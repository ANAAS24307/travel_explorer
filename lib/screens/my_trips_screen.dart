import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/trip.dart';
import '../providers/country_provider.dart';
import '../providers/favorites_provider.dart';
import '../providers/trips_provider.dart';
import 'detail_screen.dart';
import 'trip_form_screen.dart';

class MyTripsScreen extends StatelessWidget {
  const MyTripsScreen({super.key});

  Future<void> _confirmDelete(
      BuildContext context, TripsProvider provider, Trip trip) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete trip?'),
        content: Text('Remove your trip to ${trip.countryName}?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (ok == true) {
      await provider.remove(trip.id);
    }
  }

  @override
  Widget build(BuildContext context) {
    final favorites = context.watch<FavoritesProvider>();
    final tripsProvider = context.watch<TripsProvider>();
    final all = context.watch<CountryProvider>().allCountries;
    final trips = tripsProvider.trips;
    final favCountries = all.where((c) => favorites.isFavorite(c.code)).toList()
      ..sort((a, b) => a.name.compareTo(b.name));

    return Scaffold(
      appBar: AppBar(title: const Text('My Trips')),
      body: ListView(
        padding: const EdgeInsets.symmetric(vertical: 8),
        children: [
          const _SectionTitle('Planned trips'),
          if (trips.isEmpty)
            const ListTile(
              title: Text('No trips yet.'),
              subtitle: Text('Open a country and tap "Plan a trip".'),
            ),
          for (final t in trips)
            ListTile(
              leading: const Icon(Icons.flight_takeoff),
              title: Text(t.countryName),
              subtitle: Text(
                '${Trip.formatDate(t.startDate)} - ${Trip.formatDate(t.endDate)}'
                '${t.notes.isEmpty ? '' : '\n${t.notes}'}',
              ),
              isThreeLine: t.notes.isNotEmpty,
              trailing: IconButton(
                tooltip: 'Delete trip',
                icon: const Icon(Icons.delete_outline),
                onPressed: () => _confirmDelete(context, tripsProvider, t),
              ),
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => TripFormScreen(
                    countryCode: t.countryCode,
                    countryName: t.countryName,
                    existing: t,
                  ),
                ),
              ),
            ),
          const _SectionTitle('Favorites'),
          if (all.isEmpty)
            const ListTile(title: Text('Open Explore first to load countries.'))
          else if (favCountries.isEmpty)
            const ListTile(
                title: Text('No favorites yet. Tap the heart on a country.')),
          for (final c in favCountries)
            ListTile(
              leading: c.flagUrl.isEmpty
                  ? const Icon(Icons.flag_outlined)
                  : Image.network(
                      c.flagUrl,
                      width: 48,
                      errorBuilder: (context, error, stackTrace) =>
                          const Icon(Icons.broken_image_outlined),
                    ),
              title: Text(c.name),
              subtitle: Text(c.capital ?? 'No capital'),
              trailing: IconButton(
                icon: const Icon(Icons.favorite),
                onPressed: () => favorites.toggle(c.code),
              ),
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => DetailScreen(country: c)),
              ),
            ),
        ],
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String text;

  const _SectionTitle(this.text);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
      child: Text(text, style: Theme.of(context).textTheme.titleMedium),
    );
  }
}
