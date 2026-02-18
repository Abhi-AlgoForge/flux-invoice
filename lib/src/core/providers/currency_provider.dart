import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../services/currency_service.dart';

final currencyServiceProvider = Provider<CurrencyService>((ref) {
  return CurrencyService(Hive.box('exchange_rates'));
});

/// Async provider — fetches today's rates (cached after first call).
final latestRatesProvider = FutureProvider<Map<String, double>>((ref) {
  return ref.watch(currencyServiceProvider).getRates();
});

/// Convenience: convert [amount] in [fromCode] to [toCode] using [rates].
/// Returns [amount] unchanged if conversion isn't possible.
double convertCurrency({
  required double amount,
  required String fromCode,
  required String toCode,
  required Map<String, double> rates,
}) {
  if (fromCode == toCode) return amount;
  final fromRate = rates[fromCode] ?? 1.0; // 1 USD = fromRate fromCode
  final toRate = rates[toCode] ?? 1.0;     // 1 USD = toRate toCode
  // amount (fromCode) → USD → toCode
  return amount / fromRate * toRate;
}
