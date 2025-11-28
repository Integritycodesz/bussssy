import 'package:hive_flutter/hive_flutter.dart';
import '../models/student.dart';
import '../models/attendance.dart';

class DatabaseService {
  static const String studentBoxName = 'students';
  static const String attendanceBoxName = 'attendance';
  static const String settingsBoxName = 'settings';

  Future<void> init() async {
    // Register Adapters
    // Hive.registerAdapter(StudentAdapter());
    // Hive.registerAdapter(AttendanceRecordAdapter());
    // Hive.registerAdapter(DailyAttendanceAdapter());

    await Hive.openBox<Student>(studentBoxName);
    await Hive.openBox<DailyAttendance>(attendanceBoxName);
    await Hive.openBox(settingsBoxName);
  }

  // --- Student Operations ---
  Box<Student> get studentBox => Hive.box<Student>(studentBoxName);

  Future<void> saveStudents(List<Student> students) async {
    await studentBox.clear(); // Simple strategy: replace all on sync
    await studentBox.addAll(students);
  }

  List<Student> getStudentsByClass(String className) {
    return studentBox.values.where((s) => s.className == className).toList();
  }

  // --- Attendance Operations ---
  Box<DailyAttendance> get attendanceBox => Hive.box<DailyAttendance>(attendanceBoxName);

  Future<void> saveAttendance(DailyAttendance attendance) async {
    // Check if exists for this day/class
    final key = '${attendance.className}_${attendance.date.toIso8601String().split('T')[0]}';
    await attendanceBox.put(key, attendance);
  }

  List<DailyAttendance> getUnsyncedAttendance() {
    return attendanceBox.values.where((a) => !a.isSynced).toList();
  }

  Future<void> markAsSynced(String key) async {
    final attendance = attendanceBox.get(key);
    if (attendance != null) {
      attendance.isSynced = true;
      await attendance.save();
    }
  }
}
