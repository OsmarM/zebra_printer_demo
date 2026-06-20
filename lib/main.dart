import 'package:flutter/material.dart';
import 'package:zebra_bt_printer/zebra_bt_printer.dart';

void main() => runApp(const ZebraDemoApp());

class ZebraDemoApp extends StatelessWidget {
  const ZebraDemoApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Zebra Printer Demo',
      theme: ThemeData(useMaterial3: true, colorSchemeSeed: Colors.indigo),
      home: const PrinterDemoPage(),
    );
  }
}

class PrinterDemoPage extends StatefulWidget {
  const PrinterDemoPage({super.key});

  @override
  State<PrinterDemoPage> createState() => _PrinterDemoPageState();
}

class _PrinterDemoPageState extends State<PrinterDemoPage> {
  // Pre-fill with an example MAC; the user replaces it with their printer's.
  final _macController = TextEditingController(text: '48:A4:93:DB:04:6F');
  final _textController = TextEditingController(text: 'Test zebra package');

  String _status = 'Idle';
  bool _busy = false;

  @override
  void dispose() {
    _macController.dispose();
    _textController.dispose();
    super.dispose();
  }

  // ── Step 1: permissions + adapter ────────────────────────────────────────
  // ALWAYS do this and wait for it before printing. On Android 12+ printing
  // before BLUETOOTH_SCAN is granted throws the cancelDiscovery error.
  Future<bool> _ensureReady() async {
    final granted = await ZebraBtPrinter.requestPermissions();
    if (!granted) {
      _setStatus('❌ Bluetooth permissions denied. Enable them in Settings.');
      return false;
    }
    if (!await ZebraBtPrinter.isBluetoothEnabled()) {
      _setStatus('❌ Bluetooth is off. Please turn it on.');
      return false;
    }
    return true;
  }

  // ── Step 2: run a print action with the standard guard + result handling ──
  Future<void> _run(String label, Future<PrintResult> Function() action) async {
    if (_busy) return;
    setState(() {
      _busy = true;
      _status = '$label…';
    });

    try {
      if (!await _ensureReady()) return;

      final result = await action();
      if (result.isSuccess) {
        _setStatus('✅ $label: printed');
      } else {
        _setStatus('❌ $label: [${result.errorCode}] ${result.errorMessage}');
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  void _setStatus(String s) {
    if (mounted) setState(() => _status = s);
  }

  String get _mac => _macController.text.trim();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Zebra Printer Demo')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextField(
              controller: _macController,
              decoration: const InputDecoration(
                labelText: 'Printer MAC address',
                hintText: 'AA:BB:CC:DD:EE:FF',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _textController,
              decoration: const InputDecoration(
                labelText: 'Label text',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),

            FilledButton.tonalIcon(
              onPressed: _busy
                  ? null
                  : () async {
                      setState(() => _busy = true);
                      try {
                        await _ensureReady();
                      } finally {
                        if (mounted) setState(() => _busy = false);
                      }
                    },
              icon: const Icon(Icons.bluetooth),
              label: const Text('1. Check permissions & Bluetooth'),
            ),
            const SizedBox(height: 8),

            FilledButton.icon(
              onPressed: _busy
                  ? null
                  : () => _run(
                      'Text label',
                      () => ZebraBtPrinter.printLabelBluetooth(
                        mac: _mac,
                        zplText: _textController.text,
                      ),
                    ),
              icon: const Icon(Icons.print),
              label: const Text('2. Print text label (Bluetooth)'),
            ),
            const SizedBox(height: 8),

            FilledButton.icon(
              onPressed: _busy
                  ? null
                  : () => _run(
                      'Sample image',
                      () => ZebraBtPrinter.printImageBluetooth(
                        mac: _mac,
                        imageBase64: _sampleLabelPngBase64,
                        config: const PrinterConfig(
                          labelWidthDots: 600,
                          labelHeightDots: 250,
                        ),
                      ),
                    ),
              icon: const Icon(Icons.image),
              label: const Text('3. Print sample image (Bluetooth)'),
            ),

            const SizedBox(height: 24),
            if (_busy) const LinearProgressIndicator(),
            const SizedBox(height: 12),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Text('Status: $_status'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// A tiny valid PNG used only so the "print image" button has something real
/// to send. In a real app you'd build this from a rendered widget, an asset,
/// or a file — see doc/INTEGRATION.md §6.
const String _sampleLabelPngBase64 =
    'iVBORw0KGgoAAAANSUhEUgAAADwAAAAUCAYAAADuUgrYAAAAMElEQVR4nO3BAQ0AAADC'
    'oPdPbQ43oAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAvBoQAAEAAVx0AAAAAElFTkSuQmCC';
