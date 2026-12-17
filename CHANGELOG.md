## 1.0.0

- Extracted immersive 3D stereoscopic reading room and document pagination engine into the public VRlizate SDK:
  - `VrPdfLecternEnvironment` and `VrPdfStudyAmbience` (`warmLibrary`, `starryNight`, `zenStudio`) with 1-page large mode and ergonomic 2-page open-book spread.
  - `VrPdfSampleGenerator` (zero-dependency pure-Dart valid PDF 1.4 generator) and `VrPdfFreeCatalog`.
  - `VrReadingSessionController`, `VrReadingOpticalTheme`, and pluggable `VrDocumentPageSource` interface.
