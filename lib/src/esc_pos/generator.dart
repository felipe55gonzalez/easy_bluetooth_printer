import 'dart:convert';
import 'dart:typed_data';
import 'package:image/image.dart' as img;
import 'package:gbk_codec/gbk_codec.dart';
import 'commands.dart';
import 'enums.dart';
import 'pos_styles.dart';
import 'barcode.dart';

class Generator {
  final PaperSize _paperSize;
  int _maxCharsPerLine = 0;

  Generator(this._paperSize) {
    _maxCharsPerLine = _paperSize == PaperSize.mm58 ? 32 : 48;
  }

  List<int> text(String text, {
    PosStyles styles = const PosStyles(),
    int linesAfter = 0,
    bool containsChinese = false,
  }) {
    List<int> bytes = [];
    
    bytes += _setStyles(styles);

    if (containsChinese) {
      bytes += gbk.encode(text);
    } else {
      try {
        bytes += latin1.encode(text);
      } catch (e) {
        bytes += utf8.encode(text);
      }
    }
    
    bytes += [10];
    
    if (linesAfter > 0) {
      bytes += feed(linesAfter);
    }
    return bytes;
  }

  List<int> _setStyles(PosStyles styles) {
    List<int> bytes = [];
    
    bytes += [27, 97, styles.align.index];
    
    bytes += [27, 77, styles.fontType.index];

    bytes += [27, 69, styles.bold ? 1 : 0];

    bytes += [27, 45, styles.underline ? 1 : 0];

    bytes += [29, 66, styles.reverse ? 1 : 0];

    bytes += [27, 86, styles.turn90 ? 1 : 0];

    int width = styles.width.index;
    int height = styles.height.index;
    bytes += [29, 33, (width << 4) | height];

    bytes += [27, 116, styles.codeTable];

    return bytes;
  }


  List<int> feed(int n) => [27, 100, n];

  List<int> cut({PosCutMode mode = PosCutMode.full}) {
    List<int> bytes = [];
    bytes += [29, 86, mode == PosCutMode.full ? 65 : 66, 0];
    return bytes;
  }

  List<int> reset() => DocCommands.init;
  
  List<int> beep({int n = 3, int duration = 50}) {
     return [27, 66, n, duration]; 
  }

  List<int> drawer({int pin = 2}) {
    return pin == 2 ? [27, 112, 0, 25, 250] : [27, 112, 1, 25, 250];
  }

  List<int> hr({String ch = '-', int? len, int linesAfter = 0}) {
    List<int> bytes = [];
    int n = len ?? _maxCharsPerLine;
    String line = ch * (n ~/ ch.length);
    bytes += text(line);
    if (linesAfter > 0) bytes += feed(linesAfter);
    return bytes;
  }
  
  List<int> row(List<PosColumn> cols) {
    List<int> bytes = [];
    int totalWidth = cols.fold(0, (int sum, PosColumn col) => sum + col.width);
    if (totalWidth > 12) { 
      totalWidth = 12; 
    }

    String rowText = "";
    int charsPerGrid = _maxCharsPerLine ~/ 12;

    for (int i = 0; i < cols.length; i++) {
      final col = cols[i];
      int colChars = col.width * charsPerGrid;
      String txt = col.text;
      
      if (txt.length > colChars) {
        txt = txt.substring(0, colChars - 1);
      }

      int spaces = colChars - txt.length;
      if (spaces > 0) {
        if (col.styles.align == PosAlign.right) {
          txt = (" " * spaces) + txt;
        } else if (col.styles.align == PosAlign.center) {
          int left = spaces ~/ 2;
          int right = spaces - left;
          txt = (" " * left) + txt + (" " * right);
        } else {
          txt = txt + (" " * spaces);
        }
      }
      rowText += txt;
    }
    
    bytes += text(rowText);
    return bytes;
  }

  List<int> image(img.Image imgSrc, {PosAlign align = PosAlign.center}) {
    List<int> bytes = [];
    
    bytes += [27, 97, align.index];

    final int maxWidth = _paperSize.width;
    img.Image image = imgSrc;
    if (imgSrc.width > maxWidth) {
      image = img.copyResize(imgSrc, width: maxWidth);
    }

    final int widthBytes = (image.width + 7) ~/ 8;
    final int height = image.height;
    
    bytes += [29, 118, 48, 0]; 
    bytes += [widthBytes % 256, widthBytes ~/ 256]; 
    bytes += [height % 256, height ~/ 256];      

    for (int y = 0; y < height; y++) {
      for (int x = 0; x < widthBytes; x++) {
        int byte = 0;
        for (int bit = 0; bit < 8; bit++) {
          int px = x * 8 + bit;
          if (px < image.width) {
            final pixel = image.getPixel(px, y);
            final luminance = pixel.r * 0.299 + pixel.g * 0.587 + pixel.b * 0.114;
            if (luminance < 128 && pixel.a > 0) {
               byte |= (1 << (7 - bit));
            }
          }
        }
        bytes.add(byte);
      }
    }
    
    bytes += [27, 51, 30];
    return bytes;
  }

  List<int> barcode(Barcode barcode, {int width = 3, int height = 162, PosAlign align = PosAlign.center}) {
    List<int> bytes = [];
    
    bytes += [27, 97, align.index];
    
    bytes += [29, 119, width];
    
    bytes += [29, 104, height];
    
    bytes += [29, 72, 2];
    
    bytes += [29, 102, 0];
    
    int typeByte;
    switch(barcode.type) {
      case BarcodeType.UPCA: typeByte = 65; break;
      case BarcodeType.UPCE: typeByte = 66; break;
      case BarcodeType.JAN13: typeByte = 67; break;
      case BarcodeType.JAN8: typeByte = 68; break;
      case BarcodeType.CODE39: typeByte = 69; break;
      case BarcodeType.ITF: typeByte = 70; break;
      case BarcodeType.CODABAR: typeByte = 71; break;
      case BarcodeType.CODE93: typeByte = 72; break;
      case BarcodeType.CODE128: typeByte = 73; break;
    }
    
    bytes += [29, 107, typeByte];
    
    bytes += [barcode.data.length];
    
    bytes += barcode.data;
    
    return bytes;
  }

  List<int> qrcode(String content, {QRSize size = QRSize.Size4, QRCorrection cor = QRCorrection.L}) {
     List<int> bytes = [];

     bytes += [29, 40, 107, 4, 0, 49, 65, 50, 0];

     bytes += [29, 40, 107, 3, 0, 49, 67, size.index + 1];

     int correctionByte = 48; 
     if (cor == QRCorrection.M) correctionByte = 49;
     if (cor == QRCorrection.Q) correctionByte = 50;
     if (cor == QRCorrection.H) correctionByte = 51;
     bytes += [29, 40, 107, 3, 0, 49, 69, correctionByte];

     List<int> data = utf8.encode(content);
     int len = data.length + 3;
     int pL = len % 256;
     int pH = len ~/ 256;
     
     bytes += [29, 40, 107, pL, pH, 49, 80, 48];
     bytes += data;

     bytes += [29, 40, 107, 3, 0, 49, 81, 48];
     
     return bytes;
   }
}