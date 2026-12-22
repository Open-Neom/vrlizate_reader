import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/foundation.dart';

/// Origin of the active PDF loaded in the VR Reading Room.
enum VrPdfSourceKind {
  /// Built-in 4-page Spanish VR Reading Guide generated locally in memory.
  welcomeGuide,

  /// Local `.pdf` selected by the user from device storage (`1D`/`2D`).
  localFile,

  /// Public HTTPS `.pdf` (open-access classics, manuals, or user URL).
  publicHttps,

  /// Multi-MB `.pdf` streamed via HTTP `206 Byte-Range` from PC Dock Station (`3D`).
  dockVaultLan,

  /// Verified ephemeral EMXI book grant held strictly in memory (zero disk cache).
  emxiGrant;

  String get badgeEs => switch (this) {
    VrPdfSourceKind.welcomeGuide => 'GUÍA INTERACTIVA',
    VrPdfSourceKind.localFile => 'PDF LOCAL',
    VrPdfSourceKind.publicHttps => 'BIBLIOTECA ABIERTA',
    VrPdfSourceKind.dockVaultLan => 'BÓVEDA PC 3D · HTTP 206',
    VrPdfSourceKind.emxiGrant => 'EMXI AUTORIZADO',
  };
}

/// Curated open-access / public-domain PDF entry reachable over public HTTPS
/// (zero Firebase Storage cost).
@immutable
class VrPdfPublicEntry {
  const VrPdfPublicEntry({
    required this.id,
    required this.title,
    required this.author,
    required this.category,
    required this.description,
    required this.pdfHttpsUrl,
  });

  final String id;
  final String title;
  final String author;
  final String category;
  final String description;
  final String pdfHttpsUrl;
}

abstract final class VrPdfFreeCatalog {
  /// Public-domain & open-access PDFs hosted by official institutions (NASA,
  /// W3C, Internet Archive / open-license documentation).
  static const List<VrPdfPublicEntry> entries = [
    VrPdfPublicEntry(
      id: 'nasa_james_webb_guide',
      title: 'NASA · Telescopio Espacial James Webb (Guía Oficial)',
      author: 'NASA · Dominio Público',
      category: 'Ciencia y Espacio',
      description:
          'Guía ilustrada de dominio público de la NASA sobre ingeniería óptica, espectroscopía y descubrimientos del JWST.',
      pdfHttpsUrl:
          'https://www.nasa.gov/wp-content/uploads/2023/03/webb-science-writers-guide.pdf',
    ),
    VrPdfPublicEntry(
      id: 'nasa_artemis_plan',
      title: 'NASA · Plan de Exploración Lunar Artemis',
      author: 'NASA · Dominio Público',
      category: 'Exploración Espacial',
      description:
          'Documento técnico oficial del programa lunar Artemis con diagramas de órbita y arquitectura de misión.',
      pdfHttpsUrl:
          'https://www.nasa.gov/wp-content/uploads/2020/12/artemis_plan-20200921.pdf',
    ),
    VrPdfPublicEntry(
      id: 'w3c_accessibility_intro',
      title: 'W3C · Principios de Accesibilidad y Diseño Universal',
      author: 'W3C WAI · Licencia Abierta',
      category: 'Tecnología Abierta',
      description:
          'Referencia técnica abierta sobre lectura accesible, contraste y ergonomía digital.',
      pdfHttpsUrl:
          'https://www.w3.org/WAI/ER/tests/xhtml/testfiles/resources/pdf/dummy.pdf',
    ),
  ];
}

/// Pure-Dart valid PDF 1.4 generator so the VR Reading Room always opens
/// instantaneously with a crisp, real 4-page Spanish PDF document (zero
/// external asset download required).
abstract final class VrPdfSampleGenerator {
  static Uint8List? _cachedGuide;

