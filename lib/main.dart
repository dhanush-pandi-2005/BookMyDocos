import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'providers/doctor_provider.dart';
import 'screens/doctor_list_screen.dart';
import 'screens/splash_screen.dart';
import 'theme/app_theme.dart';

void main() {
  runApp(const BookMyDocApp());
}

/// Root widget configuring state management, Material 3 themes, and navigation.
class BookMyDocApp extends StatelessWidget {
  final DoctorProvider? provider;
  final bool showSplash;

  const BookMyDocApp({
    super.key,
    this.provider,
    this.showSplash = true,
  });

  @override
  Widget build(BuildContext context) {
    final Widget app = _BookMyDocMaterialApp(showSplash: showSplash);

    if (provider != null) {
      return ChangeNotifierProvider<DoctorProvider>.value(
        value: provider!,
        child: app,
      );
    }

    return ChangeNotifierProvider<DoctorProvider>(
      create: (_) => DoctorProvider()..loadDoctors(),
      child: app,
    );
  }
}

class _BookMyDocMaterialApp extends StatelessWidget {
  final bool showSplash;

  const _BookMyDocMaterialApp({required this.showSplash});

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
      home: showSplash ? const SplashScreen() : const DoctorListScreen(),
    );
  }
}
