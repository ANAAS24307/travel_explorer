import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/trip.dart';
import '../providers/trips_provider.dart';

class TripFormScreen extends StatefulWidget {
  final String countryCode;
  final String countryName;
  final Trip? existing;

  const TripFormScreen({
    super.key,
    required this.countryCode,
    required this.countryName,
    this.existing,
  });

  @override
  State<TripFormScreen> createState() => _TripFormScreenState();
}

class _TripFormScreenState extends State<TripFormScreen> {
  late final TextEditingController _notes;
  DateTimeRange? _range;

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    _notes = TextEditingController(text: e?.notes ?? '');
    if (e != null) {
      _range = DateTimeRange(start: e.startDate, end: e.endDate);
    }
  }

  @override
  void dispose() {
    _notes.dispose();
    super.dispose();
  }

  Future<void> _pickDates() async {
    final now = DateTime.now();
    final picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(now.year - 1),
      lastDate: DateTime(now.year + 5),
      initialDateRange: _range,
    );
    if (picked != null) {
      setState(() => _range = picked);
    }
  }

  Future<void> _save() async {
    final range = _range;
    if (range == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please choose your travel dates.')),
      );
      return;
    }
    final provider = context.read<TripsProvider>();
    final navigator = Navigator.of(context);
    final trip = Trip(
      id: widget.existing?.id ??
          DateTime.now().microsecondsSinceEpoch.toString(),
      countryCode: widget.countryCode,
      countryName: widget.countryName,
      startDate: range.start,
      endDate: range.end,
      notes: _notes.text.trim(),
    );
    if (widget.existing == null) {
      await provider.add(trip);
    } else {
      await provider.update(trip);
    }
    navigator.pop();
  }

  @override
  Widget build(BuildContext context) {
    final range = _range;
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.existing == null ? 'Plan a trip' : 'Edit trip'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          ListTile(
            leading: const Icon(Icons.place),
            title: const Text('Destination'),
            subtitle: Text(widget.countryName),
          ),
          ListTile(
            leading: const Icon(Icons.date_range),
            title: const Text('Dates'),
            subtitle: Text(range == null
                ? 'Tap to choose'
                : '${Trip.formatDate(range.start)} - ${Trip.formatDate(range.end)}'),
            onTap: _pickDates,
          ),
          const SizedBox(height: 8),
          TextField(
            controller: _notes,
            maxLines: 4,
            decoration: const InputDecoration(
              labelText: 'Notes',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 16),
          FilledButton.icon(
            onPressed: _save,
            icon: const Icon(Icons.check),
            label: const Text('Save trip'),
          ),
        ],
      ),
    );
  }
}
