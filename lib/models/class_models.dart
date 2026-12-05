import 'package:hive/hive.dart';

/// A class in the student's personal timetable.
///
/// [time] is stored as a 24-hour range, for example "09:00-10:30".
/// Keeping it as a string makes the model simple and easy to persist offline.
class ClassModel {
  final String courseName;
  final String day;
  final String time;
  final String room;

  const ClassModel({
    required this.courseName,
    required this.day,
    required this.time,
    required this.room,
  });
}

/// Manually maintained Hive adapter. This avoids requiring generated files.
class ClassModelAdapter extends TypeAdapter<ClassModel> {
  @override
  final int typeId = 1;

  @override
  ClassModel read(BinaryReader reader) {
    final fieldCount = reader.readByte();
    final fields = <int, dynamic>{};

    for (var i = 0; i < fieldCount; i++) {
      fields[reader.readByte()] = reader.read();
    }

    return ClassModel(
      courseName: fields[0] as String,
      day: fields[1] as String,
      time: fields[2] as String,
      room: fields[3] as String,
    );
  }

  @override
  void write(BinaryWriter writer, ClassModel obj) {
    writer
      ..writeByte(4)
      ..writeByte(0)
      ..write(obj.courseName)
      ..writeByte(1)
      ..write(obj.day)
      ..writeByte(2)
      ..write(obj.time)
      ..writeByte(3)
      ..write(obj.room);
  }
}