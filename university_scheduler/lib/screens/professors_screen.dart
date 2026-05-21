import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';
import '../models/professor.dart';
import '../services/storage_service.dart';
import '../widgets/professor_card.dart';
import '../utils/constants.dart';

class ProfessorsScreen extends StatefulWidget {
  const ProfessorsScreen({super.key});

  @override
  State<ProfessorsScreen> createState() => _ProfessorsScreenState();
}

class _ProfessorsScreenState extends State<ProfessorsScreen> {
  final StorageService _storage = StorageService();
  List<Professor> _professors = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadProfessors();
  }

  Future<void> _loadProfessors() async {
    setState(() => _isLoading = true);
    final professors = await _storage.loadProfessors();
    setState(() {
      _professors = professors;
      _isLoading = false;
    });
  }

  Future<void> _addProfessor() async {
    final result = await _showProfessorDialog();
    if (result != null) {
      await _storage.addProfessor(result);
      await _loadProfessors();
    }
  }

  Future<void> _editProfessor(Professor professor) async {
    final result = await _showProfessorDialog(professor: professor);
    if (result != null) {
      await _storage.updateProfessor(result);
      await _loadProfessors();
    }
  }

  Future<void> _deleteProfessor(Professor professor) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Professor'),
        content: Text('Are you sure you want to delete ${professor.name}?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await _storage.deleteProfessor(professor.id);
      await _loadProfessors();
    }
  }

  Future<Professor?> _showProfessorDialog({Professor? professor}) async {
    final nameController = TextEditingController(text: professor?.name ?? '');
    final maxHoursController = TextEditingController(
      text: (professor?.maxHoursPerDay ?? 8).toString(),
    );
    List<String> selectedDays = List.from(professor?.preferredDays ?? []);

    return showDialog<Professor>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: Text(professor == null ? 'Add Professor' : 'Edit Professor'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextField(
                  controller: nameController,
                  decoration: const InputDecoration(
                    labelText: 'Name',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.person),
                  ),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: maxHoursController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Max Hours per Day',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.access_time),
                  ),
                ),
                const SizedBox(height: 16),
                const Text(
                  'Preferred Days',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: AppConstants.weekDays.map((day) {
                    final isSelected = selectedDays.contains(day);
                    return FilterChip(
                      label: Text(day.substring(0, 3)),
                      selected: isSelected,
                      onSelected: (selected) {
                        setDialogState(() {
                          if (selected) {
                            selectedDays.add(day);
                          } else {
                            selectedDays.remove(day);
                          }
                        });
                      },
                    );
                  }).toList(),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                if (nameController.text.isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Please enter a name')),
                  );
                  return;
                }
                final newProfessor = Professor(
                  id: professor?.id ?? const Uuid().v4(),
                  name: nameController.text,
                  moduleIds: professor?.moduleIds ?? [],
                  maxHoursPerDay: int.tryParse(maxHoursController.text) ?? 8,
                  preferredDays: selectedDays,
                  unavailableSlots: professor?.unavailableSlots ?? {},
                );
                Navigator.pop(context, newProfessor);
              },
              child: Text(professor == null ? 'Add' : 'Save'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Professors'),
        backgroundColor: AppConstants.primaryColor,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _professors.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.person_off, size: 80, color: Colors.grey[400]),
                  const SizedBox(height: 16),
                  Text(
                    'No professors added yet',
                    style: TextStyle(fontSize: 18, color: Colors.grey[600]),
                  ),
                  const SizedBox(height: 8),
                  TextButton.icon(
                    onPressed: _addProfessor,
                    icon: const Icon(Icons.add),
                    label: const Text('Add Professor'),
                  ),
                ],
              ),
            )
          : RefreshIndicator(
              onRefresh: _loadProfessors,
              child: ListView.builder(
                padding: const EdgeInsets.symmetric(vertical: 8),
                itemCount: _professors.length,
                itemBuilder: (context, index) {
                  final professor = _professors[index];
                  return ProfessorCard(
                    professor: professor,
                    onEdit: () => _editProfessor(professor),
                    onDelete: () => _deleteProfessor(professor),
                  );
                },
              ),
            ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _addProfessor,
        icon: const Icon(Icons.add),
        label: const Text('Add Professor'),
        backgroundColor: AppConstants.primaryColor,
        foregroundColor: Colors.white,
      ),
    );
  }
}
