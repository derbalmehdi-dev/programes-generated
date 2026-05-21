import 'package:equatable/equatable.dart';

class Session extends Equatable {
  final String moduleId;
  final String moduleName;
  final String professorId;
  final String professorName;
  final String classId;
  final String className;
  final String day;
  final String startTime;
  final String endTime;
  final String? roomId;

  const Session({
    required this.moduleId,
    required this.moduleName,
    required this.professorId,
    required this.professorName,
    required this.classId,
    required this.className,
    required this.day,
    required this.startTime,
    required this.endTime,
    this.roomId,
  });

  Map<String, dynamic> toJson() => {
    'module_id': moduleId,
    'module_name': moduleName,
    'professor_id': professorId,
    'professor_name': professorName,
    'class_id': classId,
    'class_name': className,
    'day': day,
    'start_time': startTime,
    'end_time': endTime,
    'room_id': roomId,
  };

  factory Session.fromJson(Map<String, dynamic> json) => Session(
    moduleId: json['module_id'] as String,
    moduleName: json['module_name'] as String,
    professorId: json['professor_id'] as String,
    professorName: json['professor_name'] as String,
    classId: json['class_id'] as String,
    className: json['class_name'] as String,
    day: json['day'] as String,
    startTime: json['start_time'] as String,
    endTime: json['end_time'] as String,
    roomId: json['room_id'] as String?,
  );

  Session copyWith({
    String? moduleId,
    String? moduleName,
    String? professorId,
    String? professorName,
    String? classId,
    String? className,
    String? day,
    String? startTime,
    String? endTime,
    String? roomId,
  }) {
    return Session(
      moduleId: moduleId ?? this.moduleId,
      moduleName: moduleName ?? this.moduleName,
      professorId: professorId ?? this.professorId,
      professorName: professorName ?? this.professorName,
      classId: classId ?? this.classId,
      className: className ?? this.className,
      day: day ?? this.day,
      startTime: startTime ?? this.startTime,
      endTime: endTime ?? this.endTime,
      roomId: roomId ?? this.roomId,
    );
  }

  @override
  List<Object?> get props => [
    moduleId,
    moduleName,
    professorId,
    professorName,
    classId,
    className,
    day,
    startTime,
    endTime,
    roomId,
  ];
}
