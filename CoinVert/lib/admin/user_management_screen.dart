import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'admin_drawer.dart';
import '../firebase_service.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'user_details_screen.dart';

class UserManagementScreen extends StatefulWidget {
  const UserManagementScreen({super.key});

  @override
  State<UserManagementScreen> createState() => _UserManagementScreenState();
}

class _UserManagementScreenState extends State<UserManagementScreen> {
  List<Map<String, dynamic>> _users = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadUsers();
  }

  Future<void> _loadUsers() async {
    try {
      final firebaseService = FirebaseService();
      final usersData = await firebaseService.getAllDocuments('users');
      
      setState(() {
        _users = usersData
            .where((data) => data['role'] != 'admin' && data['role'] != 'administration')
            .map((data) {
          // Handle Timestamp or String dates
          DateTime registeredDate = DateTime.now();
          if (data['createdAt'] != null) {
            if (data['createdAt'] is Timestamp) {
              registeredDate = (data['createdAt'] as Timestamp).toDate();
            } else if (data['createdAt'] is String) {
              registeredDate = DateTime.tryParse(data['createdAt']) ?? DateTime.now();
            }
          }

          return {
            'id': data['id'],
            'name': data['name'] ?? 'Unknown',
            'email': data['email'] ?? 'No Email',
            'iban': data['iban'] ?? 'N/A',
            'registeredDate': registeredDate,
            'lastLogin': DateTime.now(), // Placeholder as we don't track login time yet
            'transactionCount': 0, // Placeholder
            'status': data['status'] ?? 'Active',
          };
        }).toList();
        
        _isLoading = false;
      });
    } catch (e) {
      print('Error loading users: $e');
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('User Management'),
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
      drawer: const AdminDrawer(currentPage: 'users'),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _users.isEmpty
              ? const Center(child: Text('No users found'))
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: _users.length,
                  itemBuilder: (context, index) {
                    final user = _users[index];
                    return Card(
                      margin: const EdgeInsets.only(bottom: 12),
                      elevation: 2,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: ExpansionTile(
                        leading: CircleAvatar(
                          backgroundColor: Theme.of(context).primaryColor.withOpacity(0.2),
                          child: Text(
                            user['name'][0].toUpperCase(),
                            style: TextStyle(
                              color: Theme.of(context).primaryColor,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        title: Text(
                          user['name'],
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        subtitle: Text(user['email']),
                        trailing: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: Colors.green.shade100,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            user['status'],
                            style: const TextStyle(
                              color: Colors.green,
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        children: [
                          Padding(
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                _buildDetailRow('IBAN', user['iban']),
                                const Divider(height: 20),
                                _buildDetailRow(
                                  'Registered',
                                  DateFormat('MMM d, yyyy').format(user['registeredDate']),
                                ),
                                const Divider(height: 20),
                                _buildDetailRow(
                                  'Last Login',
                                  DateFormat('MMM d, yyyy h:mm a').format(user['lastLogin']),
                                ),
                                const Divider(height: 20),
                                _buildDetailRow(
                                  'Total Transactions',
                                  user['transactionCount'].toString(),
                                ),
                                const SizedBox(height: 15),
                                Row(
                                  children: [
                                    Expanded(
                                      child: OutlinedButton.icon(
                                        onPressed: () async {
                                          await Navigator.push(
                                            context,
                                            MaterialPageRoute(
                                              builder: (context) => UserDetailsScreen(user: user),
                                            ),
                                          );
                                          _loadUsers(); // Refresh list on return
                                        },
                                        icon: const Icon(Icons.visibility),
                                        label: const Text('View Details'),
                                      ),
                                    ),
                                    const SizedBox(width: 10),
                                    Expanded(
                                      child: OutlinedButton.icon(
                                        onPressed: () {
                                          _showManageUserDialog(user);
                                        },
                                        icon: const Icon(Icons.edit),
                                        label: const Text('Manage'),
                                        style: OutlinedButton.styleFrom(
                                          foregroundColor: Theme.of(context).primaryColor,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: const TextStyle(
            color: Colors.grey,
            fontSize: 14,
          ),
        ),
        Text(
          value,
          style: const TextStyle(
            fontWeight: FontWeight.w600,
            fontSize: 14,
          ),
        ),
      ],
    );
  }

  void _showManageUserDialog(Map<String, dynamic> user) {
    String currentStatus = user['status'] ?? 'Active';
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Manage ${user['name']}'),
        content: StatefulBuilder(
          builder: (context, setState) {
            return Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                RadioListTile<String>(
                  title: const Text('Active'),
                  value: 'Active',
                  groupValue: currentStatus,
                  onChanged: (value) {
                    setState(() => currentStatus = value!);
                  },
                ),
                RadioListTile<String>(
                  title: const Text('Suspended'),
                  value: 'Suspended',
                  groupValue: currentStatus,
                  onChanged: (value) {
                    setState(() => currentStatus = value!);
                  },
                ),
                RadioListTile<String>(
                  title: const Text('Blocked'),
                  value: 'Blocked',
                  groupValue: currentStatus,
                  onChanged: (value) {
                    setState(() => currentStatus = value!);
                  },
                ),
              ],
            );
          },
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              try {
                final firebaseService = FirebaseService();
                if (user['id'] != null) {
                  await firebaseService.updateDocument('users', user['id'], {'status': currentStatus});
                  if (mounted) {
                    Navigator.pop(context);
                    _loadUsers(); // Refresh the list
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('User status updated to $currentStatus')),
                    );
                  }
                }
              } catch (e) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Error updating status: $e')),
                );
              }
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }
}
