import 'dart:convert';
import 'package:currencyconverter/constants/currency_urls.dart';
import 'package:http/http.dart' as http;

class ApiService {
  Future<Map<String, dynamic>> getCountryCurrency() async {
    try {
      var getCountryCurrency = Uri.parse(CurrencyUrls.getCountryCurrency);
      var result = await http.get(getCountryCurrency);
      if (result.statusCode == 200) {
        return json.decode(result.body);
      } else {
        throw Exception('Failed to load currencies');
      }
    } catch (e) {
      rethrow;
    }
  }

  Future<Map<String, dynamic>> getCurrencyValue({String baseCurrency = 'eur'}) async {
    try {
      String getCurrencyValue = "https://cdn.jsdelivr.net/npm/@fawazahmed0/currency-api@latest/v1/currencies/${baseCurrency.toLowerCase()}.json";
      var url = Uri.parse(getCurrencyValue);
      var result = await http.get(url);
      if (result.statusCode == 200) {
        return json.decode(result.body);
      } else {
        throw Exception('Failed to load exchange rates');
      }
    } catch (e) {
      rethrow;
    }
  }
}
