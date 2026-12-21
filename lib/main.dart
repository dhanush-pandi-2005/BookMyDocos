import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'providers/doctor_provider.dart';
import 'screens/doctor_list_screen.dart';
import 'theme/app_theme.dart';

void main() {
  runApp(const BookMyDocApp());
}

/// Root widget configuring state management, Material 3 themes, and navigation.
class BookMyDocApp extends StatelessWidget {
  final DoctorProvider? provider;

  const BookMyDocApp({
    super.key,
    this.provider,
  });

  @override
  Widget build(BuildContext context) {
    if (provider != null) {
      return ChangeNotifierProvider<DoctorProvider>.value(
        value: provider!,
        child: const _BookMyDocMaterialApp(),
      );
    }

    return ChangeNotifierProvider<DoctorProvider>(
      create: (_) => DoctorProvider()..loadDoctors(),
      child: const _BookMyDocMaterialApp(),
    );
  }
}

class _BookMyDocMaterialApp extends StatelessWidget {
  const _BookMyDocMaterialApp();

  @override
  Widget build(BuildContext context) {
    final ThemeMode themeMode = context.select<DoctorProvider, ThemeMode>(
      (DoctorProvider provider) => provider.themeMode,
    );

    return MaterialApp(
      title: 'BookMyDOC',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: themeMode,
      home: const DoctorListScreen(),
    );
  }
}
