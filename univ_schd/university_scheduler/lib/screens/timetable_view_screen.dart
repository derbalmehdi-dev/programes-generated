import 'package:flutter/material.dart';
import '../models/session.dart';
import '../models/professor.dart';
import '../models/student_class.dart';
import '../services/storage_service.dart';
import '../widgets/timetable_grid.dart';

class TimetableViewScreen extends StatefulWidget {
  const TimetableViewScreen({super.key});

  @override
  State<TimetableViewScreen> createState() => _TimetableViewScreenState();
}

class _TimetableViewScreenState extends State<TimetableViewScreen> {
  final StorageService _storage = StorageService();

  List<Session> _sessions = [];
  List<Professor> _professors = [];
  List<StudentClass> _classes = [];

  bool _isLoading = true;
  String _viewType = 'master'; // 'master', 'class', 'professor'
  String? _filterBy;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);

    final timetable = await _storage.loadLastSchedule();
    final professors = await _storage.loadProfessors();
    final classes = await _storage.loadClasses();

    setState(() {
      _sessions = timetable?.sessions ?? [];
      _professors = professors;
      _classes = classes;
      _isLoading = false;
    });
  }

  void _showSessionDetails(Session session) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(session.moduleName),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildDetailRow(Icons.person, 'Professor', session.professorName),
            _buildDetailRow(Icons.groups, 'Class', session.className),
            _buildDetailRow(Icons.calendar_today, 'Day', session.day),
            _buildDetailRow(
              Icons.access_time,
              'Time',
              '${session.startTime} - ${session.endTime}',
            ),
            if (session.roomId != null)
              _buildDetailRow(Icons.room, 'Room', session.roomId!),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Icon(icon, size: 20, color: Colors.grey[600]),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: TextStyle(fontSize: 12, color: Colors.grey[500]),
              ),
              Text(
                value,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Timetable'),
        backgroundColor: Colors.teal,
        foregroundColor: Colors.white,
        elevation: 0,
        actions: [
          IconButton(icon: const Icon(Icons.refresh), onPressed: _loadData),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _sessions.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.calendar_today,
                          size: 80, color: Colors.grey[400]),
                      const SizedBox(height: 16),
                      Text(
                        'No timetable generated yet',
                        style: TextStyle(fontSize: 18, color: Colors.grey[600]),
                      ),
                      const SizedBox(height: 8),
                      TextButton.icon(
                        onPressed: () =>
                            Navigator.pushNamed(context, '/generate'),
                        icon: const Icon(Icons.auto_awesome),
                        label: const Text('Generate Schedule'),
                      ),
                    ],
                  ),
                )
              : Column(
                  children: [
                    // View Type Selector
                    Container(
                      color: Colors.teal.shade50,
                      padding: const EdgeInsets.all(12),
                      child: Row(
                        children: [
                          Expanded(
                            child: _buildViewTypeChip(
                              'Master',
                              'master',
                              Icons.grid_view,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: _buildViewTypeChip(
                              'By Class',
                              'class',
                              Icons.groups,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: _buildViewTypeChip(
                              'By Professor',
                              'professor',
                              Icons.person,
                            ),
                          ),
                        ],
                      ),
                    ),

                    // Filter Dropdown
                    if (_viewType != 'master')
                      Padding(
                        padding: const EdgeInsets.all(12),
                        child: DropdownButtonFormField<String>(
                          initialValue: _filterBy,
                          decoration: InputDecoration(
                            labelText: _viewType == 'class'
                                ? 'Select Class'
                                : 'Select Professor',
                            border: const OutlineInputBorder(),
                            prefixIcon: Icon(
                              _viewType == 'class'
                                  ? Icons.groups
                                  : Icons.person,
                            ),
                          ),
                          items: _viewType == 'class'
                              ? _classes
                                  .map(
                                    (c) => DropdownMenuItem(
                                      value: c.id,
                                      child: Text(c.name),
                                    ),
                                  )
                                  .toList()
                              : _professors
                                  .map(
                                    (p) => DropdownMenuItem(
                                      value: p.id,
                                      child: Text(p.name),
                                    ),
                                  )
                                  .toList(),
                          onChanged: (value) {
                            setState(() => _filterBy = value);
                          },
                        ),
                      ),

                    // Timetable Grid
                    Expanded(
                      child: TimetableGrid(
                        sessions: _sessions,
                        viewType: _viewType,
                        filterBy: _filterBy,
                        onSessionTap: _showSessionDetails,
                      ),
                    ),

                    // Stats Bar
                    Container(
                      color: Colors.grey.shade100,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 12,
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: [
                          _buildStat(
                              'Total Sessions', _sessions.length.toString()),
                          _buildStat(
                            'Filtered',
                            _viewType == 'master'
                                ? _sessions.length.toString()
                                : _filterBy == null
                                    ? '0'
                                    : _sessions
                                        .where(
                                          (s) => _viewType == 'class'
                                              ? s.classId == _filterBy
                                              : s.professorId == _filterBy,
                                        )
                                        .length
                                        .toString(),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
    );
  }

  Widget _buildViewTypeChip(String label, String value, IconData icon) {
    final isSelected = _viewType == value;
    return GestureDetector(
      onTap: () {
        setState(() {
          _viewType = value;
          if (value == 'master') {
            _filterBy = null;
          }
        });
      },
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
        decoration: BoxDecoration(
          color: isSelected ? Colors.teal : Colors.white,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: isSelected ? Colors.teal : Colors.grey.shade300,
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 18,
              color: isSelected ? Colors.white : Colors.grey[600],
            ),
            const SizedBox(width: 4),
            Text(
              label,
              style: TextStyle(
                fontSize: 12,
                color: isSelected ? Colors.white : Colors.grey[600],
                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStat(String label, String value) {
    return Column(
      children: [
        Text(
          value,
          style: const TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: Colors.teal,
          ),
        ),
        Text(label, style: TextStyle(fontSize: 12, color: Colors.grey[600])),
      ],
    );
  }
}