  static Uint8List buildWelcomeGuidePdf() =>
      _cachedGuide ??= buildMultiPageTextPdf(
        title: 'VRlizate · Sala de Lectura PDF 1D/2D/3D',
        pages: const [
          [
            'BIENVENIDO A LA SALA DE LECTURA VR',
            'Lectura Espacial de Documentos PDF en 1D, 2D y 3D',
            '',
            'Esta sala te permite leer tus propios libros, tesis, partituras,',
            'manuales y documentos PDF sin fatiga visual ni depender de la nube.',
            '',
            'FUENTES COMPATIBLES:',
            '  1. PDFs locales desde tu smartphone (boton Abrir PDF).',
            '  2. Libros autorizados de EMXI (lectura segura en memoria).',
            '  3. Biblioteca publica gratuita (NASA, guias abiertas, HTTPS).',
            '  4. Boveda PDF de tu Mac/PC Dock Station por streaming HTTP 206 Range.',
            '',
            'TEMAS OPTICOS ANTI-FATIGA (boton ZL o barra superior):',
            '  - Sepia Calido: papel marfil que reduce luz azul en visor VR.',
            '  - Modo Noche VR: fondo carbon con texto crema para leer a oscuras.',
            '  - Papel Original: fidelidad total de graficas e ilustraciones.',
          ],
          [
            'MODO 1D · UN SOLO SMARTPHONE',
            'Lectura inmediata sin casco ni accesorios',
            '',
            'En Modo 1D puedes alternar con un toque entre dos vistas:',
            '',
            '  A) Estudio 3D (Atril Espacial):',
            '     Tu PDF proyectado sobre un atril inmersivo dentro de la',
            '     Biblioteca Clasica, Noche Estrellada o Cabina Zen.',
            '',
            '  B) Lector Vectorial Nitido (pdfrx / PDFium):',
            '     Zoom infinito con pellizco para letras pequenas, tablas,',
            '     planos tecnicos y notas al pie con nitidez nativa.',
            '',
            'FUNCIONES INTELIGENTES INTEGRADAS:',
            '  - Leer en voz alta (TTS): narra la pagina actual con neom_tts.',
            '  - Resumir con SAIA: explica conceptos clave de esta pagina',
            '    usando IA embebida sin depender de servidores externos.',
          ],
          [
            'MODO 2D · VISOR VR + 2o SMARTPHONE MANDO',
            'Libro abierto estereoscopico en doble ojo',
            '',
            'Abre el Dock Flotante (esquina superior izquierda) para emparejar',
            'tu segundo smartphone como mando lector sin perder tu pagina:',
            '',
            'CONTROLES DEL MANDO 2D:',
            '  - Botones L / R: pagina anterior y pagina siguiente',
            '    (con pulso haptico sutil de hoja en tu mano).',
            '  - Stick vertical: acerca o aleja fisicamente el atril 3D',
            '    entre 0.9 m y 2.2 m para ajustar el tamano de letra.',
            '  - Boton X: inicia o detiene la narracion en voz alta (TTS).',
            '  - Boton Y: alterna entre 1 Pagina Grande y Libro Abierto',
            '    de 2 paginas inclinadas ergonomicamente.',
            '  - Boton ZL: cambia entre Sepia, Modo Noche VR y Original.',
            '  - Boton ZR: pide a SAIA un resumen rapido de la pagina.',
          ],
          [
            'MODO 3D · DOCK STATION PC + VISOR + MANDO',
            'Paralaje 6-DoF real (Lean-in to Read) + Boveda PDF LAN',
            '',
            'Cuando conectas tu computadora como Dock Station (3D-VR):',
            '',
            '  1. Boveda PDF LAN (HTTP 206 Byte-Range):',
            '     Abre libros tecnicos o comics de 200+ MB guardados en tu',
            '     Mac/PC sin copiar el archivo completo al smartphone.',
            '',
            '  2. Lean-in to Read (6-DoF):',
            '     Al inclinar fisicamente tu cabeza hacia adelante, la camara',
            '     estereoscopica se acerca de forma natural a diagramas o citas.',
            '',
            '  3. Gestos de Mano IA y Cerebro SAIA en PC:',
            '     Pellizca en el aire para pasar pagina y delega resumenes',
            '     profundos al modelo local neom_ollama / saia_gguf del Dock Station.',
          ],
        ],
      );

