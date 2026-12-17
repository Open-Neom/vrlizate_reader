import 'dart:math' as math;
import 'dart:typed_data';

import 'package:flutter_scene/scene.dart';
import 'package:vector_math/vector_math.dart' as vm;
import 'package:vrlizate_scene/vrlizate_scene.dart';

/// Ambient architectural setting around the 3D stereoscopic PDF Lectern.
enum VrPdfStudyAmbience {
  warmLibrary,
  starryNight,
  zenStudio;

  String get labelEs => switch (this) {
    VrPdfStudyAmbience.warmLibrary => 'Biblioteca Clásica',
    VrPdfStudyAmbience.starryNight => 'Noche Estrellada',
    VrPdfStudyAmbience.zenStudio => 'Cabina Zen',
  };

  VrPdfStudyAmbience get next => switch (this) {
    VrPdfStudyAmbience.warmLibrary => VrPdfStudyAmbience.starryNight,
    VrPdfStudyAmbience.starryNight => VrPdfStudyAmbience.zenStudio,
    VrPdfStudyAmbience.zenStudio => VrPdfStudyAmbience.warmLibrary,
  };
}

/// Low-draw-call instanced 3D study room & floating stereoscopic lectern for
/// reading PDF pages in `1D`, `2D`, and `3D` (`flutter_scene`).
///
/// Supports both **1-Page Large Mode** and **Open Book 2-Page Spread Mode**
/// (two pages angled gently inward like a real open hardcover), with dynamic
/// distance (`Z`) and vertical height (`Y`) adjustments.
class VrPdfLecternEnvironment {
  VrPdfLecternEnvironment(this.scene) {
    _buildRoom();
    _buildLectern();
    applyAmbience(VrPdfStudyAmbience.warmLibrary);
  }

  static const double minDistance = 0.85;
  static const double maxDistance = 2.35;
  static const double defaultDistance = 1.48;
  static const double defaultHeightY = 1.56;
  static const double singlePageHeight = 1.38;
  static const double spreadPageHeight = 1.24;
  static const double spreadFoldRadians = 0.16; // ~9.2° ergonomic book fold

  final Scene scene;
  final Geometry _unitBox = CuboidGeometry(vm.Vector3.all(1));

  late final Node _lecternRoot;
  late final Node _singlePageNode;
  late final Node _singleFrameNode;
  late final Node _leftSpreadNode;
  late final Node _rightSpreadNode;
  late final Node _spreadBackingNode;
  late final DirectionalLight _keyLight;
  late final PointLight _lampLight;

  double _distance = defaultDistance;
  double _heightY = defaultHeightY;
  bool _twoPageSpread = false;
  double _singleAspect = 1 / 1.414;
  double _leftAspect = 1 / 1.414;
  double _rightAspect = 1 / 1.414;

  double get distance => _distance;
  double get heightY => _heightY;
  bool get twoPageSpread => _twoPageSpread;

  static PhysicallyBasedMaterial _mat(
    double r,
    double g,
    double b, {
    double roughness = .88,
    double metallic = 0,
    vm.Vector4? emissive,
  }) {
    final m = PhysicallyBasedMaterial()
      ..baseColorFactor = vm.Vector4(r, g, b, 1)
      ..roughnessFactor = roughness
      ..metallicFactor = metallic
      ..vertexColorWeight = 0;
    if (emissive != null) m.emissiveFactor = emissive;
    return m;
  }

  static vm.Matrix4 _box(
    double x,
    double y,
    double z,
    double w,
    double h,
    double d, {
    double rotY = 0,
  }) => vm.Matrix4.translationValues(x, y, z)
    ..rotateY(rotY)
    ..multiply(vm.Matrix4.diagonal3Values(w, h, d));

  void _batch(
    String name,
    PhysicallyBasedMaterial material,
    Iterable<vm.Matrix4> transforms,
  ) {
    final mesh = InstancedMesh(
      geometry: _unitBox,
      material: material,
      cullInstances: true,
    );
    for (final t in transforms) {
      mesh.addInstance(t);
    }
    scene.add(
      Node(name: 'pdf_study_$name')
        ..raycastable = false
        ..addComponent(InstancedMeshComponent(mesh)),
    );
  }

