import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../providers/providers.dart';
import '../../models/models.dart';
import '../../components/attendance_status_picker.dart';
import '../../components/empty_state_view.dart';
import 'add_student_to_this_section_screen.dart';

class SectionDetailScreen extends ConsumerWidget {
  final String classId;
  final String sectionId;

  const SectionDetailScreen({super.key, required this.classId, required this.sectionId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selectedDate = ref.watch(sectionDetailViewModelProvider);
    final sectionsAsync = ref.watch(sectionsProvider(classId));
    final studentsAsync = ref.watch(studentsProvider);
    final attendanceAsync = ref.watch(attendanceProvider(
      AttendanceQuery(sectionId: sectionId, date: selectedDate)
    ));
    final theme = Theme.of(context);

    // Determine the loading or error states
    if (sectionsAsync.hasError || studentsAsync.hasError || attendanceAsync.hasError) {
      return Scaffold(
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Text(
              'Error loading data:\n'
              'Sections: ${sectionsAsync.error}\n'
              'Students: ${studentsAsync.error}\n'
              'Attendance: ${attendanceAsync.error}',
              style: TextStyle(color: theme.colorScheme.error),
            ),
          ),
        ),
      );
    }

    if (!sectionsAsync.hasValue || !studentsAsync.hasValue || !attendanceAsync.hasValue) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    // Extract values
    final sections = sectionsAsync.value ?? [];
    final section = sections.firstWhere((s) => s.id == sectionId, orElse: () => Section(id: sectionId, name: 'Unknown', classId: classId, studentIds: []));
    
    final allStudents = studentsAsync.value ?? [];
    final sectionStudents = allStudents.where((s) => section.studentIds.contains(s.id)).toList();
    
    final attendanceSession = attendanceAsync.value;
    final recordsMap = {
      if (attendanceSession != null)
        for (var r in attendanceSession.records) r.studentId: r
    };

    // Calculate summaries
    int presentCount = 0;
    int absentCount = 0;
    int lateCount = 0;
    int unsetCount = 0;

    for (var student in sectionStudents) {
      final record = recordsMap[student.id];
      final status = record?.status ?? AttendanceStatus.unset;
      switch (status) {
        case AttendanceStatus.present:
          presentCount++;
          break;
        case AttendanceStatus.absent:
          absentCount++;
          break;
        case AttendanceStatus.late:
          lateCount++;
          break;
        case AttendanceStatus.unset:
          unsetCount++;
          break;
      }
    }

    final viewModel = ref.read(sectionDetailViewModelProvider.notifier);

