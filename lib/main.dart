import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

void main() {
  runApp(const ScannerApp());
}

class ScannerApp extends StatefulWidget {
  const ScannerApp({super.key});

  @override
  State<ScannerApp> createState() => _ScannerAppState();
}

class _ScannerAppState extends State<ScannerApp> {
  static const _methodChannel = MethodChannel('flutter_scanner_col/methods');
  static const _eventChannel = EventChannel('flutter_scanner_col/events');

  String _scanResult = 'Esperando lectura...';
  Stream<String>? _scanStream;

  @override
  void initState() {
    super.initState();
    _startListening();
  }

  void _startListening() {
    _scanStream = _eventChannel
        .receiveBroadcastStream()
        .map((event) => event.toString());
    _scanStream?.listen((data) {
      setState(() {
        _scanResult = data;
      });
    });
  }

  Future<void> _triggerScan() async {
    try {
      await _methodChannel.invokeMethod('triggerScanner', {
        'key': 'com.system.key_f1', // Ajusta si tu dispositivo usa otra
      });
    } catch (e) {
      debugPrint('Error al activar el escáner: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: Scaffold(
        appBar: AppBar(title: const Text('Prueba de lector')),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                _scanResult,
                style: const TextStyle(fontSize: 18),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: _triggerScan,
                child: const Text('Activar lector'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

