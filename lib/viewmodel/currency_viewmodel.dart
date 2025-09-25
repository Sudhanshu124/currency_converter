import 'package:flutter/material.dart';
import 'package:currencyconverter/service/api_service.dart';
import 'package:currencyconverter/model/currency/currency_model.dart';

class CurrencyViewModel extends ChangeNotifier {
  final ApiService _apiService = ApiService();

  Map<String, String> _currencies = {};
  Map<String, double> _exchangeRates = {};
  String _baseCurrency = 'eur';
  bool _isLoading = false;
  String? _errorMessage;

  Map<String, String> get currencies => _currencies;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  Future<void> loadCurrencies() async {
    _setLoading(true);
    _clearError();

    try {
      final currencyData = await _apiService.getCountryCurrency();
      _currencies = Map<String, String>.from(currencyData);
      notifyListeners();
    } catch (e) {
      _setError('Failed to load currencies: ${e.toString()}');
    } finally {
      _setLoading(false);
    }
  }

  Future<void> loadExchangeRates(String baseCurrency) async {
    _setLoading(true);
    _clearError();

    try {
      final ratesData = await _apiService.getCurrencyValue(baseCurrency: baseCurrency.toLowerCase());

      if (ratesData.containsKey(baseCurrency.toLowerCase())) {
        final rates = ratesData[baseCurrency.toLowerCase()] as Map<String, dynamic>;
        _exchangeRates = {};
        rates.forEach((key, value) {
          _exchangeRates[key.toUpperCase()] = (value as num).toDouble();
        });
        _baseCurrency = baseCurrency.toLowerCase();
        notifyListeners();
      }
    } catch (e) {
      _setError('Failed to load exchange rates: ${e.toString()}');
    } finally {
      _setLoading(false);
    }
  }

  ConversionResult? convertCurrency({
    required double amount,
    required String fromCurrency,
    required String toCurrency,
  }) {
    try {
      _clearError();

      fromCurrency = fromCurrency.toUpperCase();
      toCurrency = toCurrency.toUpperCase();

      if (_exchangeRates.isEmpty) {
        _setError('Exchange rates not loaded');
        return null;
      }

      double convertedAmount;
      double exchangeRate;

      if (fromCurrency == _baseCurrency.toUpperCase()) {
        if (!_exchangeRates.containsKey(toCurrency)) {
          _setError('Exchange rate not found for $toCurrency');
          return null;
        }
        exchangeRate = _exchangeRates[toCurrency]!;
        convertedAmount = amount * exchangeRate;
      } else if (toCurrency == _baseCurrency.toUpperCase()) {
        if (!_exchangeRates.containsKey(fromCurrency)) {
          _setError('Exchange rate not found for $fromCurrency');
          return null;
        }
        exchangeRate = 1 / _exchangeRates[fromCurrency]!;
        convertedAmount = amount * exchangeRate;
      } else {
        if (!_exchangeRates.containsKey(fromCurrency) || !_exchangeRates.containsKey(toCurrency)) {
          _setError('Exchange rates not found');
          return null;
        }

        double fromBaseRate = _exchangeRates[fromCurrency]!;
        double toBaseRate = _exchangeRates[toCurrency]!;
        exchangeRate = toBaseRate / fromBaseRate;
        convertedAmount = amount * exchangeRate;
      }

      return ConversionResult(
        originalAmount: amount,
        fromCurrency: fromCurrency,
        toCurrency: toCurrency,
        convertedAmount: convertedAmount,
        exchangeRate: exchangeRate,
        date: DateTime.now().toIso8601String().split('T')[0],
      );
    } catch (e) {
      _setError('Conversion failed: ${e.toString()}');
      return null;
    }
  }

  void _setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }

  void _setError(String error) {
    _errorMessage = error;
    notifyListeners();
  }

  void _clearError() {
    _errorMessage = null;
  }
}