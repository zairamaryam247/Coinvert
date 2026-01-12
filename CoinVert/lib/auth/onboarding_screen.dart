import 'package:flutter/material.dart';
import 'package:flutter_overboard/flutter_overboard.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'login_screen.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final GlobalKey<ScaffoldState> _globalKey = GlobalKey<ScaffoldState>();

  Future<void> _completeOnboarding() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('has_seen_onboarding', true);
    
    if (mounted) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const LoginScreen()),
      );
    }
  }

  final pages = [
    PageModel(
      color: const Color(0xFF1A237E), // Deep Indigo
      imageAssetPath: 'assets/onboard_1.png',
      title: 'Easy Exchange',
      body: 'Exchange currencies instantly with real-time rates and low fees.',
      doAnimateImage: true,
    ),
    PageModel(
      color: const Color(0xFF00695C), // Teal
      imageAssetPath: 'assets/onboard_2.png',
      title: 'Secure Transfers',
      body: 'Send money securely to anyone, anywhere in the world.',
      doAnimateImage: true,
    ),
    PageModel(
      color: const Color(0xFFE65100), // Orange
      imageAssetPath: 'assets/onboard_1.png', // Reusing 1st image as placeholder
      title: 'Real-time Rates',
      body: 'Track live currency rates and market trends to make informed decisions.',
      doAnimateImage: true,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: _globalKey,
      body: OverBoard(
        pages: pages,
        showBullets: true,
        skipCallback: () {
          _completeOnboarding();
        },
        finishCallback: () {
          _completeOnboarding();
        },
      ),
    );
  }
}
