import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'data/prefs/guardian_prefs.dart';
import 'ui/theme/theme.dart';
import 'ui/viewmodel/guardian_viewmodel.dart';
import 'ui/screens/permission_screen.dart';
import 'ui/screens/dashboard_screen.dart';
import 'ui/screens/contacts_screen.dart';
import 'ui/screens/incident_log_screen.dart';
import 'ui/screens/settings_screen.dart';
import 'ui/screens/decoy_calculator_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Lock to portrait
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  // Status bar style
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.light,
  ));

  // Init prefs
  await GuardianPrefs.init();

  runApp(
    ChangeNotifierProvider(
      create: (_) => GuardianViewModel(),
      child: const GuardianPulseApp(),
    ),
  );
}

class GuardianPulseApp extends StatelessWidget {
  const GuardianPulseApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'GuardianPulse',
      debugShowCheckedModeBanner: false,
      theme: buildGuardianTheme(),
      initialRoute: '/',
      onGenerateRoute: _generateRoute,
    );
  }

  Route<dynamic>? _generateRoute(RouteSettings settings) {
    switch (settings.name) {
      case '/':
        return MaterialPageRoute(builder: (_) => const _AppEntry());
      case '/dashboard':
        return MaterialPageRoute(builder: (_) => const _MainScaffold());
      case '/contacts':
        return MaterialPageRoute(builder: (_) => const ContactsScreen());
      case '/log':
        return MaterialPageRoute(builder: (_) => const IncidentLogScreen());
      case '/settings':
        return MaterialPageRoute(builder: (_) => const SettingsScreen());
      case '/calculator':
        return MaterialPageRoute(
          builder: (ctx) => DecoyCalculatorScreen(
            onSecretTrigger: () {
              ctx.read<GuardianViewModel>().activateCovert();
              Navigator.pop(ctx);
            },
          ),
        );
      default:
        return MaterialPageRoute(builder: (_) => const _AppEntry());
    }
  }
}

/// Checks permissions on first launch, then shows dashboard
class _AppEntry extends StatefulWidget {
  const _AppEntry();

  @override
  State<_AppEntry> createState() => _AppEntryState();
}

class _AppEntryState extends State<_AppEntry> {
  bool _permissionsGranted = false;

  @override
  void initState() {
    super.initState();
    _checkPermissions();
  }

  Future<void> _checkPermissions() async {
    final prefs = await SharedPreferences.getInstance();
    final granted = prefs.getBool('permissions_granted') ?? false;
    if (granted && mounted) {
      setState(() => _permissionsGranted = true);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_permissionsGranted) {
      return const _MainScaffold();
    }
    return PermissionScreen(
      onGranted: () async {
        final prefs = await SharedPreferences.getInstance();
        await prefs.setBool('permissions_granted', true);
        if (mounted) setState(() => _permissionsGranted = true);
      },
    );
  }
}

/// Bottom-nav scaffold with Dashboard as home
class _MainScaffold extends StatefulWidget {
  const _MainScaffold();

  @override
  State<_MainScaffold> createState() => _MainScaffoldState();
}

class _MainScaffoldState extends State<_MainScaffold> {
  int _currentIndex = 0;

  static const _screens = [
    DashboardScreen(),
    ContactsScreen(),
    IncidentLogScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: guardianDark,
      body: IndexedStack(
        index: _currentIndex,
        children: _screens,
      ),
      bottomNavigationBar: NavigationBar(
        backgroundColor: guardianSurface,
        indicatorColor: guardianTeal.withOpacity(0.2),
        selectedIndex: _currentIndex,
        onDestinationSelected: (i) => setState(() => _currentIndex = i),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.shield_outlined),
            selectedIcon: Icon(Icons.shield, color: guardianTeal),
            label: 'Guard',
          ),
          NavigationDestination(
            icon: Icon(Icons.people_outline),
            selectedIcon: Icon(Icons.people, color: guardianTeal),
            label: 'Contacts',
          ),
          NavigationDestination(
            icon: Icon(Icons.history_outlined),
            selectedIcon: Icon(Icons.history, color: guardianTeal),
            label: 'Log',
          ),
        ],
      ),
    );
  }
}
