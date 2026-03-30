import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../theme/theme.dart';
import '../viewmodel/guardian_viewmodel.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  late TextEditingController _safeWordCtrl;
  bool _saved = false;

  @override
  void initState() {
    super.initState();
    final vm = context.read<GuardianViewModel>();
    _safeWordCtrl = TextEditingController(text: vm.safeWord);
  }

  @override
  void dispose() {
    _safeWordCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<GuardianViewModel>();

    return Scaffold(
      backgroundColor: guardianDark,
      appBar: AppBar(title: const Text('Settings')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            // Safe Word
            _SettingSection(
              title: 'SilentShield — Safe Word',
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Say this word aloud to activate covert mode silently.',
                    style: TextStyle(color: textSecondary, fontSize: 13),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: _safeWordCtrl,
                    onChanged: (_) => setState(() => _saved = false),
                    decoration: const InputDecoration(
                      labelText: 'Safe word / phrase',
                      prefixIcon: Icon(Icons.record_voice_over, color: guardianPurple),
                    ),
                  ),
                  const SizedBox(height: 10),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: () {
                        vm.setSafeWord(_safeWordCtrl.text.trim());
                        setState(() => _saved = true);
                      },
                      icon: Icon(_saved ? Icons.check : Icons.save, size: 18),
                      label: Text(_saved ? 'Saved!' : 'Save safe word'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: guardianPurple,
                        foregroundColor: Colors.white,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Covert mode triggers
            _SettingSection(
              title: 'Covert mode triggers',
              child: Column(
                children: const [
                  _TriggerRow(icon: Icons.touch_app, text: 'Triple-press power button'),
                  _TriggerRow(icon: Icons.record_voice_over, text: 'Say your safe word aloud'),
                  _TriggerRow(icon: Icons.warning_amber, text: 'Manual button on dashboard'),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // How it works
            _SettingSection(
              title: 'How it works',
              child: Column(
                children: const [
                  _InfoRow(label: 'Pulse', value: 'Sensors detect fall, struggle, scream automatically'),
                  _InfoRow(label: 'SilentShield', value: 'Covert recording + location + silent SMS'),
                  _InfoRow(label: 'WitnessNet', value: 'BLE broadcast for nearby evidence collection'),
                  _InfoRow(label: 'Offline', value: 'Works without internet — SMS only needs cell signal'),
                ],
              ),
            ),
            const SizedBox(height: 24),

            Text(
              'GuardianPulse v1.0 · Flutter Edition',
              style: TextStyle(
                color: textSecondary.withOpacity(0.5),
                fontSize: 12,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SettingSection extends StatelessWidget {
  final String title;
  final Widget child;

  const _SettingSection({required this.title, required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: guardianCard,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              color: textPrimary,
              fontSize: 15,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 12),
          child,
        ],
      ),
    );
  }
}

class _TriggerRow extends StatelessWidget {
  final IconData icon;
  final String text;
  const _TriggerRow({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Icon(icon, color: guardianPurple, size: 20),
          const SizedBox(width: 10),
          Text(text, style: const TextStyle(color: textPrimary, fontSize: 14)),
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final String label;
  final String value;
  const _InfoRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '$label: ',
            style: const TextStyle(
              color: guardianTeal,
              fontSize: 13,
              fontWeight: FontWeight.w500,
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(color: textSecondary, fontSize: 13),
            ),
          ),
        ],
      ),
    );
  }
}
