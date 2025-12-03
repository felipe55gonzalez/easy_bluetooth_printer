# Easy Bluetooth Printer

A Flutter library to simplify thermal printing via Bluetooth. It handles scanning, connection management, **auto-reconnection**, receipt building, and **barcode generation** with a fluent API.

Designed to simplify the workflow for standard ESC/POS thermal printers (58mm and 80mm) on Android and iOS.

## Support

| Platform | Bluetooth | USB | Network |
| :--- | :---: | :---: | :---: |
| **Android** | ✅ | ❌ | ❌ |
| **iOS** | ✅ | ❌ | ❌ |
| **Windows** | ❌ | ❌ | ❌ |
| **macOS** | ❌ | ❌ | ❌ |
| **Linux** | ❌ | ❌ | ❌ |
| **Web** | ❌ | ❌ | ❌ |

## Features

* 🚀 **Auto-Connect:** Automatically reconnects to the last used printer on app startup.
* 🛠 **PrintBuilder:** A fluent, chainable API to design tickets without dealing with raw bytes.
* 📊 **Barcodes & QR:** Built-in support for 1D Barcodes (UPC, EAN, Code39) and QR Codes.
* 📱 **Ready-to-use UI:** Includes a `BluetoothDeviceList` widget to show available devices.
* 🌍 **Multilanguage:** Built-in support for English and Spanish (customizable).
* 🧪 **Simulation Ready:** `PrintBuilder` generates raw bytes, allowing you to debug/simulate printing without hardware.

## Installation

Add this to your package's `pubspec.yaml` file:

```yaml
dependencies:
  easy_bluetooth_printer: ^0.0.1
````

## Dependency Compatibility ⚠️

This library depends on `esc_pos_utils` which currently requires `image` version `3.x`.
If you are using other packages that depend on `image`, please ensure you pin the version in your `pubspec.yaml` to avoid conflicts:

```yaml
dependencies:
  # ... your other dependencies
  image: ^3.2.0
```

## Project Setup

### Android

Add the following permissions to your `android/app/src/main/AndroidManifest.xml` file:

```xml
<uses-permission android:name="android.permission.BLUETOOTH" />
<uses-permission android:name="android.permission.BLUETOOTH_ADMIN" />

<uses-permission android:name="android.permission.BLUETOOTH_SCAN" />
<uses-permission android:name="android.permission.BLUETOOTH_CONNECT" />
<uses-permission android:name="android.permission.ACCESS_FINE_LOCATION" />
<uses-permission android:name="android.permission.ACCESS_COARSE_LOCATION" />
```

> **Note:** For Android 12+, you must request Bluetooth runtime permissions in your app (e.g., using `permission_handler`) before scanning.

### iOS

Add the following keys to your `ios/Runner/Info.plist` file:

```xml
<key>NSBluetoothAlwaysUsageDescription</key>
<string>Need Bluetooth to connect to thermal printer</string>
<key>NSBluetoothPeripheralUsageDescription</key>
<string>Need Bluetooth to connect to thermal printer</string>
<key>NSLocationWhenInUseUsageDescription</key>
<string>Need location to scan for printers</string>
```

## Usage

### 1\. Initialization

Initialize the `PrinterManager` in your `main()` function. This enables the auto-connect feature.

```dart
void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialize and check for saved devices
  await PrinterManager.instance.init();
  
  runApp(const MyApp());
}
```

### 2\. Configuration (Optional)

You can set the language (English/Spanish) or paper size.

```dart
@override
void initState() {
  super.initState();
  // Set language to English (default is Spanish)
  PrinterConfig.setLanguage(isEnglish: true);
}
```

### 3\. Connection UI

Use the built-in widget to scan and connect to devices. It handles the scanning logic and error management for you.

```dart
import 'package:easy_bluetooth_printer/easy_bluetooth_printer.dart';

// ... inside your widget tree
BluetoothDeviceList(
  onDeviceSelected: (device) {
    print('Connected to: ${device.name}');
  },
)
```

### 4\. Printing a Ticket

Use `PrintBuilder` to design your receipt easily.

```dart
Future<void> printTicket() async {
  // 1. Load profile (Generic is usually fine)
  final profile = await CapabilityProfile.load();
  
  // 2. Create the builder
  final builder = PrintBuilder.create(
    paperSize: PaperSize.mm80,
    profile: profile,
  );

  // 3. Add content
  builder
    .text('MY STORE', align: PosAlign.center, bold: true, size: PosTextSize.size2)
    .feed(1)
    .text('Date: 2023-10-25', align: PosAlign.center)
    .hr()
    .row([
      PosColumn(text: 'Item', width: 8),
      PosColumn(text: 'Price', width: 4, styles: PosStyles(align: PosAlign.right)),
    ])
    .keyValue('Coca Cola', '$ 2.00')
    .keyValue('Snacks', '$ 3.50')
    .hr(char: '=')
    .keyValue('TOTAL', '$ 5.50', bold: true)
    .feed(1)
    .barcode(Barcode.code39([65, 66, 67, 49, 50])) // ABC12
    .qrcode('[https://pub.dev/packages/easy_bluetooth_printer](https://pub.dev/packages/easy_bluetooth_printer)')
    .feed(1)
    .cut();

  // 4. Send bytes to printer
  try {
    await PrinterManager.instance.printBytes(builder.build());
  } catch (e) {
    print("Error: $e");
  }
}
```

## Simulation Mode (Debugging)

If you don't have a physical printer, you can generate the bytes and inspect them in the console.

```dart
final bytes = builder.build();
debugPrint("Generated ${bytes.length} bytes");
// You can inspect 'bytes' to verify your logic without sending it to PrinterManager
```

## Contribution

Contributions are welcome\! If you find a bug or want to add a feature (like USB support or Windows compatibility), feel free to open an issue or submit a pull request.

## License

MIT License. See LICENSE file for details.

```