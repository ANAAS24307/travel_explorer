class Trip {
  final String id;
  final String countryCode;
  final String countryName;
  final DateTime startDate;
  final DateTime endDate;
  final String notes;

  const Trip({
    required this.id,
    required this.countryCode,
    required this.countryName,
    required this.startDate,
    required this.endDate,
    this.notes = '',
  });

  static String formatDate(DateTime d) {
    final day = d.day.toString().padLeft(2, '0');
    final month = d.month.toString().padLeft(2, '0');
    return '$day/$month/${d.year}';
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'countryCode': countryCode,
        'countryName': countryName,
        'startDate': startDate.toIso8601String(),
        'endDate': endDate.toIso8601String(),
        'notes': notes,
      };

  factory Trip.fromJson(Map<String, dynamic> json) {
    return Trip(
      id: json['id'] as String,
      countryCode: json['countryCode'] as String,
      countryName: json['countryName'] as String,
      startDate: DateTime.parse(json['startDate'] as String),
      endDate: DateTime.parse(json['endDate'] as String),
      notes: json['notes'] as String? ?? '',
    );
  }
}
