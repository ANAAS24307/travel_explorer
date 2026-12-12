import 'package:flutter/foundation.dart';
import '../services/storage_service.dart';

class FavoritesProvider extends ChangeNotifier {
  final StorageService _storage;
  final Set<String> _codes = {};

  FavoritesProvider({StorageService? storage})
      : _storage = storage ?? StorageService() {
    _load();
  }

  Set<String> get codes => Set.unmodifiable(_codes);

  bool isFavorite(String code) => _codes.contains(code);

  Future<void> _load() async {
    final saved = await _storage.loadFavorites();
    _codes
      ..clear()
      ..addAll(saved);
    notifyListeners();
  }

  Future<void> toggle(String code) async {
    if (code.isEmpty) return;
    if (!_codes.remove(code)) {
      _codes.add(code);
    }
    notifyListeners();
    await _storage.saveFavorites(_codes);
  }
}
