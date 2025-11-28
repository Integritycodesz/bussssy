import 'package:flutter/material.dart';
import '../models/student.dart';
import '../models/attendance.dart';
import '../services/database_service.dart';
import '../services/sync_service.dart';

class AttendanceScreen extends StatefulWidget {
  final String className;
  const AttendanceScreen({super.key, required this.className});

  @override
  State<AttendanceScreen> createState() => _AttendanceScreenState();
}

class _AttendanceScreenState extends State<AttendanceScreen> {
  final DatabaseService _dbService = DatabaseService();
  late SyncService _syncService;
  List<Student> _students = [];
  final Map<String, String> _attendanceStatus = {}; // studentId -> Status
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _syncService = SyncService(_dbService);
    _loadStudents();
  }

  Future<void> _loadStudents() async {
    // 1. Try to fetch from local DB
    var students = _dbService.getStudentsByClass(widget.className);
    
    // 2. If empty, try to fetch from server (if online)
    if (students.isEmpty) {
      await _syncService.fetchStudents('SCHOOL_ID_PLACEHOLDER', widget.className); // TODO: Get real School ID
      students = _dbService.getStudentsByClass(widget.className);
    }

    setState(() {
      _students = students;
      // Initialize all as Present by default
      for (var s in _students) {
        _attendanceStatus[s.id] = 'Present';
      }
      _isLoading = false;
    });
  }

  Future<void> _submitAttendance() async {
    setState(() => _isLoading = true);

    // 1. Create Attendance Records
    final records = _students.map((s) {
      return AttendanceRecord(
        studentId: s.id,
        status: _attendanceStatus[s.id]!,
        timestamp: DateTime.now(),
      );
    }).toList();

    // 2. Create Daily Attendance Object
    final dailyAttendance = DailyAttendance(
      className: widget.className,
      date: DateTime.now(),
      records: records,
      isSynced: false,
    );

    // 3. Save Locally
    await _dbService.saveAttendance(dailyAttendance);

    // 4. Try to Sync immediately
    await _syncService.pushAttendance();

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Attendance Saved Successfully!')),
      );
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Class ${widget.className} Attendance'),
        actions: [
          IconButton(
            icon: const Icon(Icons.cloud_sync),
            onPressed: () async {
               await _syncService.pushAttendance();
               ScaffoldMessenger.of(context).showSnackBar(
                 const SnackBar(content: Text('Sync Triggered')),
               );
            },
          )
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _students.isEmpty
              ? const Center(child: Text('No students found. Sync first?'))
              : ListView.builder(
                  itemCount: _students.length,
                  itemBuilder: (context, index) {
                    final student = _students[index];
                    return Card(
                      margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      child: ListTile(
                        leading: CircleAvatar(child: Text(student.rollNumber)),
                        title: Text(student.name),
                        subtitle: Text(student.gender),
                        trailing: DropdownButton<String>(
                          value: _attendanceStatus[student.id],
                          items: ['Present', 'Absent', 'Leave']
                              .map((status) => DropdownMenuItem(
                                    value: status,
                                    child: Text(
                                      status,
                                      style: TextStyle(
                                        color: status == 'Present'
                                            ? Colors.green
                                            : status == 'Absent'
                                                ? Colors.red
                                                : Colors.orange,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ))
                              .toList(),
                          onChanged: (val) {
                            if (val != null) {
                              setState(() {
                                _attendanceStatus[student.id] = val;
                              });
                            }
                          },
                        ),
                      ),
                    );
                  },
                ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _students.isEmpty ? null : _submitAttendance,
        label: const Text('Submit Attendance'),
        icon: const Icon(Icons.check),
      ),
    );
  }
}
