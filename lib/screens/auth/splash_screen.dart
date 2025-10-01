import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../config/app_theme.dart';
import '../../config/app_routes.dart';
import 'package:flutter_animate/flutter_animate.dart';

class SplashScreen extends StatefulWidget {
  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _navigateToNextScreen();
  }

  Future<void> _navigateToNextScreen() async {
    await Future.delayed(Duration(seconds: 3));
    
    final user = FirebaseAuth.instance.currentUser;
    
    if (!mounted) return;
    
    if (user != null) {
      Navigator.pushReplacementNamed(context, AppRoutes.home);
    } else {
      Navigator.pushReplacementNamed(context, AppRoutes.home);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              AppTheme.deepPurple,
              AppTheme.darkPurple,
              AppTheme.royalPurple,
            ],
          ),
        ),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.emoji_events,
                size: 120,
                color: AppTheme.neonGold,
              ).animate()
                .fadeIn(duration: 600.ms)
                .scale(delay: 300.ms, duration: 600.ms),
              SizedBox(height: 30),
              Text(
                'CROWN BATTLE',
                style: TextStyle(
                  fontSize: 48,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.neonGold,
                  letterSpacing: 2,
                  shadows: [
                    Shadow(
                      color: AppTheme.royalPurple,
                      blurRadius: 20,
                    ),
                  ],
                ),
              ).animate()
                .fadeIn(delay: 600.ms, duration: 600.ms)
                .slideY(begin: 0.3, end: 0),
              SizedBox(height: 10),
              Text(
                'Skill-Based Gaming Platform',
                style: TextStyle(
                  fontSize: 16,
                  color: Colors.white70,
                  letterSpacing: 1,
                ),
              ).animate()
                .fadeIn(delay: 900.ms, duration: 600.ms),
              SizedBox(height: 60),
              CircularProgressIndicator(
                color: AppTheme.neonGold,
              ).animate()
                .fadeIn(delay: 1200.ms),
            ],
          ),
        ),
      ),
    );
  }
}
