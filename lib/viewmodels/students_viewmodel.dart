import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/models.dart';
import '../repositories/attendance_repository.dart';
import '../providers/providers.dart';

class StudentsViewModel extends Notifier<String> {
  late final AttendanceRepository _repository;

  @override
  String build() {
    _repository = ref.watch(repositoryProvider);
    return '';
  }

  void updateSearchQuery(String query) {
    state = query;
  }

  Future<Student> createStudent(String firstName, String lastName, String studentNumber, String email) {
    return _repository.createStudent(firstName, lastName, studentNumber, email);
  }

  Future<void> updateStudent(String studentId, String firstName, String lastName, String studentNumber, String email) {
    return _repository.updateStudent(studentId, firstName, lastName, studentNumber, email);
  }

  Future<void> deleteStudent(String studentId) {
    return _repository.deleteStudent(studentId);
  }

  Future<void> addToSection(String studentId, String sectionId) {
    return _repository.addStudentToSection(studentId, sectionId);
  }

  Future<List<Student>> importCSV(String csvString) {
    return _repository.importStudentsCSV(csvString);
  }
}
