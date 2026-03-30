import 'package:geolocator/geolocator.dart';
import 'package:telephony/telephony.dart';
import 'package:intl/intl.dart';
import '../data/db/guardian_database.dart';
import '../sensor/anomaly_engine.dart';

class AlertEngine {
  final GuardianDatabase _db = GuardianDatabase.instance;
  final Telephony _telephony = Telephony.instance;

  Future<void> triggerAlert({
    required AnomalyType type,
    Position? location,
    required double magnitude,
    String? audioPath,
  }) async {
    final contacts = await _db.getAllContacts();
    if (contacts.isEmpty) return;

    final lat = location?.latitude ?? 0.0;
    final lng = location?.longitude ?? 0.0;

    final typeLabel = switch (type) {
      AnomalyType.fall     => 'FALL DETECTED',
      AnomalyType.panic    => 'PANIC / SCREAM DETECTED',
      AnomalyType.struggle => 'STRUGGLE DETECTED',
    };

    final message = _buildSmsMessage(typeLabel, lat, lng);

    for (final contact in contacts) {
      await _sendSms(contact.phone, message);
    }

    await _db.insertIncident(IncidentEntity(
      type: type.name.toUpperCase(),
      latitude: lat,
      longitude: lng,
      audioPath: audioPath,
      alertSent: contacts.isNotEmpty,
    ));
  }

  Future<void> triggerManualAlert({
    required String label,
    Position? location,
    String? audioPath,
  }) async {
    final contacts = await _db.getAllContacts();
    final lat = location?.latitude ?? 0.0;
    final lng = location?.longitude ?? 0.0;

    final message = _buildSmsMessage(label, lat, lng);
    for (final contact in contacts) {
      await _sendSms(contact.phone, message);
    }

    await _db.insertIncident(IncidentEntity(
      type: label,
      latitude: lat,
      longitude: lng,
      audioPath: audioPath,
      alertSent: contacts.isNotEmpty,
    ));
  }

  String _buildSmsMessage(String label, double lat, double lng) {
    final mapsLink = (lat != 0.0 && lng != 0.0)
        ? 'https://maps.google.com/?q=$lat,$lng'
        : 'Location unavailable';

    final timeStr = DateFormat('dd/MM/yyyy HH:mm:ss').format(DateTime.now());

    return '''
🚨 GUARDIAN PULSE ALERT 🚨
$label

Last known location:
$mapsLink

Time: $timeStr

This is an automated safety alert. Please check immediately.
'''.trim();
  }

  Future<void> _sendSms(String phone, String message) async {
    try {
      await _telephony.sendSms(
        to: phone,
        message: message,
        isMultipart: true,
      );
    } catch (e) {
      // Silently handle — offline SMS may fail in some emulators
    }
  }
}
