import 'dart:io';
import 'package:record/record.dart';
import 'package:path_provider/path_provider.dart';
import 'package:intl/intl.dart';

class CovertRecorder {
  final AudioRecorder _recorder = AudioRecorder();
  String? _currentPath;
  bool _isRecording = false;

  bool get isRecording => _isRecording;
  String? get currentPath => _currentPath;

  Future<String?> startRecording() async {
    if (_isRecording) return _currentPath;

    try {
      final hasPermission = await _recorder.hasPermission();
      if (!hasPermission) return null;

      final dir = await getApplicationDocumentsDirectory();
      final timestamp = DateFormat('yyyyMMdd_HHmmss').format(DateTime.now());
      final path = '${dir.path}/evidence_$timestamp.m4a';

      await _recorder.start(
        const RecordConfig(
          encoder: AudioEncoder.aacLc,
          bitRate: 64000,
          sampleRate: 16000,
          numChannels: 1,
        ),
        path: path,
      );

      _currentPath = path;
      _isRecording = true;
      return path;
    } catch (e) {
      _isRecording = false;
      return null;
    }
  }

  Future<String?> stopRecording() async {
    if (!_isRecording) return null;
    try {
      await _recorder.stop();
    } catch (_) {}
    _isRecording = false;
    return _currentPath;
  }

  Future<List<File>> getEvidenceFiles() async {
    try {
      final dir = await getApplicationDocumentsDirectory();
      return dir
          .listSync()
          .whereType<File>()
          .where((f) => f.path.contains('evidence_'))
          .toList()
        ..sort((a, b) => b.lastModifiedSync().compareTo(a.lastModifiedSync()));
    } catch (_) {
      return [];
    }
  }

  void dispose() {
    _recorder.dispose();
  }
}