  void _buildRoom() {
    final woodFloor = _mat(.14, .09, .06, roughness: .78);
    final mahogany = _mat(.19, .10, .06, roughness: .72);
    final wall = _mat(.08, .09, .12, roughness: .94);
    final brass = _mat(.76, .58, .26, roughness: .35, metallic: .72);
    final warmLamp = _mat(
      1.0,
      .86,
      .62,
      roughness: .25,
      emissive: vm.Vector4(.95, .74, .42, 1),
    );
    final bookAmber = _mat(.42, .22, .12, roughness: .86);
    final bookNavy = _mat(.12, .20, .36, roughness: .86);
    final bookEmerald = _mat(.12, .30, .24, roughness: .86);

    // Cozy 10 m × 10 m sanctuary enclosure + floor
    _batch('floor', woodFloor, [_box(0, -.05, 0, 10.0, .10, 10.0)]);
    _batch('walls', wall, [
      _box(0, 2.6, -4.8, 10.2, 5.2, .18),
      _box(-4.8, 2.6, 0, .18, 5.2, 10.2),
      _box(4.8, 2.6, 0, .18, 5.2, 10.2),
      _box(0, 2.6, 4.8, 10.2, 5.2, .18),
      _box(0, 5.2, 0, 10.2, .18, 10.2),
    ]);

    // Left & right library bookshelves + reading desk
    final woodParts = <vm.Matrix4>[
      // Desk in front of viewer below the floating lectern
      _box(0, .74, -2.15, 2.4, .07, .85),
      _box(-1.05, .37, -2.15, .10, .74, .75),
      _box(1.05, .37, -2.15, .10, .74, .75),
      // Bookshelf carcasses on left and right walls
      for (final side in [-1.0, 1.0]) ...[
        _box(side * 4.42, 2.1, -1.2, .45, 4.2, 5.6),
        for (var shelf = 0; shelf < 5; shelf++)
          _box(side * 4.28, .48 + shelf * .78, -1.2, .52, .05, 5.5),
      ],
      // Rear framing beams
      _box(-2.4, 2.6, -4.62, .18, 5.2, .22),
      _box(2.4, 2.6, -4.62, .18, 5.2, .22),
    ];
    _batch('mahogany', mahogany, woodParts);

    // Decorative instanced books along side bookshelves
    final amberBooks = <vm.Matrix4>[];
    final navyBooks = <vm.Matrix4>[];
    final emeraldBooks = <vm.Matrix4>[];
    for (final side in [-1.0, 1.0]) {
      for (var shelf = 0; shelf < 5; shelf++) {
        final y = .67 + shelf * .78;
        for (var slot = 0; slot < 14; slot++) {
          final z = -3.65 + slot * .36;
          final h = .28 + ((shelf * 7 + slot * 3) % 4) * .035;
          final x = side * 4.22;
          final tr = _box(x, y, z, .24, h, .09);
          switch ((shelf + slot) % 3) {
            case 0:
              amberBooks.add(tr);
            case 1:
              navyBooks.add(tr);
            default:
              emeraldBooks.add(tr);
          }
        }
      }
    }
    _batch('books_amber', bookAmber, amberBooks);
    _batch('books_navy', bookNavy, navyBooks);
    _batch('books_emerald', bookEmerald, emeraldBooks);

    // Brass reading lamp on the right edge of the desk
    _batch('brass', brass, [
      _box(0.95, .79, -2.1, .22, .03, .22),
      _box(0.95, 1.04, -2.1, .03, .50, .03),
      _box(0.84, 1.28, -2.02, .26, .04, .18),
    ]);
    _batch('lamp_glow', warmLamp, [_box(0.82, 1.24, -2.0, .20, .04, .12)]);

    scene.add(
      Node()..addComponent(
        DirectionalLightComponent.aimed(
          _keyLight = DirectionalLight(
            color: vm.Vector3(.96, .91, .84),
            intensity: 1.5,
          ),
          vm.Vector3(.35, -.82, -.45),
        ),
      ),
    );
    scene.add(
      Node()
        ..localTransform = vm.Matrix4.translationValues(.82, 1.52, -1.9)
        ..addComponent(
          PointLightComponent(
            _lampLight = PointLight(
              color: vm.Vector3(1.0, .84, .58),
              intensity: 2.2,
              range: 7.5,
            ),
          ),
        ),
    );
  }

