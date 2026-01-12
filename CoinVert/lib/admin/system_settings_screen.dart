import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:provider/provider.dart';
import '../theme_provider.dart';
import 'admin_drawer.dart';

class SystemSettingsScreen extends StatefulWidget {
  const SystemSettingsScreen({super.key});

  @override
  State<SystemSettingsScreen> createState() => _SystemSettingsScreenState();
}

class _SystemSettingsScreenState extends State<SystemSettingsScreen> {
  bool _globalNotifications = true;
  bool _notificationSound = true;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _globalNotifications = prefs.getBool('admin_global_notifications') ?? true;
      _notificationSound = prefs.getBool('admin_notification_sound') ?? true;
      _isLoading = false;
    });
  }

  Future<void> _saveSetting(String key, bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(key, value);
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    
    return Scaffold(
      appBar: AppBar(
        title: const Text('System Settings'),
        backgroundColor: Theme.of(context).primaryColor,
        foregroundColor: Colors.white,
        leading: Builder(
          builder: (context) => IconButton(
            icon: const Icon(Icons.menu),
            onPressed: () {
              Scaffold.of(context).openDrawer();
            },
          ),
        ),
      ),
      drawer: const AdminDrawer(currentPage: 'settings'),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(20),
              children: [
                // Global Settings
                Text(
                  'Global Settings',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Theme.of(context).primaryColor,
                  ),
                ),
                const SizedBox(height: 10),
                
                Card(
                  child: Column(
                    children: [
                      SwitchListTile(
                        title: const Text('Global Notifications'),
                        subtitle: const Text('Enable/disable notifications for all users'),
                        value: _globalNotifications,
                        activeColor: Theme.of(context).primaryColor,
                        onChanged: (val) {
                          setState(() => _globalNotifications = val);
                          _saveSetting('admin_global_notifications', val);
                        },
                      ),
                      const Divider(height: 1),
                      SwitchListTile(
                        title: const Text('Notification Sound'),
                        subtitle: const Text('Play sound when notification arrives'),
                        value: _notificationSound,
                        activeColor: Theme.of(context).primaryColor,
                        onChanged: (val) {
                          setState(() => _notificationSound = val);
                          _saveSetting('admin_notification_sound', val);
                          
                          // Show feedback
                          if (val) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('🔔 Notification sound enabled'),
                                duration: Duration(seconds: 2),
                              ),
                            );
                          }
                        },
                      ),
                      const Divider(height: 1),
                      SwitchListTile(
                        title: const Text('Dark Mode'),
                        subtitle: Text(
                          themeProvider.isDarkMode 
                            ? 'Dark theme enabled' 
                            : 'Light theme enabled',
                        ),
                        value: themeProvider.isDarkMode,
                        activeColor: Theme.of(context).primaryColor,
                        onChanged: (val) {
                          themeProvider.toggleTheme();
                        },
                      ),
                    ],
                  ),
                ),
              ],
            ),
    );
  }
}
