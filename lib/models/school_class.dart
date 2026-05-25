import 'package:flutter/material.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'school_class.freezed.dart';
part 'school_class.g.dart';

@freezed
abstract class SchoolClass with _$SchoolClass {
  const SchoolClass._();

  const factory SchoolClass({
    required String id,
    required String name,
    required String subject,
    required String professorId,
    required String colorHex,
  }) = _SchoolClass;

  Color get color {
    String hex = colorHex.replaceAll('#', '');
    if (hex.length == 6) {
      hex = 'FF$hex';
    }
    return Color(int.tryParse(hex, radix: 16) ?? 0xFF4285F4);
  }

  factory SchoolClass.fromJson(Map<String, dynamic> json) =>
      _$SchoolClassFromJson(json);
}
