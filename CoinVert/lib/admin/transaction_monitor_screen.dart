import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../firebase_service.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'admin_drawer.dart';

class TransactionMonitorScreen extends StatefulWidget {
  const TransactionMonitorScreen({super.key});

  @override
  State<TransactionMonitorScreen> createState() => _TransactionMonitorScreenState();
}

class _TransactionMonitorScreenState extends State<TransactionMonitorScreen> {

  
  List<dynamic> _allTransactions = [];
  bool _isLoading = true;
  String _filterType = 'All';

  @override
  void initState() {
    super.initState();
    _loadTransactions();
  }

  Future<void> _loadTransactions() async {
    setState(() => _isLoading = true);
    
    try {
      final firebaseService = FirebaseService();
      final transactionsData = await firebaseService.getAllDocuments('transactions');
      final transfersData = await firebaseService.getAllDocuments('transfers');
      
      setState(() {
        _allTransactions = [
          ...transactionsData.map((t) => {'type': 'Conversion', 'data': t}),
          ...transfersData.map((t) => {'type': 'Transfer', 'data': t}),
        ];
        
        // Sort by date
        _allTransactions.sort((a, b) {
          DateTime dateA = DateTime.now();
          DateTime dateB = DateTime.now();
          
          if (a['data']['createdAt'] != null) {
            dateA = (a['data']['createdAt'] as Timestamp).toDate();
          }
          if (b['data']['createdAt'] != null) {
            dateB = (b['data']['createdAt'] as Timestamp).toDate();
          }
          
          return dateB.compareTo(dateA);
        });
        
        _isLoading = false;
      });
    } catch (e) {
      print('Error loading transactions: $e');
      setState(() => _isLoading = false);
    }
  }

  List<dynamic> get _filteredTransactions {
    if (_filterType == 'All') return _allTransactions;
    return _allTransactions.where((t) => t['type'] == _filterType).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Transaction Monitor'),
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
      drawer: const AdminDrawer(currentPage: 'transactions'),
      body: Column(
        children: [
          // Filter Chips
          Container(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                const Text('Filter: ', style: TextStyle(fontWeight: FontWeight.bold)),
                const SizedBox(width: 10),
                ChoiceChip(
                  label: const Text('All'),
                  selected: _filterType == 'All',
                  onSelected: (selected) {
                    if (selected) setState(() => _filterType = 'All');
                  },
                  selectedColor: Theme.of(context).primaryColor,
                  backgroundColor: Theme.of(context).colorScheme.surface,
                  labelStyle: TextStyle(
                    color: _filterType == 'All' ? Colors.white : Theme.of(context).colorScheme.onSurface,
                    fontWeight: _filterType == 'All' ? FontWeight.bold : FontWeight.normal,
                  ),
                ),
                const SizedBox(width: 8),
                ChoiceChip(
                  label: const Text('Conversions'),
                  selected: _filterType == 'Conversion',
                  onSelected: (selected) {
                    if (selected) setState(() => _filterType = 'Conversion');
                  },
                  selectedColor: Theme.of(context).primaryColor,
                  backgroundColor: Theme.of(context).colorScheme.surface,
                  labelStyle: TextStyle(
                    color: _filterType == 'Conversion' ? Colors.white : Theme.of(context).colorScheme.onSurface,
                    fontWeight: _filterType == 'Conversion' ? FontWeight.bold : FontWeight.normal,
                  ),
                ),
                const SizedBox(width: 8),
                ChoiceChip(
                  label: const Text('Transfers'),
                  selected: _filterType == 'Transfer',
                  onSelected: (selected) {
                    if (selected) setState(() => _filterType = 'Transfer');
                  },
                  selectedColor: Theme.of(context).primaryColor,
                  backgroundColor: Theme.of(context).colorScheme.surface,
                  labelStyle: TextStyle(
                    color: _filterType == 'Transfer' ? Colors.white : Theme.of(context).colorScheme.onSurface,
                    fontWeight: _filterType == 'Transfer' ? FontWeight.bold : FontWeight.normal,
                  ),
                ),
              ],
            ),
          ),
          
          // Statistics
          Container(
            margin: const EdgeInsets.symmetric(horizontal: 16),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Theme.of(context).primaryColor.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildStatItem('Total', _allTransactions.length.toString()),
                _buildStatItem(
                  'Conversions',
                  _allTransactions.where((t) => t['type'] == 'Conversion').length.toString(),
                ),
                _buildStatItem(
                  'Transfers',
                  _allTransactions.where((t) => t['type'] == 'Transfer').length.toString(),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          
          // Transaction List
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _filteredTransactions.isEmpty
                    ? const Center(child: Text('No transactions found'))
                    : ListView.builder(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        itemCount: _filteredTransactions.length,
                        itemBuilder: (context, index) {
                          final transaction = _filteredTransactions[index];
                          return _buildTransactionCard(transaction);
                        },
                      ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatItem(String label, String value) {
    return Column(
      children: [
        Text(
          value,
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: Theme.of(context).primaryColor,
          ),
        ),
        Text(
          label,
          style: const TextStyle(
            fontSize: 12,
            color: Colors.grey,
          ),
        ),
      ],
    );
  }

  Widget _buildTransactionCard(Map<String, dynamic> transaction) {
    final type = transaction['type'];
    final data = transaction['data'];
    
    DateTime date = DateTime.now();
    if (data['createdAt'] != null) {
      date = (data['createdAt'] as Timestamp).toDate();
    }

    if (type == 'Conversion') {
      return Card(
        margin: const EdgeInsets.only(bottom: 12),
        child: ListTile(
          leading: CircleAvatar(
            backgroundColor: Colors.blue.shade100,
            child: const Icon(Icons.swap_horiz, color: Colors.blue),
          ),
          title: Text(
            '${(data['fromAmount'] ?? 0).toStringAsFixed(2)} ${data['fromCurrency'] ?? ''} → ${(data['toAmount'] ?? 0).toStringAsFixed(2)} ${data['toCurrency'] ?? ''}',
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
          subtitle: Text(DateFormat('MMM d, yyyy h:mm a').format(date)),
          trailing: Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: Colors.blue.shade50,
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Text(
              'Conversion',
              style: TextStyle(fontSize: 10, color: Colors.blue),
            ),
          ),
        ),
      );
    } else {
      return Card(
        margin: const EdgeInsets.only(bottom: 12),
        child: ListTile(
          leading: CircleAvatar(
            backgroundColor: Colors.green.shade100,
            child: const Icon(Icons.send, color: Colors.green),
          ),
          title: Text(
            '${(data['amount'] ?? 0).toStringAsFixed(2)} ${data['currency'] ?? ''} to ${data['recipientName'] ?? 'Unknown'}',
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
          subtitle: Text(DateFormat('MMM d, yyyy h:mm a').format(date)),
          trailing: Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: Colors.green.shade50,
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Text(
              'Transfer',
              style: TextStyle(fontSize: 10, color: Colors.green),
            ),
          ),
        ),
      );
    }
  }
}
