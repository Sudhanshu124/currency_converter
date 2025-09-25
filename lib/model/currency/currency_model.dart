class Currency {
  final String code;
  final String name;
  final bool isCrypto;

  Currency({required this.code, required this.name, this.isCrypto = false});

}



class ConversionResult {
  final double originalAmount;
  final String fromCurrency;
  final String toCurrency;
  final double convertedAmount;
  final double exchangeRate;
  final String date;

  ConversionResult({
    required this.originalAmount,
    required this.fromCurrency,
    required this.toCurrency,
    required this.convertedAmount,
    required this.exchangeRate,
    required this.date,
  });
}
