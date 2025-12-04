import 'package:bluetooth_print_plus/bluetooth_print_plus.dart';
import 'package:flutter/material.dart';
import '../src/printer_manager.dart';
import '../src/models/printer_config.dart';

class BluetoothDeviceList extends StatefulWidget {
  final Function(BluetoothDevice)? onDeviceSelected;
  final Widget Function(BuildContext, BluetoothDevice, bool, VoidCallback)? deviceBuilder;

  const BluetoothDeviceList({
    super.key, 
    this.onDeviceSelected,
    this.deviceBuilder,
  });

  @override
  State<BluetoothDeviceList> createState() => _BluetoothDeviceListState();
}

class _BluetoothDeviceListState extends State<BluetoothDeviceList> {
  final PrinterManager _manager = PrinterManager.instance;
  final strings = PrinterConfig.strings; 

  @override
  void initState() {
    super.initState();
    _startScan();
  }

  void _startScan() {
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
        _buildHeader(),
        const Divider(),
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
                  tooltip: strings.searching,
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
          final isConnected = _manager.connectedDevice?.address == device.address;

          final onTapAction = () async {
             try {
               if (isConnected) {
                 await _manager.disconnect();
               } else {
                 await _manager.connect(device);
                 if (widget.onDeviceSelected != null) {
                   widget.onDeviceSelected!(device);
                 }
               }
             } catch (e) {
               if (context.mounted) {
                 ScaffoldMessenger.of(context).showSnackBar(
                   SnackBar(content: Text(e.toString()), backgroundColor: Colors.red),
                 );
               }
             }
          };

          if (widget.deviceBuilder != null) {
            return widget.deviceBuilder!(context, device, isConnected, onTapAction);
          }

          return ListTile(
            leading: Icon(
              isConnected ? Icons.print : Icons.print_disabled,
              color: isConnected ? Colors.green : Colors.grey,
            ),
            title: Text(device.name ?? strings.unknownDevice),
            subtitle: Text(device.address ?? ""),
            trailing: isConnected
                ? TextButton(
                    onPressed: onTapAction,
                    child: Text(strings.disconnect, style: const TextStyle(color: Colors.red)),
                  )
                : ElevatedButton(
                    onPressed: onTapAction,
                    child: Text(strings.connect),
                  ),
          );
        });
  }
}