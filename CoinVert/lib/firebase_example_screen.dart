import 'package:flutter/material.dart';
import 'firebase_service.dart';

/// Example screen showing how to use Firebase Service
/// Yeh screen Firebase operations ko demonstrate karti hai
class FirebaseExampleScreen extends StatefulWidget {
  const FirebaseExampleScreen({super.key});

  @override
  State<FirebaseExampleScreen> createState() => _FirebaseExampleScreenState();
}

class _FirebaseExampleScreenState extends State<FirebaseExampleScreen> {
  final FirebaseService _firebaseService = FirebaseService();
  bool _isConnected = false;
  String _statusMessage = 'Checking connection...';

  @override
  void initState() {
    super.initState();
    _checkFirebaseConnection();
  }

  /// Firebase connection check karna
  Future<void> _checkFirebaseConnection() async {
    try {
      bool connected = await _firebaseService.checkConnection();
      setState(() {
        _isConnected = connected;
        _statusMessage = connected 
            ? '✅ Firebase connected successfully!' 
            : '❌ Firebase connection failed';
      });
    } catch (e) {
      setState(() {
        _isConnected = false;
        _statusMessage = '❌ Error: $e';
      });
    }
  }

  /// Example: Transaction save karna
  Future<void> _saveExampleTransaction() async {
    try {
      Map<String, dynamic> transaction = {
        'userId': 'user123',
        'fromCurrency': 'USD',
        'toCurrency': 'PKR',
        'amount': 100.0,
        'convertedAmount': 27800.0,
        'rate': 278.0,
        'timestamp': DateTime.now().toIso8601String(),
      };

      String docId = await _firebaseService.saveTransaction(transaction);
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('✅ Transaction saved with ID: $docId')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('❌ Error: $e')),
        );
      }
    }
  }

  /// Example: Transfer save karna
  Future<void> _saveExampleTransfer() async {
    try {
      Map<String, dynamic> transfer = {
        'userId': 'user123',
        'recipientName': 'John Doe',
        'recipientAccount': '1234567890',
        'amount': 5000.0,
        'currency': 'PKR',
        'status': 'pending',
        'timestamp': DateTime.now().toIso8601String(),
      };

      String docId = await _firebaseService.saveTransfer(transfer);
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('✅ Transfer saved with ID: $docId')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('❌ Error: $e')),
        );
      }
    }
  }

  /// Example: Data fetch karna
  Future<void> _fetchTransactions() async {
    try {
      List<Map<String, dynamic>> transactions = 
          await _firebaseService.getAllDocuments('transactions');
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('✅ Found ${transactions.length} transactions')),
        );
        
        // Print transactions in console
        print('📊 Transactions:');
        for (var transaction in transactions) {
          print(transaction);
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('❌ Error: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Firebase Example'),
        backgroundColor: Colors.cyan,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Connection Status Card
            Card(
              color: _isConnected ? Colors.green.shade50 : Colors.red.shade50,
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  children: [
                    Icon(
                      _isConnected ? Icons.check_circle : Icons.error,
                      color: _isConnected ? Colors.green : Colors.red,
                      size: 48,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      _statusMessage,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),
            
            // Test Buttons
            const Text(
              'Firebase Operations:',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            
            ElevatedButton.icon(
              onPressed: _isConnected ? _saveExampleTransaction : null,
              icon: const Icon(Icons.add),
              label: const Text('Save Example Transaction'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.cyan,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.all(16),
              ),
            ),
            const SizedBox(height: 12),
            
            ElevatedButton.icon(
              onPressed: _isConnected ? _saveExampleTransfer : null,
              icon: const Icon(Icons.send),
              label: const Text('Save Example Transfer'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blue,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.all(16),
              ),
            ),
            const SizedBox(height: 12),
            
            ElevatedButton.icon(
              onPressed: _isConnected ? _fetchTransactions : null,
              icon: const Icon(Icons.download),
              label: const Text('Fetch All Transactions'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.green,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.all(16),
              ),
            ),
            const SizedBox(height: 12),
            
            OutlinedButton.icon(
              onPressed: _checkFirebaseConnection,
              icon: const Icon(Icons.refresh),
              label: const Text('Refresh Connection'),
            ),
            
            const SizedBox(height: 24),
            const Divider(),
            const SizedBox(height: 8),
            
            // Usage Instructions
            const Text(
              'How to use Firebase Service:',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            const Text(
              '1. Import: import \'firebase_service.dart\';\n'
              '2. Create instance: FirebaseService _fs = FirebaseService();\n'
              '3. Use methods: await _fs.saveTransaction(data);\n'
              '4. Check console for detailed logs',
              style: TextStyle(fontSize: 12, color: Colors.grey),
            ),
          ],
        ),
      ),
    );
  }
}
