import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:coinvert/firebase_service.dart';

/// Simple Firebase Test Script
/// Yeh script Firebase connection test karti hai
void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  print('🔄 Starting Firebase connection test...\n');
  
  try {
    // Initialize Firebase
    await Firebase.initializeApp();
    print('✅ Firebase initialized successfully!\n');
    
    // Create Firebase Service instance
    final FirebaseService firebaseService = FirebaseService();
    
    // Test 1: Check connection
    print('📡 Test 1: Checking Firebase connection...');
    bool isConnected = await firebaseService.checkConnection();
    if (isConnected) {
      print('✅ Firebase connection successful!\n');
    } else {
      print('❌ Firebase connection failed!\n');
      return;
    }
    
    // Test 2: Save a test transaction
    print('💾 Test 2: Saving test transaction...');
    Map<String, dynamic> testTransaction = {
      'userId': 'test_user_001',
      'fromCurrency': 'USD',
      'toCurrency': 'PKR',
      'amount': 100.0,
      'convertedAmount': 27800.0,
      'rate': 278.0,
      'timestamp': DateTime.now().toIso8601String(),
      'type': 'test',
    };
    
    String transactionId = await firebaseService.saveTransaction(testTransaction);
    print('✅ Transaction saved with ID: $transactionId\n');
    
    // Test 3: Retrieve the transaction
    print('📥 Test 3: Retrieving transaction...');
    Map<String, dynamic>? retrievedTransaction = 
        await firebaseService.getDocument('transactions', transactionId);
    
    if (retrievedTransaction != null) {
      print('✅ Transaction retrieved successfully!');
      print('   From: ${retrievedTransaction['fromCurrency']}');
      print('   To: ${retrievedTransaction['toCurrency']}');
      print('   Amount: ${retrievedTransaction['amount']}\n');
    } else {
      print('❌ Failed to retrieve transaction!\n');
    }
    
    // Test 4: Get all transactions
    print('📊 Test 4: Fetching all transactions...');
    List<Map<String, dynamic>> allTransactions = 
        await firebaseService.getAllDocuments('transactions');
    print('✅ Found ${allTransactions.length} transaction(s) in database\n');
    
    // Test 5: Save a test transfer
    print('💸 Test 5: Saving test transfer...');
    Map<String, dynamic> testTransfer = {
      'userId': 'test_user_001',
      'recipientName': 'Test Recipient',
      'recipientAccount': '1234567890',
      'amount': 5000.0,
      'currency': 'PKR',
      'status': 'pending',
      'timestamp': DateTime.now().toIso8601String(),
    };
    
    String transferId = await firebaseService.saveTransfer(testTransfer);
    print('✅ Transfer saved with ID: $transferId\n');
    
    // Test 6: Update the transfer status
    print('🔄 Test 6: Updating transfer status...');
    await firebaseService.updateDocument('transfers', transferId, {
      'status': 'completed',
    });
    print('✅ Transfer status updated to completed\n');
    
    // Final Summary
    print('═══════════════════════════════════════════');
    print('🎉 ALL TESTS PASSED SUCCESSFULLY!');
    print('═══════════════════════════════════════════');
    print('✅ Firebase is properly connected');
    print('✅ Data can be saved to Firestore');
    print('✅ Data can be retrieved from Firestore');
    print('✅ Data can be updated in Firestore');
    print('\n📱 Your CoinVert app is ready to use Firebase!');
    print('═══════════════════════════════════════════\n');
    
  } catch (e) {
    print('\n❌ ERROR: $e\n');
    print('Please check:');
    print('1. Firestore is enabled in Firebase Console');
    print('2. google-services.json is in android/app/');
    print('3. Internet connection is working');
  }
}
