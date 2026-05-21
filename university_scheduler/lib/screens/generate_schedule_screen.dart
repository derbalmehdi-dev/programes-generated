import 'package:flutter/material.dart';
import '../models/professor.dart';
import '../models/module.dart';
import '../models/student_class.dart';
import '../models/timetable.dart';
import '../services/api_service.dart';
import '../services/storage_service.dart';
import '../utils/constants.dart';

class GenerateScheduleScreen extends StatefulWidget {
  const GenerateScheduleScreen({super.key});

  @override
  State<GenerateScheduleScreen> createState() => _GenerateScheduleScreenState();
}

class _GenerateScheduleScreenState extends State<GenerateScheduleScreen> {
  final StorageService _storage = StorageService();
  final ApiService _api = ApiService();

  List<Professor> _professors = [];
  List<Module> _modules = [];
  List<StudentClass> _classes = [];

  bool _isLoading = true;
  bool _isGenerating = false;
  bool _isServerOnline = false;
  String? _errorMessage;
  Timetable? _generatedTimetable;

  @override
  void initState() {
    super.initState();
    _loadData();
    _checkServer();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    final professors = await _storage.loadProfessors();
    final modules = await _storage.loadModules();
    final classes = await _storage.loadClasses();
    setState(() {
      _professors = professors;
      _modules = modules;
      _classes = classes;
      _isLoading = false;
    });
  }

  Future<void> _checkServer() async {
    final isOnline = await _api.checkHealth();
    setState(() => _isServerOnline = isOnline);
  }

  Future<void> _generateSchedule() async {
    if (_professors.isEmpty || _modules.isEmpty || _classes.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please add professors, modules, and classes first'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    if (!_isServerOnline) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Backend server is not running. Please start the Python server.',
          ),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    setState(() {
      _isGenerating = true;
      _errorMessage = null;
    });

    try {
      final timetable = await _api.generateSchedule(
        professors: _professors,
        modules: _modules,
        classes: _classes,
      );

      if (timetable.success) {
        await _storage.saveLastSchedule(timetable);
        setState(() {
          _generatedTimetable = timetable;
          _isGenerating = false;
        });

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                'Schedule generated with ${timetable.sessions.length} sessions!',
              ),
              backgroundColor: Colors.green,
              action: SnackBarAction(
                label: 'View',
                textColor: Colors.white,
                onPressed: () => Navigator.pushNamed(context, '/timetable'),
              ),
            ),
          );
        }
      } else {
        setState(() {
          _errorMessage = timetable.message ?? 'Failed to generate schedule';
          _isGenerating = false;
        });
      }
    } catch (e) {
      setState(() {
        _errorMessage = e.toString();
        _isGenerating = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Generate Schedule'),
        backgroundColor: Colors.purple,
        foregroundColor: Colors.white,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {
              _loadData();
              _checkServer();
            },
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Server Status Card
                  Card(
                    child: ListTile(
                      leading: Icon(
                        _isServerOnline ? Icons.cloud_done : Icons.cloud_off,
                        color: _isServerOnline ? Colors.green : Colors.red,
                      ),
                      title: Text(
                        _isServerOnline ? 'Server Online' : 'Server Offline',
                      ),
                      subtitle: Text(
                        _isServerOnline
                            ? 'Connected to ${AppConstants.baseUrl}'
                            : 'Make sure Python backend is running',
                      ),
                      trailing: TextButton(
                        onPressed: _checkServer,
                        child: const Text('Refresh'),
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Data Summary
                  const Text(
                    'Data Summary',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: _buildSummaryCard(
                          'Professors',
                          _professors.length,
                          Icons.person,
                          Colors.blue,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _buildSummaryCard(
                          'Modules',
                          _modules.length,
                          Icons.book,
                          Colors.green,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _buildSummaryCard(
                          'Classes',
                          _classes.length,
                          Icons.groups,
                          Colors.orange,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),

                  // Validation Warnings
                  if (_professors.isEmpty ||
                      _modules.isEmpty ||
                      _classes.isEmpty)
                    Card(
                      color: Colors.orange.shade50,
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Row(
                          children: [
                            const Icon(Icons.warning, color: Colors.orange),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    'Missing Data',
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  if (_professors.isEmpty)
                                    const Text('• Add at least one professor'),
                                  if (_modules.isEmpty)
                                    const Text('• Add at least one module'),
                                  if (_classes.isEmpty)
                                    const Text('• Add at least one class'),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  const SizedBox(height: 24),

                  // Generate Button
                  SizedBox(
                    height: 56,
                    child: ElevatedButton.icon(
                      onPressed: _isGenerating ? null : _generateSchedule,
                      icon: _isGenerating
                          ? const SizedBox(
                              width: 24,
                              height: 24,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : const Icon(Icons.auto_awesome),
                      label: Text(
                        _isGenerating ? 'Generating...' : 'Generate Schedule',
                        style: const TextStyle(fontSize: 18),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.purple,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                  ),

                  // Error Message
                  if (_errorMessage != null) ...[
                    const SizedBox(height: 16),
                    Card(
                      color: Colors.red.shade50,
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Row(
                          children: [
                            const Icon(Icons.error, color: Colors.red),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                _errorMessage!,
                                style: const TextStyle(color: Colors.red),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],

                  // Success Message with Metrics
                  if (_generatedTimetable != null &&
                      _generatedTimetable!.success) ...[
                    const SizedBox(height: 24),
                    Card(
                      color: Colors.green.shade50,
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                const Icon(
                                  Icons.check_circle,
                                  color: Colors.green,
                                ),
                                const SizedBox(width: 12),
                                const Text(
                                  'Schedule Generated!',
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 16,
                                    color: Colors.green,
                                  ),
                                ),
                              ],
                            ),
                            if (_generatedTimetable!.metrics != null) ...[
                              const SizedBox(height: 12),
                              Text(
                                'Total Sessions: ${_generatedTimetable!.metrics!.totalSessions}',
                              ),
                              Text(
                                'Average Professor Working Days: ${_generatedTimetable!.metrics!.averageProfessorWorkingDays}',
                              ),
                            ],
                            const SizedBox(height: 16),
                            SizedBox(
                              width: double.infinity,
                              child: OutlinedButton.icon(
                                onPressed: () =>
                                    Navigator.pushNamed(context, '/timetable'),
                                icon: const Icon(Icons.calendar_month),
                                label: const Text('View Timetable'),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
    );
  }

  Widget _buildSummaryCard(
    String title,
    int count,
    IconData icon,
    Color color,
  ) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Icon(icon, size: 32, color: color),
            const SizedBox(height: 8),
            Text(
              count.toString(),
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
            Text(
              title,
              style: TextStyle(fontSize: 12, color: Colors.grey[600]),
            ),
          ],
        ),
      ),
    );
  }
}
