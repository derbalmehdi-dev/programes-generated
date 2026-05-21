import 'package:flutter/material.dart';

class AppConstants {
  // API Configuration
  static const String baseUrl = 'http://localhost:8000';
  // For Android Emulator: 'http://10.0.2.2:8000'
  // For iOS Simulator: 'http://localhost:8000'
  // For Physical Device: 'http://YOUR_IP:8000'

  // Days of the week
  static const List<String> weekDays = [
    'Monday',
    'Tuesday',
    'Wednesday',
    'Thursday',
    'Friday',
    'Saturday',
  ];

  // Time slots (8:00 AM to 6:00 PM)
  static const List<String> timeSlots = [
    '08:00',
    '09:00',
    '10:00',
    '11:00',
    '12:00',
    '13:00',
    '14:00',
    '15:00',
    '16:00',
    '17:00',
    '18:00',
  ];

  // Module types
  static const List<String> moduleTypes = [
    'lecture',
    'lab',
    'tutorial',
    'seminar',
  ];

  // Session durations
  static const List<double> sessionDurations = [1.0, 1.5, 2.0, 2.5, 3.0];

  // Years
  static const List<String> years = ['1', '2', '3', '4', '5'];

  // App Colors
  static const Color primaryColor = Color(0xFF1565C0);
  static const Color secondaryColor = Color(0xFF42A5F5);
  static const Color accentColor = Color(0xFF64B5F6);
  static const Color backgroundColor = Color(0xFFF5F5F5);
  static const Color cardColor = Colors.white;
  static const Color errorColor = Color(0xFFD32F2F);
  static const Color successColor = Color(0xFF388E3C);
  static const Color warningColor = Color(0xFFF57C00);

  // Session type colors
  static const Map<String, Color> sessionTypeColors = {
    'lecture': Color(0xFF1976D2),
    'lab': Color(0xFF388E3C),
    'tutorial': Color(0xFFF57C00),
    'seminar': Color(0xFF7B1FA2),
  };

  // Grid dimensions
  static const double cellWidth = 150.0;
  static const double cellHeight = 80.0;
  static const double timeColumnWidth = 80.0;

  // Storage keys
  static const String professorsKey = 'professors';
  static const String modulesKey = 'modules';
  static const String classesKey = 'classes';
  static const String lastScheduleKey = 'last_schedule';
}
