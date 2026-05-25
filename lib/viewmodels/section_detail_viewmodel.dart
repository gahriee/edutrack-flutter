import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/models.dart';
import '../repositories/attendance_repository.dart';
import '../providers/providers.dart';

class SectionDetailViewModel extends Notifier<DateTime> {
  late final AttendanceRepository _repository;

  @override
  DateTime build() {
    _repository = ref.watch(repositoryProvider);
    final now = DateTime.now();
    return DateTime(now.year, now.month, now.day);
  }

  void goToPreviousDay() {
    state = state.subtract(const Duration(days: 1));
  }

  void goToNextDay() {
    state = state.add(const Duration(days: 1));
  }

  void pickDate(DateTime date) {
    state = DateTime(date.year, date.month, date.day);
  }

  Future<void> markAttendance(String sectionId, DateTime date, String studentId, AttendanceStatus status) {
    return _repository.updateRecord(sectionId, date, studentId, status);
  }

  Future<void> removeStudent(String studentId, String sectionId) {
    return _repository.removeStudentFromSection(studentId, sectionId);
  }

  Future<void> addStudent(String studentId, String sectionId) {
    return _repository.addStudentToSection(studentId, sectionId);
  }
}
