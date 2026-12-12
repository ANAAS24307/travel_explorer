import 'dart:async';
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/country.dart';

class ApiException implements Exception {
  final String message;
  final int? statusCode;
  ApiException(this.message, {this.statusCode});
  @override
  String toString() => message;
}

class CountryService {
  static const String _apiKey = String.fromEnvironment('RC_API_KEY');
  static const String _baseUrl = 'https://api.restcountries.com/countries/v5';
  static const String _fields =
      'names.common,codes.alpha_2,flag.url_png,capitals,region,'
      'population,currencies,coordinates,area.kilometers';

  Future<List<Country>> fetchAllCountries() async {
    if (_apiKey.isEmpty) {
      throw ApiException('API key missing. Run with --dart-define=RC_API_KEY=...');
    }

    final countries = <Country>[];
    var offset = 0;
    var more = true;

    while (more && offset <= 300) {
      final uri = Uri.parse(
          '$_baseUrl?limit=100&offset=$offset&response_fields=$_fields');
      try {
        final response = await http
            .get(uri, headers: {'Authorization': 'Bearer $_apiKey'})
            .timeout(const Duration(seconds: 15));

        if (response.statusCode == 401) {
          throw ApiException('Invalid API key.', statusCode: 401);
        }
        if (response.statusCode == 403) {
          throw ApiException(
              'Access denied (403). Check your API key and allowed origins.',
              statusCode: 403);
        }
        if (response.statusCode == 429) {
          throw ApiException('Monthly quota reached.', statusCode: 429);
        }
        if (response.statusCode != 200) {
          throw ApiException('Server error (${response.statusCode}).',
              statusCode: response.statusCode);
        }

        final body = jsonDecode(utf8.decode(response.bodyBytes))
            as Map<String, dynamic>;
        final data = body['data'] as Map<String, dynamic>?;
        final objects = data?['objects'] as List<dynamic>? ?? [];
        countries.addAll(
            objects.map((e) => Country.fromJson(e as Map<String, dynamic>)));
        more = (data?['meta'] as Map<String, dynamic>?)?['more'] == true;
        offset += 100;
      } on ApiException {
        rethrow;
      } on TimeoutException {
        throw ApiException('The request timed out. Check your connection.');
      } catch (_) {
        throw ApiException('No internet connection or API unreachable.');
      }
    }

    if (countries.isEmpty) throw ApiException('No countries returned.');
    return countries;
  }
}
