import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../providers/providers.dart';
import '../../models/models.dart';
import '../../components/empty_state_view.dart';

class AddStudentToThisSectionScreen extends ConsumerWidget {
  final String classId;
  final String sectionId;

  const AddStudentToThisSectionScreen({
    super.key,
    required this.classId,
    required this.sectionId,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final sectionsAsync = ref.watch(sectionsProvider(classId));
    final studentsAsync = ref.watch(studentsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Add Students'),
      ),
      body: (sectionsAsync.isLoading || studentsAsync.isLoading) && !sectionsAsync.hasValue && !studentsAsync.hasValue
          ? const Center(child: CircularProgressIndicator())
          : (sectionsAsync.hasError || studentsAsync.hasError)
              ? Center(
                  child: Text(
                    'Error: ${sectionsAsync.error ?? studentsAsync.error}',
                    style: TextStyle(color: theme.colorScheme.error),
                  ),
                )
              : Builder(
                  builder: (context) {
                    final sections = sectionsAsync.value ?? [];
                    final section = sections.firstWhere(
                      (s) => s.id == sectionId,
                      orElse: () => Section(id: sectionId, name: '', classId: classId, studentIds: []),
                    );
                    
                    final allStudents = studentsAsync.value ?? [];
                    final availableStudents = allStudents
                        .where((s) => !section.studentIds.contains(s.id))
                        .toList();

                    if (availableStudents.isEmpty) {
                      return const EmptyStateView(
                        icon: Icons.check_circle_outline,
                        message: 'All your students are already in this section!',
                      );
                    }

                    return ListView.builder(
                      padding: const EdgeInsets.all(16.0),
                      itemCount: availableStudents.length,
                      itemBuilder: (context, index) {
                        final student = availableStudents[index];
                        return Card(
                          margin: const EdgeInsets.only(bottom: 8.0),
                          clipBehavior: Clip.antiAlias,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: ListTile(
                            leading: CircleAvatar(
                              backgroundColor: theme.colorScheme.primaryContainer,
                              child: Icon(Icons.person, color: theme.colorScheme.onPrimaryContainer),
                            ),
                            title: Text(
                              '${student.firstName} ${student.lastName}',
                              style: const TextStyle(fontWeight: FontWeight.bold),
                            ),
                            subtitle: Text('ID: ${student.studentNumber}'),
                            trailing: FilledButton.icon(
                              onPressed: () async {
                                try {
                                  await ref.read(sectionDetailViewModelProvider.notifier).addStudent(student.id, sectionId);
                                  if (context.mounted) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(content: Text('Added ${student.firstName} to section')),
                                    );
                                  }
                                } catch (e) {
                                  if (context.mounted) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(content: Text('Error: $e')),
                                    );
                                  }
                                }
                              },
                              icon: const Icon(Icons.add, size: 18),
                              label: const Text('Add'),
                            ),
                          ),
                        );
                      },
                    );
                  },
                ),
    );
  }
}
