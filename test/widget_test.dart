// Demo test for the zebra_bt_printer integration.
//
// It runs WITHOUT a real printer: we replace the plugin's platform
// implementation with a fake one (`FakeZebraBtPrinterPlatform`) that records
// the calls the app makes and returns canned results. This is exactly how you
// would unit/widget-test a feature that talks to hardware.

import 'package:flutter_test/flutter_test.dart';
import 'package:plugin_platform_interface/plugin_platform_interface.dart';
import 'package:zebra_bt_printer/zebra_bt_printer.dart';
import 'package:zebra_bt_printer/zebra_bt_printer_platform_interface.dart';

import 'package:zebra_printer_demo/main.dart';

/// A fake printer "backend". Instead of opening Bluetooth, it just remembers
/// what was requested and returns whatever we tell it to.
class FakeZebraBtPrinterPlatform
    with MockPlatformInterfaceMixin
    implements ZebraBtPrinterPlatform {
  bool permissionsGranted = true;
  bool bluetoothEnabled = true;
  PrintResult nextResult = const PrintResult.success();

  String? lastMethod;
  String? lastMac;
  String? lastText;

  @override
  Future<bool> requestPermissions() async => permissionsGranted;

  @override
  Future<bool> isBluetoothEnabled() async => bluetoothEnabled;

  @override
  Future<PrintResult> printLabelBluetooth({
    required String mac,
    required String zplText,
  }) async {
    lastMethod = 'printLabelBluetooth';
    lastMac = mac;
    lastText = zplText;
    return nextResult;
  }

  @override
  Future<PrintResult> printImageBluetooth({
    required String mac,
    required String imageBase64,
    PrinterConfig config = const PrinterConfig(),
  }) async {
    lastMethod = 'printImageBluetooth';
    lastMac = mac;
    return nextResult;
  }

  @override
  Future<PrintResult> printImageIP({
    required String ip,
    required String imageBase64,
    PrinterConfig config = const PrinterConfig(),
  }) async {
    lastMethod = 'printImageIP';
    return nextResult;
  }
}

void main() {
  late FakeZebraBtPrinterPlatform fake;

  setUp(() {
    fake = FakeZebraBtPrinterPlatform();
    ZebraBtPrinterPlatform.instance = fake;
  });

  testWidgets('happy path: tapping "Print text label" prints successfully',
      (tester) async {
    await tester.pumpWidget(const ZebraDemoApp());

    // Tap the text-label button.
    await tester.tap(find.text('2. Print text label (Bluetooth)'));
    await tester.pumpAndSettle();

    // The app called the right method with the prefilled values…
    expect(fake.lastMethod, 'printLabelBluetooth');
    expect(fake.lastMac, '48:A4:93:DB:04:6F');
    expect(fake.lastText, 'Hello from Flutter');

    // …and the UI shows success.
    expect(find.textContaining('printed'), findsOneWidget);
  });

  testWidgets('denied permissions: it never prints and warns the user',
      (tester) async {
    fake.permissionsGranted = false;

    await tester.pumpWidget(const ZebraDemoApp());
    await tester.tap(find.text('2. Print text label (Bluetooth)'));
    await tester.pumpAndSettle();

    expect(fake.lastMethod, isNull); // print was never attempted
    expect(find.textContaining('permissions denied'), findsOneWidget);
  });

  testWidgets('print failure: surfaces the error code and message',
      (tester) async {
    fake.nextResult = const PrintResult.failure(
      errorMessage: 'printer offline',
      errorCode: 'PRINT_ERROR',
    );

    await tester.pumpWidget(const ZebraDemoApp());
    await tester.tap(find.text('2. Print text label (Bluetooth)'));
    await tester.pumpAndSettle();

    expect(find.textContaining('PRINT_ERROR'), findsOneWidget);
    expect(find.textContaining('printer offline'), findsOneWidget);
  });
}
