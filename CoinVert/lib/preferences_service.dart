import 'package:shared_preferences/shared_preferences.dart';

class PreferencesService {
  static const String _keyFromCurrency = 'from_currency';
  static const String _keyToCurrency = 'to_currency';
  static const String _keyDefaultBase = 'default_base_currency';

  Future<void> saveLastUsedPair(String from, String to) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyFromCurrency, from);
    await prefs.setString(_keyToCurrency, to);
  }

  Future<Map<String, String>?> getLastUsedPair() async {
    final prefs = await SharedPreferences.getInstance();
    final from = prefs.getString(_keyFromCurrency);
    final to = prefs.getString(_keyToCurrency);
    if (from != null && to != null) {
      return {'from': from, 'to': to};
    }
    return null;
  }

  Future<void> saveDefaultBaseCurrency(String currency) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyDefaultBase, currency);
  }

  Future<String?> getDefaultBaseCurrency() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_keyDefaultBase);
  }

  Future<void> saveNotificationsEnabled(bool enabled) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('notifications_enabled', enabled);
  }

  Future<bool> getNotificationsEnabled() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool('notifications_enabled') ?? true; // Default to true
  }
}
