import 'package:flutter/material.dart';
import 'package:easy_bluetooth_printer/easy_bluetooth_printer.dart';
import 'package:permission_handler/permission_handler.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Inicializamos el manager para la auto-conexión
  await PrinterManager.instance.init();
  runApp(const MaterialApp(home: MyApp()));
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  // Configuración por defecto
  PaperSize _paperSize = PaperSize.mm80;

  // Variable para controlar el modo simulación
  bool _isSimulationMode = false;

  @override
  void initState() {
    super.initState();
    // Configuramos el idioma a Inglés por defecto para el ejemplo
    PrinterConfig.setLanguage(isEnglish: true);
    _requestPermissions();
  }

  // La app es responsable de pedir permisos, no la librería.
  Future<void> _requestPermissions() async {
    await [
      Permission.bluetooth,
      Permission.bluetoothScan,
      Permission.bluetoothConnect,
      Permission.location,
    ].request();
  }

  // Ejemplo de impresión completa
  Future<void> _printDemo() async {
    // 1. Crear el builder (Ya no necesitamos cargar CapabilityProfile)
    final builder = PrintBuilder.create(
      paperSize: _paperSize,
    );

    // 2. Diseñar el ticket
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

    // Agregamos items
    builder
        .keyValue('Coca Cola 600ml', '\$ 1.50')
        .keyValue('Snickers Bar', '\$ 1.20')
        .hr(char: '=')
        .keyValue('TOTAL', '\$ 2.70', bold: true);

    builder.feed(1);

    // Probamos el soporte de Código de Barras (CODE39)
    builder
        .text('Barcode (CODE39):', align: PosAlign.center)
        .barcode(Barcode.code39([65, 66, 67, 49, 50, 51])); // ABC123

    builder.feed(1);

    // Probamos QR Code
    builder.qrcode('https://pub.dev/packages/easy_bluetooth_printer');

    builder
        .feed(1)
        .text('Thank you for your purchase', align: PosAlign.center)
        .cut();

    // 3. Generar los bytes
    final bytes = builder.build();

    // 4. Enviar a imprimir O Simular
    if (_isSimulationMode) {
      // --- LÓGICA DE SIMULACIÓN ---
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
      // --- LÓGICA REAL DE IMPRESIÓN ---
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
          // Sección de configuración rápida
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
                // Switch para modo simulación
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

          // LISTA DE DISPOSITIVOS (O MENSAJE DE SIMULACIÓN)
          Expanded(
            child: _isSimulationMode
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: const [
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

          // Botón gigante de imprimir
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            child: StreamBuilder<bool>(
              stream: PrinterManager.instance.isConnectedStream,
              initialData: false,
              builder: (context, snapshot) {
                final isConnected = snapshot.data ?? false;

                // Habilitar si está conectado O si es simulación
                final canPrint = isConnected || _isSimulationMode;

                return ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: canPrint
                        ? (_isSimulationMode ? Colors.orange : Colors.blue)
                        : Colors.grey,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                  icon: Icon(
                      _isSimulationMode ? Icons.bug_report : Icons.print,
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