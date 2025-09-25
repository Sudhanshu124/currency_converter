class ExchangeRate {
  final String baseCurrency;
  final Map<String, double> rates;

  ExchangeRate({required this.baseCurrency, required this.rates});

  factory ExchangeRate.fromJson(Map<String, dynamic> json) {
    final baseCurrency = json.keys.firstWhere((key) => key != 'date');
    final ratesData = json[baseCurrency] as Map<String, dynamic>;

    final rates = <String, double>{};
    ratesData.forEach((key, value) {
      rates[key.toUpperCase()] = (value as num).toDouble();
    });

    return ExchangeRate(baseCurrency: baseCurrency.toUpperCase(), rates: rates);
  }
}
