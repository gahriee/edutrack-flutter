import 'package:freezed_annotation/freezed_annotation.dart';
import 'timestamp_converter.dart';
import 'attendance_status.dart';

part 'attendance_record.freezed.dart';
part 'attendance_record.g.dart';

@freezed
abstract class AttendanceRecord with _$AttendanceRecord {
  const factory AttendanceRecord({
    required String id,
    required String sectionId,
    required String studentId,
    @TimestampConverter() required DateTime date,
    required AttendanceStatus status,
  }) = _AttendanceRecord;

  factory AttendanceRecord.fromJson(Map<String, dynamic> json) =>
      _$AttendanceRecordFromJson(json);
}
