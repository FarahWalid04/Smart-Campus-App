/// A public holiday parsed from the Nager.Date REST API.
class PublicHoliday {
  final DateTime date;
  final String localName;
  final String name;
  final String countryCode;
  final bool global;
  final List<String> types;

  const PublicHoliday({
    required this.date,
    required this.localName,
    required this.name,
    required this.countryCode,
    required this.global,
    required this.types,
  });

  factory PublicHoliday.fromJson(Map<String, dynamic> json) {
    return PublicHoliday(
      date: DateTime.parse(json['date'] as String),
      localName: json['localName'] as String? ?? '',
      name: json['name'] as String? ?? '',
      countryCode: json['countryCode'] as String? ?? '',
      global: json['global'] as bool? ?? true,
      types: (json['types'] as List<dynamic>? ?? const [])
          .map((e) => e.toString())
          .toList(),
    );
  }
}