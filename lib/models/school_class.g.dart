// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'school_class.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_SchoolClass _$SchoolClassFromJson(Map<String, dynamic> json) => _SchoolClass(
  id: json['id'] as String,
  name: json['name'] as String,
  subject: json['subject'] as String,
  professorId: json['professorId'] as String,
  colorHex: json['colorHex'] as String,
);

Map<String, dynamic> _$SchoolClassToJson(_SchoolClass instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'subject': instance.subject,
      'professorId': instance.professorId,
      'colorHex': instance.colorHex,
    };
