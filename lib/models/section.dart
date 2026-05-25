import 'package:freezed_annotation/freezed_annotation.dart';

part 'section.freezed.dart';
part 'section.g.dart';

@freezed
abstract class Section with _$Section {
  const factory Section({
    required String id,
    required String name,
    required String classId,
    @Default([]) List<String> studentIds,
  }) = _Section;

  factory Section.fromJson(Map<String, dynamic> json) =>
      _$SectionFromJson(json);
}
