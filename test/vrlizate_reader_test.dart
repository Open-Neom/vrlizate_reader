import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:vrlizate_reader/vrlizate_reader.dart';

void main() {
  test('VrPdfSampleGenerator builds a valid PDF 1.4 document in memory', () {
    final guide = VrPdfSampleGenerator.buildWelcomeGuidePdf();
    expect(guide.length, greaterThan(1000));
    expect(ascii.decode(guide.sublist(0, 8)), '%PDF-1.4');
    expect(ascii.decode(guide.sublist(guide.length - 6)).trim(), '%%EOF');

    final custom = VrPdfSampleGenerator.buildMultiPageTextPdf(
      title: 'Manual Técnico VR',
      pages: const [
        ['Capitulo 1', 'Introduccion al lector espacial'],
        ['Capitulo 2', 'Modo libro abierto de dos paginas'],
      ],
    );
    expect(ascii.decode(custom.sublist(0, 8)), '%PDF-1.4');
  });

  test('VrReadingSessionController handles 1-page, 2-page spread, distance clamps, and bookmarks', () {
    final session = VrReadingSessionController(
      title: 'Guía VR',
      totalPages: 10,
    );

    expect(session.currentPage, 1);
    expect(session.nextPage(), isTrue);
    expect(session.currentPage, 2);

    session.toggleTwoPageSpread();
    expect(session.pageStep, 2);
    expect(session.nextPage(), isTrue);
    expect(session.currentPage, 4);

    session.adjustDistance(-5.0);
    expect(session.lecternDistance, VrPdfLecternEnvironment.minDistance);

    expect(session.toggleBookmark(), isTrue);
    expect(session.bookmarks, [4]);
    session.cycleOpticalTheme();
    expect(session.opticalTheme, VrReadingOpticalTheme.vrNight);
    session.cycleAmbience();
    expect(session.ambience, VrPdfStudyAmbience.starryNight);
  });
}
