// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of '../../../state/notification/notification_settings_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$NotificationSettingsState {

 NotificationPermissionStatus get permissionStatus; PushDeviceSnapshot get registration; bool get syncing; bool get requestingPermission; bool get syncSucceeded; Failure? get syncError;
/// Create a copy of NotificationSettingsState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$NotificationSettingsStateCopyWith<NotificationSettingsState> get copyWith => _$NotificationSettingsStateCopyWithImpl<NotificationSettingsState>(this as NotificationSettingsState, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is NotificationSettingsState&&(identical(other.permissionStatus, permissionStatus) || other.permissionStatus == permissionStatus)&&(identical(other.registration, registration) || other.registration == registration)&&(identical(other.syncing, syncing) || other.syncing == syncing)&&(identical(other.requestingPermission, requestingPermission) || other.requestingPermission == requestingPermission)&&(identical(other.syncSucceeded, syncSucceeded) || other.syncSucceeded == syncSucceeded)&&(identical(other.syncError, syncError) || other.syncError == syncError));
}


@override
int get hashCode => Object.hash(runtimeType,permissionStatus,registration,syncing,requestingPermission,syncSucceeded,syncError);

@override
String toString() {
  return 'NotificationSettingsState(permissionStatus: $permissionStatus, registration: $registration, syncing: $syncing, requestingPermission: $requestingPermission, syncSucceeded: $syncSucceeded, syncError: $syncError)';
}


}

/// @nodoc
abstract mixin class $NotificationSettingsStateCopyWith<$Res>  {
  factory $NotificationSettingsStateCopyWith(NotificationSettingsState value, $Res Function(NotificationSettingsState) _then) = _$NotificationSettingsStateCopyWithImpl;
@useResult
$Res call({
 NotificationPermissionStatus permissionStatus, PushDeviceSnapshot registration, bool syncing, bool requestingPermission, bool syncSucceeded, Failure? syncError
});


$PushDeviceSnapshotCopyWith<$Res> get registration;

}
/// @nodoc
class _$NotificationSettingsStateCopyWithImpl<$Res>
    implements $NotificationSettingsStateCopyWith<$Res> {
  _$NotificationSettingsStateCopyWithImpl(this._self, this._then);

  final NotificationSettingsState _self;
  final $Res Function(NotificationSettingsState) _then;

/// Create a copy of NotificationSettingsState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? permissionStatus = null,Object? registration = null,Object? syncing = null,Object? requestingPermission = null,Object? syncSucceeded = null,Object? syncError = freezed,}) {
  return _then(_self.copyWith(
permissionStatus: null == permissionStatus ? _self.permissionStatus : permissionStatus // ignore: cast_nullable_to_non_nullable
as NotificationPermissionStatus,registration: null == registration ? _self.registration : registration // ignore: cast_nullable_to_non_nullable
as PushDeviceSnapshot,syncing: null == syncing ? _self.syncing : syncing // ignore: cast_nullable_to_non_nullable
as bool,requestingPermission: null == requestingPermission ? _self.requestingPermission : requestingPermission // ignore: cast_nullable_to_non_nullable
as bool,syncSucceeded: null == syncSucceeded ? _self.syncSucceeded : syncSucceeded // ignore: cast_nullable_to_non_nullable
as bool,syncError: freezed == syncError ? _self.syncError : syncError // ignore: cast_nullable_to_non_nullable
as Failure?,
  ));
}
/// Create a copy of NotificationSettingsState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PushDeviceSnapshotCopyWith<$Res> get registration {
  
  return $PushDeviceSnapshotCopyWith<$Res>(_self.registration, (value) {
    return _then(_self.copyWith(registration: value));
  });
}
}


