abstract class PrinterMessages {
  String get nearbyDevices;
  String get searching;
  String get rescan;
  String get scanningError;
  String get noDevicesFound;
  String get bluetoothOff;
  String get unknownDevice;
  String get connect;
  String get disconnect;
  String get noPrinterConnected;
  String get dataSendError;
  String get autoConnectionFailed;
  String get savedPrinter;
}

class SpanishMessages implements PrinterMessages {
  const SpanishMessages();
  @override
  String get nearbyDevices => "Dispositivos Cercanos";
  @override
  String get searching => "Buscando...";
  @override
  String get rescan => "Escanear de nuevo";
  @override
  String get scanningError => "Error al escanear";
  @override
  String get noDevicesFound =>
      "No se encontraron dispositivos.\nAsegúrate de que el Bluetooth esté encendido.";
  @override
  String get bluetoothOff => "El Bluetooth está apagado";
  @override
  String get unknownDevice => "Dispositivo Desconocido";
  @override
  String get connect => "Conectar";
  @override
  String get disconnect => "Desconectar";
  @override
  String get noPrinterConnected => "No hay impresora conectada";
  @override
  String get dataSendError => "Error al enviar datos";
  @override
  String get autoConnectionFailed => "Fallo al autoconectar";
  @override
  String get savedPrinter => "Impresora Guardada";
}

class EnglishMessages implements PrinterMessages {
  const EnglishMessages();
  @override
  String get nearbyDevices => "Nearby Devices";
  @override
  String get searching => "Searching...";
  @override
  String get rescan => "Scan Again";
  @override
  String get scanningError => "Scanning error";
  @override
  String get noDevicesFound =>
      "No devices found.\nPlease ensure Bluetooth is enabled.";
  @override
  String get bluetoothOff => "Bluetooth is off";
  @override
  String get unknownDevice => "Unknown Device";
  @override
  String get connect => "Connect";
  @override
  String get disconnect => "Disconnect";
  @override
  String get noPrinterConnected => "No printer connected";
  @override
  String get dataSendError => "Error sending data";
  @override
  String get autoConnectionFailed => "Auto-connection failed";
  @override
  String get savedPrinter => "Saved Printer";
}
