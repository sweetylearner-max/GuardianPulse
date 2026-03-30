import 'dart:async';
import 'package:geolocator/geolocator.dart';
import '../sensor/anomaly_engine.dart';
import '../alert/alert_engine.dart';
import '../witness/witness_net.dart';
import 'covert_recorder.dart';

class GuardianService {
  static final GuardianService instance = GuardianService._();
  GuardianService._();

  final _anomalyEngine  = AnomalyEngine();
  final _alertEngine    = AlertEngine();
  final _witnessNet     = WitnessNet();
  final _covertRecorder = CovertRecorder();

  StreamSubscription? _anomalySub;
  Position? _lastPosition;
  StreamSubscription<Position>? _locationSub;
  bool _isRunning = false;

  bool get isRunning => _isRunning;

  Future<void> start() async {
    if (_isRunning) return;
    _isRunning = true;
    _startLocationUpdates();
    _anomalyEngine.start();
    _listenForAnomalies();
  }

  void stop() {
    _isRunning = false;
    _anomalySub?.cancel();
    _locationSub?.cancel();
    _anomalyEngine.stop();
    _covertRecorder.stopRecording();
    _witnessNet.stopBroadcast();
  }

  Future<void> activateCovert() async {
    final audioPath = await _covertRecorder.startRecording();
    if (_lastPosition != null) {
      await _witnessNet.broadcastEmergency(
        _lastPosition!.latitude,
        _lastPosition!.longitude,
      );
    }
    await _alertEngine.triggerManualAlert(
      label: 'COVERT MODE ACTIVATED',
      location: _lastPosition,
      audioPath: audioPath,
    );
    // Auto-stop recording after 10 minutes
    Timer(const Duration(minutes: 10), () {
      _covertRecorder.stopRecording();
      _witnessNet.stopBroadcast();
    });
  }

  void _listenForAnomalies() {
    _anomalySub = _anomalyEngine.anomalyStream.listen((event) async {
      final audioPath = await _covertRecorder.startRecording();
      if (_lastPosition != null) {
        await _witnessNet.broadcastEmergency(
          _lastPosition!.latitude,
          _lastPosition!.longitude,
        );
      }
      await _alertEngine.triggerAlert(
        type: event.type,
        location: _lastPosition,
        magnitude: event.magnitude,
        audioPath: audioPath,
      );
      // Stop recording after 2 minutes
      Timer(const Duration(minutes: 2), () {
        _covertRecorder.stopRecording();
        _witnessNet.stopBroadcast();
      });
    });
  }

  void _startLocationUpdates() {
    try {
      _locationSub = Geolocator.getPositionStream(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.balanced,
          distanceFilter: 10,
        ),
      ).listen(
        (pos) => _lastPosition = pos,
        onError: (_) {},
      );

      // Also get last known immediately
      Geolocator.getLastKnownPosition().then((pos) {
        _lastPosition ??= pos;
      }).catchError((_) {});
    } catch (_) {}
  }
}
