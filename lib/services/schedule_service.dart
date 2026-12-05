import 'package:hive_flutter/hive_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/class_models.dart';

/// Owns the local schedule database and the schedule-view preference.
///
/// No Firebase or network calls are made here: all schedule CRUD operations
/// work on the device and remain available in airplane mode.
class ScheduleService {
  static const String boxName = 'classScheduleBox';
  static const String _viewPreferenceKey = 'schedule_show_week_view';
  static Future<void>? _hiveInitialization;

  Box<ClassModel>? _box;

  Box<ClassModel> get box {
    final currentBox = _box;
    if (currentBox == null || !currentBox.isOpen) {
      throw StateError('ScheduleService has not been initialized.');
    }
    return currentBox;
  }

  Future<void> initialize() async {
    // Hive is only used by this feature in the supplied project.
    _hiveInitialization ??= Hive.initFlutter();
    await _hiveInitialization;

    if (!Hive.isAdapterRegistered(1)) {
      Hive.registerAdapter(ClassModelAdapter());
    }

    _box = Hive.isBoxOpen(boxName)
        ? Hive.box<ClassModel>(boxName)
        : await Hive.openBox<ClassModel>(boxName);
  }

  List<ClassModel> getClasses() => box.values.toList(growable: false);

  Future<void> addClass(ClassModel classModel) async {
    await box.add(classModel);
  }

  Future<void> updateClass(int index, ClassModel classModel) async {
    if (index < 0 || index >= box.length) {
      throw StateError('Invalid schedule class index: $index');
    }
    await box.putAt(index, classModel);
  }

  Future<void> deleteClass(int index) async {
    if (index < 0 || index >= box.length) {
      throw StateError('Invalid schedule class index: $index');
    }
    await box.deleteAt(index);
  }

  Future<bool> loadWeekViewPreference() async {
    final preferences = await SharedPreferences.getInstance();
    return preferences.getBool(_viewPreferenceKey) ?? true;
  }

  Future<void> saveWeekViewPreference(bool showWeekView) async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.setBool(_viewPreferenceKey, showWeekView);
  }
}