import 'transfer_model.dart';
import 'firebase_service.dart';

class TransferService {
  final FirebaseService _firebaseService = FirebaseService();

  Future<void> saveTransfer(TransferTransaction transaction) async {
    try {
      await _firebaseService.saveTransfer({
        'id': transaction.id,
        'recipientName': transaction.recipientName,
        'accountNumber': transaction.accountNumber,
        'amount': transaction.amount,
        'fromCurrency': transaction.fromCurrency,
        'toCurrency': transaction.toCurrency,
        'convertedAmount': transaction.convertedAmount,
        'rate': transaction.rate,
        'date': transaction.date.toIso8601String(),
        'type': 'transfer',
      });
    } catch (e) {
      print('Error saving transfer: $e');
      rethrow;
    }
  }

  Future<List<TransferTransaction>> getTransfers() async {
    try {
      final docs = await _firebaseService.getAllDocuments('transfers');
      return docs.map((data) {
        return TransferTransaction(
          id: data['id'] ?? '',
          recipientName: data['recipientName'] ?? 'Unknown',
          accountNumber: data['accountNumber'] ?? '',
          amount: (data['amount'] as num?)?.toDouble() ?? 0.0,
          fromCurrency: data['fromCurrency'] ?? 'USD',
          toCurrency: data['toCurrency'] ?? 'USD',
          convertedAmount: (data['convertedAmount'] as num?)?.toDouble() ?? 0.0,
          rate: (data['rate'] as num?)?.toDouble() ?? 1.0,
          date: DateTime.tryParse(data['date'] ?? '') ?? DateTime.now(),
        );
      }).toList();
    } catch (e) {
      print('Error fetching transfers: $e');
      return [];
    }
  }
}
