import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/fx_rates_payload.dart';

/// Fetches USD-based FX rates from open.er-api.com — free, no API key,
/// updated roughly daily. (Deliberately not Frankfurter.app: its ECB
/// dataset has no AED, and AED is one of this app's four supported
/// currencies.)
abstract interface class FxRateRemoteDataSource {
  Future<Map<String, double>> fetchRates();
}

class HttpFxRateRemoteDataSource implements FxRateRemoteDataSource {
  HttpFxRateRemoteDataSource(this._client);

  static const String _endpoint = 'https://open.er-api.com/v6/latest/USD';

  final http.Client _client;

  @override
  Future<Map<String, double>> fetchRates() async {
    final response = await _client
        .get(Uri.parse(_endpoint))
        .timeout(const Duration(seconds: 10));
    if (response.statusCode != 200) {
      throw FxRateFetchException('Unexpected status ${response.statusCode}');
    }
    final payload = FxRatesPayload.fromJson(
      jsonDecode(response.body) as Map<String, dynamic>,
    );
    if (payload.result != 'success') {
      throw FxRateFetchException('Upstream reported result: ${payload.result}');
    }
    return payload.rates;
  }
}

class FxRateFetchException implements Exception {
  const FxRateFetchException(this.message);

  final String message;

  @override
  String toString() => 'FxRateFetchException: $message';
}
