import 'package:flutter/material.dart';

import '../models/holiday_model.dart';
import '../services/holiday_service.dart';

enum _HolidayFilter { upcoming, thisYear }

class CampusInfoScreen extends StatefulWidget {
  const CampusInfoScreen({super.key});

  @override
  State<CampusInfoScreen> createState() => _CampusInfoScreenState();
}

class _CampusInfoScreenState extends State<CampusInfoScreen> {
  final HolidayService _service = HolidayService();

  late Future<List<PublicHoliday>> _future;
  DateTime? _lastUpdated;
  _HolidayFilter _filter = _HolidayFilter.upcoming;

  @override
  void initState() {
    super.initState();
    _future = _load();
  }

  Future<List<PublicHoliday>> _load() async {
    // Keep the loading indicator visible for at least 600 ms so the user
    // can see that a retry is happening, even when the request fails fast.
    final results = await Future.wait<dynamic>([
      _service.fetchHolidays(),
      Future<void>.delayed(const Duration(milliseconds: 600)),
    ]);

    _lastUpdated = DateTime.now();
    return results[0] as List<PublicHoliday>;
  }

  Future<void> _refresh() async {
    final newFuture = _load();

    setState(() {
      _future = newFuture;
    });

    try {
      await newFuture;
    } catch (_) {
      // The error is displayed by the FutureBuilder.
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Public Holidays'),
        actions: [
          IconButton(
            tooltip: 'Refresh',
            icon: const Icon(Icons.refresh),
            onPressed: _refresh,
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _refresh,
        child: FutureBuilder<List<PublicHoliday>>(
          future: _future,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return _scrollable(
                const Padding(
                  padding: EdgeInsets.only(top: 120),
                  child: Center(
                    child: CircularProgressIndicator(),
                  ),
                ),
              );
            }

            if (snapshot.hasError) {
              return _scrollable(_buildError(snapshot.error));
            }

            return _scrollable(_buildContent(snapshot.data!));
          },
        ),
      ),
    );
  }

  /// Always scrollable so pull-to-refresh works in every state.
  Widget _scrollable(Widget child) {
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.all(16),
      children: [child],
    );
  }

  Widget _buildError(Object? error) {
    final scheme = Theme.of(context).colorScheme;

    final message = error is HolidayException
        ? error.message
        : 'Could not load public holidays. Please try again.';

    return Padding(
      padding: const EdgeInsets.only(top: 80),
      child: Column(
        children: [
          Icon(
            Icons.cloud_off,
            size: 72,
            color: scheme.error,
          ),
          const SizedBox(height: 16),
          Text(
            'Something went wrong',
            style: Theme.of(context).textTheme.titleLarge,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          Text(
            message,
            style: Theme.of(context).textTheme.bodyLarge,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 24),
          FilledButton.icon(
            onPressed: _refresh,
            icon: const Icon(Icons.refresh),
            label: const Text('Try again'),
          ),
        ],
      ),
    );
  }

  Widget _buildContent(List<PublicHoliday> holidays) {
    final textTheme = Theme.of(context).textTheme;
    final today = DateUtils.dateOnly(DateTime.now());

    final upcoming =
        holidays.where((h) => !h.date.isBefore(today)).toList();

    final thisYear =
        holidays.where((h) => h.date.year == today.year).toList();

    final shown =
        _filter == _HolidayFilter.upcoming ? upcoming : thisYear;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (upcoming.isNotEmpty)
          _NextHolidayCard(holiday: upcoming.first),
        if (upcoming.isNotEmpty)
          const SizedBox(height: 20),
        SizedBox(
          width: double.infinity,
          child: SegmentedButton<_HolidayFilter>(
            segments: const [
              ButtonSegment(
                value: _HolidayFilter.upcoming,
                label: Text('Upcoming'),
              ),
              ButtonSegment(
                value: _HolidayFilter.thisYear,
                label: Text('This year'),
              ),
            ],
            selected: {_filter},
            onSelectionChanged: (selection) {
              setState(() {
                _filter = selection.first;
              });
            },
          ),
        ),
        const SizedBox(height: 12),
        if (shown.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 24),
            child: Text(
              'No holidays to show.',
              style: textTheme.bodyLarge,
            ),
          ),
        for (final holiday in shown)
          _HolidayTile(holiday: holiday),
        const SizedBox(height: 12),
        if (_lastUpdated != null)
          Text(
            '${HolidayService.countryName} • '
            'Last updated at ${_formatTime(_lastUpdated!)} • '
            'Source: Nager.Date',
            style: textTheme.bodySmall,
          ),
      ],
    );
  }
}

