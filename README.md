# vrlizate_reader

![Arquitectura de vrlizate_reader](doc/overview.png)

Sala de lectura estereoscópica en 3D para documentos PDF y libros dentro del **VRlizate SDK** (`v1.0.0`): atril de madera flotante con modo **1 página grande** o **libro abierto de 2 páginas**, 3 ambientes de estudio (`Biblioteca Clásica`, `Noche Estrellada`, `Cabina Zen`), temas ópticos anti-fatiga, controlador de paginación/marcadores y generador de documentos PDF 1.4 en Pure Dart.

> Versión actual: **1.0.0**. Consulta [CHANGELOG.md](CHANGELOG.md). Desacoplado de cualquier motor PDF concreto mediante `VrDocumentPageSource`: tu app puede inyectar `pdfrx`, `pdfx`, EPUB o imágenes rasterizadas.

---

## ¿Qué resuelve y cuándo usarlo?

- **Lectura inmersiva sin fatiga ocular (`VrPdfLecternEnvironment`):** construye un estudio 3D de muy pocos *draw calls* sobre `flutter_scene` con atril ajustable en distancia (`0.85–2.35 m`), altura vertical y plegado ergonómico de libro abierto (`~9.2°`).
- **Temas ópticos para lentes VR (`VrReadingOpticalTheme`):** alterna entre `Sepia Cálido`, `Modo Noche VR` y `Papel Original`.
- **Controlador de sesión completo (`VrReadingSessionController`):** maneja paginación de 1 o 2 páginas, marcadores, progreso, cambio de ambiente e integración natural con mirada/joystick (`L`/`R`).
- **Generador PDF 1.4 cero-dependencias (`VrPdfSampleGenerator`):** crea documentos PDF válidos en memoria al instante para tutoriales, pruebas o recibos sin descargas externas.

---

## Instalación

```yaml
dependencies:
  vrlizate_reader: ^1.0.0
  vrlizate_scene: ^1.0.0
```

---

## Ejemplos de implementación

Consulta los 3 escenarios verificables en [example/vrlizate_reader_example.dart](example/vrlizate_reader_example.dart).

### 1. Montar el atril y sala de estudio 3D en `flutter_scene`

```dart
import 'package:vrlizate_reader/vrlizate_reader.dart';

final lectern = VrPdfLecternEnvironment(scene)
  ..applyAmbience(VrPdfStudyAmbience.starryNight);
// Ajusta distancia ergonómica y modo libro abierto (2 páginas inclinadas)
```

### 2. Gestionar paginación, marcadores y temas ópticos (`VrReadingSessionController`)

```dart
final session = VrReadingSessionController(
  title: 'Manual Técnico VR',
  totalPages: 24,
  opticalTheme: VrReadingOpticalTheme.warmSepia,
);

session.toggleTwoPageSpread();
session.nextPage();
session.adjustDistance(-0.20);
session.toggleBookmark();
```

### 3. Generar un PDF 1.4 válido en memoria al vuelo (`VrPdfSampleGenerator`)

```dart
final pdfBytes = VrPdfSampleGenerator.buildMultiPageTextPdf(
  title: 'Guía de Bienvenida VR',
  pages: const [
    ['CAPITULO 1', 'Lectura espacial en 1D, 2D y 3D.'],
    ['CAPITULO 2', 'Usa L y R en el mando para pasar paginas.'],
  ],
);
```

---

## API principal

| Clase | Responsabilidad |
| --- | --- |
| `VrPdfLecternEnvironment` & `VrPdfStudyAmbience` | Sala de lectura 3D y atril flotante (1 página o libro abierto de 2 páginas). |
| `VrReadingSessionController` | `ChangeNotifier` de paginación, distancia, altura, tema óptico y marcadores. |
| `VrDocumentPageSource` | Interfaz pluggable para inyectar páginas RGBA desde `pdfrx`, `pdfx` o EPUB. |
| `VrPdfSampleGenerator` & `VrPdfFreeCatalog` | Generador PDF 1.4 en memoria y catálogo de documentos abiertos (NASA / W3C). |

---

## Verificación

```sh
flutter pub get
flutter analyze
flutter test
```

## Licencia

Apache License 2.0 — consulta [LICENSE](LICENSE).
