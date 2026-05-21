import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/professor.dart';
import '../models/module.dart';
import '../models/student_class.dart';
import '../models/timetable.dart';
import '../utils/constants.dart';

class StorageService {
  SharedPreferences? _prefs;

  Future<SharedPreferences> get prefs async {
    _prefs ??= await SharedPreferences.getInstance();
    return _prefs!;
  }

  // Professors
  Future<void> saveProfessors(List<Professor> professors) async {
    final p = await prefs;
    final jsonList = professors
        .map((prof) => jsonEncode(prof.toJson()))
        .toList();
    await p.setStringList(AppConstants.professorsKey, jsonList);
  }

  Future<List<Professor>> loadProfessors() async {
    final p = await prefs;
    final jsonList = p.getStringList(AppConstants.professorsKey) ?? [];
    return jsonList
        .map((json) => Professor.fromJson(jsonDecode(json)))
        .toList();
  }

  Future<void> addProfessor(Professor professor) async {
    final professors = await loadProfessors();
    professors.add(professor);
    await saveProfessors(professors);
  }

  Future<void> updateProfessor(Professor professor) async {
    final professors = await loadProfessors();
    final index = professors.indexWhere((p) => p.id == professor.id);
    if (index != -1) {
      professors[index] = professor;
      await saveProfessors(professors);
    }
  }

  Future<void> deleteProfessor(String id) async {
    final professors = await loadProfessors();
    professors.removeWhere((p) => p.id == id);
    await saveProfessors(professors);
  }

  // Modules
  Future<void> saveModules(List<Module> modules) async {
    final p = await prefs;
    final jsonList = modules.map((mod) => jsonEncode(mod.toJson())).toList();
    await p.setStringList(AppConstants.modulesKey, jsonList);
  }

  Future<List<Module>> loadModules() async {
    final p = await prefs;
    final jsonList = p.getStringList(AppConstants.modulesKey) ?? [];
    return jsonList.map((json) => Module.fromJson(jsonDecode(json))).toList();
  }

  Future<void> addModule(Module module) async {
    final modules = await loadModules();
    modules.add(module);
    await saveModules(modules);
  }

  Future<void> updateModule(Module module) async {
    final modules = await loadModules();
    final index = modules.indexWhere((m) => m.id == module.id);
    if (index != -1) {
      modules[index] = module;
      await saveModules(modules);
    }
  }

  Future<void> deleteModule(String id) async {
    final modules = await loadModules();
    modules.removeWhere((m) => m.id == id);
    await saveModules(modules);
  }

  // Classes
  Future<void> saveClasses(List<StudentClass> classes) async {
    final p = await prefs;
    final jsonList = classes.map((cls) => jsonEncode(cls.toJson())).toList();
    await p.setStringList(AppConstants.classesKey, jsonList);
  }

  Future<List<StudentClass>> loadClasses() async {
    final p = await prefs;
    final jsonList = p.getStringList(AppConstants.classesKey) ?? [];
    return jsonList
        .map((json) => StudentClass.fromJson(jsonDecode(json)))
        .toList();
  }

  Future<void> addClass(StudentClass studentClass) async {
    final classes = await loadClasses();
    classes.add(studentClass);
    await saveClasses(classes);
  }

  Future<void> updateClass(StudentClass studentClass) async {
    final classes = await loadClasses();
    final index = classes.indexWhere((c) => c.id == studentClass.id);
    if (index != -1) {
      classes[index] = studentClass;
      await saveClasses(classes);
    }
  }

  Future<void> deleteClass(String id) async {
    final classes = await loadClasses();
    classes.removeWhere((c) => c.id == id);
    await saveClasses(classes);
  }

  // Last Schedule
  Future<void> saveLastSchedule(Timetable timetable) async {
    final p = await prefs;
    final json = jsonEncode({
      'success': timetable.success,
      'schedule': timetable.sessions.map((s) => s.toJson()).toList(),
      'metrics': timetable.metrics != null
          ? {
              'total_sessions': timetable.metrics!.totalSessions,
              'average_professor_working_days':
                  timetable.metrics!.averageProfessorWorkingDays,
              'professors_count': timetable.metrics!.professorsCount,
              'modules_count': timetable.metrics!.modulesCount,
              'classes_count': timetable.metrics!.classesCount,
            }
          : null,
      'message': timetable.message,
    });
    await p.setString(AppConstants.lastScheduleKey, json);
  }

  Future<Timetable?> loadLastSchedule() async {
    final p = await prefs;
    final json = p.getString(AppConstants.lastScheduleKey);
    if (json == null) return null;
    return Timetable.fromJson(jsonDecode(json));
  }

  Future<void> clearAll() async {
    final p = await prefs;
    await p.clear();
  }
}
