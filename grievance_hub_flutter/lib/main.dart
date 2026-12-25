// Serverpod's Flutter packages still build on package:flutter/material.dart.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import 'client.dart';
import 'screens/home_screen.dart';
import 'screens/login_screen.dart';
import 'ui/grievance_theme.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeClient();
  runApp(const GrievanceHubApp());
}

class GrievanceHubApp extends StatefulWidget {
  const GrievanceHubApp({super.key});

  @override
  State<GrievanceHubApp> createState() => _GrievanceHubAppState();
}

class _GrievanceHubAppState extends State<GrievanceHubApp> {
  ThemeMode _themeMode = ThemeMode.light;
  PortalSession? _session;

  void _toggleTheme() {
    setState(() {
      _themeMode =
          _themeMode == ThemeMode.light ? ThemeMode.dark : ThemeMode.light;
    });
  }

  @override
  Widget build(BuildContext context) {
    final isDark = _themeMode == ThemeMode.dark;
    return MaterialApp(
      title: 'GrievanceHub — Student Grievance Redressal',
      debugShowCheckedModeBanner: false,
      theme: GrievanceTheme.light(),
      darkTheme: GrievanceTheme.dark(),
      themeMode: _themeMode,
      home: _session == null
          ? RoleSelectionScreen(
              isDarkMode: isDark,
              onToggleTheme: _toggleTheme,
              onAuthenticated: (session) => setState(() => _session = session),
            )
          : HomeScreen(
              session: _session!,
              isDarkMode: isDark,
              onToggleTheme: _toggleTheme,
              onSignOut: () => setState(() => _session = null),
            ),
    );
  }
}
