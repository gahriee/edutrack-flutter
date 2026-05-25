import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../providers/providers.dart';
import '../../models/models.dart';

class AddStudentToSectionScreen extends ConsumerStatefulWidget {
  final Student student;

  const AddStudentToSectionScreen({super.key, required this.student});

  @override
  ConsumerState<AddStudentToSectionScreen> createState() => _AddStudentToSectionScreenState();
}

class _AddStudentToSectionScreenState extends ConsumerState<AddStudentToSectionScreen> {
  String? _selectedClassId;
  String? _selectedSectionId;
  bool _isLoading = false;

  Future<void> _submit() async {
    if (_selectedSectionId == null) return;
    
    setState(() => _isLoading = true);
    
    try {
      await ref.read(studentsViewModelProvider.notifier).addToSection(
        widget.student.id,
        _selectedSectionId!,
      );
      if (mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Student added to section successfully')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error adding student to section: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final classesAsync = ref.watch(classesProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text('Assign ${widget.student.firstName}'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
            
            // Class Dropdown
            classesAsync.when(
              data: (classes) {
                if (classes.isEmpty) {
                  return const Text('No classes available. Create a class first.');
                }
                return InputDecorator(
                  decoration: const InputDecoration(
                    labelText: 'Select Class',
                    border: OutlineInputBorder(),
                  ),
                  child: DropdownButton<String>(
                    value: _selectedClassId,
                    isExpanded: true,
                    underline: const SizedBox(),
                    items: classes.map((c) {
                      return DropdownMenuItem(
                        value: c.id,
                        child: Text(c.name),
                      );
                    }).toList(),
                    onChanged: (val) {
                      setState(() {
                        _selectedClassId = val;
                        _selectedSectionId = null; // reset section
                      });
                    },
                  ),
                );
              },
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, st) => Text('Error loading classes: $e'),
            ),
            
            const SizedBox(height: 16),

            // Section Dropdown
            if (_selectedClassId == null)
              InputDecorator(
                decoration: const InputDecoration(
                  labelText: 'Select Section',
                  border: OutlineInputBorder(),
                ),
                child: DropdownButton<String>(
                  value: null,
                  isExpanded: true,
                  underline: const SizedBox(),
                  items: const [],
                  onChanged: null,
                  hint: const Text('Select a class first'),
                ),
              )
            else
              Consumer(
                builder: (context, ref, child) {
                  final sectionsAsync = ref.watch(sectionsProvider(_selectedClassId!));
                  return sectionsAsync.when(
                    data: (sections) {
                      if (sections.isEmpty) {
                        return const Text('No sections in this class.');
                      }
                      return InputDecorator(
                        decoration: const InputDecoration(
                          labelText: 'Select Section',
                          border: OutlineInputBorder(),
                        ),
                        child: DropdownButton<String>(
                          value: _selectedSectionId,
                          isExpanded: true,
                          underline: const SizedBox(),
                          items: sections.map((s) {
                            // Disable if student is already in section
                            final alreadyIn = s.studentIds.contains(widget.student.id);
                            return DropdownMenuItem(
                              value: s.id,
                              enabled: !alreadyIn,
                              child: Text(alreadyIn ? '${s.name} (Already in section)' : s.name),
                            );
                          }).toList(),
                          onChanged: (val) {
                            setState(() {
                              _selectedSectionId = val;
                            });
                          },
                        ),
                      );
                    },
                    loading: () => const Center(child: CircularProgressIndicator()),
                    error: (e, st) => Text('Error loading sections: $e'),
                  );
                },
              ),

            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: (_isLoading || _selectedSectionId == null) ? null : _submit,
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
                backgroundColor: Theme.of(context).colorScheme.primary,
                foregroundColor: Theme.of(context).colorScheme.onPrimary,
              ),
              child: _isLoading 
                ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                : const Text('Add to Section'),
            ),
            const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }
}
