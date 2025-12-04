import 'esc_pos/generator.dart';
import 'esc_pos/enums.dart';
import 'esc_pos/pos_styles.dart';
import 'esc_pos/barcode.dart';
import 'esc_pos/capability_profile.dart'; 
import 'package:shared_preferences/shared_preferences.dart';
import '../i18n/printer_messages.dart';

class PrinterConfig {
  static const String _keyPaperSize = 'easy_bt_printer_paper_size';
  static PrinterMessages _messages = const SpanishMessages();
  static PrinterMessages get strings => _messages;
  static void setLanguage({required bool isEnglish}) {
    if (isEnglish) {
      _messages = const EnglishMessages();
    } else {
      _messages = const SpanishMessages();
    }
  }

  static void setCustomMessages(PrinterMessages customMessages) {
    _messages = customMessages;
  }

  static Future<void> savePaperSize(PaperSize size) async {
    final prefs = await SharedPreferences.getInstance();
    final String identifier = (size == PaperSize.mm58) ? 'mm58' : 'mm80';
    await prefs.setString(_keyPaperSize, identifier);
  }

  static Future<PaperSize> loadPaperSize() async {
    final prefs = await SharedPreferences.getInstance();
    final String? identifier = prefs.getString(_keyPaperSize);

    if (identifier == 'mm58') {
      return PaperSize.mm58;
    }
    return PaperSize.mm80;
  }
}
