import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  _SplashScreenState createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  double _opacity = 0.0;

  @override
  void initState() {
    super.initState();
    // Start logo fade-in animation
    Future.delayed(const Duration(milliseconds: 200), () {
      setState(() => _opacity = 1.0);
    });
    _checkAuth();
  }

  // Handle navigation logic after splash delay
  void _checkAuth() async {
    // Show splash for 4 seconds
    await Future.delayed(const Duration(seconds: 4));

    final prefs = await SharedPreferences.getInstance();

    // Mark that the user has seen the splash screen
    await prefs.setBool('is_first_time', false);

    if (!mounted) return;

    // Navigate to Login (since first-time users need to authenticate)
    Navigator.pushReplacementNamed(context, '/login');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        // Elegant Burgundy Gradient background
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF800000), Color(0xFF4D0000)],
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Logo with Fade-in Animation
            AnimatedOpacity(
              duration: const Duration(seconds: 2),
              opacity: _opacity,
              child: Container(
                padding: const EdgeInsets.all(25),
                decoration: BoxDecoration(
                  color: Colors.black.withOpacity(0.3),
                  shape: BoxShape.circle,
                  border:
                      Border.all(color: const Color(0xFFC5A059), width: 0.5),
                ),
                child: const Icon(
                  Icons.movie_filter_rounded,
                  size: 80,
                  color: Color(0xFFC5A059),
                ),
              ),
            ),
            const SizedBox(height: 40),
            // iOS Style Loading Indicator
            const CupertinoActivityIndicator(
              radius: 15,
              color: Color(0xFFC5A059),
            ),
          ],
        ),
      ),
    );
  }
}
