import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';
import '../models/module.dart';
import '../models/professor.dart';
import '../models/student_class.dart';
import '../services/storage_service.dart';
import '../widgets/module_card.dart';
import '../utils/constants.dart';

class ModulesScreen extends StatefulWidget {
  const ModulesScreen({super.key});

  @override
  State<ModulesScreen> createState() => _ModulesScreenState();
}

class _ModulesScreenState extends State<ModulesScreen> {
  final StorageService _storage = StorageService();
  List<Module> _modules = [];
  List<Professor> _professors = [];
  List<StudentClass> _classes = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    final modules = await _storage.loadModules();
    final professors = await _storage.loadProfessors();
    final classes = await _storage.loadClasses();
    setState(() {
      _modules = modules;
      _professors = professors;
      _classes = classes;
      _isLoading = false;
    });
  }

  String? _getProfessorName(String professorId) {
    final professor = _professors.where((p) => p.id == professorId).firstOrNull;
    return professor?.name;
  }

  Future<void> _addModule() async {
    if (_professors.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please add professors first'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }
    final result = await _showModuleDialog();
    if (result != null) {
      await _storage.addModule(result);
      // Update professor's module list
      final professor = _professors.firstWhere(
        (p) => p.id == result.professorId,
      );
      final updatedProfessor = professor.copyWith(
        moduleIds: [...professor.moduleIds, result.id],
      );
      await _storage.updateProfessor(updatedProfessor);
      await _loadData();
    }
  }

  Future<void> _editModule(Module module) async {
    final result = await _showModuleDialog(module: module);
    if (result != null) {
      await _storage.updateModule(result);
      await _loadData();
    }
  }

  Future<void> _deleteModule(Module module) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Module'),
        content: Text('Are you sure you want to delete ${module.name}?'),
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
      await _storage.deleteModule(module.id);
      await _loadData();
    }
  }

  Future<Module?> _showModuleDialog({Module? module}) async {
    final nameController = TextEditingController(text: module?.name ?? '');
    final codeController = TextEditingController(text: module?.code ?? '');
    final sessionsController = TextEditingController(
      text: (module?.sessionsPerWeek ?? 2).toString(),
    );
    String? selectedProfessorId = module?.professorId ?? _professors.first.id;
    double selectedDuration = module?.durationHours ?? 2.0;
    String selectedType = module?.type ?? 'lecture';
    List<String> selectedClassIds = List.from(module?.classIds ?? []);

    return showDialog<Module>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: Text(module == null ? 'Add Module' : 'Edit Module'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextField(
                  controller: nameController,
                  decoration: const InputDecoration(
                    labelText: 'Module Name',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.book),
                  ),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: codeController,
                  decoration: const InputDecoration(
                    labelText: 'Module Code (e.g., CS101)',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.code),
                  ),
                  textCapitalization: TextCapitalization.characters,
                ),
                const SizedBox(height: 16),
                DropdownButtonFormField<String>(
                  initialValue: selectedProfessorId,
                  decoration: const InputDecoration(
                    labelText: 'Professor',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.person),
                  ),
                  items: _professors.map((p) {
                    return DropdownMenuItem(value: p.id, child: Text(p.name));
                  }).toList(),
                  onChanged: (value) {
                    setDialogState(() => selectedProfessorId = value);
                  },
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: sessionsController,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          labelText: 'Sessions/Week',
                          border: OutlineInputBorder(),
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: DropdownButtonFormField<double>(
                        initialValue: selectedDuration,
                        decoration: const InputDecoration(
                          labelText: 'Duration (h)',
                          border: OutlineInputBorder(),
                        ),
                        items: AppConstants.sessionDurations.map((d) {
                          return DropdownMenuItem(
                            value: d,
                            child: Text('$d h'),
                          );
                        }).toList(),
                        onChanged: (value) {
                          setDialogState(() => selectedDuration = value ?? 2.0);
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                DropdownButtonFormField<String>(
                  initialValue: selectedType,
                  decoration: const InputDecoration(
                    labelText: 'Type',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.category),
                  ),
                  items: AppConstants.moduleTypes.map((t) {
                    return DropdownMenuItem(
                      value: t,
                      child: Text(t[0].toUpperCase() + t.substring(1)),
                    );
                  }).toList(),
                  onChanged: (value) {
                    setDialogState(() => selectedType = value ?? 'lecture');
                  },
                ),
                const SizedBox(height: 16),
                const Text(
                  'Assigned Classes',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                if (_classes.isEmpty)
                  Text(
                    'No classes available. Add classes first.',
                    style: TextStyle(color: Colors.grey[600], fontSize: 12),
                  )
                else
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: _classes.map((cls) {
                      final isSelected = selectedClassIds.contains(cls.id);
                      return FilterChip(
                        label: Text(cls.name),
                        selected: isSelected,
                        onSelected: (selected) {
                          setDialogState(() {
                            if (selected) {
                              selectedClassIds.add(cls.id);
                            } else {
                              selectedClassIds.remove(cls.id);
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
                if (nameController.text.isEmpty ||
                    codeController.text.isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Please fill all required fields'),
                    ),
                  );
                  return;
                }
                final newModule = Module(
                  id: module?.id ?? const Uuid().v4(),
                  name: nameController.text,
                  code: codeController.text.toUpperCase(),
                  professorId: selectedProfessorId!,
                  sessionsPerWeek: int.tryParse(sessionsController.text) ?? 2,
                  durationHours: selectedDuration,
                  type: selectedType,
                  classIds: selectedClassIds,
                );
                Navigator.pop(context, newModule);
              },
              child: Text(module == null ? 'Add' : 'Save'),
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
        title: const Text('Modules'),
        backgroundColor: Colors.green,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _modules.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.book_outlined,
                          size: 80, color: Colors.grey[400]),
                      const SizedBox(height: 16),
                      Text(
                        'No modules added yet',
                        style: TextStyle(fontSize: 18, color: Colors.grey[600]),
                      ),
                      const SizedBox(height: 8),
                      TextButton.icon(
                        onPressed: _addModule,
                        icon: const Icon(Icons.add),
                        label: const Text('Add Module'),
                      ),
                    ],
                  ),
                )
              : RefreshIndicator(
                  onRefresh: _loadData,
                  child: ListView.builder(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    itemCount: _modules.length,
                    itemBuilder: (context, index) {
                      final module = _modules[index];
                      return ModuleCard(
                        module: module,
                        professorName: _getProfessorName(module.professorId),
                        onEdit: () => _editModule(module),
                        onDelete: () => _deleteModule(module),
                      );
                    },
                  ),
                ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _addModule,
        icon: const Icon(Icons.add),
        label: const Text('Add Module'),
        backgroundColor: Colors.green,
        foregroundColor: Colors.white,
      ),
    );
  }
}
