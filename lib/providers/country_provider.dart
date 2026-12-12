import 'package:flutter/foundation.dart';
import '../models/country.dart';
import '../services/country_service.dart';

enum SortOption { nameAsc, populationDesc }

class CountryProvider extends ChangeNotifier {
  final CountryService _service;

  CountryProvider({CountryService? service})
      : _service = service ?? CountryService();

  List<Country> _all = [];
  bool _isLoading = false;
  String? _error;
  String _query = '';
  String _region = 'All';
  SortOption _sort = SortOption.nameAsc;

  bool get isLoading => _isLoading;
  String? get error => _error;
  String get region => _region;
  SortOption get sort => _sort;
  bool get hasData => _all.isNotEmpty;
  List<Country> get allCountries => List.unmodifiable(_all);

  List<String> get regions {
    final set = _all
        .map((c) => c.region)
        .where((r) => r.isNotEmpty && r != 'Unknown')
        .toSet()
        .toList()
      ..sort();
    return ['All', ...set];
  }

  List<Country> get countries {
    final q = _query.trim().toLowerCase();
    final list = _all.where((c) {
      final matchesRegion = _region == 'All' || c.region == _region;
      final matchesQuery = q.isEmpty || c.name.toLowerCase().contains(q);
      return matchesRegion && matchesQuery;
    }).toList();

    list.sort((a, b) => _sort == SortOption.nameAsc
        ? a.name.compareTo(b.name)
        : b.population.compareTo(a.population));
    return list;
  }

  Future<void> loadCountries({bool force = false}) async {
    if (_isLoading) return;
    if (_all.isNotEmpty && !force) return; // load once, save API quota
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      _all = await _service.fetchAllCountries();
    } on ApiException catch (e) {
      _error = e.message;
    } catch (_) {
      _error = 'Unexpected error.';
    }
    _isLoading = false;
    notifyListeners();
  }

  void setQuery(String value) {
    _query = value;
    notifyListeners();
  }

  void setRegion(String value) {
    _region = value;
    notifyListeners();
  }

  void setSort(SortOption value) {
    _sort = value;
    notifyListeners();
  }
}