    return Scaffold(
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Custom Header
            Container(
              color: theme.colorScheme.surface,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(8, 24, 24, 16),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.arrow_back),
                      onPressed: () {
                        if (context.canPop()) {
                          context.pop();
                        } else {
                          context.go('/');
                        }
                      },
                      tooltip: 'Back',
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            section.name,
                            style: theme.textTheme.headlineMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                              color: theme.colorScheme.onSurface,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Attendance & Roster',
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      decoration: BoxDecoration(
                        color: theme.colorScheme.primary,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: IconButton(
                        icon: const Icon(Icons.person_add, color: Colors.white),
                        tooltip: 'Add Student',
                        onPressed: () {
                          Navigator.of(context, rootNavigator: true).push(
                            MaterialPageRoute(
                              fullscreenDialog: true,
                              builder: (context) => AddStudentToThisSectionScreen(
                                classId: classId,
                                sectionId: sectionId,
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Date Bar
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
              child: Container(
                decoration: BoxDecoration(
                  color: theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.3),
                  borderRadius: BorderRadius.circular(16),
                ),
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.chevron_left),
                      onPressed: () => viewModel.goToPreviousDay(),
                    ),
                    TextButton.icon(
                      onPressed: () async {
                        final date = await showDatePicker(
                          context: context,
                          initialDate: selectedDate,
                          firstDate: DateTime(2020),
                          lastDate: DateTime(2030),
                        );
                        if (date != null) {
                          viewModel.pickDate(date);
                        }
                      },
                      icon: const Icon(Icons.calendar_today, size: 18),
                      label: Text(
                        DateFormat('EEEE, MMM d, yyyy').format(selectedDate),
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.chevron_right),
                      onPressed: () => viewModel.goToNextDay(),
                    ),
                  ],
                ),
              ),
            ),

            // Summary Cards
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 16),
              child: Row(
                children: [
                  Expanded(
                    child: _SummaryCard(
                      label: 'Present',
                      count: presentCount,
                      color: AttendanceStatus.present.color,
                      icon: AttendanceStatus.present.icon,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _SummaryCard(
                      label: 'Absent',
                      count: absentCount,
                      color: AttendanceStatus.absent.color,
                      icon: AttendanceStatus.absent.icon,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _SummaryCard(
                      label: 'Late',
                      count: lateCount,
                      color: AttendanceStatus.late.color,
                      icon: AttendanceStatus.late.icon,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _SummaryCard(
                      label: 'Unset',
                      count: unsetCount,
                      color: AttendanceStatus.unset.color,
                      icon: AttendanceStatus.unset.icon,
                    ),
                  ),
                ],
              ),
            ),

            // Mark All Buttons
            if (sectionStudents.isNotEmpty)
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 0, 24, 12),
                child: Row(
                  children: [
                    Text(
                      'Mark All:',
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(width: 12),
                    _MarkAllChip(
                      label: 'Present',
                      color: AttendanceStatus.present.color,
                      icon: AttendanceStatus.present.icon,
                      onTap: () {
                        for (var student in sectionStudents) {
                          viewModel.markAttendance(sectionId, selectedDate, student.id, AttendanceStatus.present);
                        }
                      },
                    ),
                    const SizedBox(width: 8),
                    _MarkAllChip(
                      label: 'Absent',
                      color: AttendanceStatus.absent.color,
                      icon: AttendanceStatus.absent.icon,
                      onTap: () {
                        for (var student in sectionStudents) {
                          viewModel.markAttendance(sectionId, selectedDate, student.id, AttendanceStatus.absent);
                        }
                      },
                    ),
                    const SizedBox(width: 8),
                    _MarkAllChip(
                      label: 'Late',
                      color: AttendanceStatus.late.color,
                      icon: AttendanceStatus.late.icon,
                      onTap: () {
                        for (var student in sectionStudents) {
                          viewModel.markAttendance(sectionId, selectedDate, student.id, AttendanceStatus.late);
                        }
                      },
                    ),
                  ],
                ),
              ),

            // Students List
            Expanded(
              child: sectionStudents.isEmpty
                  ? LayoutBuilder(
                      builder: (context, constraints) => SingleChildScrollView(
                        physics: const AlwaysScrollableScrollPhysics(),
                        child: ConstrainedBox(
                          constraints: BoxConstraints(minHeight: constraints.maxHeight),
                          child: const EmptyStateView(
                            icon: Icons.people_outline,
                            message: 'No students in this section.',
                          ),
                        ),
                      ),
                    )
                  : ListView.builder(
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 8.0),
                      itemCount: sectionStudents.length,
                      itemBuilder: (context, index) {
                        final student = sectionStudents[index];
                        final record = recordsMap[student.id];
                        final status = record?.status ?? AttendanceStatus.unset;
                        final isFirst = index == 0;
                        final isLast = index == sectionStudents.length - 1;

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
                          child: Dismissible(
                            key: ValueKey(student.id),
                            direction: DismissDirection.endToStart,
                            background: Container(
                              color: theme.colorScheme.error,
                              alignment: Alignment.centerRight,
                              padding: const EdgeInsets.only(right: 24.0),
                              child: Icon(Icons.person_remove, color: theme.colorScheme.onError),
                            ),
                            confirmDismiss: (direction) async {
                              return await showDialog<bool>(
                                context: context,
                                builder: (context) => AlertDialog(
                                  title: const Text('Remove Student?'),
                                  content: Text('Remove ${student.firstName} from this section? Their attendance records for this section will be deleted.'),
                                  actions: [
                                    TextButton(
                                      onPressed: () => Navigator.pop(context, false),
                                      child: const Text('Cancel'),
                                    ),
                                    TextButton(
                                      onPressed: () => Navigator.pop(context, true),
                                      style: TextButton.styleFrom(foregroundColor: theme.colorScheme.error),
                                      child: const Text('Remove'),
                                    ),
                                  ],
                                ),
                              );
                            },
                            onDismissed: (direction) {
                              viewModel.removeStudent(student.id, sectionId);
                            },
                            child: Padding(
                              padding: const EdgeInsets.all(16.0),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      CircleAvatar(
                                        backgroundColor: theme.colorScheme.primaryContainer,
                                        child: Icon(
                                          Icons.person,
                                          color: theme.colorScheme.onPrimaryContainer,
                                        ),
                                      ),
                                      const SizedBox(width: 16),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              '${student.firstName} ${student.lastName}',
                                              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                                            ),
                                            Text(
                                              'ID: ${student.studentNumber}',
                                              style: TextStyle(color: theme.colorScheme.onSurfaceVariant, fontSize: 13),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 16),
                                  SizedBox(
                                    width: double.infinity,
                                    child: AttendanceStatusPicker(
                                      selected: status,
                                      onChanged: (newStatus) {
                                        viewModel.markAttendance(sectionId, selectedDate, student.id, newStatus);
                                      },
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SummaryCard extends StatelessWidget {
  final String label;
  final int count;
  final Color color;
  final IconData icon;

  const _SummaryCard({
    required this.label,
    required this.count,
    required this.color,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            count.toString(),
            style: TextStyle(
              color: color,
              fontSize: 28,
              fontWeight: FontWeight.bold,
              height: 1.0,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            label,
            style: TextStyle(
              color: color.withValues(alpha: 0.8),
              fontWeight: FontWeight.w600,
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }
}

class _MarkAllChip extends StatelessWidget {
  final String label;
  final Color color;
  final IconData icon;
  final VoidCallback onTap;

  const _MarkAllChip({
    required this.label,
    required this.color,
    required this.icon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 8),
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surface,
            borderRadius: BorderRadius.circular(10),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.03),
                blurRadius: 4,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 14, color: color),
              const SizedBox(width: 4),
              Text(
                label,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: color,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
