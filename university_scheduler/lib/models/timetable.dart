import 'package:equatable/equatable.dart';
import 'session.dart';

class ScheduleMetrics extends Equatable {
  final int totalSessions;
  final double averageProfessorWorkingDays;
  final int professorsCount;
  final int modulesCount;
  final int classesCount;

  const ScheduleMetrics({
    required this.totalSessions,
    required this.averageProfessorWorkingDays,
    required this.professorsCount,
    required this.modulesCount,
    required this.classesCount,
  });

  factory ScheduleMetrics.fromJson(Map<String, dynamic> json) =>
      ScheduleMetrics(
        totalSessions: json['total_sessions'] as int,
        averageProfessorWorkingDays:
            (json['average_professor_working_days'] as num).toDouble(),
        professorsCount: json['professors_count'] as int,
        modulesCount: json['modules_count'] as int,
        classesCount: json['classes_count'] as int,
      );

  @override
  List<Object?> get props => [
    totalSessions,
    averageProfessorWorkingDays,
    professorsCount,
    modulesCount,
    classesCount,
  ];
}

class Timetable extends Equatable {
  final bool success;
  final List<Session> sessions;
  final ScheduleMetrics? metrics;
  final String? message;

  const Timetable({
    required this.success,
    required this.sessions,
    this.metrics,
    this.message,
  });

  factory Timetable.fromJson(Map<String, dynamic> json) => Timetable(
    success: json['success'] as bool,
    sessions:
        (json['schedule'] as List<dynamic>?)
            ?.map((s) => Session.fromJson(s as Map<String, dynamic>))
            .toList() ??
        [],
    metrics: json['metrics'] != null
        ? ScheduleMetrics.fromJson(json['metrics'] as Map<String, dynamic>)
        : null,
    message: json['message'] as String?,
  );

  @override
  List<Object?> get props => [success, sessions, metrics, message];
}
