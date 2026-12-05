import 'package:flutter/material.dart';

import 'theme/app_theme.dart';
import 'screens/auth_gate.dart';

class SmartCampusApp extends StatelessWidget {
  const SmartCampusApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Smart Campus',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,

      builder: (context, child) {
        return MediaQuery(
          data: MediaQuery.of(context).copyWith(
            textScaler: MediaQuery.of(context)
                .textScaler
                .clamp(
                  minScaleFactor: 1.0,
                  maxScaleFactor: 2.0,
                ),
          ),
          child: child!,
        );
      },

      home: const AuthGate(),
    );
  }
}