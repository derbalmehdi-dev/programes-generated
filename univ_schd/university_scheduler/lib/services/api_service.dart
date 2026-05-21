import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/professor.dart';
import '../models/module.dart';
import '../models/student_class.dart';
import '../models/timetable.dart';
import '../utils/constants.dart';

class ApiService {
  final String baseUrl;

  ApiService({String? baseUrl}) : baseUrl = baseUrl ?? AppConstants.baseUrl;

  Future<bool> checkHealth() async {
    try {
      final response = await http
          .get(Uri.parse('$baseUrl/health'))
          .timeout(const Duration(seconds: 5));
      return response.statusCode == 200;
    } catch (e) {
      return false;
    }
  }

  Future<Timetable> generateSchedule({
    required List<Professor> professors,
    required List<Module> modules,
    required List<StudentClass> classes,
  }) async {
    try {
      final response = await http
          .post(
            Uri.parse('$baseUrl/generate-schedule'),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({
              'professors': professors.map((p) => p.toJson()).toList(),
              'modules': modules.map((m) => m.toJson()).toList(),
              'classes': classes.map((c) => c.toJson()).toList(),
            }),
          )
          .timeout(const Duration(seconds: 120));

      if (response.statusCode == 200) {
        return Timetable.fromJson(jsonDecode(response.body));
      } else {
        final error = jsonDecode(response.body);
        throw Exception(error['detail'] ?? 'Failed to generate schedule');
      }
    } catch (e) {
      if (e is Exception) {
        rethrow;
      }
      throw Exception('Error connecting to server: $e');
    }
  }

  Future<Map<String, dynamic>> validateInput({
    required List<Professor> professors,
    required List<Module> modules,
    required List<StudentClass> classes,
  }) async {
    try {
      final response = await http
          .post(
            Uri.parse('$baseUrl/validate-input'),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({
              'professors': professors.map((p) => p.toJson()).toList(),
              'modules': modules.map((m) => m.toJson()).toList(),
              'classes': classes.map((c) => c.toJson()).toList(),
            }),
          )
          .timeout(const Duration(seconds: 30));

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        throw Exception('Failed to validate input');
      }
    } catch (e) {
      if (e is Exception) {
        rethrow;
      }
      throw Exception('Error connecting to server: $e');
    }
  }

  Future<Map<String, dynamic>> checkConflicts({
    required List<Professor> professors,
    required List<Module> modules,
    required List<StudentClass> classes,
  }) async {
    try {
      final response = await http
          .post(
            Uri.parse('$baseUrl/check-conflicts'),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({
              'professors': professors.map((p) => p.toJson()).toList(),
              'modules': modules.map((m) => m.toJson()).toList(),
              'classes': classes.map((c) => c.toJson()).toList(),
            }),
          )
          .timeout(const Duration(seconds: 30));

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        throw Exception('Failed to check conflicts');
      }
    } catch (e) {
      if (e is Exception) {
        rethrow;
      }
      throw Exception('Error connecting to server: $e');
    }
  }
}
