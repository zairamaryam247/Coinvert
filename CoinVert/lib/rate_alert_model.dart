class RateAlert {
  final String id;
  final String fromCurrency;
  final String toCurrency;
  final double targetRate;
  final bool isAbove; // true: alert when rate >= target, false: alert when rate <= target

  RateAlert({
    required this.id,
    required this.fromCurrency,
    required this.toCurrency,
    required this.targetRate,
    required this.isAbove,
  });
}
