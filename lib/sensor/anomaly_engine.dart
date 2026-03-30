import 'dart:async';
import 'dart:math';
import 'package:sensors_plus/sensors_plus.dart';
import 'package:noise_meter/noise_meter.dart';

enum AnomalyType { fall, panic, struggle }

class AnomalyEvent {
  final AnomalyType type;
  final double magnitude;
  final DateTime timestamp;

  AnomalyEvent({
    required this.type,
    required this.magnitude,
    DateTime? timestamp,
  }) : timestamp = timestamp ?? DateTime.now();
}

class AnomalyEngine {
  final double fallThreshold;
  final double panicThreshold;

  AnomalyEngine({
    this.fallThreshold = 22.0,
    this.panicThreshold = 18.0,
  });

  final _anomalyController = StreamController<AnomalyEvent>.broadcast();
  Stream<AnomalyEvent> get anomalyStream => _anomalyController.stream;

  StreamSubscription? _accelSub;
  StreamSubscription? _gyroSub;
  StreamSubscription? _noiseSub;

  final _accelWindow = <double>[];
  static const _windowSize = 50;
  static const _cooldownMs = 5000;
  int _lastEventTime = 0;

  NoiseMeter? _noiseMeter;

  void start() {
    _startAccelerometer();
    _startGyroscope();
    _startMicMonitor();
  }

  void stop() {
    _accelSub?.cancel();
    _gyroSub?.cancel();
    _noiseSub?.cancel();
    _noiseSub = null;
  }

  void dispose() {
    stop();
    _anomalyController.close();
  }

  void _startAccelerometer() {
    _accelSub = accelerometerEventStream(
      samplingPeriod: SensorInterval.normalInterval,
    ).listen((event) {
      final mag = sqrt(
        event.x * event.x + event.y * event.y + event.z * event.z,
      );

      if (_accelWindow.length >= _windowSize) _accelWindow.removeAt(0);
      _accelWindow.add(mag);

      final now = DateTime.now().millisecondsSinceEpoch;
      if (now - _lastEventTime < _cooldownMs) return;

      // Fall detection: sudden spike
      if (mag > fallThreshold) {
        _lastEventTime = now;
        _emit(AnomalyEvent(type: AnomalyType.fall, magnitude: mag));
        return;
      }

      // Struggle: high sustained variance
      if (_accelWindow.length >= 20) {
        final avg = _accelWindow.reduce((a, b) => a + b) / _accelWindow.length;
        final variance = _accelWindow
            .map((v) => (v - avg) * (v - avg))
            .reduce((a, b) => a + b) /
            _accelWindow.length;

        if (variance > panicThreshold) {
          _lastEventTime = now;
          _emit(AnomalyEvent(type: AnomalyType.struggle, magnitude: variance));
        }
      }
    }, onError: (_) {});
  }

  void _startGyroscope() {
    _gyroSub = gyroscopeEventStream(
      samplingPeriod: SensorInterval.normalInterval,
    ).listen((event) {
      final rotMag = sqrt(
        event.x * event.x + event.y * event.y + event.z * event.z,
      );

      final now = DateTime.now().millisecondsSinceEpoch;
      if (rotMag > 8.0 && now - _lastEventTime > _cooldownMs) {
        _lastEventTime = now;
        _emit(AnomalyEvent(type: AnomalyType.struggle, magnitude: rotMag));
      }
    }, onError: (_) {});
  }

  void _startMicMonitor() {
    try {
      _noiseMeter = NoiseMeter();
      _noiseSub = _noiseMeter!.noise.listen((noiseReading) {
        // noiseReading.meanDecibel: average dB
        // Scream threshold ≈ 85 dB
        final db = noiseReading.meanDecibel;
        final now = DateTime.now().millisecondsSinceEpoch;
        if (db > 85 && now - _lastEventTime > _cooldownMs) {
          _lastEventTime = now;
          _emit(AnomalyEvent(type: AnomalyType.panic, magnitude: db));
        }
      }, onError: (_) {});
    } catch (_) {
      // Mic permission not granted or unavailable
    }
  }

  void _emit(AnomalyEvent event) {
    if (!_anomalyController.isClosed) {
      _anomalyController.add(event);
    }
  }
}
