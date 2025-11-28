import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'database_service.dart';
import '../models/attendance.dart';
import '../models/student.dart';

class SyncService {
  final DatabaseService _dbService;
  final Dio _dio;
  final String _baseUrl = 'http://10.0.2.2:5000/api'; // Android Emulator localhost

  SyncService(this._dbService) : _dio = Dio();

  // Check connectivity
  Future<bool> get isOnline async {
    var connectivityResult = await (Connectivity().checkConnectivity());
    return connectivityResult != ConnectivityResult.none;
  }

  // 1. Push Unsynced Attendance
  Future<void> pushAttendance() async {
    if (!await isOnline) return;

    final unsynced = _dbService.getUnsyncedAttendance();
    if (unsynced.isEmpty) return;

    try {
      // Convert Hive objects to JSON
      final records = unsynced.map((a) => {
        'className': a.className,
        'date': a.date.toIso8601String(),
        'records': a.records.map((r) => {
          'studentId': r.studentId,
          'status': r.status,
          'timestamp': r.timestamp.toIso8601String(),
        }).toList(),
        // 'teacherId': '...', // Should be injected from Auth State
        // 'schoolId': '...',
      }).toList();

      final response = await _dio.post('$_baseUrl/attendance/sync', data: {
        'records': records
      });

      if (response.statusCode == 200) {
        // Mark as synced locally
        // Note: In a real app, we'd match IDs returned by server.
        // For now, we assume success means all sent were synced.
        for (var item in unsynced) {
          // We need a key to save it back. 
          // In DatabaseService, we need a method to update the object directly since it extends HiveObject
          item.isSynced = true;
          await item.save(); 
        }
        print('Sync Successful: ${unsynced.length} records pushed.');
      }
    } catch (e) {
      print('Sync Failed: $e');
    }
  }

  // 2. Pull Student List
  Future<void> fetchStudents(String schoolId, String className) async {
    if (!await isOnline) return;

    try {
      final response = await _dio.get('$_baseUrl/attendance/students', queryParameters: {
        'schoolId': schoolId,
        'className': className
      });

      if (response.statusCode == 200) {
        final List<dynamic> data = response.data;
        final students = data.map((json) => Student.fromJson(json)).toList();
        
        await _dbService.saveStudents(students);
        print('Fetched ${students.length} students.');
      }
    } catch (e) {
      print('Fetch Students Failed: $e');
    }
  }
}
