import 'enums.dart';

class Barcode {
  final BarcodeType type;
  final List<int> data;

  const Barcode(this.type, this.data);

  factory Barcode.upcA(List<int> data) => Barcode(BarcodeType.UPCA, data);
  factory Barcode.upcE(List<int> data) => Barcode(BarcodeType.UPCE, data);
  factory Barcode.ean13(List<int> data) => Barcode(BarcodeType.JAN13, data);
  factory Barcode.ean8(List<int> data) => Barcode(BarcodeType.JAN8, data);
  factory Barcode.code39(List<int> data) => Barcode(BarcodeType.CODE39, data);
  factory Barcode.itf(List<int> data) => Barcode(BarcodeType.ITF, data);
  factory Barcode.codabar(List<int> data) => Barcode(BarcodeType.CODABAR, data);
  factory Barcode.code93(List<int> data) => Barcode(BarcodeType.CODE93, data);
  factory Barcode.code128(List<int> data) => Barcode(BarcodeType.CODE128, data);
}