  void _buildLectern() {
    _lecternRoot = Node(name: 'pdf_lectern_root');
    final backingMat = _mat(.07, .08, .11, roughness: .85);
    final placeholderMat = UnlitMaterial()
      ..baseColorFactor = vm.Vector4(.92, .88, .78, 1)
      ..vertexColorWeight = 0;

    _singleFrameNode = Node(
      name: 'pdf_single_frame',
      mesh: Mesh(_unitBox, backingMat),
    )..raycastable = false;

    _singlePageNode = Node(
      name: 'pdf_single_page',
      mesh: Mesh(
        PlaneGeometry(
          width: singlePageHeight * _singleAspect,
          depth: singlePageHeight,
        ),
        placeholderMat,
      ),
    )..raycastable = false;

    _spreadBackingNode = Node(
      name: 'pdf_spread_spine',
      mesh: Mesh(_unitBox, _mat(.22, .12, .07, roughness: .75)),
    )..raycastable = false;

    _leftSpreadNode = Node(
      name: 'pdf_spread_left',
      mesh: Mesh(
        PlaneGeometry(
          width: spreadPageHeight * _leftAspect,
          depth: spreadPageHeight,
        ),
        placeholderMat,
      ),
    )..raycastable = false;

    _rightSpreadNode = Node(
      name: 'pdf_spread_right',
      mesh: Mesh(
        PlaneGeometry(
          width: spreadPageHeight * _rightAspect,
          depth: spreadPageHeight,
        ),
        placeholderMat,
      ),
    )..raycastable = false;

    _lecternRoot
      ..add(_singleFrameNode)
      ..add(_singlePageNode)
      ..add(_spreadBackingNode)
      ..add(_leftSpreadNode)
      ..add(_rightSpreadNode);
    scene.add(_lecternRoot);
    _syncLecternLayout();
  }

  void applyAmbience(VrPdfStudyAmbience ambience) {
    switch (ambience) {
      case VrPdfStudyAmbience.warmLibrary:
        VrSky.applyGradient(
          scene,
          VrSky.interior(
            ceiling: vm.Vector3(.08, .065, .055),
            walls: vm.Vector3(.055, .048, .044),
            floor: vm.Vector3(.035, .026, .020),
          ),
          intensity: .75,
        );
        _keyLight.intensity = 1.55;
        _lampLight.intensity = 2.4;
      case VrPdfStudyAmbience.starryNight:
        VrSky.applyGradient(
          scene,
          VrSky.interior(
            ceiling: vm.Vector3(.012, .020, .052),
            walls: vm.Vector3(.010, .016, .036),
            floor: vm.Vector3(.006, .010, .020),
          ),
          intensity: .45,
        );
        _keyLight.intensity = .65;
        _lampLight.intensity = 1.3;
      case VrPdfStudyAmbience.zenStudio:
        VrSky.applyGradient(
          scene,
          VrSky.interior(
            ceiling: vm.Vector3(.045, .068, .075),
            walls: vm.Vector3(.032, .050, .058),
            floor: vm.Vector3(.020, .032, .038),
          ),
          intensity: .68,
        );
        _keyLight.intensity = 1.25;
        _lampLight.intensity = 1.8;
    }
  }

  void setLecternTransform({double? distance, double? heightY}) {
    if (distance != null && distance.isFinite) {
      _distance = distance.clamp(minDistance, maxDistance);
    }
    if (heightY != null && heightY.isFinite) {
      _heightY = heightY.clamp(1.15, 2.05);
    }
    _syncLecternLayout();
  }

  void setTwoPageSpread(bool spread) {
    if (_twoPageSpread == spread) return;
    _twoPageSpread = spread;
    _syncLecternLayout();
  }

  /// Uploads an RGBA8888 bitmap onto the single-page 3D lectern.
  void setSinglePagePixels({
    required Uint8List rgbaPixels,
    required int width,
    required int height,
  }) {
    final aspect = height > 0 ? (width / height).clamp(0.45, 1.85) : (1 / 1.414);
    _singleAspect = aspect;
    final texture = Texture2D.fromPixels(
      rgbaPixels,
      width,
      height,
      sampling: const TextureSampling(mipmaps: false),
    );
    _singlePageNode.mesh = Mesh(
      PlaneGeometry(
        width: singlePageHeight * aspect,
        depth: singlePageHeight,
      ),
      UnlitMaterial(colorTexture: texture)..vertexColorWeight = 0,
    );
    _syncLecternLayout();
  }

