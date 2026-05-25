import 'package:freezed_annotation/freezed_annotation.dart';
import 'attendance_record.dart';

part 'attendance_session.freezed.dart';

@freezed
abstract class AttendanceSession with _$AttendanceSession {
  const factory AttendanceSession({
    required String id,
    required String sectionId,
    required DateTime date,
    required List<AttendanceRecord> records,
  }) = _AttendanceSession;
}
