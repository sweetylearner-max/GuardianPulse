import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../theme/theme.dart';
import '../viewmodel/guardian_viewmodel.dart';
import '../../data/db/guardian_database.dart';

class IncidentLogScreen extends StatelessWidget {
  const IncidentLogScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<GuardianViewModel>();

    return Scaffold(
      backgroundColor: guardianDark,
      appBar: AppBar(title: const Text('Incident Log')),
      body: vm.incidents.isEmpty
          ? const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.check_circle_outline, color: guardianTeal, size: 64),
                  SizedBox(height: 12),
                  Text(
                    'No incidents recorded',
                    style: TextStyle(color: textSecondary, fontSize: 16),
                  ),
                  Text(
                    'Stay safe!',
                    style: TextStyle(color: guardianTeal, fontSize: 13),
                  ),
                ],
              ),
            )
          : ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: vm.incidents.length,
              separatorBuilder: (_, __) => const SizedBox(height: 10),
              itemBuilder: (ctx, i) => _IncidentCard(incident: vm.incidents[i]),
            ),
    );
  }
}

class _IncidentCard extends StatelessWidget {
  final IncidentEntity incident;

  const _IncidentCard({required this.incident});

  @override
  Widget build(BuildContext context) {
    final (icon, color, label) = switch (incident.type) {
      'FALL'                    => (Icons.man, guardianRed, 'Fall detected'),
      'PANIC'                   => (Icons.record_voice_over, dangerOrange, 'Panic / scream'),
      'STRUGGLE'                => (Icons.pan_tool, const Color(0xFFFFB300), 'Struggle detected'),
      'COVERT MODE ACTIVATED'   => (Icons.visibility_off, guardianPurple, 'Covert mode'),
      _ => (Icons.warning, guardianRed, incident.type),
    };

    final dateStr = DateFormat('dd MMM yyyy, HH:mm:ss')
        .format(DateTime.fromMillisecondsSinceEpoch(incident.timestamp));

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: guardianCard,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: color.withOpacity(0.15),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, color: color, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    color: textPrimary,
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  dateStr,
                  style: const TextStyle(color: textSecondary, fontSize: 12),
                ),
                if (incident.latitude != 0.0) ...[
                  const SizedBox(height: 4),
                  Text(
                    '📍 ${incident.latitude.toStringAsFixed(4)}, ${incident.longitude.toStringAsFixed(4)}',
                    style: const TextStyle(color: guardianTeal, fontSize: 12),
                  ),
                ],
                if (incident.audioPath != null) ...[
                  const SizedBox(height: 2),
                  const Text(
                    '🎙 Audio evidence saved',
                    style: TextStyle(color: guardianPurple, fontSize: 12),
                  ),
                ],
              ],
            ),
          ),
          if (incident.alertSent)
            const Icon(Icons.check_circle, color: guardianTeal, size: 18),
        ],
      ),
    );
  }
}
