import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';

import '../models/class_models.dart';
import '../services/schedule_service.dart';

const List<String> _weekDays = <String>[
  'Saturday',
  'Sunday',
  'Monday',
  'Tuesday',
  'Wednesday',
  'Thursday',
  'Friday',
];

class ScheduleScreen extends StatefulWidget {
  const ScheduleScreen({super.key});

  @override
  State<ScheduleScreen> createState() => _ScheduleScreenState();
}

class _ScheduleScreenState extends State<ScheduleScreen> {
  final ScheduleService _service = ScheduleService();
  late Future<void> _initialization;

  String _selectedDay = _todayName();
  bool _showWeekView = true;

  static String _todayName() {
    // DateTime uses Monday=1 ... Sunday=7. The timetable starts on Saturday.
    const days = <int, String>{
      DateTime.monday: 'Monday',
      DateTime.tuesday: 'Tuesday',
      DateTime.wednesday: 'Wednesday',
      DateTime.thursday: 'Thursday',
      DateTime.friday: 'Friday',
      DateTime.saturday: 'Saturday',
      DateTime.sunday: 'Sunday',
    };
    return days[DateTime.now().weekday] ?? 'Saturday';
  }

  @override
  void initState() {
    super.initState();
    _initialization = _initialize();
  }

  void _retryInitialization() {
    setState(() {
      _initialization = _initialize();
    });
  }

  Future<void> _initialize() async {
    await _service.initialize();
    final savedPreference = await _service.loadWeekViewPreference();
    if (mounted) {
      setState(() => _showWeekView = savedPreference);
    }
  }

  Future<void> _changeView(bool showWeekView) async {
    setState(() => _showWeekView = showWeekView);
    await _service.saveWeekViewPreference(showWeekView);
  }

  Future<void> _addClass() async {
    final result = await showDialog<ClassModel>(
      context: context,
      builder: (_) => const _ClassEditorDialog(),
    );

    if (result != null) {
      await _service.addClass(result);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Class added to your offline schedule.')),
        );
      }
    }
  }

  Future<void> _editClass(int index, ClassModel classModel) async {
    final result = await showDialog<ClassModel>(
      context: context,
      builder: (_) => _ClassEditorDialog(initialClass: classModel),
    );

    if (result != null) {
      await _service.updateClass(index, result);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Class updated.')),
        );
      }
    }
  }

  Future<void> _deleteClass(int index, ClassModel classModel) async {
    final shouldDelete = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete class?'),
        content: Text('Remove ${classModel.courseName} from your schedule?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (shouldDelete == true) {
      await _service.deleteClass(index);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'My Schedule',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            tooltip: 'Add a class',
            onPressed: _addClass,
            icon: const Icon(Icons.add_circle_outline),
          ),
          const SizedBox(width: 4),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _addClass,
        icon: const Icon(Icons.add),
        label: const Text('Add class'),
      ),
      body: FutureBuilder<void>(
        future: _initialization,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return _InitializationError(
              message: 'Could not open your local schedule: ${snapshot.error}',
              onRetry: _retryInitialization,
            );
          }

          return ValueListenableBuilder<Box<ClassModel>>(
            valueListenable: _service.box.listenable(),
            builder: (context, box, _) {
              final entries = <_IndexedClass>[
                for (var i = 0; i < box.length; i++)
                  if (box.getAt(i) != null)
                    _IndexedClass(index: i, classModel: box.getAt(i)!),
              ]..sort(_compareClasses);

              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Your classes, all in one place',
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(height: 16),
                        SegmentedButton<bool>(
                          segments: const [
                            ButtonSegment<bool>(
                              value: false,
                              label: Text('Day view'),
                              icon: Icon(Icons.today_outlined),
                            ),
                            ButtonSegment<bool>(
                              value: true,
                              label: Text('Week view'),
                              icon: Icon(Icons.calendar_view_week_outlined),
                            ),
                          ],
                          selected: <bool>{_showWeekView},
                          onSelectionChanged: (selection) {
                            _changeView(selection.first);
                          },
                        ),
                      ],
                    ),
                  ),
                  if (!_showWeekView) _buildDaySelector(),
                  Expanded(
                    child: entries.isEmpty
                        ? _EmptySchedule(onAdd: _addClass)
                        : _showWeekView
                            ? _buildWeekList(entries)
                            : _buildDayList(entries),
                  ),
                ],
              );
            },
          );
        },
      ),
    );
  }

  Widget _buildDaySelector() {
    return SizedBox(
      height: 58,
      child: ListView.separated(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        scrollDirection: Axis.horizontal,
        itemCount: _weekDays.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final day = _weekDays[index];
          return ChoiceChip(
            label: Text(day.substring(0, 3)),
            selected: _selectedDay == day,
            onSelected: (_) => setState(() => _selectedDay = day),
          );
        },
      ),
    );
  }

  Widget _buildWeekList(List<_IndexedClass> entries) {
    final grouped = <String, List<_IndexedClass>>{
      for (final day in _weekDays) day: <_IndexedClass>[],
    };
    for (final entry in entries) {
      grouped[entry.classModel.day]?.add(entry);
    }

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
      children: [
        for (final day in _weekDays)
          if (grouped[day]!.isNotEmpty) ...[
            _DayHeading(day: day, count: grouped[day]!.length),
            for (final entry in grouped[day]!)
              _ClassCard(
                classModel: entry.classModel,
                onEdit: () => _editClass(entry.index, entry.classModel),
                onDelete: () => _deleteClass(entry.index, entry.classModel),
              ),
          ],
      ],
    );
  }

  Widget _buildDayList(List<_IndexedClass> entries) {
    final dayEntries = entries
        .where((entry) => entry.classModel.day == _selectedDay)
        .toList();

    if (dayEntries.isEmpty) {
      return _EmptySchedule(
        message: 'No classes on $_selectedDay.',
        onAdd: _addClass,
      );
    }

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 100),
      children: [
        _DayHeading(day: _selectedDay, count: dayEntries.length),
        for (final entry in dayEntries)
          _ClassCard(
            classModel: entry.classModel,
            onEdit: () => _editClass(entry.index, entry.classModel),
            onDelete: () => _deleteClass(entry.index, entry.classModel),
          ),
      ],
    );
  }

  int _compareClasses(_IndexedClass a, _IndexedClass b) {
    final dayComparison = _weekDays
        .indexOf(a.classModel.day)
        .compareTo(_weekDays.indexOf(b.classModel.day));
    if (dayComparison != 0) return dayComparison;
    return _startTime(a.classModel.time).compareTo(_startTime(b.classModel.time));
  }

  String _startTime(String range) => range.split('-').first.trim();
}

