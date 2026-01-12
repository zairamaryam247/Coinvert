import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../preferences_service.dart';
import 'help_screen.dart';
import '../theme_provider.dart';
import 'logout_button.dart';

class SettingsScreen extends StatefulWidget {
  final List<String> availableCurrencies;
  final Function(String) onDefaultCurrencyChanged;

  const SettingsScreen({
    super.key,
    required this.availableCurrencies,
    required this.onDefaultCurrencyChanged,
  });

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final PreferencesService _prefsService = PreferencesService();
  String? _defaultBaseCurrency;
  bool _notificationsEnabled = true;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    final defaultBase = await _prefsService.getDefaultBaseCurrency();
    final notifications = await _prefsService.getNotificationsEnabled();
    setState(() {
      _defaultBaseCurrency = defaultBase;
      _notificationsEnabled = notifications;
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    
    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings'),
        actions: const [
          LogoutButton(),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(20),
              children: [
                Text(
                  'Preferences',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Theme.of(context).primaryColor,
                  ),
                ),
                const SizedBox(height: 20),
                ListTile(
                  title: const Text('Default Base Currency'),
                  subtitle: const Text('Currency selected by default when app starts (if no history)'),
                  trailing: DropdownButton<String>(
                    value: _defaultBaseCurrency ?? (widget.availableCurrencies.contains('USD') ? 'USD' : null),
                    items: widget.availableCurrencies.map((c) {
                      return DropdownMenuItem(
                        value: c,
                        child: Text(c),
                      );
                    }).toList(),
                    onChanged: (val) async {
                      if (val != null) {
                        await _prefsService.saveDefaultBaseCurrency(val);
                        setState(() {
                          _defaultBaseCurrency = val;
                        });
                        widget.onDefaultCurrencyChanged(val);
                      }
                    },
                  ),
                ),
                SwitchListTile(
                  title: const Text('Enable Notifications'),
                  subtitle: const Text('Receive alerts for rate targets'),
                  value: _notificationsEnabled,
                  onChanged: (val) async {
                    await _prefsService.saveNotificationsEnabled(val);
                    setState(() {
                      _notificationsEnabled = val;
                    });
                  },
                ),
                SwitchListTile(
                  title: const Text('Dark Mode'),
                  subtitle: Text(
                    themeProvider.isDarkMode 
                      ? 'Dark theme enabled' 
                      : 'Light theme enabled',
                  ),
                  value: themeProvider.isDarkMode,
                  onChanged: (val) {
                    themeProvider.toggleTheme();
                  },
                ),
                const Divider(),
                ListTile(
                  leading: const Icon(Icons.help_outline),
                  title: const Text('Help & Support'),
                  subtitle: const Text('FAQ, Contact & Feedback'),
                  trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => const HelpScreen()),
                    );
                  },
                ),
                const Divider(),
                ListTile(
                  leading: const Icon(Icons.info_outline),
                  title: const Text('About'),
                  subtitle: const Text('CoinVert v1.0.0'),
                ),
              ],
            ),
    );
  }
}
