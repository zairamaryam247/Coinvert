import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../firebase_service.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class UserDetailsScreen extends StatefulWidget {
  final Map<String, dynamic> user;

  const UserDetailsScreen({super.key, required this.user});

  @override
  State<UserDetailsScreen> createState() => _UserDetailsScreenState();
}

class _UserDetailsScreenState extends State<UserDetailsScreen> {
  List<Map<String, dynamic>> _transactions = [];
  bool _isLoadingTransactions = true;
  late String _currentStatus;

  @override
  void initState() {
    super.initState();
    _currentStatus = widget.user['status'] ?? 'Active';
    _loadTransactions();
  }

  Future<void> _loadTransactions() async {
    try {
      final firebaseService = FirebaseService();
      // Assuming 'id' is available in the user map passed from the list
      // If not, we might need to ensure it's passed or handle it.
      // In user_management_screen.dart, we are mapping data, need to ensure 'id' is included.
      if (widget.user['id'] != null) {
        final transactions = await firebaseService.getUserTransactions(widget.user['id']);
        if (mounted) {
          setState(() {
            _transactions = transactions;
            _isLoadingTransactions = false;
          });
        }
      } else {
        if (mounted) {
          setState(() {
            _isLoadingTransactions = false;
          });
        }
      }
    } catch (e) {
      print('Error loading transactions: $e');
      if (mounted) {
        setState(() {
          _isLoadingTransactions = false;
        });
      }
    }
  }

  Future<void> _updateStatus(String newStatus) async {
    try {
      final firebaseService = FirebaseService();
      if (widget.user['id'] != null) {
        await firebaseService.updateDocument('users', widget.user['id'], {'status': newStatus});
        if (mounted) {
          setState(() {
            _currentStatus = newStatus;
          });
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('User status updated to $newStatus')),
          );
        }
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error updating status: $e')),
      );
    }
  }

  void _showManageDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Manage User Status'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              title: const Text('Active'),
              leading: Radio<String>(
                value: 'Active',
                groupValue: _currentStatus,
                onChanged: (value) {
                  Navigator.pop(context);
                  _updateStatus(value!);
                },
              ),
            ),
            ListTile(
              title: const Text('Suspended'),
              leading: Radio<String>(
                value: 'Suspended',
                groupValue: _currentStatus,
                onChanged: (value) {
                  Navigator.pop(context);
                  _updateStatus(value!);
                },
              ),
            ),
            ListTile(
              title: const Text('Blocked'),
              leading: Radio<String>(
                value: 'Blocked',
                groupValue: _currentStatus,
                onChanged: (value) {
                  Navigator.pop(context);
                  _updateStatus(value!);
                },
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.user['name'] ?? 'User Details'),
        backgroundColor: Theme.of(context).primaryColor,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.edit),
            onPressed: _showManageDialog,
            tooltip: 'Manage User',
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // User Header Card
            Card(
              elevation: 3,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 30,
                      backgroundColor: Theme.of(context).primaryColor.withOpacity(0.2),
                      child: Text(
                        (widget.user['name'] ?? 'U')[0].toUpperCase(),
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: Theme.of(context).primaryColor,
                        ),
                      ),
                    ),
                    const SizedBox(width: 20),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            widget.user['name'] ?? 'Unknown',
                            style: const TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 5),
                          Text(
                            widget.user['email'] ?? 'No Email',
                            style: TextStyle(
                              fontSize: 14,
                              color: Colors.grey[600],
                            ),
                          ),
                          const SizedBox(height: 10),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                            decoration: BoxDecoration(
                              color: _getStatusColor(_currentStatus).withOpacity(0.1),
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(color: _getStatusColor(_currentStatus)),
                            ),
                            child: Text(
                              _currentStatus,
                              style: TextStyle(
                                color: _getStatusColor(_currentStatus),
                                fontWeight: FontWeight.bold,
                                fontSize: 12,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),

            // Details Section
            const Text(
              'Information',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            Card(
              elevation: 2,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    _buildInfoRow(Icons.account_balance, 'IBAN', widget.user['iban'] ?? 'N/A'),
                    const Divider(),
                    _buildInfoRow(
                      Icons.calendar_today,
                      'Registered',
                      widget.user['registeredDate'] is DateTime
                          ? DateFormat('MMM d, yyyy').format(widget.user['registeredDate'])
                          : 'Unknown',
                    ),
                    const Divider(),
                    _buildInfoRow(
                      Icons.login,
                      'Last Login',
                      widget.user['lastLogin'] is DateTime
                          ? DateFormat('MMM d, yyyy h:mm a').format(widget.user['lastLogin'])
                          : 'Unknown',
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),

            // Transactions Section
            const Text(
              'Recent Transactions',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            _isLoadingTransactions
                ? const Center(child: CircularProgressIndicator())
                : _transactions.isEmpty
                    ? const Card(
                        child: Padding(
                          padding: EdgeInsets.all(20),
                          child: Center(child: Text('No transactions found')),
                        ),
                      )
                    : ListView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: _transactions.length,
                        itemBuilder: (context, index) {
                          final tx = _transactions[index];
                          final isDeposit = tx['type'] == 'deposit';
                          return Card(
                            margin: const EdgeInsets.only(bottom: 10),
                            child: ListTile(
                              leading: CircleAvatar(
                                backgroundColor: isDeposit ? Colors.green.withOpacity(0.1) : Colors.red.withOpacity(0.1),
                                child: Icon(
                                  isDeposit ? Icons.arrow_downward : Icons.arrow_upward,
                                  color: isDeposit ? Colors.green : Colors.red,
                                ),
                              ),
                              title: Text(
                                tx['type']?.toString().toUpperCase() ?? 'TRANSACTION',
                                style: const TextStyle(fontWeight: FontWeight.bold),
                              ),
                              subtitle: Text(
                                tx['createdAt'] != null
                                    ? DateFormat('MMM d, yyyy').format((tx['createdAt'] as Timestamp).toDate())
                                    : 'Unknown Date',
                              ),
                              trailing: Text(
                                '${isDeposit ? '+' : '-'}\$${tx['amount'] ?? 0}',
                                style: TextStyle(
                                  color: isDeposit ? Colors.green : Colors.red,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16,
                                ),
                              ),
                            ),
                          );
                        },
                      ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Icon(icon, size: 20, color: Colors.grey),
          const SizedBox(width: 15),
          Text(
            label,
            style: const TextStyle(
              fontSize: 14,
              color: Colors.grey,
            ),
          ),
          const Spacer(),
          Text(
            value,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'active':
        return Colors.green;
      case 'suspended':
        return Colors.orange;
      case 'blocked':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }
}
