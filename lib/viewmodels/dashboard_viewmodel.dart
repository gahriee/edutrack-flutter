import '../models/models.dart';
import '../repositories/attendance_repository.dart';

class DashboardViewModel {
  final AttendanceRepository _repository;

  DashboardViewModel(this._repository);

  Future<SchoolClass> addClass(String name, String subject, String colorHex) {
    return _repository.addClass(name, subject, colorHex);
  }

  Future<void> updateClass(String classId, String name, String subject, String colorHex) {
    return _repository.updateClass(classId, name, subject, colorHex);
  }

  Future<void> deleteClass(String classId) {
    return _repository.deleteClass(classId);
  }
}
