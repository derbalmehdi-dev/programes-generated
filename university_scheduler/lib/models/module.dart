import 'package:equatable/equatable.dart';

class Module extends Equatable {
  final String id;
  final String name;
  final String code;
  final String professorId;
  final int sessionsPerWeek;
  final double durationHours;
  final String type;
  final List<String> classIds;

  const Module({
    required this.id,
    required this.name,
    required this.code,
    required this.professorId,
    required this.sessionsPerWeek,
    required this.durationHours,
    required this.type,
    required this.classIds,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'code': code,
    'professor_id': professorId,
    'sessions_per_week': sessionsPerWeek,
    'duration_hours': durationHours,
    'type': type,
    'class_ids': classIds,
  };

  factory Module.fromJson(Map<String, dynamic> json) => Module(
    id: json['id'] as String,
    name: json['name'] as String,
    code: json['code'] as String,
    professorId: json['professor_id'] as String,
    sessionsPerWeek: json['sessions_per_week'] as int,
    durationHours: (json['duration_hours'] as num).toDouble(),
    type: json['type'] as String,
    classIds: List<String>.from(json['class_ids'] ?? []),
  );

  Module copyWith({
    String? id,
    String? name,
    String? code,
    String? professorId,
    int? sessionsPerWeek,
    double? durationHours,
    String? type,
    List<String>? classIds,
  }) {
    return Module(
      id: id ?? this.id,
      name: name ?? this.name,
      code: code ?? this.code,
      professorId: professorId ?? this.professorId,
      sessionsPerWeek: sessionsPerWeek ?? this.sessionsPerWeek,
      durationHours: durationHours ?? this.durationHours,
      type: type ?? this.type,
      classIds: classIds ?? this.classIds,
    );
  }

  @override
  List<Object?> get props => [
    id,
    name,
    code,
    professorId,
    sessionsPerWeek,
    durationHours,
    type,
    classIds,
  ];
}
