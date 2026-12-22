## Unreleased (flutter_scene 0.25.1) - 2026-12-22

- Upgrade to `flutter_scene ^0.25.1` and remove legacy `scaleByVector3(-1, 1, 1)` X-mirror transforms on single-page and two-page spread lectern quads in `VrPdfLecternEnvironment`.

## 1.0.0

- Extracted immersive 3D stereoscopic reading room and document pagination engine into the public VRlizate SDK:
  - `VrPdfLecternEnvironment` and `VrPdfStudyAmbience` (`warmLibrary`, `starryNight`, `zenStudio`) with 1-page large mode and ergonomic 2-page open-book spread.
  - `VrPdfSampleGenerator` (zero-dependency pure-Dart valid PDF 1.4 generator) and `VrPdfFreeCatalog`.
  - `VrReadingSessionController`, `VrReadingOpticalTheme`, and pluggable `VrDocumentPageSource` interface.
