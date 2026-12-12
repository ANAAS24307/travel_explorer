import 'package:flutter/foundation.dart';
import '../models/trip.dart';
import '../services/storage_service.dart';

class TripsProvider extends ChangeNotifier {
  final StorageService _storage;
  final List<Trip> _trips = [];

  TripsProvider({StorageService? storage})
      : _storage = storage ?? StorageService() {
    _load();
  }

  List<Trip> get trips => List.unmodifiable(_trips);

  Future<void> _load() async {
    final saved = await _storage.loadTrips();
    _trips
      ..clear()
      ..addAll(saved);
    _sort();
    notifyListeners();
  }

  void _sort() => _trips.sort((a, b) => a.startDate.compareTo(b.startDate));

  Future<void> add(Trip trip) async {
    _trips.add(trip);
    _sort();
    notifyListeners();
    await _storage.saveTrips(_trips);
  }

  Future<void> update(Trip trip) async {
    final index = _trips.indexWhere((t) => t.id == trip.id);
    if (index == -1) return;
    _trips[index] = trip;
    _sort();
    notifyListeners();
    await _storage.saveTrips(_trips);
  }

  Future<void> remove(String id) async {
    _trips.removeWhere((t) => t.id == id);
    notifyListeners();
    await _storage.saveTrips(_trips);
  }
}
