import 'transaction_model.dart';
import 'firebase_service.dart';

class HistoryService {
  final FirebaseService _firebaseService = FirebaseService();

  Future<void> saveTransaction(ConversionTransaction transaction) async {
    try {
      await _firebaseService.saveTransaction({
        'id': transaction.id,
        'fromCurrency': transaction.fromCurrency,
        'toCurrency': transaction.toCurrency,
        'fromAmount': transaction.fromAmount,
        'toAmount': transaction.toAmount,
        'rate': transaction.rate,
        'date': transaction.date.toIso8601String(),
        'type': 'conversion',
      });
    } catch (e) {
      print('Error saving transaction: $e');
    }
  }

  Future<List<ConversionTransaction>> getTransactions() async {
    try {
      final docs = await _firebaseService.getAllDocuments('transactions');
      return docs.map((data) {
        return ConversionTransaction(
          id: data['id'] ?? '',
          date: DateTime.tryParse(data['date'] ?? '') ?? DateTime.now(),
          fromCurrency: data['fromCurrency'] ?? 'USD',
          toCurrency: data['toCurrency'] ?? 'USD',
          fromAmount: (data['fromAmount'] as num?)?.toDouble() ?? 0.0,
          toAmount: (data['toAmount'] as num?)?.toDouble() ?? 0.0,
          rate: (data['rate'] as num?)?.toDouble() ?? 1.0,
        );
      }).toList();
    } catch (e) {
      print('Error fetching transactions: $e');
      return [];
    }
  }

  Future<void> clearHistory() async {
    // In a real app, we might not want to clear all server history easily
    // Or we could implement a delete method in FirebaseService
  }
}
