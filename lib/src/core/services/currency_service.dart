import 'dart:convert';

import 'package:hive/hive.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';

class CurrencyService {
  final Box _box;

  CurrencyService(this._box);

  Future<Map<String, double>> getRates() async {
    final today = DateFormat('yyyy-MM-dd').format(DateTime.now());

    // Return cached rates if we already fetched today
    if (_box.containsKey(today)) {
      final cached = _box.get(today);
      if (cached is Map) {
        return cached.map((k, v) => MapEntry(k.toString(), (v as num).toDouble()));
      }
    }

    // Fetch fresh rates
    try {
      final rates = await _fetchRates();
      await _box.put(today, rates);
      // Prune old entries — keep only last 5 days
      final keys = (_box.keys.toList()..sort()).cast<String>();
      for (final k in keys.take((keys.length - 5).clamp(0, keys.length))) {
        await _box.delete(k);
      }
      return rates;
    } catch (_) {
      // Fallback: most recent cached entry
      if (_box.isNotEmpty) {
        final last = _box.getAt(_box.length - 1);
        if (last is Map) {
          return last.map((k, v) => MapEntry(k.toString(), (v as num).toDouble()));
        }
      }
      return {'USD': 1.0};
    }
  }

  Future<Map<String, double>> _fetchRates() async {
    final response = await http
        .get(Uri.parse('https://api.frankfurter.dev/v1/latest?base=USD'))
        .timeout(const Duration(seconds: 15));

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body) as Map<String, dynamic>;
      final rawRates = data['rates'] as Map<String, dynamic>;
      final rates = <String, double>{'USD': 1.0};
      rawRates.forEach((k, v) {
        rates[k] = (v as num).toDouble();
      });
      return rates;
    }
    throw Exception('Frankfurter HTTP ${response.statusCode}');
  }
}
