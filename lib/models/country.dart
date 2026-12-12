class Country {
  final String name;
  final String code; // alpha-2
  final String flagUrl;
  final String? capital;
  final String region;
  final int population;
  final String? currencyCode;
  final double? lat;
  final double? lng;
  final double? areaKm2;

  const Country({
    required this.name,
    required this.code,
    required this.flagUrl,
    this.capital,
    required this.region,
    required this.population,
    this.currencyCode,
    this.lat,
    this.lng,
    this.areaKm2,
  });

  factory Country.fromJson(Map<String, dynamic> json) {
    final names = json['names'] as Map<String, dynamic>?;
    final codes = json['codes'] as Map<String, dynamic>?;
    final flag = json['flag'] as Map<String, dynamic>?;
    final capitals = json['capitals'] as List<dynamic>?;
    final currencies = json['currencies'] as List<dynamic>?;
    final coords = json['coordinates'] as Map<String, dynamic>?;
    final area = json['area'] as Map<String, dynamic>?;

    return Country(
      name: names?['common'] as String? ?? 'Unknown',
      code: codes?['alpha_2'] as String? ?? '',
      flagUrl: flag?['url_png'] as String? ?? '',
      capital: (capitals != null && capitals.isNotEmpty)
          ? (capitals[0] as Map<String, dynamic>)['name'] as String?
          : null,
      region: json['region'] as String? ?? 'Unknown',
      population: (json['population'] as num?)?.toInt() ?? 0,
      currencyCode: (currencies != null && currencies.isNotEmpty)
          ? (currencies[0] as Map<String, dynamic>)['code'] as String?
          : null,
      lat: (coords?['lat'] as num?)?.toDouble(),
      lng: (coords?['lng'] as num?)?.toDouble(),
      areaKm2: (area?['kilometers'] as num?)?.toDouble(),
    );
  }
}
