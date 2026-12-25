// Serverpod's Flutter packages still build on package:flutter/material.dart.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import 'client.dart';
import 'screens/home_screen.dart';
import 'ui/grievance_theme.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeClient();
  runApp(const GrievanceHubApp());
}

class GrievanceHubApp extends StatelessWidget {
  const GrievanceHubApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'GrievanceHub — Student Grievance Redressal',
      debugShowCheckedModeBanner: false,
      theme: GrievanceTheme.light(),
      home: const HomeScreen(),
    );
  }
}
