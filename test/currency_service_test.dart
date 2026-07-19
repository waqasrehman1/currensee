import 'package:flutter_test/flutter_test.dart';
import 'package:currensee_app/services/currency_service.dart';

void main() {
  group('CurrencyService', () {
    final currencyService = CurrencyService();

    test('getCurrencies fetches a map of currencies', () async {
      final currencies = await currencyService.getCurrencies();
      expect(currencies, isNotEmpty);
      expect(currencies.containsKey('USD'), isTrue);
      expect(currencies.containsKey('EUR'), isTrue);
      print('Successfully fetched ${currencies.length} currencies.');
    });

    test('getExchangeRate fetches the correct rate', () async {
      final rate = await currencyService.getExchangeRate('USD', 'EUR');
      expect(rate, isPositive);
      print('1 USD = $rate EUR');
    });
  });
}
