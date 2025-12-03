import 'package:bluetooth_print_plus/bluetooth_print_plus.dart';
import 'package:flutter/material.dart';
import '../src/printer_manager.dart';
import '../src/models/printer_config.dart'; // Importante importar esto

/// Un widget listo para usar que muestra una lista de dispositivos Bluetooth.
/// Maneja el escaneo y la conexión automáticamente.
class BluetoothDeviceList extends StatefulWidget {
  /// Callback opcional que se ejecuta al conectar exitosamente un dispositivo.
  final Function(BluetoothDevice)? onDeviceSelected;

  const BluetoothDeviceList({super.key, this.onDeviceSelected});

  @override
  State<BluetoothDeviceList> createState() => _BluetoothDeviceListState();
}

class _BluetoothDeviceListState extends State<BluetoothDeviceList> {
  final PrinterManager _manager = PrinterManager.instance;
  final strings = PrinterConfig.strings;
  @override
  void initState() {
    super.initState();
    // Iniciar escaneo automáticamente al abrir el widget
    _startScan();
  }

  void _startScan() {
    // Pequeño delay para asegurar que la UI esté lista
    Future.delayed(Duration.zero, () async {
      try {
        await _manager.startScan(timeout: const Duration(seconds: 4));
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('${strings.scanningError}: $e')),
          );
        }
      }
    });
  }

  @override
  void dispose() {
    _manager.stopScan();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Encabezado con estado de escaneo
        _buildHeader(),
        const Divider(),
        // Lista de dispositivos
        Expanded(
          child: StreamBuilder<List<BluetoothDevice>>(
            stream: _manager.scanResultsStream,
            initialData: const [],
            builder: (context, snapshot) {
              final devices = snapshot.data ?? [];

              if (devices.isEmpty) {
                return _buildEmptyState();
              }

              return ListView.builder(
                itemCount: devices.length,
                itemBuilder: (context, index) {
                  return _buildDeviceItem(devices[index]);
                },
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildHeader() {
    return StreamBuilder<bool>(
      stream: _manager.isScanningStream,
      initialData: false,
      builder: (context, snapshot) {
        final isScanning = snapshot.data ?? false;

        return Padding(
          padding: const EdgeInsets.all(8.0),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                isScanning ? strings.searching : strings.nearbyDevices,
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              if (isScanning)
                const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              else
                IconButton(
                  icon: const Icon(Icons.refresh),
                  onPressed: _startScan,
                  tooltip: strings.rescan,
                ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildEmptyState() {
    return StreamBuilder<bool>(
      stream: _manager.isScanningStream,
      initialData: false,
      builder: (context, snapshot) {
        final isScanning = snapshot.data ?? false;
        return Center(
          child: Text(
            isScanning ? strings.searching : strings.noDevicesFound,
            textAlign: TextAlign.center,
            style: const TextStyle(color: Colors.grey),
          ),
        );
      },
    );
  }

  Widget _buildDeviceItem(BluetoothDevice device) {
    return StreamBuilder<bool>(
        stream: _manager.isConnectedStream,
        initialData: false,
        builder: (context, snapshot) {
          // Verificamos si este ítem específico es el conectado
          final isConnected =
              _manager.connectedDevice?.address == device.address;

          return ListTile(
            leading: Icon(
              isConnected ? Icons.print : Icons.print_disabled,
              color: isConnected ? Colors.green : Colors.grey,
            ),
            title: Text(device.name),
            subtitle: Text(device.address),
            trailing: isConnected
                ? TextButton(
                    onPressed: () async {
                      await _manager.disconnect();
                    },
                    child: Text(strings.disconnect,
                        style: const TextStyle(color: Colors.red)),
                  )
                : ElevatedButton(
                    onPressed: () async {
                      await _manager.connect(device);
                      if (widget.onDeviceSelected != null) {
                        widget.onDeviceSelected!(device);
                      }
                    },
                    child: Text(strings.connect),
                  ),
          );
        });
  }
}