  /// Encodes a deterministic, spec-compliant PDF 1.4 document with exact byte
  /// offsets in its cross-reference table (`xref`).
  static Uint8List buildMultiPageTextPdf({
    required String title,
    required List<List<String>> pages,
  }) {
    final safePages = pages.isEmpty
        ? const [
            ['Documento vacio'],
          ]
        : pages;
    final objects = <String>[];

    // Object 1: Catalog
    objects.add('<< /Type /Catalog /Pages 2 0 R >>');

    // Reserve Object 2: Pages dictionary (filled after computing page IDs)
    final pageCount = safePages.length;
    final pageObjIds = <int>[];
    for (var i = 0; i < pageCount; i++) {
      // Object 3 is Font; each page uses 2 objects: Page + Content stream.
      pageObjIds.add(4 + i * 2);
    }
    final kids = pageObjIds.map((id) => '$id 0 R').join(' ');
    objects.add('<< /Type /Pages /Kids [ $kids ] /Count $pageCount >>');

    // Object 3: Built-in Helvetica Type1 font with WinAnsiEncoding
    objects.add(
      '<< /Type /Font /Subtype /Type1 /BaseFont /Helvetica /Encoding /WinAnsiEncoding >>',
    );

    // Objects 4..: Page + Content stream pairs
    for (var p = 0; p < pageCount; p++) {
      final pageObjId = 4 + p * 2;
      final contentObjId = pageObjId + 1;
      final lines = safePages[p];
      final streamBuf = StringBuffer()
        // Subtle header rule and page number footer
        ..writeln('0.12 0.24 0.42 rg')
        ..writeln('48 776 499 2 re f')
        ..writeln('0.10 0.12 0.16 rg');

      var y = 744;
      for (var i = 0; i < lines.length; i++) {
        final raw = _sanitizeLatin1(lines[i]);
        final fontSize = i == 0
            ? 20
            : i == 1
            ? 13
            : 12;
        if (raw.isNotEmpty) {
          streamBuf
            ..writeln('BT')
            ..writeln('/F1 $fontSize Tf')
            ..writeln('48 $y Td')
            ..writeln('(${_escapePdfString(raw)}) Tj')
            ..writeln('ET');
        }
        y -= i == 0
            ? 28
            : i == 1
            ? 24
            : 22;
        if (y < 72) break;
      }

      // Footer
      final footer = _sanitizeLatin1(
        '$title  ·  Pagina ${p + 1} de $pageCount',
      );
      streamBuf
        ..writeln('0.38 0.42 0.48 rg')
        ..writeln('BT')
        ..writeln('/F1 10 Tf')
        ..writeln('48 42 Td')
        ..writeln('(${_escapePdfString(footer)}) Tj')
        ..writeln('ET');

      final contentStr = streamBuf.toString();
      final contentLen = latin1.encode(contentStr).length;
      objects.add(
        '<< /Type /Page /Parent 2 0 R /MediaBox [0 0 595 842] '
        '/Resources << /Font << /F1 3 0 R >> >> '
        '/Contents $contentObjId 0 R >>',
      );
      objects.add('<< /Length $contentLen >>\nstream\n$contentStr\nendstream');
    }

    final out = BytesBuilder(copy: false);
    void writeAscii(String s) => out.add(latin1.encode(s));

    writeAscii('%PDF-1.4\n%\xE2\xE3\xCF\xD3\n');
    final offsets = <int>[0];
    for (var i = 0; i < objects.length; i++) {
      offsets.add(out.length);
      writeAscii('${i + 1} 0 obj\n${objects[i]}\nendobj\n');
    }
    final xrefStart = out.length;
    writeAscii('xref\n0 ${objects.length + 1}\n');
    writeAscii('0000000000 65535 f \n');
    for (var i = 1; i < offsets.length; i++) {
      writeAscii('${offsets[i].toString().padLeft(10, '0')} 00000 n \n');
    }
    writeAscii(
      'trailer\n<< /Size ${objects.length + 1} /Root 1 0 R >>\n'
      'startxref\n$xrefStart\n%%EOF\n',
    );
    return out.takeBytes();
  }

  static String _sanitizeLatin1(String input) {
    final buf = StringBuffer();
    for (final rune in input.runes) {
      if (rune >= 32 && rune <= 126) {
        buf.writeCharCode(rune);
      } else {
        buf.write(switch (rune) {
          0x00B7 => '-',
          0x2013 || 0x2014 => '-',
          0x201C || 0x201D => '"',
          0x2018 || 0x2019 => "'",
          0x00E1 => 'a',
          0x00E9 => 'e',
          0x00ED => 'i',
          0x00F3 => 'o',
          0x00FA => 'u',
          0x00F1 => 'n',
          0x00C1 => 'A',
          0x00C9 => 'E',
          0x00CD => 'I',
          0x00D3 => 'O',
          0x00DA => 'U',
          0x00D1 => 'N',
          _ => ' ',
        });
      }
    }
    return buf.toString();
  }

  static String _escapePdfString(String input) => input
      .replaceAll('\\', '\\\\')
      .replaceAll('(', '\\(')
      .replaceAll(')', '\\)');
}
