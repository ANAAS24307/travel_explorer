import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/country.dart';
import '../providers/favorites_provider.dart';
import 'trip_form_screen.dart';

class DetailScreen extends StatelessWidget {
  final Country country;

  const DetailScreen({super.key, required this.country});

  static String _formatNumber(num value) {
    return value
        .round()
        .toString()
        .replaceAllMapped(RegExp(r'\B(?=(\d{3})+(?!\d))'), (match) => ',');
  }

  @override
  Widget build(BuildContext context) {
    final favorites = context.watch<FavoritesProvider>();
    final isFav = favorites.isFavorite(country.code);

    return Scaffold(
      appBar: AppBar(
        title: Text(country.name),
        actions: [
          IconButton(
            tooltip: isFav ? 'Remove from favorites' : 'Add to favorites',
            icon: Icon(isFav ? Icons.favorite : Icons.favorite_border),
            onPressed: () => favorites.toggle(country.code),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          SizedBox(
            height: 180,
            width: double.infinity,
            child: country.flagUrl.isEmpty
                ? const Icon(Icons.flag_outlined, size: 64)
                : Image.network(
                    country.flagUrl,
                    fit: BoxFit.contain,
                    errorBuilder: (context, error, stackTrace) =>
                        const Icon(Icons.broken_image_outlined, size: 64),
                  ),
          ),
          const SizedBox(height: 16),
          _InfoRow(
            icon: Icons.location_city,
            label: 'Capital',
            value: country.capital ?? 'No capital',
          ),
          _InfoRow(icon: Icons.public, label: 'Region', value: country.region),
          _InfoRow(
            icon: Icons.people,
            label: 'Population',
            value: _formatNumber(country.population),
          ),
          _InfoRow(
            icon: Icons.square_foot,
            label: 'Area',
            value: country.areaKm2 == null
                ? 'Unknown'
                : '${_formatNumber(country.areaKm2!)} km²',
          ),
          _InfoRow(
            icon: Icons.attach_money,
            label: 'Currency',
            value: country.currencyCode ?? 'Unknown',
          ),
          const SizedBox(height: 16),
          FilledButton.icon(
            icon: const Icon(Icons.flight_takeoff),
            label: const Text('Plan a trip'),
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => TripFormScreen(
                  countryCode: country.code,
                  countryName: country.name,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _InfoRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      dense: true,
      leading: Icon(icon),
      title: Text(label),
      subtitle: Text(value),
    );
  }
}
