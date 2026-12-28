import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../../data/local_db_service.dart';
import '../../widgets/brand_logo.dart';
import '../home/home_page.dart';
import 'get_started_page.dart';
import 'login_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _fadeAnimation;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    );

    _fadeAnimation = CurvedAnimation(parent: _controller, curve: Curves.easeIn);
    _scaleAnimation = Tween<double>(begin: 0.9, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOutBack),
    );

    _controller.forward();

    // Route based on saved onboarding & login state
    Future.delayed(const Duration(milliseconds: 2200), () {
      if (!mounted) return;
      final userBox = Hive.box(LocalDbService.userBoxName);
      final bool isLoggedIn = userBox.get('is_logged_in', defaultValue: false) == true;
      final bool hasSelectedLang =
          userBox.get('has_selected_language', defaultValue: false) == true;

      final Widget nextPage = isLoggedIn
          ? const HomePage()
          : (hasSelectedLang ? const LoginScreen() : const GetStartedPage());

      Navigator.pushReplacement(
        context,
        PageRouteBuilder(
          transitionDuration: const Duration(milliseconds: 600),
          pageBuilder: (_, _, _) => nextPage,
          transitionsBuilder: (_, animation, _, child) =>
              FadeTransition(opacity: animation, child: child),
        ),
      );
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: FadeTransition(
          opacity: _fadeAnimation,
          child: ScaleTransition(
            scale: _scaleAnimation,
            child: const BrandLogo(isInitialsOnly: true, fontSize: 80),
          ),
        ),
      ),
    );
  }
}