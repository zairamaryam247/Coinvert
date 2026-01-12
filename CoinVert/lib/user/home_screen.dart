import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../currency_service.dart';
import '../history_service.dart';
import '../notification_service.dart';
import '../preferences_service.dart';
import '../transaction_model.dart';
import '../rate_alert_model.dart';
import '../currency_selector.dart';
import '../history_chart.dart';
import '../trend_analysis_widget.dart';
import '../auth/login_screen.dart';
import 'history_screen.dart';
import 'news_screen.dart';
import 'alerts_screen.dart';
import 'money_transfer_screen.dart';
import 'profile_screen.dart';
import 'settings_screen.dart';
import 'logout_button.dart';
import 'package:showcaseview/showcaseview.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ShowCaseWidget(
      builder: (context) => const HomeScreenContent(),
    );
  }
}

class HomeScreenContent extends StatefulWidget {
  const HomeScreenContent({super.key});

  @override
  State<HomeScreenContent> createState() => _HomeScreenContentState();
}

class _HomeScreenContentState extends State<HomeScreenContent> {
  final CurrencyService _currencyService = CurrencyService();
  final HistoryService _historyService = HistoryService();
  final PreferencesService _prefsService = PreferencesService();
  final NotificationService _notificationService = NotificationService();
  final TextEditingController _amountController = TextEditingController();

  final GlobalKey _menuKey = GlobalKey();
  final GlobalKey _amountKey = GlobalKey();
  final GlobalKey _currencyKey = GlobalKey();

  String _fromCurrency = 'USD';
  String _toCurrency = 'EUR';
  double _result = 0.0;
  Map<String, dynamic> _rates = {};
  bool _isLoading = false;
  String _errorMessage = '';
  Map<String, double> _historyRates = {};
  bool _isHistoryLoading = false;
  final List<RateAlert> _activeAlerts = [];

  String _userName = 'User';
  String _userEmail = 'user@example.com';
  String _userRole = 'user';
  String? _userImage;

  double _bankBalance = 1000.00; // Example starting balance
  String _bankCurrency = 'USD';

  @override
  void initState() {
    super.initState();
    _loadUserInfo();
    _loadPreferences();
    _fetchRates();
    WidgetsBinding.instance.addPostFrameCallback((_) => _checkAndStartShowcase());
  }

  @override
  void dispose() {
    _amountController.dispose();
    super.dispose();
  }

  Future<void> _checkAndStartShowcase() async {
    final prefs = await SharedPreferences.getInstance();
    bool hasSeenShowcase = prefs.getBool('has_seen_home_showcase') ?? false;
    if (!hasSeenShowcase) {
      if (mounted) {
        ShowCaseWidget.of(context).startShowCase([
          _menuKey,
          _amountKey,
          _currencyKey,
        ]);
        await prefs.setBool('has_seen_home_showcase', true);
      }
    }
  }

