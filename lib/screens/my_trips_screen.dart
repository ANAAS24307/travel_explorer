import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/country_provider.dart';
import '../providers/favorites_provider.dart';
import 'detail_screen.dart';

class MyTripsScreen extends StatelessWidget {
  const MyTripsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final favorites = context.watch<FavoritesProvider>();
    final all = context.watch<CountryProvider>().allCountries;
    final favCountries = all.where((c) => favorites.isFavorite(c.code)).toList()
      ..sort((a, b) => a.name.compareTo(b.name));

    Widget body;
    if (all.isEmpty) {
      body = const Center(child: Text('Open Explore first to load countries.'));
    } else if (favCountries.isEmpty) {
      body = const Center(
          child: Text('No favorites yet. Tap the heart on a country.'));
    } else {
      body = ListView.builder(
        itemCount: favCountries.length,
        itemBuilder: (context, index) {
          final c = favCountries[index];
          return ListTile(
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
          );
        },
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text('My Trips')),
      body: body,
    );
  }
}
