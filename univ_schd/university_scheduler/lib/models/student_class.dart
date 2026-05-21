import 'package:equatable/equatable.dart';

class StudentClass extends Equatable {
  final String id;
  final String name;
  final int studentCount;
  final List<String> moduleIds;
  final String year;
  final String program;

  const StudentClass({
    required this.id,
    required this.name,
    required this.studentCount,
    required this.moduleIds,
    required this.year,
    required this.program,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'student_count': studentCount,
    'module_ids': moduleIds,
    'year': year,
    'program': program,
  };

  factory StudentClass.fromJson(Map<String, dynamic> json) => StudentClass(
    id: json['id'] as String,
    name: json['name'] as String,
    studentCount: json['student_count'] as int,
    moduleIds: List<String>.from(json['module_ids'] ?? []),
    year: json['year'] as String,
    program: json['program'] as String,
  );

  StudentClass copyWith({
    String? id,
    String? name,
    int? studentCount,
    List<String>? moduleIds,
    String? year,
    String? program,
  }) {
    return StudentClass(
      id: id ?? this.id,
      name: name ?? this.name,
      studentCount: studentCount ?? this.studentCount,
      moduleIds: moduleIds ?? this.moduleIds,
      year: year ?? this.year,
      program: program ?? this.program,
    );
  }

  @override
  List<Object?> get props => [id, name, studentCount, moduleIds, year, program];
}