/// Adds pattern-matching-related methods to [NotificationSettingsState].
extension NotificationSettingsStatePatterns on NotificationSettingsState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _NotificationSettingsState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _NotificationSettingsState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _NotificationSettingsState value)  $default,){
final _that = this;
switch (_that) {
case _NotificationSettingsState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _NotificationSettingsState value)?  $default,){
final _that = this;
switch (_that) {
case _NotificationSettingsState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( NotificationPermissionStatus permissionStatus,  PushDeviceSnapshot registration,  bool syncing,  bool requestingPermission,  bool syncSucceeded,  Failure? syncError)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _NotificationSettingsState() when $default != null:
return $default(_that.permissionStatus,_that.registration,_that.syncing,_that.requestingPermission,_that.syncSucceeded,_that.syncError);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( NotificationPermissionStatus permissionStatus,  PushDeviceSnapshot registration,  bool syncing,  bool requestingPermission,  bool syncSucceeded,  Failure? syncError)  $default,) {final _that = this;
switch (_that) {
case _NotificationSettingsState():
return $default(_that.permissionStatus,_that.registration,_that.syncing,_that.requestingPermission,_that.syncSucceeded,_that.syncError);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( NotificationPermissionStatus permissionStatus,  PushDeviceSnapshot registration,  bool syncing,  bool requestingPermission,  bool syncSucceeded,  Failure? syncError)?  $default,) {final _that = this;
switch (_that) {
case _NotificationSettingsState() when $default != null:
return $default(_that.permissionStatus,_that.registration,_that.syncing,_that.requestingPermission,_that.syncSucceeded,_that.syncError);case _:
  return null;

}
}

}

/// @nodoc


class _NotificationSettingsState implements NotificationSettingsState {
  const _NotificationSettingsState({this.permissionStatus = NotificationPermissionStatus.notRequested, this.registration = const PushDeviceSnapshot(), this.syncing = false, this.requestingPermission = false, this.syncSucceeded = false, this.syncError});
  

@override@JsonKey() final  NotificationPermissionStatus permissionStatus;
@override@JsonKey() final  PushDeviceSnapshot registration;
@override@JsonKey() final  bool syncing;
@override@JsonKey() final  bool requestingPermission;
@override@JsonKey() final  bool syncSucceeded;
@override final  Failure? syncError;

/// Create a copy of NotificationSettingsState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$NotificationSettingsStateCopyWith<_NotificationSettingsState> get copyWith => __$NotificationSettingsStateCopyWithImpl<_NotificationSettingsState>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _NotificationSettingsState&&(identical(other.permissionStatus, permissionStatus) || other.permissionStatus == permissionStatus)&&(identical(other.registration, registration) || other.registration == registration)&&(identical(other.syncing, syncing) || other.syncing == syncing)&&(identical(other.requestingPermission, requestingPermission) || other.requestingPermission == requestingPermission)&&(identical(other.syncSucceeded, syncSucceeded) || other.syncSucceeded == syncSucceeded)&&(identical(other.syncError, syncError) || other.syncError == syncError));
}


@override
int get hashCode => Object.hash(runtimeType,permissionStatus,registration,syncing,requestingPermission,syncSucceeded,syncError);

@override
String toString() {
  return 'NotificationSettingsState(permissionStatus: $permissionStatus, registration: $registration, syncing: $syncing, requestingPermission: $requestingPermission, syncSucceeded: $syncSucceeded, syncError: $syncError)';
}


}

/// @nodoc
abstract mixin class _$NotificationSettingsStateCopyWith<$Res> implements $NotificationSettingsStateCopyWith<$Res> {
  factory _$NotificationSettingsStateCopyWith(_NotificationSettingsState value, $Res Function(_NotificationSettingsState) _then) = __$NotificationSettingsStateCopyWithImpl;
@override @useResult
$Res call({
 NotificationPermissionStatus permissionStatus, PushDeviceSnapshot registration, bool syncing, bool requestingPermission, bool syncSucceeded, Failure? syncError
});


@override $PushDeviceSnapshotCopyWith<$Res> get registration;

}
/// @nodoc
class __$NotificationSettingsStateCopyWithImpl<$Res>
    implements _$NotificationSettingsStateCopyWith<$Res> {
  __$NotificationSettingsStateCopyWithImpl(this._self, this._then);

  final _NotificationSettingsState _self;
  final $Res Function(_NotificationSettingsState) _then;

/// Create a copy of NotificationSettingsState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? permissionStatus = null,Object? registration = null,Object? syncing = null,Object? requestingPermission = null,Object? syncSucceeded = null,Object? syncError = freezed,}) {
  return _then(_NotificationSettingsState(
permissionStatus: null == permissionStatus ? _self.permissionStatus : permissionStatus // ignore: cast_nullable_to_non_nullable
as NotificationPermissionStatus,registration: null == registration ? _self.registration : registration // ignore: cast_nullable_to_non_nullable
as PushDeviceSnapshot,syncing: null == syncing ? _self.syncing : syncing // ignore: cast_nullable_to_non_nullable
as bool,requestingPermission: null == requestingPermission ? _self.requestingPermission : requestingPermission // ignore: cast_nullable_to_non_nullable
as bool,syncSucceeded: null == syncSucceeded ? _self.syncSucceeded : syncSucceeded // ignore: cast_nullable_to_non_nullable
as bool,syncError: freezed == syncError ? _self.syncError : syncError // ignore: cast_nullable_to_non_nullable
as Failure?,
  ));
}

/// Create a copy of NotificationSettingsState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PushDeviceSnapshotCopyWith<$Res> get registration {
  
  return $PushDeviceSnapshotCopyWith<$Res>(_self.registration, (value) {
    return _then(_self.copyWith(registration: value));
  });
}
}

// dart format on
