import 'package:equatable/equatable.dart';

class Professor extends Equatable {
  final String id;
  final String name;
  final List<String> moduleIds;
  final Map<String, List<String>> unavailableSlots;
  final int maxHoursPerDay;
  final List<String> preferredDays;

  const Professor({
    required this.id,
    required this.name,
    required this.moduleIds,
    this.unavailableSlots = const {},
    this.maxHoursPerDay = 8,
    this.preferredDays = const [],
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'module_ids': moduleIds,
    'unavailable_slots': unavailableSlots,
    'max_hours_per_day': maxHoursPerDay,
    'preferred_days': preferredDays,
  };

  factory Professor.fromJson(Map<String, dynamic> json) => Professor(
    id: json['id'] as String,
    name: json['name'] as String,
    moduleIds: List<String>.from(json['module_ids'] ?? []),
    unavailableSlots: Map<String, List<String>>.from(
      (json['unavailable_slots'] as Map<String, dynamic>?)?.map(
            (k, v) => MapEntry(k, List<String>.from(v)),
          ) ??
          {},
    ),
    maxHoursPerDay: json['max_hours_per_day'] as int? ?? 8,
    preferredDays: List<String>.from(json['preferred_days'] ?? []),
  );

  Professor copyWith({
    String? id,
    String? name,
    List<String>? moduleIds,
    Map<String, List<String>>? unavailableSlots,
    int? maxHoursPerDay,
    List<String>? preferredDays,
  }) {
    return Professor(
      id: id ?? this.id,
      name: name ?? this.name,
      moduleIds: moduleIds ?? this.moduleIds,
      unavailableSlots: unavailableSlots ?? this.unavailableSlots,
      maxHoursPerDay: maxHoursPerDay ?? this.maxHoursPerDay,
      preferredDays: preferredDays ?? this.preferredDays,
    );
  }

  @override
  List<Object?> get props => [
    id,
    name,
    moduleIds,
    unavailableSlots,
    maxHoursPerDay,
    preferredDays,
  ];
}
