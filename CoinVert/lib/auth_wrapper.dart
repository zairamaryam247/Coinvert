import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'auth/login_screen.dart';
import 'user/home_screen.dart';
import 'admin/admin_dashboard.dart';
import 'firebase_service.dart';

class AuthWrapper extends StatefulWidget {
  const AuthWrapper({super.key});

  @override
  State<AuthWrapper> createState() => _AuthWrapperState();
}

class _AuthWrapperState extends State<AuthWrapper> {
  String _userRole = 'user';
  bool _isLoadingPrefs = true;

  @override
  void initState() {
    super.initState();
    _loadUserRole();
  }

  Future<void> _loadUserRole() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _userRole = prefs.getString('user_role') ?? 'user';
      _isLoadingPrefs = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseService().authStateChanges,
      builder: (context, snapshot) {
        // Show loading while checking Auth state or loading Prefs
        if (snapshot.connectionState == ConnectionState.waiting || _isLoadingPrefs) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        if (snapshot.hasData && snapshot.data != null) {
          // User is logged in
          if (_userRole == 'admin') {
            return const AdminDashboard();
          } else {
            return const HomeScreen();
          }
        }

        // User is not logged in
        return const LoginScreen();
      },
    );
  }
}
