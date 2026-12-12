import 'package:flutter/material.dart';
import 'services/country_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    final list = await CountryService().fetchAllCountries();
    debugPrint('Loaded ${list.length} countries');
    debugPrint('${list.first.name} / ${list.first.capital}');
  } catch (e) {
    debugPrint('Error: $e');
  }
  runApp(const MaterialApp(
      home: Scaffold(body: Center(child: Text('Check console')))));
}