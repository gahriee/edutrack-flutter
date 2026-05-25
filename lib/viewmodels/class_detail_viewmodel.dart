import '../models/models.dart';
import '../repositories/attendance_repository.dart';

class ClassDetailViewModel {
  final AttendanceRepository _repository;

  ClassDetailViewModel(this._repository);

  Future<Section> addSection(String name, String classId) {
    return _repository.addSection(name, classId);
  }

  Future<void> deleteSection(String sectionId) {
    return _repository.deleteSection(sectionId);
  }
}
