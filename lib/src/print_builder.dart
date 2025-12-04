import 'esc_pos/generator.dart';
import 'esc_pos/enums.dart';
import 'esc_pos/pos_styles.dart';
import 'esc_pos/barcode.dart';
import 'esc_pos/capability_profile.dart'; 
import 'package:image/image.dart' as img;

class PrintBuilder {
  late Generator _generator;
  final List<int> _bytes = [];

  PrintBuilder._(PaperSize paperSize, CapabilityProfile profile) {
    _generator = Generator(paperSize, profile);
  }

  static PrintBuilder create({
    PaperSize paperSize = PaperSize.mm80,
    required CapabilityProfile profile,
  }) {
    return PrintBuilder._(paperSize, profile);
  }

  PrintBuilder text(
    String text, {
    PosStyles styles = const PosStyles(),
    bool bold = false,
    bool reverse = false,
    PosAlign align = PosAlign.left,
    PosTextSize size = PosTextSize.size1,
  }) {
    final newStyle = styles.copyWith(
      bold: bold,
      reverse: reverse,
      align: align,
      height: size,
      width: size,
    );
    _bytes.addAll(_generator.text(text, styles: newStyle));
    return this;
  }

  PrintBuilder row(List<PosColumn> columns) {
    _bytes.addAll(_generator.row(columns));
    return this;
  }

  PrintBuilder keyValue(
    String key,
    String value, {
    bool bold = false,
  }) {
    _bytes.addAll(_generator.row([
      PosColumn(
        text: key,
        width: 6,
        styles: PosStyles(align: PosAlign.left, bold: bold),
      ),
      PosColumn(
        text: value,
        width: 6,
        styles: PosStyles(align: PosAlign.right, bold: bold),
      ),
    ]));
    return this;
  }

  PrintBuilder image(img.Image image, {PosAlign align = PosAlign.center}) {
    _bytes.addAll(_generator.image(image, align: align));
    return this;
  }

  PrintBuilder barcode(
    Barcode barcode, {
    int? width,
    int? height,
    PosAlign align = PosAlign.center,
  }) {
    _bytes.addAll(_generator.barcode(
      barcode,
      width: width,
      height: height,
      align: align,
    ));
    return this;
  }

  PrintBuilder qrcode(
    String text, {
    QRSize size = QRSize.Size4,
    QRCorrection level = QRCorrection.L,
  }) {
    _bytes.addAll(_generator.qrcode(text, size: size, cor: level));
    return this;
  }

  PrintBuilder hr({String char = '-', int lines = 1}) {
    _bytes.addAll(_generator.hr(ch: char, linesAfter: 0));
    return this;
  }

  PrintBuilder rawBytes(List<int> cmd) {
    _bytes.addAll(cmd);
    return this;
  }

  PrintBuilder feed([int lines = 1]) {
    _bytes.addAll(_generator.feed(lines));
    return this;
  }

  PrintBuilder cut() {
    _bytes.addAll(_generator.cut());
    return this;
  }

  List<int> build() {
    return _bytes;
  }
}
