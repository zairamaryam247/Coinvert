import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'admin_dashboard.dart';
import '../firebase_service.dart';

class AdminLogoutButton extends StatelessWidget {
  const AdminLogoutButton({super.key});

  @override
  Widget build(BuildContext context) {
    return IconButton(
      icon: Icon(Icons.logout, color: Theme.of(context).primaryColor),
      tooltip: 'Admin Logout',
      onPressed: () {
        showDialog(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text('Admin Logout'),
            content: const Text('Are you sure you want to logout from admin panel?'),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Cancel'),
              ),
              TextButton(
                onPressed: () async {
                  Navigator.pop(context); // Close dialog
                  
                  // Sign out from Firebase
                  await FirebaseService().signOut();
                  
                  // Clear local preferences
                  final prefs = await SharedPreferences.getInstance();
                  await prefs.setBool('is_admin_logged_in', false);
                  
                  if (context.mounted) {
                    // Navigate back to main screen
                    Navigator.of(context).pushAndRemoveUntil(
                      MaterialPageRoute(builder: (context) => const AdminDashboard()),
                      (route) => false,
                    );
                    // Pop to go back to main app
                    Navigator.of(context).pop();
                  }
                },
                child: Text('Logout', style: TextStyle(color: Theme.of(context).primaryColor)),
              ),
            ],
          ),
        );
      },
    );
  }
}
