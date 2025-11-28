import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'database_service.dart';

class AuthService {
  final Dio _dio = Dio();
  final String _baseUrl = 'http://10.0.2.2:5000/api'; // Android Emulator localhost

  Future<bool> login(String employeeId, String password) async {
    try {
      final response = await _dio.post('$_baseUrl/auth/login', data: {
        'employeeId': employeeId,
        'password': password,
      });

      if (response.statusCode == 200) {
        final data = response.data;
        final token = data['token'];
        final teacher = data['teacher'];

        // Save Token & User Info Locally
        var box = Hive.box(DatabaseService.settingsBoxName);
        await box.put('token', token);
        await box.put('teacherId', teacher['id']);
        await box.put('schoolId', teacher['school']['_id']);
        await box.put('schoolLat', teacher['school']['location']['lat']);
        await box.put('schoolLng', teacher['school']['location']['lng']);

        return true;
      }
      return false;
    } catch (e) {
      print('Login Failed: $e');
      return false;
    }
  }

  Future<void> logout() async {
    var box = Hive.box(DatabaseService.settingsBoxName);
    await box.clear();
  }

  bool get isLoggedIn {
    var box = Hive.box(DatabaseService.settingsBoxName);
    return box.containsKey('token');
  }
}
