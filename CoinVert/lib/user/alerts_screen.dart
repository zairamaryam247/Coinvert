import 'package:flutter/material.dart';
import '../rate_alert_model.dart';
import 'logout_button.dart';

class AlertsScreen extends StatefulWidget {
  final List<RateAlert> activeAlerts;
  final Function(RateAlert) onAddAlert;
  final Function(String) onRemoveAlert;
  final List<String> availableCurrencies;

  const AlertsScreen({
    super.key,
    required this.activeAlerts,
    required this.onAddAlert,
    required this.onRemoveAlert,
    required this.availableCurrencies,
  });

  @override
  State<AlertsScreen> createState() => _AlertsScreenState();
}

class _AlertsScreenState extends State<AlertsScreen> {
  void _showAddAlertBottomSheet() {
    String fromCurrency = widget.availableCurrencies.contains('USD') ? 'USD' : widget.availableCurrencies.first;
    String toCurrency = widget.availableCurrencies.contains('PKR') ? 'PKR' : widget.availableCurrencies.last;
    final TextEditingController rateController = TextEditingController();
    bool isAbove = true;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom,
            left: 20,
            right: 20,
            top: 20,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Set Rate Alert',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: Theme.of(context).primaryColor,
                    ),
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      value: fromCurrency,
                      items: widget.availableCurrencies.map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(),
                      onChanged: (val) => setState(() => fromCurrency = val!),
                      decoration: const InputDecoration(labelText: 'From', border: OutlineInputBorder()),
                    ),
                  ),
                  const SizedBox(width: 10),
                  const Icon(Icons.arrow_forward),
                  const SizedBox(width: 10),
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      value: toCurrency,
                      items: widget.availableCurrencies.map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(),
                      onChanged: (val) => setState(() => toCurrency = val!),
                      decoration: const InputDecoration(labelText: 'To', border: OutlineInputBorder()),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 15),
              TextField(
                controller: rateController,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                decoration: const InputDecoration(
                  labelText: 'Target Rate',
                  hintText: 'e.g. 280.5',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.trending_up),
                ),
              ),
              const SizedBox(height: 15),
              Row(
                children: [
                  const Text('Alert when rate is:'),
                  const SizedBox(width: 15),
                  ChoiceChip(
                    label: const Text('Above'),
                    selected: isAbove,
                    onSelected: (val) => setState(() => isAbove = true),
                    selectedColor: Theme.of(context).primaryColor,
                    labelStyle: TextStyle(color: isAbove ? Colors.black : Colors.white),
                  ),
                  const SizedBox(width: 10),
                  ChoiceChip(
                    label: const Text('Below'),
                    selected: !isAbove,
                    onSelected: (val) => setState(() => isAbove = false),
                    selectedColor: Theme.of(context).primaryColor,
                    labelStyle: TextStyle(color: !isAbove ? Colors.black : Colors.white),
                  ),
                ],
              ),
              const SizedBox(height: 25),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    final rate = double.tryParse(rateController.text);
                    if (rate != null) {
                      final alert = RateAlert(
                        id: DateTime.now().millisecondsSinceEpoch.toString(),
                        fromCurrency: fromCurrency,
                        toCurrency: toCurrency,
                        targetRate: rate,
                        isAbove: isAbove,
                      );
                      widget.onAddAlert(alert);
                      Navigator.pop(context);
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 15),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                  child: const Text('Set Alert', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                ),
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Rate Alerts'),
        actions: const [
          LogoutButton(),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _showAddAlertBottomSheet,
        backgroundColor: Theme.of(context).primaryColor,
        child: const Icon(Icons.add, color: Colors.black),
      ),
      body: widget.activeAlerts.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.notifications_off_outlined, size: 80, color: Colors.grey[700]),
                  const SizedBox(height: 20),
                  Text(
                    'No active alerts',
                    style: TextStyle(color: Colors.grey[500], fontSize: 18),
                  ),
                ],
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(10),
              itemCount: widget.activeAlerts.length,
              itemBuilder: (context, index) {
                final alert = widget.activeAlerts[index];
                return Card(
                  margin: const EdgeInsets.only(bottom: 10),
                  color: Theme.of(context).colorScheme.surface,
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: Theme.of(context).colorScheme.primaryContainer,
                      child: Icon(
                        alert.isAbove ? Icons.trending_up : Icons.trending_down,
                        color: Theme.of(context).colorScheme.primary,
                      ),
                    ),
                    title: Text(
                      '${alert.fromCurrency} \u2192 ${alert.toCurrency}',
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    subtitle: Text(
                      'Alert when ${alert.isAbove ? "above" : "below"} ${alert.targetRate}',
                    ),
                    trailing: IconButton(
                      icon: const Icon(Icons.delete_outline, color: Colors.red),
                      onPressed: () => widget.onRemoveAlert(alert.id),
                    ),
                  ),
                );
              },
            ),
    );
  }
}
