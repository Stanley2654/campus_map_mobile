
import 'package:flutter/material.dart';
import 'package:mapdang_mobile/core/theme/app_theme.dart';
import 'package:mapdang_mobile/features/onboarding/screens/onboarding_screen.dart';
import 'package:mapdang_mobile/features/auth/screens/admin_login_screen.dart';
import 'package:mapdang_mobile/features/user/screens/home_screen.dart';
import 'package:mapdang_mobile/features/admin/screens/admin_home_screen.dart';

void main() {
  runApp(const MapDangApp());
}

class MapDangApp extends StatelessWidget {
  const MapDangApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'MapDang',
      theme: AppTheme.lightTheme,
       darkTheme: AppTheme.darkTheme, // ✅ support du mode sombre
      themeMode: ThemeMode.system,
      initialRoute: '/onboarding',
      routes: {
        '/onboarding': (context) => const OnboardingScreen(),
        '/admin-login': (context) => const AdminLoginScreen(),
        '/home': (context) => const HomeScreen(),
        '/admin': (context) => const AdminHomeScreen(),
      },
      debugShowCheckedModeBanner: false,
    );
  }
}