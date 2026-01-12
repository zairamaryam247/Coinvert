class TransferTransaction {
  final String id;
  final DateTime date;
  final String recipientName;
  final String accountNumber;
  final String fromCurrency;
  final String toCurrency;
  final double amount;
  final double convertedAmount;
  final double rate;

  TransferTransaction({
    required this.id,
    required this.date,
    required this.recipientName,
    required this.accountNumber,
    required this.fromCurrency,
    required this.toCurrency,
    required this.amount,
    required this.convertedAmount,
    required this.rate,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'date': date.toIso8601String(),
      'recipientName': recipientName,
      'accountNumber': accountNumber,
      'fromCurrency': fromCurrency,
      'toCurrency': toCurrency,
      'amount': amount,
      'convertedAmount': convertedAmount,
      'rate': rate,
    };
  }

  factory TransferTransaction.fromJson(Map<String, dynamic> json) {
    return TransferTransaction(
      id: json['id'],
      date: DateTime.parse(json['date']),
      recipientName: json['recipientName'],
      accountNumber: json['accountNumber'],
      fromCurrency: json['fromCurrency'],
      toCurrency: json['toCurrency'],
      amount: json['amount'],
      convertedAmount: json['convertedAmount'],
      rate: json['rate'],
    );
  }
}
