import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/catalogue_product.dart';

/// HTTP client for fetching demonstration vehicle products from DummyJSON.
class CatalogueApiClient {
  CatalogueApiClient({http.Client? client}) : _client = client ?? http.Client();

  static final Uri endpoint =
      Uri.parse('https://dummyjson.com/products/category/vehicle');

  final http.Client _client;

  /// Fetches and parses products from [endpoint].
  Future<List<CatalogueProduct>> fetchProducts() async {
    final http.Response response = await _client
        .get(endpoint)
        .timeout(const Duration(seconds: 15));

    if (response.statusCode != 200) {
      throw Exception(
        'Failed to load catalogue (HTTP ${response.statusCode}).',
      );
    }

    final Object? decoded = jsonDecode(response.body);
    if (decoded is! Map<String, dynamic>) {
      throw const FormatException('Unexpected catalogue response format.');
    }

    final Object? productsRaw = decoded['products'];
    if (productsRaw is! List<dynamic>) {
      throw const FormatException('Missing products list in API response.');
    }

    return productsRaw
        .whereType<Map<String, dynamic>>()
        .map(CatalogueProduct.fromJson)
        .toList();
  }
}
