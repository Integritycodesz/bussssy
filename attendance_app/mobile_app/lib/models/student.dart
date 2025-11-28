import 'package:hive/hive.dart';

part 'student.g.dart';

@HiveType(typeId: 1)
class Student extends HiveObject {
  @HiveField(0)
  final String id; // MongoDB ID

  @HiveField(1)
  final String name;

  @HiveField(2)
  final String rollNumber;

  @HiveField(3)
  final String className;

  @HiveField(4)
  final String gender;

  Student({
    required this.id,
    required this.name,
    required this.rollNumber,
    required this.className,
    required this.gender,
  });

  factory Student.fromJson(Map<String, dynamic> json) {
    return Student(
      id: json['_id'],
      name: json['name'],
      rollNumber: json['rollNumber'],
      className: json['class'],
      gender: json['gender'],
    );
  }
}
