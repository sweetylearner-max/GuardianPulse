import 'dart:async';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';

class WitnessNet {
  static const _guardianUuid = '0000GP00-0000-1000-8000-00805F9B34FB';

  bool _isAdvertising = false;
  Timer? _stopTimer;

  bool get isAdvertising => _isAdvertising;

  Future<void> broadcastEmergency(double latitude, double longitude) async {
    if (_isAdvertising) return;

    try {
      final adapterState = await FlutterBluePlus.adapterState.first;
      if (adapterState != BluetoothAdapterState.on) return;

      // Flutter Blue Plus on Android supports advertising via startAdvertising
      // We set the service UUID so nearby scanner apps can detect GuardianPulse
      await FlutterBluePlus.startAdvertising(
        AdvertisementData(
          localName: 'GP-SOS',
          serviceUuids: [Guid(_guardianUuid)],
          manufacturerData: {
            0x0047: [0x53, 0x4F, 0x53], // "SOS"
          },
        ),
        timeout: const Duration(seconds: 30),
      );

      _isAdvertising = true;

      // Auto-stop after 30s
      _stopTimer = Timer(const Duration(seconds: 30), stopBroadcast);
    } catch (e) {
      _isAdvertising = false;
    }
  }

  Future<void> stopBroadcast() async {
    _stopTimer?.cancel();
    try {
      await FlutterBluePlus.stopAdvertising();
    } catch (_) {}
    _isAdvertising = false;
  }
}
