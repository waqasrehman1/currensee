import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter/foundation.dart';

class CurrencyService {
  static const String _baseUrl = 'https://cdn.jsdelivr.net/npm/@fawazahmed0/currency-api';

  Future<Map<String, String>> getCurrencies() async {
    try {
      final response = await http.get(Uri.parse('$_baseUrl@latest/v1/currencies.json'));
      if (response.statusCode == 200) {
        final Map<String, dynamic> data = json.decode(response.body);
        // Ensure uppercase keys (e.g., 'usd' -> 'USD')
        return data.map((key, value) => MapEntry(key.toUpperCase(), value.toString()));
      } else {
        throw Exception('Failed to load currencies');
      }
    } catch (e) {
      throw Exception('Network error: $e');
    }
  }

  Future<double> getExchangeRate(String from, String to) async {
    if (from == to) return 1.0;
    try {
      final f = from.toLowerCase();
      final t = to.toLowerCase();
      final response = await http.get(Uri.parse('$_baseUrl@latest/v1/currencies/$f.json'));
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data[f] != null && data[f][t] != null) {
          return (data[f][t] as num).toDouble();
        }
        throw Exception('Currency pair not found');
      } else {
        throw Exception('Failed to load exchange rate');
      }
    } catch (e) {
      throw Exception('Network error: $e');
    }
  }

  /// Fetches historical exchange rates for the past [days]
  Future<Map<String, double>> getHistoricalRates(String from, String to, {int days = 7}) async {
    try {
      final f = from.toLowerCase();
      final t = to.toLowerCase();
      Map<String, double> result = {};
      final endDate = DateTime.now();
      
      // We will make concurrent requests for the past [days]
      List<Future<void>> requests = [];

      for (int i = 0; i < days; i++) {
        final date = endDate.subtract(Duration(days: i));
        final dateStr = '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
        
        requests.add(
          http.get(Uri.parse('$_baseUrl@$dateStr/v1/currencies/$f.json')).then((response) {
            if (response.statusCode == 200) {
              final data = json.decode(response.body);
              if (data[f] != null && data[f][t] != null) {
                result[dateStr] = (data[f][t] as num).toDouble();
              }
            }
          }).catchError((e) {
            debugPrint('Error fetching historical date $dateStr: $e');
          })
        );
      }

      await Future.wait(requests);
      return result;
    } catch (e) {
      debugPrint('Error fetching historical rates: $e');
      return {};
    }
  }
}
