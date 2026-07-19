import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/currency_service.dart';

class CurrencyProvider with ChangeNotifier {
  final CurrencyService _currencyService = CurrencyService();
  
  Map<String, String> _currencies = {};
  String _fromCurrency = 'USD';
  String _toCurrency = 'EUR';
  double _amount = 1.0;
  double _convertedAmount = 0.0;
  bool _isLoading = false;
  String? _errorMessage;

  Map<String, String> get currencies => _currencies;
  String get fromCurrency => _fromCurrency;
  String get toCurrency => _toCurrency;
  double get amount => _amount;
  double get convertedAmount => _convertedAmount;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  CurrencyProvider() {
    _init();
  }

  Future<void> _init() async {
    _isLoading = true;
    notifyListeners();
    try {
      await _loadPreferences();
      _currencies = await _currencyService.getCurrencies();
      // Ensure saved currencies exist in the fetched list
      if (!_currencies.containsKey(_fromCurrency)) _fromCurrency = 'USD';
      if (!_currencies.containsKey(_toCurrency)) _toCurrency = 'EUR';
      await convert();
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> _loadPreferences() async {
    final prefs = await SharedPreferences.getInstance();
    _fromCurrency = prefs.getString('fromCurrency') ?? 'USD';
    _toCurrency = prefs.getString('toCurrency') ?? 'EUR';
  }

  Future<void> _savePreferences() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('fromCurrency', _fromCurrency);
    await prefs.setString('toCurrency', _toCurrency);
  }

  void setAmount(double value) {
    _amount = value;
    convert();
  }

  void setFromCurrency(String currency) {
    _fromCurrency = currency;
    _savePreferences();
    convert();
  }

  void setToCurrency(String currency) {
    _toCurrency = currency;
    _savePreferences();
    convert();
  }

  void swapCurrencies() {
    final temp = _fromCurrency;
    _fromCurrency = _toCurrency;
    _toCurrency = temp;
    _savePreferences();
    convert();
  }

  Future<void> convert() async {
    if (_currencies.isEmpty) return;
    
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final rate = await _currencyService.getExchangeRate(_fromCurrency, _toCurrency);
      _convertedAmount = _amount * rate;
    } catch (e) {
      _errorMessage = 'Failed to fetch conversion rate';
      _convertedAmount = 0.0;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