  Future<void> _loadUserInfo() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _userName = prefs.getString('user_name') ?? 'User';
      _userEmail = prefs.getString('user_email') ?? 'user@example.com';
      _userRole = prefs.getString('user_role') ?? 'user';
      _userImage = prefs.getString('user_image');
    });
  }

  Future<void> _loadPreferences() async {
    final lastUsed = await _prefsService.getLastUsedPair();
    if (lastUsed != null) {
      setState(() {
        _fromCurrency = lastUsed['from']!;
        _toCurrency = lastUsed['to']!;
      });
    } else {
      final defaultBase = await _prefsService.getDefaultBaseCurrency();
      if (defaultBase != null) {
        setState(() {
          _fromCurrency = defaultBase;
        });
      }
    }
    _fetchHistory();
  }

  Future<void> _fetchRates() async {
    setState(() {
      _isLoading = true;
      _errorMessage = '';
    });
    try {
      final rates = await _currencyService.fetchRates();
      setState(() {
        _rates = rates;
        _isLoading = false;
        _errorMessage = '';
      });
      _convertCurrency();
      _checkAlerts();
    } catch (e) {
      setState(() {
        _isLoading = false;
        _errorMessage = 'Failed to load rates. Please check internet.';
      });
    }
  }

  Future<void> _fetchHistory() async {
    setState(() {
      _isHistoryLoading = true;
    });
    final history = await _currencyService.fetchHistoricalRates(_fromCurrency, _toCurrency);
    setState(() {
      _historyRates = history;
      _isHistoryLoading = false;
    });
  }

  void _convertCurrency() {
    if (_rates.isEmpty) return;
    double amount = double.tryParse(_amountController.text) ?? 0.0;
    double fromRate = (_rates[_fromCurrency] as num).toDouble();
    double toRate = (_rates[_toCurrency] as num).toDouble();
    setState(() {
      _result = (amount / fromRate) * toRate;
    });
    if (amount > 0) {
      final transaction = ConversionTransaction(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        date: DateTime.now(),
        fromCurrency: _fromCurrency,
        toCurrency: _toCurrency,
        fromAmount: amount,
        toAmount: _result,
        rate: toRate / fromRate,
      );
      _historyService.saveTransaction(transaction);
      _prefsService.saveLastUsedPair(_fromCurrency, _toCurrency);
    }
  }

  void _checkAlerts() {
    for (var alert in _activeAlerts) {
      if (_rates.containsKey(alert.fromCurrency) && _rates.containsKey(alert.toCurrency)) {
        double fromRate = (_rates[alert.fromCurrency] as num).toDouble();
        double toRate = (_rates[alert.toCurrency] as num).toDouble();
        double currentRate = toRate / fromRate;
        bool triggered = false;
        if (alert.isAbove && currentRate >= alert.targetRate) triggered = true;
        if (!alert.isAbove && currentRate <= alert.targetRate) triggered = true;
        if (triggered) {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  'ALERT: ${alert.fromCurrency} to ${alert.toCurrency} reached ${currentRate.toStringAsFixed(2)}!',
                  style: const TextStyle(color: Colors.black),
                ),
                backgroundColor: Theme.of(context).primaryColor,
                duration: const Duration(seconds: 5),
                action: SnackBarAction(label: 'DISMISS', textColor: Colors.black, onPressed: () {}),
              ),
            );
          }
          _prefsService.getNotificationsEnabled().then((enabled) {
            if (enabled) {
              _notificationService.showNotification(
                'Rate Alert Triggered!',
                '${alert.fromCurrency} to ${alert.toCurrency} is now ${currentRate.toStringAsFixed(2)}',
              );
            }
          });
        }
      }
    }
  }

  void _swapCurrencies() {
    setState(() {
      final temp = _fromCurrency;
      _fromCurrency = _toCurrency;
      _toCurrency = temp;
      _convertCurrency();
      _fetchHistory();
      _prefsService.saveLastUsedPair(_fromCurrency, _toCurrency);
    });
  }

  void _showCurrencySearch(bool isFrom) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => CurrencySelector(
        currencies: _rates.keys.toList(),
        onSelect: (currency) {
          setState(() {
            if (isFrom) {
              _fromCurrency = currency;
            } else {
              _toCurrency = currency;
            }
            _convertCurrency();
            _fetchHistory();
            _prefsService.saveLastUsedPair(_fromCurrency, _toCurrency);
          });
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).appBarTheme.backgroundColor,
        leading: Builder(
          builder: (context) => Showcase(
            key: _menuKey,
            title: 'Menu',
            description: 'Access history, news, alerts, and settings here.',
            child: IconButton(
              icon: Icon(
                Icons.currency_exchange,
                color: Theme.of(context).colorScheme.primary,
                size: 28,
              ),
              onPressed: () {
                Scaffold.of(context).openDrawer();
              },
            ),
          ),
        ),
        title: const Text('CoinVert'),
        centerTitle: false,
        actions: const [
          LogoutButton(),
        ],
      ),
      drawer: Drawer(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            DrawerHeader(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    Theme.of(context).appBarTheme.backgroundColor!,
                    Theme.of(context).colorScheme.primary.withOpacity(0.3),
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  CircleAvatar(
                    radius: 32,
                    backgroundColor: Colors.white,
                    backgroundImage: _userImage != null ? MemoryImage(base64Decode(_userImage!)) : null,
                    child: _userImage == null
                        ? Icon(Icons.account_circle, size: 64, color: Theme.of(context).colorScheme.primary)
                        : null,
                  ),
                  const SizedBox(height: 10),
                  Text(
                    _userName,
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.primary,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    _userEmail,
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.9),
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
            ),
            ListTile(
              leading: const Icon(Icons.history),
              title: const Text('Transaction History'),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const HistoryScreen()),
                );
              },
            ),
            ListTile(
              leading: const Icon(Icons.newspaper),
              title: const Text('Market News'),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const NewsScreen()),
                );
              },
            ),
            ListTile(
              leading: const Icon(Icons.notifications_active_outlined),
              title: const Text('Rate Alerts'),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => AlertsScreen(
                      activeAlerts: _activeAlerts,
                      availableCurrencies: _rates.keys.toList(),
                      onAddAlert: (alert) {
                        setState(() {
                          _activeAlerts.add(alert);
                        });
                        _checkAlerts();
                      },
                      onRemoveAlert: (id) {
                        setState(() {
                          _activeAlerts.removeWhere((a) => a.id == id);
                        });
                      },
                    ),
                  ),
                );
              },
            ),
            ListTile(
              leading: const Icon(Icons.send_to_mobile),
              title: const Text('Money Transfer'),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => MoneyTransferScreen(
                      availableCurrencies: _rates.keys.toList(),
                    ),
                  ),
                );
              },
            ),
            const Divider(),
            ListTile(
              leading: const Icon(Icons.person),
              title: const Text('Profile'),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const ProfileScreen()),
                ).then((_) {
                  _loadUserInfo();
                  setState(() {});
                });
              },
            ),
            ListTile(
              leading: const Icon(Icons.settings),
              title: const Text('Settings'),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => SettingsScreen(
                      availableCurrencies: _rates.keys.toList(),
                      onDefaultCurrencyChanged: (currency) {},
                    ),
                  ),
                );
              },
            ),
            if (_userRole == 'admin' || _userRole == 'administration') ...[
              const Divider(),
              ListTile(
                leading: Icon(Icons.admin_panel_settings, color: Theme.of(context).primaryColor),
                title: Text('Admin Portal', style: TextStyle(color: Theme.of(context).primaryColor, fontWeight: FontWeight.bold)),
                subtitle: const Text('Administrative access'),
                onTap: () {
                  Navigator.pop(context);
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => const LoginScreen()),
                  );
                },
              ),
            ],
            const Divider(),
          ],
        ),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _errorMessage.isNotEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(_errorMessage, style: const TextStyle(color: Colors.red)),
                      const SizedBox(height: 10),
                      ElevatedButton(
                        onPressed: _fetchRates,
                        child: const Text('Retry'),
                      )
                    ],
                  ),
                )
              : Center(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(20.0),
                    child: Column(
                      children: [
                        // BANK BALANCE CARD
            Card(
  color: Theme.of(context).colorScheme.primaryContainer,
  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
  child: Padding(
    padding: const EdgeInsets.all(16.0),
    child: Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        const Text(
          'Bank Balance',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Colors.black, // <-- set to black
          ),
        ),
        Text(
          '${_currencyService.getCurrencySymbol(_bankCurrency)}${_bankBalance.toStringAsFixed(2)}',
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Colors.black, // <-- set to black
          ),
        ),
      ],
    ),
  ),
),
const SizedBox(height: 20),

                        // CONVERT CARD
                        Card(
                          elevation: 5,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(15),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.all(20.0),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Text(
                                  'Convert Currency',
                                  style: TextStyle(
                                    fontSize: 24,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(height: 20),
                                Showcase(
                                  key: _amountKey,
                                  title: 'Amount',
                                  description: 'Enter the amount you want to convert.',
                                  child: TextField(
                                    controller: _amountController,
                                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                                    decoration: InputDecoration(
                                      labelText: 'Amount',
                                      border: const OutlineInputBorder(),
                                      prefixIcon: const Icon(Icons.monetization_on_outlined),
                                      prefixText: _currencyService.getCurrencySymbol(_fromCurrency) + ' ',
                                    ),
                                    onChanged: (value) => _convertCurrency(),
                                  ),
                                ),
                                const SizedBox(height: 20),
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Expanded(
                                      child: Showcase(
                                        key: _currencyKey,
                                        title: 'Currency Selection',
                                        description: 'Tap to change the source or target currency.',
                                        child: _buildCurrencySelector(
                                          context,
                                          _fromCurrency,
                                          true,
                                        ),
                                      ),
                                    ),
                                    IconButton(
                                      icon: const Icon(Icons.swap_horiz, size: 30),
                                      onPressed: _swapCurrencies,
                                      color: Theme.of(context).primaryColor,
                                    ),
                                    Expanded(
                                      child: _buildCurrencySelector(
                                        context,
                                        _toCurrency,
                                        false,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 20),
                                Container(
                                  padding: const EdgeInsets.all(15),
                                  decoration: BoxDecoration(
                                    color: Theme.of(context).colorScheme.surface,
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: Column(
                                    children: [
                                      Text(
                                        'Converted Amount',
                                        style: TextStyle(
                                          fontSize: 16,
                                          color: Theme.of(context).colorScheme.onSurface,
                                        ),
                                      ),
                                      const SizedBox(height: 5),
                                      Text(
                                        '${_currencyService.getCurrencySymbol(_toCurrency)}${_result.toStringAsFixed(2)}',
                                        style: TextStyle(
                                          fontSize: 32,
                                          fontWeight: FontWeight.bold,
                                          color: Theme.of(context).colorScheme.primary,
                                        ),
                                      ),
                                      Text(
                                        '1 $_fromCurrency = ${((_rates[_toCurrency] as num) / (_rates[_fromCurrency] as num)).toStringAsFixed(4)} $_toCurrency',
                                        style: TextStyle(
                                          fontSize: 12,
                                          color: Theme.of(context).colorScheme.onSurface.withOpacity(0.7),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(height: 30),
                                _isHistoryLoading
                                    ? const Center(child: CircularProgressIndicator())
                                    : HistoryChart(
                                        history: _historyRates,
                                        fromCurrency: _fromCurrency,
                                        toCurrency: _toCurrency,
                                      ),
                                if (!_isHistoryLoading)
                                  TrendAnalysisWidget(
                                    history: _historyRates,
                                    fromCurrency: _fromCurrency,
                                    toCurrency: _toCurrency,
                                  ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
    );
  }

  Widget _buildCurrencySelector(BuildContext context, String currency, bool isFrom) {
  return InkWell(
    onTap: () => _showCurrencySearch(isFrom),
    borderRadius: BorderRadius.circular(8),
    child: Container(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 12),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            currency,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          const Icon(Icons.arrow_drop_down),
        ],
      ),
    ),
  );
}
}