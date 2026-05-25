import 'package:freezed_annotation/freezed_annotation.dart';

part 'professor.freezed.dart';
part 'professor.g.dart';

@freezed
abstract class Professor with _$Professor {
  const factory Professor({
    required String id,
    required String name,
    required String email,
  }) = _Professor;

  factory Professor.fromJson(Map<String, dynamic> json) =>
      _$ProfessorFromJson(json);
}