  /// Uploads left & optional right RGBA8888 bitmaps for Open Book 2-Page mode.
  void setSpreadPixels({
    required Uint8List leftRgba,
    required int leftWidth,
    required int leftHeight,
    Uint8List? rightRgba,
    int? rightWidth,
    int? rightHeight,
  }) {
    _leftAspect = leftHeight > 0
        ? (leftWidth / leftHeight).clamp(0.45, 1.65)
        : (1 / 1.414);
    final leftTex = Texture2D.fromPixels(
      leftRgba,
      leftWidth,
      leftHeight,
      sampling: const TextureSampling(mipmaps: false),
    );
    _leftSpreadNode.mesh = Mesh(
      PlaneGeometry(
        width: spreadPageHeight * _leftAspect,
        depth: spreadPageHeight,
      ),
      UnlitMaterial(colorTexture: leftTex)..vertexColorWeight = 0,
    );

    if (rightRgba != null && rightWidth != null && rightHeight != null) {
      _rightAspect = rightHeight > 0
          ? (rightWidth / rightHeight).clamp(0.45, 1.65)
          : _leftAspect;
      final rightTex = Texture2D.fromPixels(
        rightRgba,
        rightWidth,
        rightHeight,
        sampling: const TextureSampling(mipmaps: false),
      );
      _rightSpreadNode.mesh = Mesh(
        PlaneGeometry(
          width: spreadPageHeight * _rightAspect,
          depth: spreadPageHeight,
        ),
        UnlitMaterial(colorTexture: rightTex)..vertexColorWeight = 0,
      );
      _rightSpreadNode.visible = _twoPageSpread;
    } else {
      _rightSpreadNode.visible = false;
    }
    _syncLecternLayout();
  }

  void _syncLecternLayout() {
    _lecternRoot.localTransform = vm.Matrix4.translationValues(
      0,
      _heightY,
      -_distance,
    );

    final singleW = singlePageHeight * _singleAspect;
    _singleFrameNode
      ..visible = !_twoPageSpread
      ..localTransform = _box(
        0,
        0,
        -.028,
        singleW + .06,
        singlePageHeight + .06,
        .035,
      );
    // PlaneGeometry faces +Y by default; rotateX(+pi/2) + scaleX(-1) faces +Z
    // with upright, unmirrored UVs (same convention as VrCinemaDemo).
    _singlePageNode
      ..visible = !_twoPageSpread
      ..localTransform =
          (vm.Matrix4.identity()
            ..multiply(vm.Matrix4.rotationX(math.pi / 2))
            ..scaleByVector3(vm.Vector3(-1, 1, 1)));

    final leftW = spreadPageHeight * _leftAspect;
    final rightW = spreadPageHeight * _rightAspect;
    const spineGap = 0.025;
    _spreadBackingNode
      ..visible = _twoPageSpread
      ..localTransform = _box(0, 0, -.035, .04, spreadPageHeight + .05, .04);

    _leftSpreadNode
      ..visible = _twoPageSpread
      ..localTransform =
          (vm.Matrix4.translationValues(
              -(leftW * 0.5 + spineGap),
              0,
              math.sin(spreadFoldRadians) * leftW * 0.45,
            )
            ..rotateY(spreadFoldRadians)
            ..multiply(vm.Matrix4.rotationX(math.pi / 2))
            ..scaleByVector3(vm.Vector3(-1, 1, 1)));

    _rightSpreadNode.localTransform =
        (vm.Matrix4.translationValues(
            rightW * 0.5 + spineGap,
            0,
            math.sin(spreadFoldRadians) * rightW * 0.45,
          )
          ..rotateY(-spreadFoldRadians)
          ..multiply(vm.Matrix4.rotationX(math.pi / 2))
          ..scaleByVector3(vm.Vector3(-1, 1, 1)));
    if (!_twoPageSpread) _rightSpreadNode.visible = false;
  }
}
