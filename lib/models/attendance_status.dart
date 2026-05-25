import 'package:flutter/material.dart';

enum AttendanceStatus {
  present,
  absent,
  late,
  unset,
}

extension AttendanceStatusX on AttendanceStatus {
  String get label => name[0].toUpperCase() + name.substring(1);

  Color get color {
    switch (this) {
      case AttendanceStatus.present:
        return const Color(0xFF16A34A); // Green 600
      case AttendanceStatus.absent:
        return const Color(0xFFDC2626); // Red 600
      case AttendanceStatus.late:
        return const Color(0xFFD97706); // Amber 600
      case AttendanceStatus.unset:
        return const Color(0xFF94A3B8); // Slate 400
    }
  }

  IconData get icon {
    switch (this) {
      case AttendanceStatus.present:
        return Icons.check_circle_rounded;
      case AttendanceStatus.absent:
        return Icons.cancel_rounded;
      case AttendanceStatus.late:
        return Icons.schedule_rounded;
      case AttendanceStatus.unset:
        return Icons.radio_button_unchecked_rounded;
    }
  }
}
