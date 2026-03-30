import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../theme/theme.dart';
import '../viewmodel/guardian_viewmodel.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _pulseController;
  late Animation<double> _pulseAnim;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..repeat(reverse: true);
    _pulseAnim = Tween<double>(begin: 1.0, end: 1.08).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<GuardianViewModel>();
    final isActive = vm.isActive;

    return Scaffold(
      backgroundColor: guardianDark,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 12),
              _buildHeader(context, vm),
              const SizedBox(height: 32),
              _buildActivateButton(isActive, vm),
              const SizedBox(height: 28),
              _buildStatsRow(context, vm),
              const SizedBox(height: 20),
              _buildModulesSection(isActive),
              const SizedBox(height: 20),
              _buildCovertButton(context, vm),
              const SizedBox(height: 8),
              if (vm.contacts.isEmpty) _buildNoContactsWarning(),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context, GuardianViewModel vm) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'GuardianPulse',
              style: TextStyle(
                color: textPrimary,
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
            Row(
              children: [
                Container(
                  width: 8,
                  height: 8,
                  margin: const EdgeInsets.only(right: 6),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: vm.isActive ? guardianTeal : const Color(0xFF444444),
                  ),
                ),
                Text(
                  vm.isActive ? 'Monitoring active' : 'Protection off',
                  style: TextStyle(
                    color: vm.isActive ? guardianTeal : textSecondary,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ],
        ),
        IconButton(
          onPressed: () => Navigator.pushNamed(context, '/settings'),
          icon: const Icon(Icons.settings, color: textSecondary),
        ),
      ],
    );
  }

  Widget _buildActivateButton(bool isActive, GuardianViewModel vm) {
    return Center(
      child: AnimatedBuilder(
        animation: _pulseAnim,
        builder: (context, child) {
          return Transform.scale(
            scale: isActive ? _pulseAnim.value : 1.0,
            child: Stack(
              alignment: Alignment.center,
              children: [
                if (isActive)
                  Container(
                    width: 200,
                    height: 200,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: guardianRed.withOpacity(0.15),
                    ),
                  ),
                GestureDetector(
                  onTap: vm.toggleActive,
                  child: Container(
                    width: 170,
                    height: 170,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: RadialGradient(
                        colors: isActive
                            ? [guardianRed, guardianRedDark]
                            : [const Color(0xFF2A2A3E), guardianSurface],
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: (isActive ? guardianRed : guardianTeal)
                              .withOpacity(0.3),
                          blurRadius: 20,
                          spreadRadius: 2,
                        ),
                      ],
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          isActive ? Icons.shield : Icons.shield_outlined,
                          color: Colors.white,
                          size: 40,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          isActive ? 'ACTIVE' : 'ACTIVATE',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          isActive ? 'Tap to stop' : 'Tap to protect',
                          style: TextStyle(
                            color: Colors.white.withOpacity(0.7),
                            fontSize: 11,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildStatsRow(BuildContext context, GuardianViewModel vm) {
    return Row(
      children: [
        Expanded(
          child: _StatCard(
            icon: Icons.people,
            value: '${vm.contacts.length}',
            label: 'Contacts',
            color: guardianPurple,
            onTap: () => Navigator.pushNamed(context, '/contacts'),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _StatCard(
            icon: Icons.history,
            value: '${vm.incidents.length}',
            label: 'Alerts sent',
            color: dangerOrange,
            onTap: () => Navigator.pushNamed(context, '/log'),
          ),
        ),
      ],
    );
  }

  Widget _buildModulesSection(bool isActive) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Protection modules',
          style: TextStyle(
            color: textPrimary,
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 12),
        _ModuleCard(
          icon: Icons.monitor_heart,
          title: 'Pulse',
          subtitle: 'Sensor anomaly detection',
          active: isActive,
          color: guardianTeal,
        ),
        const SizedBox(height: 10),
        _ModuleCard(
          icon: Icons.visibility_off,
          title: 'SilentShield',
          subtitle: 'Covert mode — triple tap power button',
          active: isActive,
          color: guardianPurple,
        ),
        const SizedBox(height: 10),
        _ModuleCard(
          icon: Icons.wifi,
          title: 'WitnessNet',
          subtitle: 'BLE mesh — nearby evidence collection',
          active: isActive,
          color: const Color(0xFF1565C0),
        ),
      ],
    );
  }

  Widget _buildCovertButton(BuildContext context, GuardianViewModel vm) {
    return OutlinedButton.icon(
      onPressed: () => _showCovertDialog(context, vm),
      icon: const Icon(Icons.warning_amber, size: 18),
      label: const Text('Trigger SilentShield manually'),
      style: OutlinedButton.styleFrom(
        foregroundColor: guardianRed,
        side: BorderSide(color: guardianRed.withOpacity(0.5)),
        minimumSize: const Size.fromHeight(46),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }

  Widget _buildNoContactsWarning() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFF3E1A00),
        borderRadius: BorderRadius.circular(12),
      ),
      child: const Row(
        children: [
          Icon(Icons.warning, color: dangerOrange),
          SizedBox(width: 10),
          Expanded(
            child: Text(
              'No trusted contacts added. Alerts cannot be sent!',
              style: TextStyle(color: dangerOrange, fontSize: 13),
            ),
          ),
        ],
      ),
    );
  }

  void _showCovertDialog(BuildContext context, GuardianViewModel vm) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Activate SilentShield?'),
        content: const Text(
          'This will silently record audio, track location and send SMS to all trusted contacts immediately.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              vm.activateCovert();
              Navigator.pop(ctx);
            },
            child: const Text(
              'ACTIVATE',
              style: TextStyle(
                color: guardianRed,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Helper Widgets ─────────────────────────────────────────

class _StatCard extends StatelessWidget {
  final IconData icon;
  final String value;
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _StatCard({
    required this.icon,
    required this.value,
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: guardianCard,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Column(
          children: [
            Icon(icon, color: color, size: 24),
            const SizedBox(height: 6),
            Text(
              value,
              style: TextStyle(
                color: color,
                fontSize: 26,
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(label, style: const TextStyle(color: textSecondary, fontSize: 12)),
          ],
        ),
      ),
    );
  }
}

class _ModuleCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final bool active;
  final Color color;

  const _ModuleCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.active,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: guardianCard,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: color.withOpacity(0.15),
            ),
            child: Icon(icon, color: color, size: 20),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: textPrimary,
                    fontSize: 15,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                Text(
                  subtitle,
                  style: const TextStyle(color: textSecondary, fontSize: 12),
                ),
              ],
            ),
          ),
          Container(
            width: 10,
            height: 10,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: active ? guardianTeal : const Color(0xFF444444),
            ),
          ),
        ],
      ),
    );
  }
}
