import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';
import '../theme/theme.dart';

class PermissionScreen extends StatefulWidget {
  final VoidCallback onGranted;
  const PermissionScreen({super.key, required this.onGranted});

  @override
  State<PermissionScreen> createState() => _PermissionScreenState();
}

class _PermissionScreenState extends State<PermissionScreen> {
  bool _loading = false;

  static const _requiredPermissions = [
    Permission.sms,
    Permission.location,
    Permission.microphone,
    Permission.bluetoothAdvertise,
  ];

  static const _permissionInfo = [
    (Icons.sms, 'SMS', 'Send silent emergency alerts to trusted contacts'),
    (Icons.location_on, 'Location', 'Include your location in alerts'),
    (Icons.mic, 'Microphone', 'Detect screams and record evidence'),
    (Icons.bluetooth, 'Bluetooth', 'BLE broadcast for WitnessNet'),
  ];

  Future<void> _requestAll() async {
    setState(() => _loading = true);

    final statuses = await _requiredPermissions.request();
    final allGranted = statuses.values.every(
      (s) => s == PermissionStatus.granted,
    );

    setState(() => _loading = false);

    if (allGranted) {
      widget.onGranted();
    } else {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Some permissions denied. App may not work fully.',
            ),
            backgroundColor: dangerOrange,
          ),
        );
        // Still proceed so user can use what's available
        widget.onGranted();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: guardianDark,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(28),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Logo / Icon
              Container(
                width: 80,
                height: 80,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: guardianRed.withOpacity(0.15),
                ),
                child: const Icon(Icons.shield, color: guardianRed, size: 44),
              ),
              const SizedBox(height: 24),
              const Text(
                'GuardianPulse',
                style: TextStyle(
                  color: textPrimary,
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Needs a few permissions to protect you',
                textAlign: TextAlign.center,
                style: TextStyle(color: textSecondary, fontSize: 15),
              ),
              const SizedBox(height: 36),

              // Permission list
              ...List.generate(_permissionInfo.length, (i) {
                final (icon, name, desc) = _permissionInfo[i];
                return Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: guardianCard,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 38,
                        height: 38,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: guardianTeal.withOpacity(0.15),
                        ),
                        child: Icon(icon, color: guardianTeal, size: 20),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              name,
                              style: const TextStyle(
                                color: textPrimary,
                                fontSize: 14,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            Text(
                              desc,
                              style: const TextStyle(
                                color: textSecondary,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              }),

              const SizedBox(height: 28),

              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton(
                  onPressed: _loading ? null : _requestAll,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: guardianTeal,
                    foregroundColor: Colors.black,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: _loading
                      ? const SizedBox(
                          width: 22,
                          height: 22,
                          child: CircularProgressIndicator(
                            strokeWidth: 2.5,
                            color: Colors.black,
                          ),
                        )
                      : const Text(
                          'Grant Permissions',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
