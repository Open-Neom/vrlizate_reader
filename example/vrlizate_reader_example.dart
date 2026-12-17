import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:vrlizate_reader/vrlizate_reader.dart';

/// Escenario 1: Generar un PDF 1.4 válido en memoria sin dependencias nativas
/// (`VrPdfSampleGenerator`), ideal para guías de bienvenida o manuales embebidos.
void scenarioGenerateInMemoryPdf() {
  final pdfBytes = VrPdfSampleGenerator.buildMultiPageTextPdf(
    title: 'Guía Rápida de Lectura Espacial',
    pages: const [
      ['BIENVENIDO', 'Este PDF fue generado 100% en Pure Dart en memoria.'],
      ['MODO LIBRO', 'Alterna entre 1 pagina grande o libro abierto en 3D.'],
    ],
  );
  final header = ascii.decode(pdfBytes.sublist(0, 8));
  assert(header == '%PDF-1.4');
  debugPrint('[1] PDF generado en memoria: $header (${pdfBytes.length} bytes)');
}

/// Escenario 2: Controlar paginación en modo libro abierto (2 páginas),
/// distancia ergonómica del atril 3D, tema óptico sepia/noche y marcadores.
void scenarioReadingSessionFlow() {
  final session = VrReadingSessionController(
    title: 'Manual del Telescopio James Webb',
    totalPages: 24,
    opticalTheme: VrReadingOpticalTheme.warmSepia,
  );

  session.toggleTwoPageSpread(); // Modo libro abierto (avanza de 2 en 2)
  session.nextPage();
  session.adjustDistance(-0.20); // Acerca el atril 20 cm
  session.toggleBookmark();
  session.cycleAmbience(); // Biblioteca Clásica -> Noche Estrellada

  assert(session.currentPage == 3 && session.bookmarks.contains(3));
  debugPrint(
    '[2] Página ${session.currentPage}/${session.totalPages} '
    '(atril a ${session.lecternDistance.toStringAsFixed(2)} m, '
    'ambiente=${session.ambience.labelEs}, marcadores=${session.bookmarks})',
  );
}

/// Escenario 3: Inspeccionar el catálogo de documentos públicos abiertos (NASA / W3C).
void scenarioOpenAccessPdfCatalog() {
  final entries = VrPdfFreeCatalog.entries;
  assert(entries.isNotEmpty);
  debugPrint(
    '[3] Documentos abiertos disponibles (${entries.length}): '
    '${entries.map((e) => e.title).join(' | ')}',
  );
}

void main() {
  scenarioGenerateInMemoryPdf();
  scenarioReadingSessionFlow();
  scenarioOpenAccessPdfCatalog();
}