class _IndexedClass {
  const _IndexedClass({required this.index, required this.classModel});

  final int index;
  final ClassModel classModel;
}

class _DayHeading extends StatelessWidget {
  const _DayHeading({required this.day, required this.count});

  final String day;
  final int count;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 16, 4, 8),
      child: Row(
        children: [
          Text(
            day,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: Theme.of(context).colorScheme.primary,
                ),
          ),
          const SizedBox(width: 8),
          Text(
            '$count ${count == 1 ? 'class' : 'classes'}',
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ],
      ),
    );
  }
}

class _ClassCard extends StatelessWidget {
  const _ClassCard({
    required this.classModel,
    required this.onEdit,
    required this.onDelete,
  });

  final ClassModel classModel;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 4,
              height: 62,
              decoration: BoxDecoration(
                color: theme.colorScheme.primary,
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    classModel.courseName,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 14,
                    runSpacing: 6,
                    children: [
                      _InfoLabel(
                        icon: Icons.access_time,
                        text: _displayTime(context, classModel.time),
                      ),
                      _InfoLabel(
                        icon: Icons.location_on_outlined,
                        text: classModel.room,
                      ),
                    ],
                  ),
                ],
              ),
            ),
            PopupMenuButton<String>(
              tooltip: 'Class actions',
              onSelected: (value) {
                if (value == 'edit') onEdit();
                if (value == 'delete') onDelete();
              },
              itemBuilder: (_) => const [
                PopupMenuItem(value: 'edit', child: Text('Edit')),
                PopupMenuItem(value: 'delete', child: Text('Delete')),
              ],
            ),
          ],
        ),
      ),
    );
  }

  String _displayTime(BuildContext context, String storedRange) {
    final parts = storedRange.split('-');
    if (parts.length != 2) return storedRange;

    TimeOfDay? parse(String value) {
      final pieces = value.trim().split(':');
      if (pieces.length != 2) return null;
      final hour = int.tryParse(pieces[0]);
      final minute = int.tryParse(pieces[1]);
      if (hour == null || minute == null || hour > 23 || minute > 59) {
        return null;
      }
      return TimeOfDay(hour: hour, minute: minute);
    }

    final start = parse(parts[0]);
    final end = parse(parts[1]);
    if (start == null || end == null) return storedRange;
    return '${start.format(context)} – ${end.format(context)}';
  }
}

class _InfoLabel extends StatelessWidget {
  const _InfoLabel({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 16, color: Theme.of(context).colorScheme.secondary),
        const SizedBox(width: 5),
        Flexible(child: Text(text, style: Theme.of(context).textTheme.bodySmall)),
      ],
    );
  }
}

class _EmptySchedule extends StatelessWidget {
  const _EmptySchedule({
    required this.onAdd,
    this.message = 'Your schedule is empty.',
  });

