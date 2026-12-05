import 'package:flutter_test/flutter_test.dart';

import 'package:smart_campus_app/models/holiday_model.dart';

void main() {
  group('PublicHoliday.fromJson', () {
    final sampleJson = {
      'date': '2026-01-07',
      'localName': 'Coptic Christmas',
      'name': 'Christmas Day',
      'countryCode': 'EG',
      'fixed': false,
      'global': true,
      'counties': null,
      'launchYear': null,
      'types': ['Public'],
    };

    test('parses all the fields', () {
      final holiday = PublicHoliday.fromJson(sampleJson);

      expect(holiday.date, DateTime(2026, 1, 7));
      expect(holiday.name, 'Christmas Day');
      expect(holiday.localName, 'Coptic Christmas');
      expect(holiday.countryCode, 'EG');
      expect(holiday.global, true);
      expect(holiday.types, ['Public']);
    });

    test('handles missing optional fields', () {
      final holiday = PublicHoliday.fromJson({'date': '2026-05-01'});

      expect(holiday.name, '');
      expect(holiday.types, isEmpty);
      expect(holiday.global, true);
    });
  });
}