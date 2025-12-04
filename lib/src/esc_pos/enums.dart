enum PosTextSize { size1, size2, size3, size4, size5, size6, size7, size8 }
enum PosAlign { left, center, right }
enum PosCutMode { full, partial }
enum PosFontType { fontA, fontB }
enum QRCorrection { L, M, Q, H }
enum QRSize { Size1, Size2, Size3, Size4, Size5, Size6, Size7, Size8 }
enum BarcodeType {
  UPCA,
  UPCE,
  JAN13,
  JAN8,
  CODE39,
  ITF,
  CODABAR,
  CODE93,
  CODE128
}

enum PaperSize { mm58, mm80 }

extension PaperSizeExt on PaperSize {
  int get width {
    return this == PaperSize.mm58 ? 384 : 576;
  }
}