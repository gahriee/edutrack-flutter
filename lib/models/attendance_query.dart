class AttendanceQuery {
  final String sectionId;
  final DateTime date;
  const AttendanceQuery({required this.sectionId, required this.date});

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AttendanceQuery &&
          sectionId == other.sectionId &&
          date.year == other.date.year &&
          date.month == other.date.month &&
          date.day == other.date.day;

  @override
  int get hashCode => Object.hash(sectionId, date.year, date.month, date.day);
}
