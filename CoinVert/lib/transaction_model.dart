class ConversionTransaction {
  final String id;
  final DateTime date;
  final String fromCurrency;
  final String toCurrency;
  final double fromAmount;
  final double toAmount;
  final double rate;

  ConversionTransaction({
    required this.id,
    required this.date,
    required this.fromCurrency,
    required this.toCurrency,
    required this.fromAmount,
    required this.toAmount,
    required this.rate,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'date': date.toIso8601String(),
      'fromCurrency': fromCurrency,
      'toCurrency': toCurrency,
      'fromAmount': fromAmount,
      'toAmount': toAmount,
      'rate': rate,
    };
  }

  factory ConversionTransaction.fromJson(Map<String, dynamic> json) {
    return ConversionTransaction(
      id: json['id'],
      date: DateTime.parse(json['date']),
      fromCurrency: json['fromCurrency'],
      toCurrency: json['toCurrency'],
      fromAmount: json['fromAmount'],
      toAmount: json['toAmount'],
      rate: json['rate'],
    );
  }
}