class _NextHolidayCard extends StatelessWidget {
  final PublicHoliday holiday;

  const _NextHolidayCard({required this.holiday});

  @override
  Widget build(BuildContext context) {
    // Dark blue background with white text for strong contrast.
    const textColor = Colors.white;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [
            Color(0xFF172B4D),
            Color(0xFF3D6B8E),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(
                Icons.celebration,
                color: textColor,
                size: 20,
              ),
              SizedBox(width: 6),
              Expanded(
                child: Text(
                  'Next public holiday',
                  style: TextStyle(
                    color: textColor,
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            holiday.name,
            style: const TextStyle(
              color: textColor,
              fontSize: 26,
              fontWeight: FontWeight.bold,
            ),
          ),
          if (holiday.localName.isNotEmpty &&
              holiday.localName != holiday.name)
            Padding(
              padding: const EdgeInsets.only(top: 2),
              child: Text(
                holiday.localName,
                style: const TextStyle(
                  color: textColor,
                  fontSize: 18,
                ),
              ),
            ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 24,
            runSpacing: 8,
            children: [
              _Detail(
                icon: Icons.event,
                label: _formatDate(holiday.date),
              ),
              _Detail(
                icon: Icons.timer_outlined,
                label: _countdownText(holiday.date),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Detail extends StatelessWidget {
  final IconData icon;
  final String label;

  const _Detail({
    required this.icon,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          icon,
          color: Colors.white,
          size: 18,
        ),
        const SizedBox(width: 6),
        Text(
          label,
          style: const TextStyle(color: Colors.white),
        ),
      ],
    );
  }
}

class _HolidayTile extends StatelessWidget {
  final PublicHoliday holiday;

  const _HolidayTile({required this.holiday});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final isPast = _daysUntil(holiday.date) < 0;

    final hasLocalName =
        holiday.localName.isNotEmpty &&
        holiday.localName != holiday.name;

    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              constraints: const BoxConstraints(minWidth: 52),
              padding: const EdgeInsets.symmetric(
                vertical: 8,
                horizontal: 8,
              ),
              decoration: BoxDecoration(
                color: isPast
                    ? scheme.surfaceContainerHighest
                    : scheme.primaryContainer,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    '${holiday.date.day}',
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    _monthNames[holiday.date.month - 1],
                    style: const TextStyle(fontSize: 12),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    holiday.name,
                    style: textTheme.titleMedium?.copyWith(
                      color: isPast
                          ? scheme.onSurfaceVariant
                          : null,
                    ),
                  ),
                  if (hasLocalName)
                    Padding(
                      padding: const EdgeInsets.only(top: 2),
                      child: Text(
                        holiday.localName,
                        style: textTheme.bodyMedium,
                      ),
                    ),
                  Padding(
                    padding: const EdgeInsets.only(top: 2),
                    child: Text(
                      _countdownText(holiday.date),
                      style: textTheme.bodyMedium?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

const List<String> _monthNames = [
  'Jan',
  'Feb',
  'Mar',
  'Apr',
  'May',
  'Jun',
  'Jul',
  'Aug',
  'Sep',
  'Oct',
  'Nov',
  'Dec',
];

const List<String> _weekdayNames = [
  'Monday',
  'Tuesday',
  'Wednesday',
  'Thursday',
  'Friday',
  'Saturday',
  'Sunday',
];

/// Whole days from today until [date] (negative if the date has passed).
int _daysUntil(DateTime date) {
  final now = DateTime.now();
  final today = DateTime.utc(
    now.year,
    now.month,
    now.day,
  );
  final target = DateTime.utc(
    date.year,
    date.month,
    date.day,
  );

  return target.difference(today).inDays;
}

String _countdownText(DateTime date) {
  final days = _daysUntil(date);

  if (days < 0) return 'Passed';
  if (days == 0) return 'Today';
  if (days == 1) return 'Tomorrow';

  return 'In $days days';
}

String _formatDate(DateTime date) {
  final weekday = _weekdayNames[date.weekday - 1];

  return '$weekday, ${date.day} '
      '${_monthNames[date.month - 1]} ${date.year}';
}

String _formatTime(DateTime t) {
  final h = t.hour.toString().padLeft(2, '0');
  final m = t.minute.toString().padLeft(2, '0');

  return '$h:$m';
}