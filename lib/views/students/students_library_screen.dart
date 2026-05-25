import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../providers/providers.dart';
import '../../components/empty_state_view.dart';
import '../../models/student.dart';
import 'create_student_screen.dart';
import 'edit_student_screen.dart';
import 'add_student_to_section_screen.dart';

enum StudentSortOption { firstName, lastName, studentId }

class StudentsLibraryScreen extends ConsumerStatefulWidget {
  const StudentsLibraryScreen({super.key});

  @override
  ConsumerState<StudentsLibraryScreen> createState() => _StudentsLibraryScreenState();
}

class _StudentsLibraryScreenState extends ConsumerState<StudentsLibraryScreen> {
  StudentSortOption _sortBy = StudentSortOption.firstName;



  Future<bool> _confirmDeleteStudent(BuildContext context, Student student) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Student?'),
        content: Text('Are you sure you want to delete ${student.firstName} ${student.lastName}? This will also remove them from all sections and delete their attendance records. This action cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              ref.read(studentsViewModelProvider.notifier).deleteStudent(student.id);
              Navigator.of(context).pop(true);
            },
            style: TextButton.styleFrom(
              foregroundColor: Theme.of(context).colorScheme.error,
            ),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    return result ?? false;
  }

  Widget _buildStudentItem(BuildContext context, Student student, ThemeData theme) {
    return Dismissible(
      key: Key(student.id),
      direction: DismissDirection.endToStart,
      background: Container(
        color: theme.colorScheme.error,
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 24.0),
        child: Icon(Icons.delete_outline, color: theme.colorScheme.onError),
      ),
      confirmDismiss: (direction) => _confirmDeleteStudent(context, student),
      child: InkWell(
        onTap: () {
          Navigator.of(context, rootNavigator: true).push(
            MaterialPageRoute(
              fullscreenDialog: true,
              builder: (context) => EditStudentScreen(student: student),
            ),
          );
        },
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
          child: ListTile(
            contentPadding: EdgeInsets.zero,
            leading: CircleAvatar(
              backgroundColor: theme.colorScheme.primaryContainer,
              child: Icon(
                Icons.person,
                color: theme.colorScheme.onPrimaryContainer,
              ),
            ),
            title: Text(
              '${student.firstName} ${student.lastName}',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            subtitle: Text(student.studentNumber),
            trailing: Container(
              decoration: BoxDecoration(
                color: theme.colorScheme.surfaceContainerHighest,
                shape: BoxShape.circle,
              ),
              child: IconButton(
                icon: const Icon(Icons.person_add_alt_1),
                tooltip: 'Add to Section',
                color: theme.colorScheme.onSurfaceVariant,
                onPressed: () {
                  Navigator.of(context, rootNavigator: true).push(
                    MaterialPageRoute(
                      fullscreenDialog: true,
                      builder: (context) => AddStudentToSectionScreen(student: student),
                    ),
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final studentsAsync = ref.watch(studentsProvider);
    final searchQuery = ref.watch(studentsViewModelProvider);
    final viewModel = ref.read(studentsViewModelProvider.notifier);
    final theme = Theme.of(context);

    return Scaffold(
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              color: theme.colorScheme.surface,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Custom Header
                  Padding(
                    padding: const EdgeInsets.fromLTRB(24, 32, 24, 16),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Students',
                                style: theme.textTheme.headlineMedium?.copyWith(
                                  fontWeight: FontWeight.bold,
                                  color: theme.colorScheme.onSurface,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                'Manage your student roster',
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  color: theme.colorScheme.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                        ),
                        // Action Buttons
                        Row(
                          children: [
                            Container(
                              decoration: BoxDecoration(
                                color: theme.colorScheme.primary,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: IconButton(
                                icon: const Icon(Icons.person_add, color: Colors.white),
                                onPressed: () {
                                  Navigator.of(context, rootNavigator: true).push(
                                    MaterialPageRoute(
                                      fullscreenDialog: true,
                                      builder: (context) => const CreateStudentScreen(),
                                    ),
                                  );
                                },
                                tooltip: 'Add Student',
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),

                  // Search Bar & Filters
                  Padding(
                    padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        SearchBar(
                          hintText: 'Search by name or ID...',
                          leading: const Icon(Icons.search),
                          onChanged: (value) => viewModel.updateSearchQuery(value),
                          elevation: WidgetStateProperty.all(0),
                          backgroundColor: WidgetStateProperty.all(theme.colorScheme.surface),
                          side: WidgetStateProperty.all(BorderSide(color: theme.colorScheme.outlineVariant.withValues(alpha: 0.5))),
                        ),
                        const SizedBox(height: 12),
                        SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: Row(
                            children: [
                              Icon(Icons.sort, size: 16, color: theme.colorScheme.onSurfaceVariant),
                              const SizedBox(width: 8),
                              Text('Sort by:', style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
                              const SizedBox(width: 12),
                              ChoiceChip(
                                label: const Text('First Name'),
                                selected: _sortBy == StudentSortOption.firstName,
                                selectedColor: theme.colorScheme.primary,
                                checkmarkColor: Colors.white,
                                labelStyle: TextStyle(
                                  color: _sortBy == StudentSortOption.firstName ? Colors.white : theme.colorScheme.onSurface,
                                ),
                                onSelected: (selected) {
                                  if (selected) setState(() => _sortBy = StudentSortOption.firstName);
                                },
                              ),
                              const SizedBox(width: 8),
                              ChoiceChip(
                                label: const Text('Last Name'),
                                selected: _sortBy == StudentSortOption.lastName,
                                selectedColor: theme.colorScheme.primary,
                                checkmarkColor: Colors.white,
                                labelStyle: TextStyle(
                                  color: _sortBy == StudentSortOption.lastName ? Colors.white : theme.colorScheme.onSurface,
                                ),
                                onSelected: (selected) {
                                  if (selected) setState(() => _sortBy = StudentSortOption.lastName);
                                },
                              ),
                              const SizedBox(width: 8),
                              ChoiceChip(
                                label: const Text('Student ID'),
                                selected: _sortBy == StudentSortOption.studentId,
                                selectedColor: theme.colorScheme.primary,
                                checkmarkColor: Colors.white,
                                labelStyle: TextStyle(
                                  color: _sortBy == StudentSortOption.studentId ? Colors.white : theme.colorScheme.onSurface,
                                ),
                                onSelected: (selected) {
                                  if (selected) setState(() => _sortBy = StudentSortOption.studentId);
                                },
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            // Content
            Expanded(
              child: studentsAsync.when(
                data: (allStudents) {
                  Widget wrapWithRefresh(Widget child) {
                    return RefreshIndicator(
                      onRefresh: () async {
                        ref.invalidate(studentsProvider);
                        try {
                          await ref.read(studentsProvider.future);
                        } catch (_) {}
                      },
                      child: child,
                    );
                  }

                  if (allStudents.isEmpty) {
                    return wrapWithRefresh(
                      LayoutBuilder(
                        builder: (context, constraints) => SingleChildScrollView(
                          physics: const AlwaysScrollableScrollPhysics(),
                          child: ConstrainedBox(
                            constraints: BoxConstraints(minHeight: constraints.maxHeight),
                            child: const EmptyStateView(
                              icon: Icons.people,
                              message: 'No students yet.\nTap the + button to add one.',
                            ),
                          ),
                        ),
                      ),
                    );
                  }

                  final filteredStudents = allStudents.where((s) {
                    final query = searchQuery.toLowerCase();
                    return s.firstName.toLowerCase().contains(query) ||
                           s.lastName.toLowerCase().contains(query) ||
                           s.studentNumber.toLowerCase().contains(query);
                  }).toList();

                  filteredStudents.sort((a, b) {
                    switch (_sortBy) {
                      case StudentSortOption.firstName:
                        return a.firstName.toLowerCase().compareTo(b.firstName.toLowerCase());
                      case StudentSortOption.lastName:
                        return a.lastName.toLowerCase().compareTo(b.lastName.toLowerCase());
                      case StudentSortOption.studentId:
                        return a.studentNumber.compareTo(b.studentNumber);
                    }
                  });

                  if (filteredStudents.isEmpty) {
                    return wrapWithRefresh(
                      LayoutBuilder(
                        builder: (context, constraints) => SingleChildScrollView(
                          physics: const AlwaysScrollableScrollPhysics(),
                          child: ConstrainedBox(
                            constraints: BoxConstraints(minHeight: constraints.maxHeight),
                            child: const EmptyStateView(
                              icon: Icons.search_off,
                              message: 'No students found matching your search.',
                            ),
                          ),
                        ),
                      ),
                    );
                  }

                  return wrapWithRefresh(
                    ListView.builder(
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16.0),
                      itemCount: filteredStudents.length,
                      itemBuilder: (context, index) {
                        final student = filteredStudents[index];
                        final isFirst = index == 0;
                        final isLast = index == filteredStudents.length - 1;

                        return Container(
                          decoration: BoxDecoration(
                            color: theme.colorScheme.surface,
                            borderRadius: BorderRadius.vertical(
                              top: Radius.circular(isFirst ? 16 : 0),
                              bottom: Radius.circular(isLast ? 16 : 0),
                            ),
                            border: Border(
                              bottom: isLast ? BorderSide.none : BorderSide(color: theme.colorScheme.outlineVariant.withValues(alpha: 0.5)),
                            ),
                          ),
                          clipBehavior: Clip.antiAlias,
                          child: _buildStudentItem(context, student, theme),
                        );
                      },
                    ),
                  );
                },
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (e, st) => Center(child: Text('Error: $e')),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
