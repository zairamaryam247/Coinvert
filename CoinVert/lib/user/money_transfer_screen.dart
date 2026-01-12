import 'package:flutter/material.dart';
import '../transfer_model.dart';
import '../transfer_service.dart';
import '../currency_service.dart';
import 'logout_button.dart';
import 'receipt_screen.dart';

class MoneyTransferScreen extends StatefulWidget {
  final List<String> availableCurrencies;

  const MoneyTransferScreen({
    super.key,
    required this.availableCurrencies,
  });

  @override
  State<MoneyTransferScreen> createState() => _MoneyTransferScreenState();
}

class _MoneyTransferScreenState extends State<MoneyTransferScreen> {
  final _formKey = GlobalKey<FormState>();
  final TransferService _transferService = TransferService();
  final CurrencyService _currencyService = CurrencyService();
  
  final TextEditingController _recipientNameController = TextEditingController();
  final TextEditingController _accountNumberController = TextEditingController();
  final TextEditingController _amountController = TextEditingController();
  
  String _fromCurrency = 'USD';
  String _toCurrency = 'PKR';
  bool _isLoading = false;
  List<TransferTransaction> _recentTransfers = [];
  double _estimatedRate = 0.0;
  bool _isRateLoading = false;

  @override
  void initState() {
    super.initState();
    if (widget.availableCurrencies.isNotEmpty) {
      _fromCurrency = widget.availableCurrencies.contains('USD') ? 'USD' : widget.availableCurrencies.first;
      _toCurrency = widget.availableCurrencies.contains('PKR') ? 'PKR' : widget.availableCurrencies.last;
    }
    _loadRecentTransfers();
    _fetchRate();
  }

  Future<void> _loadRecentTransfers() async {
    final transfers = await _transferService.getTransfers();
    setState(() {
      _recentTransfers = transfers;
    });
  }

  Future<void> _fetchRate() async {
    setState(() => _isRateLoading = true);
    try {
      final rates = await _currencyService.fetchRates();
      if (rates.containsKey(_fromCurrency) && rates.containsKey(_toCurrency)) {
        double fromRate = (rates[_fromCurrency] as num).toDouble();
        double toRate = (rates[_toCurrency] as num).toDouble();
        setState(() {
          _estimatedRate = toRate / fromRate;
        });
      }
    } catch (e) {
      debugPrint('Error fetching rate: $e');
    } finally {
      setState(() => _isRateLoading = false);
    }
  }

  void _handleTransfer() async {
    if (_formKey.currentState!.validate()) {
      setState(() => _isLoading = true);
      
      // Simulate network delay
      await Future.delayed(const Duration(seconds: 2));

      final double amount = double.parse(_amountController.text);
      final double convertedAmount = amount * _estimatedRate;

      final transaction = TransferTransaction(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        recipientName: _recipientNameController.text,
        accountNumber: _accountNumberController.text,
        amount: amount,
        fromCurrency: _fromCurrency,
        toCurrency: _toCurrency,
        date: DateTime.now(),
        convertedAmount: convertedAmount,
        rate: _estimatedRate,
      );

      await _transferService.saveTransfer(transaction);

      if (mounted) {
        setState(() => _isLoading = false);
        // Navigate to Receipt Screen
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (context) => ReceiptScreen(transaction: transaction),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Money Transfer'),
        actions: const [
          LogoutButton(),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Transfer Card
              Card(
                elevation: 4,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    children: [
                      Text(
                        'Send Money',
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: Theme.of(context).primaryColor,
                        ),
                      ),
                      const SizedBox(height: 20),
                      TextFormField(
                        controller: _recipientNameController,
                        decoration: const InputDecoration(
                          labelText: 'Recipient Name',
                          prefixIcon: Icon(Icons.person),
                          border: OutlineInputBorder(),
                        ),
                        validator: (value) => value!.isEmpty ? 'Required' : null,
                      ),
                      const SizedBox(height: 15),
                      TextFormField(
                        controller: _accountNumberController,
                        decoration: const InputDecoration(
                          labelText: 'IBAN / Account Number',
                          prefixIcon: Icon(Icons.account_balance),
                          border: OutlineInputBorder(),
                        ),
                        validator: (value) => value!.isEmpty ? 'Required' : null,
                      ),
                      const SizedBox(height: 15),
                      Row(
                        children: [
                          Expanded(
                            flex: 2,
                            child: TextFormField(
                              controller: _amountController,
                              keyboardType: const TextInputType.numberWithOptions(decimal: true),
                              decoration: const InputDecoration(
                                labelText: 'Amount',
                                prefixIcon: Icon(Icons.attach_money),
                                border: OutlineInputBorder(),
                              ),
                              validator: (value) {
                                if (value == null || value.isEmpty) return 'Required';
                                if (double.tryParse(value) == null) return 'Invalid';
                                return null;
                              },
                              onChanged: (val) => setState(() {}),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 15),
                      Row(
                        children: [
                          Expanded(
                            child: DropdownButtonFormField<String>(
                              value: _fromCurrency,
                              items: widget.availableCurrencies.map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(),
                              onChanged: (val) {
                                setState(() => _fromCurrency = val!);
                                _fetchRate();
                              },
                              decoration: const InputDecoration(labelText: 'From', border: OutlineInputBorder()),
                            ),
                          ),
                          const SizedBox(width: 10),
                          const Icon(Icons.arrow_forward),
                          const SizedBox(width: 10),
                          Expanded(
                            child: DropdownButtonFormField<String>(
                              value: _toCurrency,
                              items: widget.availableCurrencies.map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(),
                              onChanged: (val) {
                                setState(() => _toCurrency = val!);
                                _fetchRate();
                              },
                              decoration: const InputDecoration(labelText: 'To', border: OutlineInputBorder()),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),
                      if (_isRateLoading)
                        const LinearProgressIndicator()
                      else
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: Theme.of(context).colorScheme.surfaceContainerHighest,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text('Exchange Rate:'),
                              Text(
                                '1 $_fromCurrency = ${_estimatedRate.toStringAsFixed(4)} $_toCurrency',
                                style: const TextStyle(fontWeight: FontWeight.bold),
                              ),
                            ],
                          ),
                        ),
                      const SizedBox(height: 20),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: _isLoading ? null : _handleTransfer,
                          style: ElevatedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 15),
                            backgroundColor: Theme.of(context).primaryColor,
                            foregroundColor: Colors.black,
                          ),
                          child: _isLoading
                              ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2))
                              : const Text('Transfer Now', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 30),
              Text(
                'Recent Transfers',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 10),
              _recentTransfers.isEmpty
                  ? const Center(child: Text('No recent transfers', style: TextStyle(color: Colors.grey)))
                  : ListView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: _recentTransfers.length,
                      itemBuilder: (context, index) {
                        final transfer = _recentTransfers[index];
                        return Card(
                          child: ListTile(
                            leading: CircleAvatar(
                              backgroundColor: Theme.of(context).colorScheme.primaryContainer,
                              child: Text(transfer.recipientName[0].toUpperCase()),
                            ),
                            title: Text(transfer.recipientName),
                            subtitle: Text('${transfer.amount} ${transfer.fromCurrency}'),
                            trailing: Text(
                              '${transfer.convertedAmount.toStringAsFixed(2)} ${transfer.toCurrency}',
                              style: const TextStyle(fontWeight: FontWeight.bold),
                            ),
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => ReceiptScreen(transaction: transfer),
                                ),
                              );
                            },
                          ),
                        );
                      },
                    ),
            ],
          ),
        ),
      ),
    );
  }
}
