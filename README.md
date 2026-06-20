# zebra_printer_demo

A minimal, standalone Flutter app showing how to integrate the
[`zebra_bt_printer`](../zebra_bt_printer) plugin from another project.

It demonstrates the **verified flow**: request permissions → check Bluetooth →
print, with typed result handling.

## What's inside

| File | Purpose |
| --- | --- |
| `lib/main.dart` | One-screen demo: MAC field, text field, and 3 buttons (check permissions, print text, print image). |
| `test/widget_test.dart` | Tests that run **without a printer** by swapping in a fake platform. |
| `pubspec.yaml` | Shows how to depend on the plugin (path here; swap for `git` in your repo). |
| `android/app/build.gradle.kts` | `minSdk = 24` (required by the plugin). |

## Run it

```bash
flutter pub get
flutter run            # on a physical Android device with Bluetooth
```

1. Enter your printer's **MAC address** (e.g. `48:A4:93:DB:04:6F`).
2. Tap **1. Check permissions & Bluetooth** and accept the dialog.
3. Tap **2. Print text label** or **3. Print sample image**.

> Use a **physical Android device** — Bluetooth printing does not work on
> emulators, and iOS is unsupported (calls fail gracefully).

## Run the tests (no hardware needed)

```bash
flutter test
```

The tests replace the plugin's platform with `FakeZebraBtPrinterPlatform`, so
they verify the app's logic (the happy path, denied permissions, and a print
failure) without any Bluetooth device. This is the recommended pattern for
testing your own printing features.

## Using the plugin in your own app

See the full guide: [`../zebra_bt_printer/doc/INTEGRATION.md`](../zebra_bt_printer/doc/INTEGRATION.md)
(Spanish: `INTEGRACION.md`). The essentials:

```dart
import 'package:zebra_bt_printer/zebra_bt_printer.dart';

if (!await ZebraBtPrinter.requestPermissions()) return; // wait for the dialog!
if (!await ZebraBtPrinter.isBluetoothEnabled()) return;

final result = await ZebraBtPrinter.printImageBluetooth(
  mac: '48:A4:93:DB:04:6F',
  imageBase64: myBase64Image,
);
if (!result.isSuccess) {
  print('[${result.errorCode}] ${result.errorMessage}');
}
```
