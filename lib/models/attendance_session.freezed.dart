// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'attendance_session.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$AttendanceSession {

 String get id; String get sectionId; DateTime get date; List<AttendanceRecord> get records;
/// Create a copy of AttendanceSession
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AttendanceSessionCopyWith<AttendanceSession> get copyWith => _$AttendanceSessionCopyWithImpl<AttendanceSession>(this as AttendanceSession, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AttendanceSession&&(identical(other.id, id) || other.id == id)&&(identical(other.sectionId, sectionId) || other.sectionId == sectionId)&&(identical(other.date, date) || other.date == date)&&const DeepCollectionEquality().equals(other.records, records));
}


@override
int get hashCode => Object.hash(runtimeType,id,sectionId,date,const DeepCollectionEquality().hash(records));

@override
String toString() {
  return 'AttendanceSession(id: $id, sectionId: $sectionId, date: $date, records: $records)';
}


}

/// @nodoc
abstract mixin class $AttendanceSessionCopyWith<$Res>  {
  factory $AttendanceSessionCopyWith(AttendanceSession value, $Res Function(AttendanceSession) _then) = _$AttendanceSessionCopyWithImpl;
@useResult
$Res call({
 String id, String sectionId, DateTime date, List<AttendanceRecord> records
});




}
/// @nodoc
class _$AttendanceSessionCopyWithImpl<$Res>
    implements $AttendanceSessionCopyWith<$Res> {
  _$AttendanceSessionCopyWithImpl(this._self, this._then);

  final AttendanceSession _self;
  final $Res Function(AttendanceSession) _then;

/// Create a copy of AttendanceSession
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? sectionId = null,Object? date = null,Object? records = null,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,sectionId: null == sectionId ? _self.sectionId : sectionId // ignore: cast_nullable_to_non_nullable
as String,date: null == date ? _self.date : date // ignore: cast_nullable_to_non_nullable
as DateTime,records: null == records ? _self.records : records // ignore: cast_nullable_to_non_nullable
as List<AttendanceRecord>,
  ));
}

}


/// Adds pattern-matching-related methods to [AttendanceSession].
extension AttendanceSessionPatterns on AttendanceSession {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _AttendanceSession value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _AttendanceSession() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _AttendanceSession value)  $default,){
final _that = this;
switch (_that) {
case _AttendanceSession():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _AttendanceSession value)?  $default,){
final _that = this;
switch (_that) {
case _AttendanceSession() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String sectionId,  DateTime date,  List<AttendanceRecord> records)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _AttendanceSession() when $default != null:
return $default(_that.id,_that.sectionId,_that.date,_that.records);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String sectionId,  DateTime date,  List<AttendanceRecord> records)  $default,) {final _that = this;
switch (_that) {
case _AttendanceSession():
return $default(_that.id,_that.sectionId,_that.date,_that.records);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String sectionId,  DateTime date,  List<AttendanceRecord> records)?  $default,) {final _that = this;
switch (_that) {
case _AttendanceSession() when $default != null:
return $default(_that.id,_that.sectionId,_that.date,_that.records);case _:
  return null;

}
}

}

/// @nodoc


class _AttendanceSession implements AttendanceSession {
  const _AttendanceSession({required this.id, required this.sectionId, required this.date, required final  List<AttendanceRecord> records}): _records = records;
  

@override final  String id;
@override final  String sectionId;
@override final  DateTime date;
 final  List<AttendanceRecord> _records;
@override List<AttendanceRecord> get records {
  if (_records is EqualUnmodifiableListView) return _records;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_records);
}


/// Create a copy of AttendanceSession
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AttendanceSessionCopyWith<_AttendanceSession> get copyWith => __$AttendanceSessionCopyWithImpl<_AttendanceSession>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _AttendanceSession&&(identical(other.id, id) || other.id == id)&&(identical(other.sectionId, sectionId) || other.sectionId == sectionId)&&(identical(other.date, date) || other.date == date)&&const DeepCollectionEquality().equals(other._records, _records));
}


@override
int get hashCode => Object.hash(runtimeType,id,sectionId,date,const DeepCollectionEquality().hash(_records));

@override
String toString() {
  return 'AttendanceSession(id: $id, sectionId: $sectionId, date: $date, records: $records)';
}


}

/// @nodoc
abstract mixin class _$AttendanceSessionCopyWith<$Res> implements $AttendanceSessionCopyWith<$Res> {
  factory _$AttendanceSessionCopyWith(_AttendanceSession value, $Res Function(_AttendanceSession) _then) = __$AttendanceSessionCopyWithImpl;
@override @useResult
$Res call({
 String id, String sectionId, DateTime date, List<AttendanceRecord> records
});




}
/// @nodoc
class __$AttendanceSessionCopyWithImpl<$Res>
    implements _$AttendanceSessionCopyWith<$Res> {
  __$AttendanceSessionCopyWithImpl(this._self, this._then);

  final _AttendanceSession _self;
  final $Res Function(_AttendanceSession) _then;

/// Create a copy of AttendanceSession
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? sectionId = null,Object? date = null,Object? records = null,}) {
  return _then(_AttendanceSession(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,sectionId: null == sectionId ? _self.sectionId : sectionId // ignore: cast_nullable_to_non_nullable
as String,date: null == date ? _self.date : date // ignore: cast_nullable_to_non_nullable
as DateTime,records: null == records ? _self._records : records // ignore: cast_nullable_to_non_nullable
as List<AttendanceRecord>,
  ));
}


}

// dart format on
