import 'dart:async';
import 'package:currencyconverter/viewmodel/currency_viewmodel.dart';
import 'package:currencyconverter/widgets/searchable_dropdown.dart';
import 'package:flutter/material.dart';

class CurrencyConverterPage extends StatefulWidget {
  const CurrencyConverterPage({super.key});

  @override
  CurrencyConverterPageState createState() => CurrencyConverterPageState();
}

class CurrencyConverterPageState extends State<CurrencyConverterPage> {
  final CurrencyViewModel _viewModel = CurrencyViewModel();
  final TextEditingController _amountController = TextEditingController();

  String _fromCurrency = 'EUR';
  String _toCurrency = 'USD';
  String? _conversionResult;

  final List<String> _popularCurrencies = [
    'usd', 'eur', 'gbp', 'jpy', 'cad'
  ];

  Timer? _debounceTimer;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    await _viewModel.loadCurrencies();
    await _viewModel.loadExchangeRates(_fromCurrency.toLowerCase());
    setState(() {});
  }

  void _onAmountChanged(String value) {
    _debounceTimer?.cancel();
    _debounceTimer = Timer(Duration(milliseconds: 500), () {
      _convertCurrency();
    });
  }

  Future<void> _convertCurrency() async {
    if (_amountController.text.isEmpty) {
      setState(() {
        _conversionResult = null;
      });
      return;
    }

    final amount = double.tryParse(_amountController.text);
    if (amount != null && amount > 0) {
      final result = _viewModel.convertCurrency(
        amount: amount,
        fromCurrency: _fromCurrency,
        toCurrency: _toCurrency,
      );

      setState(() {
        if (result != null) {
          _conversionResult = '${amount.toStringAsFixed(2)} ${result.fromCurrency} = ${result.convertedAmount.toStringAsFixed(2)} ${result.toCurrency}';
        } else {
          _conversionResult = null;
        }
      });
    } else {
      setState(() {
        _conversionResult = null;
      });
    }
  }

  Future<void> _onFromCurrencyChanged(String? newValue) async {
    if (newValue != null) {
      setState(() {
        _fromCurrency = newValue;
      });
      await _viewModel.loadExchangeRates(newValue.toLowerCase());
      setState(() {});
      _convertCurrency();
    }
  }

  void _onToCurrencyChanged(String? newValue) {
    if (newValue != null) {
      setState(() {
        _toCurrency = newValue;
      });
      _convertCurrency();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Currency Converter'),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextField(
              controller: _amountController,
              keyboardType: TextInputType.numberWithOptions(decimal: true),
              decoration: InputDecoration(
                labelText: 'Amount',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.monetization_on),
                hintText: 'Enter amount to convert',
              ),
              onChanged: _onAmountChanged,
            ),
            SizedBox(height: 16),

            SearchableDropdown(
              value: _fromCurrency,
              items: _viewModel.currencies,
              popularItems: _popularCurrencies,
              labelText: 'From Currency',
              onChanged: _onFromCurrencyChanged,
            ),
            SizedBox(height: 16),

            SearchableDropdown(
              value: _toCurrency,
              items: _viewModel.currencies,
              popularItems: _popularCurrencies,
              labelText: 'To Currency',
              onChanged: _onToCurrencyChanged,
            ),
            SizedBox(height: 24),

            if (_conversionResult != null)
              Padding(
                padding: EdgeInsets.all(16),
                child: Column(
                  children: [
                    Text(
                      'Converted Amount',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 8),
                    Text(
                      _conversionResult!,
                      style: TextStyle(
                        fontSize: 20,
                        color: Colors.blueGrey,
                        fontWeight: FontWeight.bold,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    _amountController.dispose();
    _debounceTimer?.cancel();
    super.dispose();
  }
}
