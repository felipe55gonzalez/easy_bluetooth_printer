import 'dart:async';
import 'dart:typed_data';
import 'package:bluetooth_print_plus/bluetooth_print_plus.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'models/printer_config.dart';

class PrinterManager {
  static final PrinterManager _instance = PrinterManager._internal();
  static PrinterManager get instance => _instance;

  factory PrinterManager() => _instance;

  PrinterManager._internal();

  BluetoothDevice? _connectedDevice;

  final StreamController<bool> _isConnectedController = StreamController<bool>.broadcast();
  final StreamController<bool> _isScanningController = StreamController<bool>.broadcast();
  final StreamController<List<BluetoothDevice>> _scanResultsController = StreamController<List<BluetoothDevice>>.broadcast();

  Stream<bool> get isConnectedStream => _isConnectedController.stream;
  Stream<bool> get isScanningStream => _isScanningController.stream;
  Stream<List<BluetoothDevice>> get scanResultsStream => _scanResultsController.stream;
  
  BluetoothDevice? get connectedDevice => _connectedDevice;

  static const String _prefKeyAddress = 'easy_bt_printer_address';

  String get _msgBluetoothOff => PrinterConfig.strings.bluetoothOff;
  String get _msgNoPrinter => PrinterConfig.strings.noPrinterConnected;
  String get _msgSendError => PrinterConfig.strings.dataSendError;
  String get _msgAutoFail => PrinterConfig.strings.autoConnectionFailed;
  String get _msgSavedName => PrinterConfig.strings.savedPrinter;

  Future<void> init() async {
    BluetoothPrintPlus.connectState.listen((state) {
      final isConnected = state == ConnectState.connected;
      _isConnectedController.add(isConnected);
      if (!isConnected) _connectedDevice = null;
    });

    BluetoothPrintPlus.isScanning.listen((scanning) {
      _isScanningController.add(scanning);
    });

    BluetoothPrintPlus.scanResults.listen((results) {
      _scanResultsController.add(results);
    });

    await _tryAutoConnect();
  }

  Future<void> startScan({Duration timeout = const Duration(seconds: 4)}) async {
    _scanResultsController.add([]); 
    
    if (!BluetoothPrintPlus.isBlueOn) {
      throw Exception(_msgBluetoothOff);
    }
    await BluetoothPrintPlus.startScan(timeout: timeout);
  }

  Future<void> stopScan() async {
    await BluetoothPrintPlus.stopScan();
  }

  Future<void> connect(BluetoothDevice device) async {
    if (_connectedDevice?.address == device.address) return;

    if (_connectedDevice != null) {
      await disconnect();
    }

    try {
      await BluetoothPrintPlus.connect(device).timeout(
        const Duration(seconds: 10),
        onTimeout: () {
          throw TimeoutException("Connection timed out");
        },
      );
      
      _connectedDevice = device;

      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_prefKeyAddress, device.address!);
    } catch (e) {
      _connectedDevice = null;
      rethrow;
    }
  }

  Future<void> disconnect() async {
    await BluetoothPrintPlus.disconnect();
    _connectedDevice = null;
  }

  Future<void> _tryAutoConnect() async {
    final prefs = await SharedPreferences.getInstance();
    final savedAddress = prefs.getString(_prefKeyAddress);

    if (savedAddress != null && _connectedDevice == null) {
      final device = BluetoothDevice(_msgSavedName, savedAddress);
      try {
        await BluetoothPrintPlus.connect(device).timeout(const Duration(seconds: 5));
        _connectedDevice = device;
        _isConnectedController.add(true);
      } catch (e) {
        debugPrint("$_msgAutoFail: $e");
      }
    }
  }

  Future<void> printBytes(List<int> bytes, {int chunkSize = 1024, int delayMs = 20}) async {
    if (_connectedDevice == null) {
      throw Exception(_msgNoPrinter);
    }
    
    if (bytes.isEmpty) return;

    try {
      final len = bytes.length;
      if (len <= chunkSize) {
        await BluetoothPrintPlus.write(Uint8List.fromList(bytes));
      } else {
        for (var i = 0; i < len; i += chunkSize) {
          var end = (i + chunkSize < len) ? i + chunkSize : len;
          var chunk = bytes.sublist(i, end);
          
          await BluetoothPrintPlus.write(Uint8List.fromList(chunk));
          await Future.delayed(Duration(milliseconds: delayMs));
        }
      }
    } catch (e) {
      throw Exception("$_msgSendError: $e");
    }
  }
}