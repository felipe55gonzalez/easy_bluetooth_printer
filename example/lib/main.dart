import 'package:flutter/material.dart';
import 'package:easy_bluetooth_printer/easy_bluetooth_printer.dart';
import 'package:permission_handler/permission_handler.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Initialize the printer manager
  await PrinterManager.instance.init();
  runApp(const MaterialApp(home: MyApp()));
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  // Default paper size configuration
  PaperSize _paperSize = PaperSize.mm80;

  // NEW: Variable to control simulation mode
  bool _isSimulationMode = false;

  @override
  void initState() {
    super.initState();
    // Set the library language to English by default
    PrinterConfig.setLanguage(isEnglish: true);
    _requestPermissions();
  }

  // The app is responsible for requesting permissions, not the library.
  Future<void> _requestPermissions() async {
    await [
      Permission.bluetooth,
      Permission.bluetoothScan,
      Permission.bluetoothConnect,
      Permission.location,
    ].request();
  }

  // Full printing example
  Future<void> _printDemo() async {
    // 1. Load profile (usually 'default' works for most printers)
    final profile = await CapabilityProfile.load();

    // 2. Create the builder using our new PrintBuilder class
    final builder = PrintBuilder.create(
      paperSize: _paperSize,
      profile: profile,
    );

    // 3. Design the ticket
    builder
        .text('PRINT DEMO',
            align: PosAlign.center, bold: true, size: PosTextSize.size2)
        .feed(1)
        .text('Testing easy_bluetooth_printer lib', align: PosAlign.center)
        .hr()
        .row([
      PosColumn(text: 'Product', width: 8),
      PosColumn(
          text: 'Price',
          width: 4,
          styles: const PosStyles(align: PosAlign.right)),
    ]).hr();

    // Adding items
    builder
        .keyValue('Coca Cola 600ml', '\$ 1.50')
        .keyValue('Snickers Bar', '\$ 1.20')
        .hr(char: '=')
        .keyValue('TOTAL', '\$ 2.70', bold: true);

    builder.feed(1);

    // Testing the new Barcode support
    builder
        .text('Barcode (CODE39):', align: PosAlign.center)
        .barcode(Barcode.code39([65, 66, 67, 49, 50, 51])); // ABC123

    builder.feed(1);

    // Testing QR Code
    builder.qrcode('https://pub.dev/packages/easy_bluetooth_printer');

    builder
        .feed(1)
        .text('Thank you for your purchase', align: PosAlign.center)
        .cut();

    // 4. Send to printer OR Simulate
    final bytes = builder.build();

    if (_isSimulationMode) {
      // --- SIMULATION LOGIC ---
      debugPrint("--- START SIMULATED PRINT ---");
      debugPrint("Data size: ${bytes.length} bytes");
      debugPrint(
          "Content (Hex): ${bytes.map((e) => e.toRadixString(16).padLeft(2, '0')).join(' ')}");
      debugPrint("--- END SIMULATED PRINT ---");

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Simulation successful. Check debug console.'),
          backgroundColor: Colors.orange,
        ),
      );
    } else {
      // --- REAL PRINT LOGIC ---
      try {
        await PrinterManager.instance.printBytes(bytes);
      } catch (e) {
        debugPrint("Error printing: $e");
        if (!mounted) return;

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Error: $e"), backgroundColor: Colors.red),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Easy Bluetooth Printer Demo')),
      body: Column(
        children: [
          // Quick configuration section
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    DropdownButton<PaperSize>(
                      value: _paperSize,
                      items: const [
                        DropdownMenuItem(
                            value: PaperSize.mm80, child: Text('80mm')),
                        DropdownMenuItem(
                            value: PaperSize.mm58, child: Text('58mm')),
                      ],
                      onChanged: (val) {
                        if (val != null) setState(() => _paperSize = val);
                      },
                    ),
                    ElevatedButton(
                      onPressed: () {
                        PrinterConfig.setLanguage(isEnglish: false);
                        setState(() {});
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                              content: Text('Language set to Spanish')),
                        );
                      },
                      child: const Text('Set Spanish'),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                // NEW: Toggle for simulation mode
                SwitchListTile(
                  title: const Text("Simulation Mode"),
                  subtitle:
                      const Text("Use this if you don't have a printer device"),
                  value: _isSimulationMode,
                  activeColor: Colors.orange,
                  onChanged: (val) {
                    setState(() {
                      _isSimulationMode = val;
                    });
                  },
                ),
              ],
            ),
          ),
          const Divider(thickness: 2),

          // DEVICE LIST (OR SIMULATION MESSAGE)
          Expanded(
            child: _isSimulationMode
                ? const Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.developer_mode,
                            size: 64, color: Colors.orange),
                        SizedBox(height: 16),
                        Text(
                          "Simulation Mode Active",
                          style: TextStyle(
                              fontSize: 20, fontWeight: FontWeight.bold),
                        ),
                        Text(
                          "Prints will be logged to the console.",
                          style: TextStyle(color: Colors.grey),
                        ),
                      ],
                    ),
                  )
                : BluetoothDeviceList(
                    onDeviceSelected: (device) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('Selected: ${device.name}')),
                      );
                    },
                  ),
          ),

          // Giant print button
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            child: StreamBuilder<bool>(
              stream: PrinterManager.instance.isConnectedStream,
              initialData: false,
              builder: (context, snapshot) {
                final isConnected = snapshot.data ?? false;

                // Enable button if connected OR if in simulation mode
                final canPrint = isConnected || _isSimulationMode;

                return ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: canPrint
                        ? (_isSimulationMode ? Colors.orange : Colors.blue)
                        : Colors.grey,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                  icon: Icon(_isSimulationMode ? Icons.bug_report : Icons.print,
                      color: Colors.white),
                  label: Text(
                    _isSimulationMode
                        ? 'SIMULATE PRINT (DEBUG)'
                        : (isConnected
                            ? 'PRINT TEST TICKET'
                            : 'CONNECT A PRINTER'),
                    style: const TextStyle(color: Colors.white, fontSize: 16),
                  ),
                  onPressed: canPrint ? _printDemo : null,
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
