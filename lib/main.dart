import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'core/theme/app_theme.dart';
import 'core/localization/app_strings.dart';
import 'data/local_db_service.dart';
import 'pages/auth/splash_screen.dart';

final ValueNotifier<ThemeMode> appThemeNotifier = ValueNotifier<ThemeMode>(ThemeMode.system);

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await LocalDbService.init();

  final userBox = Hive.box(LocalDbService.userBoxName);
  final savedLang = userBox.get('language', defaultValue: 'English');
  appLanguageNotifier.value = savedLang;

  final savedRole = userBox.get('role', defaultValue: 'Farmer');
  appRoleNotifier.value = savedRole;

  final savedTheme = userBox.get('theme_mode', defaultValue: 'system');
  appThemeNotifier.value = switch (savedTheme) {
    'light' => ThemeMode.light,
    'dark' => ThemeMode.dark,
    _ => ThemeMode.system,
  };

  runApp(const GreenLightApp());
}

class GreenLightApp extends StatelessWidget {
  const GreenLightApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<ThemeMode>(
      valueListenable: appThemeNotifier,
      builder: (context, currentMode, child) {
        return MaterialApp(
          title: 'GreenLight',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.lightTheme,
          darkTheme: AppTheme.darkTheme,
          themeMode: currentMode,
          home: const SplashScreen(),
        );
      },
    );
  }
}