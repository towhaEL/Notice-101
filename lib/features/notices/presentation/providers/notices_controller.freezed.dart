// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'notices_controller.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$NoticesState {

 DateTime get serverTime; List<Notice> get notices;/// Notices whose read save is in flight (double-tap guard).
 Set<String> get savingIds; bool get markingAll;
/// Create a copy of NoticesState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$NoticesStateCopyWith<NoticesState> get copyWith => _$NoticesStateCopyWithImpl<NoticesState>(this as NoticesState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as NoticesState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is NoticesState&&(identical(other.serverTime, _this.serverTime) || other.serverTime == _this.serverTime)&&const DeepCollectionEquality().equals(other.notices, _this.notices)&&const DeepCollectionEquality().equals(other.savingIds, _this.savingIds)&&(identical(other.markingAll, _this.markingAll) || other.markingAll == _this.markingAll));
}


@override
int get hashCode {
  final _this = this as NoticesState;
  return Object.hash(runtimeType,_this.serverTime,const DeepCollectionEquality().hash(_this.notices),const DeepCollectionEquality().hash(_this.savingIds),_this.markingAll);
}

@override
String toString() {
  final _this = this as NoticesState;
  return 'NoticesState(serverTime: ${_this.serverTime}, notices: ${_this.notices}, savingIds: ${_this.savingIds}, markingAll: ${_this.markingAll})';
}


}

/// @nodoc
abstract mixin class $NoticesStateCopyWith<$Res>  {
  factory $NoticesStateCopyWith(NoticesState value, $Res Function(NoticesState) _then) = _$NoticesStateCopyWithImpl;
@useResult
$Res call({
 DateTime serverTime, List<Notice> notices, Set<String> savingIds, bool markingAll
});




}
/// @nodoc
class _$NoticesStateCopyWithImpl<$Res>
    implements $NoticesStateCopyWith<$Res> {
  _$NoticesStateCopyWithImpl(this._self, this._then);

  final NoticesState _self;
  final $Res Function(NoticesState) _then;

/// Create a copy of NoticesState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? serverTime = null,Object? notices = null,Object? savingIds = null,Object? markingAll = null,}) {
  return _then(NoticesState(
serverTime: null == serverTime ? _self.serverTime : serverTime // ignore: cast_nullable_to_non_nullable
as DateTime,notices: null == notices ? _self.notices : notices // ignore: cast_nullable_to_non_nullable
as List<Notice>,savingIds: null == savingIds ? _self.savingIds : savingIds // ignore: cast_nullable_to_non_nullable
as Set<String>,markingAll: null == markingAll ? _self.markingAll : markingAll // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [NoticesState].
extension NoticesStatePatterns on NoticesState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _NoticesState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _NoticesState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _NoticesState value)  $default,){
final _that = this;
switch (_that) {
case _NoticesState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _NoticesState value)?  $default,){
final _that = this;
switch (_that) {
case _NoticesState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( DateTime serverTime,  List<Notice> notices,  Set<String> savingIds,  bool markingAll)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _NoticesState() when $default != null:
return $default(_that.serverTime,_that.notices,_that.savingIds,_that.markingAll);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( DateTime serverTime,  List<Notice> notices,  Set<String> savingIds,  bool markingAll)  $default,) {final _that = this;
switch (_that) {
case _NoticesState():
return $default(_that.serverTime,_that.notices,_that.savingIds,_that.markingAll);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( DateTime serverTime,  List<Notice> notices,  Set<String> savingIds,  bool markingAll)?  $default,) {final _that = this;
switch (_that) {
case _NoticesState() when $default != null:
return $default(_that.serverTime,_that.notices,_that.savingIds,_that.markingAll);case _:
  return null;

}
}

}

/// @nodoc


class _NoticesState extends NoticesState {
  const _NoticesState({required this.serverTime, required  List<Notice> notices,  Set<String> savingIds = const <String>{}, this.markingAll = false}): _notices = notices,_savingIds = savingIds,super._();
  

@override final  DateTime serverTime;
 final  List<Notice> _notices;
@override List<Notice> get notices {
  if (_notices is EqualUnmodifiableListView) return _notices;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_notices);
}

/// Notices whose read save is in flight (double-tap guard).
 final  Set<String> _savingIds;
/// Notices whose read save is in flight (double-tap guard).
@override@JsonKey() Set<String> get savingIds {
  if (_savingIds is EqualUnmodifiableSetView) return _savingIds;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableSetView(_savingIds);
}

@override@JsonKey() final  bool markingAll;

/// Create a copy of NoticesState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$NoticesStateCopyWith<_NoticesState> get copyWith => __$NoticesStateCopyWithImpl<_NoticesState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _NoticesState&&(identical(other.serverTime, serverTime) || other.serverTime == serverTime)&&const DeepCollectionEquality().equals(other.notices, _notices)&&const DeepCollectionEquality().equals(other.savingIds, _savingIds)&&(identical(other.markingAll, markingAll) || other.markingAll == markingAll));
}


@override
int get hashCode {
    return Object.hash(runtimeType,serverTime,const DeepCollectionEquality().hash(_notices),const DeepCollectionEquality().hash(_savingIds),markingAll);
}

@override
String toString() {
    return 'NoticesState(serverTime: $serverTime, notices: $notices, savingIds: $savingIds, markingAll: $markingAll)';
}


}

/// @nodoc
abstract mixin class _$NoticesStateCopyWith<$Res> implements $NoticesStateCopyWith<$Res> {
  factory _$NoticesStateCopyWith(_NoticesState value, $Res Function(_NoticesState) _then) = __$NoticesStateCopyWithImpl;
@override @useResult
$Res call({
 DateTime serverTime, List<Notice> notices, Set<String> savingIds, bool markingAll
});




}
/// @nodoc
class __$NoticesStateCopyWithImpl<$Res>
    implements _$NoticesStateCopyWith<$Res> {
  __$NoticesStateCopyWithImpl(this._self, this._then);

  final _NoticesState _self;
  final $Res Function(_NoticesState) _then;

/// Create a copy of NoticesState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? serverTime = null,Object? notices = null,Object? savingIds = null,Object? markingAll = null,}) {
  return _then(_NoticesState(
serverTime: null == serverTime ? _self.serverTime : serverTime // ignore: cast_nullable_to_non_nullable
as DateTime,notices: null == notices ? _self._notices : notices // ignore: cast_nullable_to_non_nullable
as List<Notice>,savingIds: null == savingIds ? _self._savingIds : savingIds // ignore: cast_nullable_to_non_nullable
as Set<String>,markingAll: null == markingAll ? _self.markingAll : markingAll // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

// dart format on
