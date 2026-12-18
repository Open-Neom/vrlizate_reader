import 'package:flutter/foundation.dart';
import 'package:vrlizate_commons/vrlizate_commons.dart';
import 'package:vrlizate_core/vrlizate_core.dart';

import 'vr_pdf_lectern_environment.dart';

/// Anti-fatigue optical tint themes for reading inside smartphone VR lenses.
enum VrReadingOpticalTheme {
  warmSepia('Sepia Cálido'),
  vrNight('Modo Noche VR'),
  originalPaper('Papel Original');

  const VrReadingOpticalTheme(this.labelEs);
  final String labelEs;

  VrReadingOpticalTheme get next => switch (this) {
    VrReadingOpticalTheme.warmSepia => VrReadingOpticalTheme.vrNight,
    VrReadingOpticalTheme.vrNight => VrReadingOpticalTheme.originalPaper,
    VrReadingOpticalTheme.originalPaper => VrReadingOpticalTheme.warmSepia,
  };
}

/// Pluggable document page source allowing any Flutter host to supply pages
/// from `pdfrx`, `pdfx`, EPUB renderers, or rasterized image buffers without
/// coupling `vrlizate_reader` to a specific PDF engine.
abstract class VrDocumentPageSource {
  String get title;
  int get pageCount;

  /// Renders the 1-based [pageNumber] into straight-RGBA pixels (`width`, `height`, `rgbaBytes`).
  Future<({int width, int height, Uint8List rgbaBytes})?> renderPageRgba(
    int pageNumber, {
    int targetWidth = 1024,
  });

  Future<void> dispose();
}

/// Stateful reading session controller managing page navigation, 1-page vs
/// 2-page open-book spread stepping, ergonomic lectern distance/height,
/// optical theme, study ambience, and bookmarks.
class VrReadingSessionController extends ChangeNotifier
    with VrSintReactiveMixin
    implements VrReadingSessionUseCase {
  VrReadingSessionController({
    required this.title,
    required int totalPages,
    int initialPage = 1,
    bool twoPageSpread = false,
    VrReadingOpticalTheme opticalTheme = VrReadingOpticalTheme.warmSepia,
    VrPdfStudyAmbience ambience = VrPdfStudyAmbience.warmLibrary,
    double lecternDistance = VrPdfLecternEnvironment.defaultDistance,
    double lecternHeightY = VrPdfLecternEnvironment.defaultHeightY,
  }) : _totalPages = totalPages < 1 ? 1 : totalPages,
       _currentPage = initialPage.clamp(1, totalPages < 1 ? 1 : totalPages),
       _twoPageSpread = twoPageSpread,
       _opticalTheme = opticalTheme,
       _ambience = ambience,
       _lecternDistance = lecternDistance.clamp(
         VrPdfLecternEnvironment.minDistance,
         VrPdfLecternEnvironment.maxDistance,
       ),
       _lecternHeightY = lecternHeightY.clamp(1.0, 2.2);

  final String title;
  final Set<int> _bookmarks = <int>{};
  int _totalPages;
  int _currentPage;
  bool _twoPageSpread;
  VrReadingOpticalTheme _opticalTheme;
  VrPdfStudyAmbience _ambience;
  double _lecternDistance;
  double _lecternHeightY;

  @override
  int get totalPages => _totalPages;
  @override
  int get currentPage => _currentPage;
  @override
  double get zoomFactor =>
      (VrPdfLecternEnvironment.defaultDistance / _lecternDistance)
          .clamp(0.5, 2.5);
  @override
  void setZoom(double factor) {
    if (!factor.isFinite || factor <= 0) return;
    _lecternDistance = (VrPdfLecternEnvironment.defaultDistance / factor).clamp(
      VrPdfLecternEnvironment.minDistance,
      VrPdfLecternEnvironment.maxDistance,
    );
    notifyListeners();
  }
  bool get twoPageSpread => _twoPageSpread;
  VrReadingOpticalTheme get opticalTheme => _opticalTheme;
  VrPdfStudyAmbience get ambience => _ambience;
  double get lecternDistance => _lecternDistance;
  double get lecternHeightY => _lecternHeightY;
  List<int> get bookmarks => (_bookmarks.toList()..sort());

  double get progress => _totalPages <= 1
      ? 1.0
      : ((_currentPage - 1) / (_totalPages - 1)).clamp(0.0, 1.0);

  int get pageStep => _twoPageSpread ? 2 : 1;

  bool get canGoNext => _currentPage + pageStep <= _totalPages ||
      (_twoPageSpread && _currentPage < _totalPages);

  bool get canGoPrevious => _currentPage > 1;

  @override
  void goToPage(int page) {
    final clamped = page.clamp(1, _totalPages);
    if (clamped == _currentPage) return;
    _currentPage = clamped;
    notifyListeners();
  }

  @override
  bool nextPage() {
    if (!canGoNext) return false;
    _currentPage = (_currentPage + pageStep).clamp(1, _totalPages);
    notifyListeners();
    return true;
  }

  @override
  bool previousPage() {
    if (!canGoPrevious) return false;
    _currentPage = (_currentPage - pageStep).clamp(1, _totalPages);
    notifyListeners();
    return true;
  }

  void toggleTwoPageSpread() {
    _twoPageSpread = !_twoPageSpread;
    notifyListeners();
  }

  void cycleOpticalTheme() {
    _opticalTheme = _opticalTheme.next;
    notifyListeners();
  }

  void cycleAmbience() {
    _ambience = _ambience.next;
    notifyListeners();
  }

  void adjustDistance(double deltaMeters) {
    if (!deltaMeters.isFinite) return;
    _lecternDistance = (_lecternDistance + deltaMeters).clamp(
      VrPdfLecternEnvironment.minDistance,
      VrPdfLecternEnvironment.maxDistance,
    );
    notifyListeners();
  }

  void adjustHeight(double deltaMeters) {
    if (!deltaMeters.isFinite) return;
    _lecternHeightY = (_lecternHeightY + deltaMeters).clamp(1.0, 2.2);
    notifyListeners();
  }

  bool toggleBookmark([int? page]) {
    final target = (page ?? _currentPage).clamp(1, _totalPages);
    final added = _bookmarks.add(target);
    if (!added) _bookmarks.remove(target);
    notifyListeners();
    return added;
  }

  void updateTotalPages(int totalPages) {
    _totalPages = totalPages < 1 ? 1 : totalPages;
    _currentPage = _currentPage.clamp(1, _totalPages);
    notifyListeners();
  }
}