  final VoidCallback onAdd;
  final String message;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.event_note_outlined,
              size: 56,
              color: Theme.of(context).colorScheme.primary,
            ),
            const SizedBox(height: 12),
            Text(
              message,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 6),
            const Text(
              'Add your classes once and they will stay available offline.',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: onAdd,
              icon: const Icon(Icons.add),
              label: const Text('Add your first class'),
            ),
          ],
        ),
      ),
    );
  }
}

class _InitializationError extends StatelessWidget {
  const _InitializationError({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.error_outline, size: 44),
            const SizedBox(height: 12),
            Text(message, textAlign: TextAlign.center),
            const SizedBox(height: 12),
            FilledButton(onPressed: onRetry, child: const Text('Retry')),
          ],
        ),
      ),
    );
  }
}

class _ClassEditorDialog extends StatefulWidget {
  const _ClassEditorDialog({this.initialClass});

  final ClassModel? initialClass;

  @override
  State<_ClassEditorDialog> createState() => _ClassEditorDialogState();
}

class _ClassEditorDialogState extends State<_ClassEditorDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _courseController;
  late final TextEditingController _roomController;

  String _day = _weekDays.first;
  TimeOfDay _startTime = const TimeOfDay(hour: 9, minute: 0);
  TimeOfDay _endTime = const TimeOfDay(hour: 10, minute: 0);

  @override
  void initState() {
    super.initState();
    final existing = widget.initialClass;
    _courseController = TextEditingController(text: existing?.courseName ?? '');
    _roomController = TextEditingController(text: existing?.room ?? '');

    if (existing != null) {
      _day = existing.day;
      final parts = existing.time.split('-');
      if (parts.length == 2) {
        _startTime = _parseTime(parts[0]) ?? _startTime;
        _endTime = _parseTime(parts[1]) ?? _endTime;
      }
    }
  }

  TimeOfDay? _parseTime(String value) {
    final parts = value.trim().split(':');
    if (parts.length != 2) return null;
    final hour = int.tryParse(parts[0]);
    final minute = int.tryParse(parts[1]);
    if (hour == null || minute == null || hour > 23 || minute > 59) {
      return null;
    }
    return TimeOfDay(hour: hour, minute: minute);
  }

  String _storedTime(TimeOfDay value) =>
      '${value.hour.toString().padLeft(2, '0')}:${value.minute.toString().padLeft(2, '0')}';

  Future<void> _chooseTime({required bool isStart}) async {
    final selected = await showTimePicker(
      context: context,
      initialTime: isStart ? _startTime : _endTime,
    );
    if (selected != null) {
      setState(() {
        if (isStart) {
          _startTime = selected;
        } else {
          _endTime = selected;
        }
      });
    }
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;

    final startMinutes = _startTime.hour * 60 + _startTime.minute;
    final endMinutes = _endTime.hour * 60 + _endTime.minute;
    if (endMinutes <= startMinutes) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('End time must be after start time.')),
      );
      return;
    }

    Navigator.pop(
      context,
      ClassModel(
        courseName: _courseController.text.trim(),
        day: _day,
        time: '${_storedTime(_startTime)}-${_storedTime(_endTime)}',
        room: _roomController.text.trim(),
      ),
    );
  }

  @override
  void dispose() {
    _courseController.dispose();
    _roomController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.initialClass != null;

    return AlertDialog(
      title: Text(isEditing ? 'Edit class' : 'Add a class'),
      content: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: _courseController,
                textCapitalization: TextCapitalization.words,
                decoration: const InputDecoration(
                  labelText: 'Course name',
                  prefixIcon: Icon(Icons.menu_book_outlined),
                  border: OutlineInputBorder(),
                ),
                validator: (value) => value == null || value.trim().isEmpty
                    ? 'Enter a course name'
                    : null,
              ),
              const SizedBox(height: 14),
              DropdownButtonFormField<String>(
                value: _day,
                decoration: const InputDecoration(
                  labelText: 'Day',
                  prefixIcon: Icon(Icons.calendar_today_outlined),
                  border: OutlineInputBorder(),
                ),
                items: _weekDays
                    .map((day) => DropdownMenuItem(value: day, child: Text(day)))
                    .toList(),
                onChanged: (value) {
                  if (value != null) setState(() => _day = value);
                },
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => _chooseTime(isStart: true),
                      child: Column(
                        children: [
                          const Text('Starts'),
                          Text(_startTime.format(context)),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => _chooseTime(isStart: false),
                      child: Column(
                        children: [
                          const Text('Ends'),
                          Text(_endTime.format(context)),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _roomController,
                textCapitalization: TextCapitalization.characters,
                decoration: const InputDecoration(
                  labelText: 'Room',
                  prefixIcon: Icon(Icons.location_on_outlined),
                  border: OutlineInputBorder(),
                ),
                validator: (value) => value == null || value.trim().isEmpty
                    ? 'Enter a room'
                    : null,
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: _save,
          child: Text(isEditing ? 'Save changes' : 'Add class'),
        ),
      ],
    );
  }
}