import 'package:hive/hive.dart';

part 'attendance.g.dart';

@HiveType(typeId: 2)
class AttendanceRecord extends HiveObject {
  @HiveField(0)
  final String studentId;

  @HiveField(1)
  String status; // Present, Absent, Leave

  @HiveField(2)
  final DateTime timestamp;

  AttendanceRecord({
    required this.studentId,
    required this.status,
    required this.timestamp,
  });
}

@HiveType(typeId: 3)
class DailyAttendance extends HiveObject {
  @HiveField(0)
  final String className;

  @HiveField(1)
  final DateTime date;

  @HiveField(2)
  final List<AttendanceRecord> records;

  @HiveField(3)
  bool isSynced;

  DailyAttendance({
    required this.className,
    required this.date,
    required this.records,
    this.isSynced = false,
  });
}
