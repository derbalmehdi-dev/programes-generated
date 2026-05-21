import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';
import '../models/student_class.dart';
import '../models/module.dart';
import '../services/storage_service.dart';
import '../widgets/class_card.dart';
import '../utils/constants.dart';

class ClassesScreen extends StatefulWidget {
  const ClassesScreen({super.key});

  @override
  State<ClassesScreen> createState() => _ClassesScreenState();
}

class _ClassesScreenState extends State<ClassesScreen> {
  final StorageService _storage = StorageService();
  List<StudentClass> _classes = [];
  List<Module> _modules = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    final classes = await _storage.loadClasses();
    final modules = await _storage.loadModules();
    setState(() {
      _classes = classes;
      _modules = modules;
      _isLoading = false;
    });
  }

  Future<void> _addClass() async {
    final result = await _showClassDialog();
    if (result != null) {
      await _storage.addClass(result);
      await _loadData();
    }
  }

  Future<void> _editClass(StudentClass studentClass) async {
    final result = await _showClassDialog(studentClass: studentClass);
    if (result != null) {
      await _storage.updateClass(result);
      await _loadData();
    }
  }

  Future<void> _deleteClass(StudentClass studentClass) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Class'),
        content: Text('Are you sure you want to delete ${studentClass.name}?'),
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
      await _storage.deleteClass(studentClass.id);
      await _loadData();
    }
  }

  Future<StudentClass?> _showClassDialog({StudentClass? studentClass}) async {
    final nameController = TextEditingController(
      text: studentClass?.name ?? '',
    );
    final studentCountController = TextEditingController(
      text: (studentClass?.studentCount ?? 30).toString(),
    );
    final programController = TextEditingController(
      text: studentClass?.program ?? '',
    );
    String selectedYear = studentClass?.year ?? '1';
    List<String> selectedModuleIds = List.from(studentClass?.moduleIds ?? []);

    return showDialog<StudentClass>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: Text(studentClass == null ? 'Add Class' : 'Edit Class'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextField(
                  controller: nameController,
                  decoration: const InputDecoration(
                    labelText: 'Class Name',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.groups),
                    hintText: 'e.g., CS Year 1 Group A',
                  ),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: programController,
                  decoration: const InputDecoration(
                    labelText: 'Program',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.school),
                    hintText: 'e.g., Computer Science',
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        initialValue: selectedYear,
                        decoration: const InputDecoration(
                          labelText: 'Year',
                          border: OutlineInputBorder(),
                        ),
                        items: AppConstants.years.map((y) {
                          return DropdownMenuItem(
                            value: y,
                            child: Text('Year $y'),
                          );
                        }).toList(),
                        onChanged: (value) {
                          setDialogState(() => selectedYear = value ?? '1');
                        },
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: TextField(
                        controller: studentCountController,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          labelText: 'Students',
                          border: OutlineInputBorder(),
                          prefixIcon: Icon(Icons.people),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                const Text(
                  'Enrolled Modules',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                if (_modules.isEmpty)
                  Text(
                    'No modules available. Add modules first.',
                    style: TextStyle(color: Colors.grey[600], fontSize: 12),
                  )
                else
                  Container(
                    constraints: const BoxConstraints(maxHeight: 200),
                    child: SingleChildScrollView(
                      child: Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: _modules.map((module) {
                          final isSelected = selectedModuleIds.contains(
                            module.id,
                          );
                          return FilterChip(
                            label: Text('${module.code}\n${module.name}'),
                            selected: isSelected,
                            onSelected: (selected) {
                              setDialogState(() {
                                if (selected) {
                                  selectedModuleIds.add(module.id);
                                } else {
                                  selectedModuleIds.remove(module.id);
                                }
                              });
                            },
                          );
                        }).toList(),
                      ),
                    ),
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
                if (nameController.text.isEmpty ||
                    programController.text.isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Please fill all required fields'),
                    ),
                  );
                  return;
                }
                final newClass = StudentClass(
                  id: studentClass?.id ?? const Uuid().v4(),
                  name: nameController.text,
                  studentCount: int.tryParse(studentCountController.text) ?? 30,
                  moduleIds: selectedModuleIds,
                  year: selectedYear,
                  program: programController.text,
                );
                Navigator.pop(context, newClass);
              },
              child: Text(studentClass == null ? 'Add' : 'Save'),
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
        title: const Text('Classes'),
        backgroundColor: Colors.orange,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _classes.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.groups_outlined,
                        size: 80,
                        color: Colors.grey[400],
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'No classes added yet',
                        style: TextStyle(fontSize: 18, color: Colors.grey[600]),
                      ),
                      const SizedBox(height: 8),
                      TextButton.icon(
                        onPressed: _addClass,
                        icon: const Icon(Icons.add),
                        label: const Text('Add Class'),
                      ),
                    ],
                  ),
                )
              : RefreshIndicator(
                  onRefresh: _loadData,
                  child: ListView.builder(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    itemCount: _classes.length,
                    itemBuilder: (context, index) {
                      final studentClass = _classes[index];
                      return ClassCard(
                        studentClass: studentClass,
                        onEdit: () => _editClass(studentClass),
                        onDelete: () => _deleteClass(studentClass),
                      );
                    },
                  ),
                ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _addClass,
        icon: const Icon(Icons.add),
        label: const Text('Add Class'),
        backgroundColor: Colors.orange,
        foregroundColor: Colors.white,
      ),
    );
  }
}
