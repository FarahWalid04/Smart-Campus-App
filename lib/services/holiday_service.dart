import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:http/http.dart' as http;

import '../models/holiday_model.dart';

/// Error with a message that is safe to show directly to the user.
class HolidayException implements Exception {
  final String message;
  const HolidayException(this.message);

  @override
  String toString() => message;
}

/// Fetches public holidays from the Nager.Date REST API.
class HolidayService {
  static const String countryCode = 'EG';
  static const String countryName = 'Egypt';

  /// Returns the holidays of the current year and the next year, sorted by date.
  Future<List<PublicHoliday>> fetchHolidays() async {
    final year = DateTime.now().year;

    try {
      final results = await Future.wait([
        _fetchYear(year),
        _fetchYear(year + 1),
      ]);

      final all = [...results[0], ...results[1]]
        ..sort((a, b) => a.date.compareTo(b.date));
      return all;
    } on HolidayException {
      rethrow;
    } on TimeoutException {
      throw const HolidayException(
        'The request timed out. Check your connection and try again.',
      );
    } on http.ClientException {
      throw const HolidayException(
        'No internet connection. Please check your network and try again.',
      );
    } on FormatException {
      throw const HolidayException(
        'Received an unexpected response from the holidays service.',
      );
    } catch (_) {
      throw const HolidayException(
        'Could not load public holidays. Please try again.',
      );
    }
  }

  Future<List<PublicHoliday>> _fetchYear(int year) async {
    final uri = Uri.https(
      'date.nager.at',
      '/api/v3/PublicHolidays/$year/$countryCode',
      // On the web the browser may serve a cached response even when the
      // device is offline. A changing query value forces a real network call
      // so connection errors are detected correctly.
      kIsWeb ? {'_': DateTime.now().millisecondsSinceEpoch.toString()} : null,
    );

    final response = await http.get(uri).timeout(const Duration(seconds: 10));

    if (response.statusCode != 200) {
      throw HolidayException(
        'The holidays service returned an error '
        '(code ${response.statusCode}). Please try again later.',
      );
    }

    final decoded = jsonDecode(response.body) as List<dynamic>;
    return decoded
        .map((item) => PublicHoliday.fromJson(item as Map<String, dynamic>))
        .toList();
  }
}