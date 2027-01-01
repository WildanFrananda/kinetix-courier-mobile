// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of '../../../models/wallet/driver_wallet.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$DriverWallet {

@CourierPrincipalIdConverter() CourierPrincipalId get ownerPrincipalId; bool get exists; int get availableMinor; int get pendingMinor; String get currency; int? get id;
/// Create a copy of DriverWallet
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$DriverWalletCopyWith<DriverWallet> get copyWith => _$DriverWalletCopyWithImpl<DriverWallet>(this as DriverWallet, _$identity);

  /// Serializes this DriverWallet to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is DriverWallet&&(identical(other.ownerPrincipalId, ownerPrincipalId) || other.ownerPrincipalId == ownerPrincipalId)&&(identical(other.exists, exists) || other.exists == exists)&&(identical(other.availableMinor, availableMinor) || other.availableMinor == availableMinor)&&(identical(other.pendingMinor, pendingMinor) || other.pendingMinor == pendingMinor)&&(identical(other.currency, currency) || other.currency == currency)&&(identical(other.id, id) || other.id == id));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,ownerPrincipalId,exists,availableMinor,pendingMinor,currency,id);

@override
String toString() {
  return 'DriverWallet(ownerPrincipalId: $ownerPrincipalId, exists: $exists, availableMinor: $availableMinor, pendingMinor: $pendingMinor, currency: $currency, id: $id)';
}


}

/// @nodoc
abstract mixin class $DriverWalletCopyWith<$Res>  {
  factory $DriverWalletCopyWith(DriverWallet value, $Res Function(DriverWallet) _then) = _$DriverWalletCopyWithImpl;
@useResult
$Res call({
@CourierPrincipalIdConverter() CourierPrincipalId ownerPrincipalId, bool exists, int availableMinor, int pendingMinor, String currency, int? id
});




}
/// @nodoc
class _$DriverWalletCopyWithImpl<$Res>
    implements $DriverWalletCopyWith<$Res> {
  _$DriverWalletCopyWithImpl(this._self, this._then);

  final DriverWallet _self;
  final $Res Function(DriverWallet) _then;

/// Create a copy of DriverWallet
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? ownerPrincipalId = null,Object? exists = null,Object? availableMinor = null,Object? pendingMinor = null,Object? currency = null,Object? id = freezed,}) {
  return _then(_self.copyWith(
ownerPrincipalId: null == ownerPrincipalId ? _self.ownerPrincipalId : ownerPrincipalId // ignore: cast_nullable_to_non_nullable
as CourierPrincipalId,exists: null == exists ? _self.exists : exists // ignore: cast_nullable_to_non_nullable
as bool,availableMinor: null == availableMinor ? _self.availableMinor : availableMinor // ignore: cast_nullable_to_non_nullable
as int,pendingMinor: null == pendingMinor ? _self.pendingMinor : pendingMinor // ignore: cast_nullable_to_non_nullable
as int,currency: null == currency ? _self.currency : currency // ignore: cast_nullable_to_non_nullable
as String,id: freezed == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}

}


/// Adds pattern-matching-related methods to [DriverWallet].
extension DriverWalletPatterns on DriverWallet {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _DriverWallet value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _DriverWallet() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _DriverWallet value)  $default,){
final _that = this;
switch (_that) {
case _DriverWallet():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _DriverWallet value)?  $default,){
final _that = this;
switch (_that) {
case _DriverWallet() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@CourierPrincipalIdConverter()  CourierPrincipalId ownerPrincipalId,  bool exists,  int availableMinor,  int pendingMinor,  String currency,  int? id)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _DriverWallet() when $default != null:
return $default(_that.ownerPrincipalId,_that.exists,_that.availableMinor,_that.pendingMinor,_that.currency,_that.id);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@CourierPrincipalIdConverter()  CourierPrincipalId ownerPrincipalId,  bool exists,  int availableMinor,  int pendingMinor,  String currency,  int? id)  $default,) {final _that = this;
switch (_that) {
case _DriverWallet():
return $default(_that.ownerPrincipalId,_that.exists,_that.availableMinor,_that.pendingMinor,_that.currency,_that.id);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@CourierPrincipalIdConverter()  CourierPrincipalId ownerPrincipalId,  bool exists,  int availableMinor,  int pendingMinor,  String currency,  int? id)?  $default,) {final _that = this;
switch (_that) {
case _DriverWallet() when $default != null:
return $default(_that.ownerPrincipalId,_that.exists,_that.availableMinor,_that.pendingMinor,_that.currency,_that.id);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _DriverWallet implements DriverWallet {
  const _DriverWallet({@CourierPrincipalIdConverter() required this.ownerPrincipalId, required this.exists, required this.availableMinor, required this.pendingMinor, required this.currency, this.id});
  factory _DriverWallet.fromJson(Map<String, dynamic> json) => _$DriverWalletFromJson(json);

@override@CourierPrincipalIdConverter() final  CourierPrincipalId ownerPrincipalId;
@override final  bool exists;
@override final  int availableMinor;
@override final  int pendingMinor;
@override final  String currency;
@override final  int? id;

/// Create a copy of DriverWallet
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$DriverWalletCopyWith<_DriverWallet> get copyWith => __$DriverWalletCopyWithImpl<_DriverWallet>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$DriverWalletToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _DriverWallet&&(identical(other.ownerPrincipalId, ownerPrincipalId) || other.ownerPrincipalId == ownerPrincipalId)&&(identical(other.exists, exists) || other.exists == exists)&&(identical(other.availableMinor, availableMinor) || other.availableMinor == availableMinor)&&(identical(other.pendingMinor, pendingMinor) || other.pendingMinor == pendingMinor)&&(identical(other.currency, currency) || other.currency == currency)&&(identical(other.id, id) || other.id == id));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,ownerPrincipalId,exists,availableMinor,pendingMinor,currency,id);

@override
String toString() {
  return 'DriverWallet(ownerPrincipalId: $ownerPrincipalId, exists: $exists, availableMinor: $availableMinor, pendingMinor: $pendingMinor, currency: $currency, id: $id)';
}


}

/// @nodoc
abstract mixin class _$DriverWalletCopyWith<$Res> implements $DriverWalletCopyWith<$Res> {
  factory _$DriverWalletCopyWith(_DriverWallet value, $Res Function(_DriverWallet) _then) = __$DriverWalletCopyWithImpl;
@override @useResult
$Res call({
@CourierPrincipalIdConverter() CourierPrincipalId ownerPrincipalId, bool exists, int availableMinor, int pendingMinor, String currency, int? id
});




}
/// @nodoc
class __$DriverWalletCopyWithImpl<$Res>
    implements _$DriverWalletCopyWith<$Res> {
  __$DriverWalletCopyWithImpl(this._self, this._then);

  final _DriverWallet _self;
  final $Res Function(_DriverWallet) _then;

/// Create a copy of DriverWallet
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? ownerPrincipalId = null,Object? exists = null,Object? availableMinor = null,Object? pendingMinor = null,Object? currency = null,Object? id = freezed,}) {
  return _then(_DriverWallet(
ownerPrincipalId: null == ownerPrincipalId ? _self.ownerPrincipalId : ownerPrincipalId // ignore: cast_nullable_to_non_nullable
as CourierPrincipalId,exists: null == exists ? _self.exists : exists // ignore: cast_nullable_to_non_nullable
as bool,availableMinor: null == availableMinor ? _self.availableMinor : availableMinor // ignore: cast_nullable_to_non_nullable
as int,pendingMinor: null == pendingMinor ? _self.pendingMinor : pendingMinor // ignore: cast_nullable_to_non_nullable
as int,currency: null == currency ? _self.currency : currency // ignore: cast_nullable_to_non_nullable
as String,id: freezed == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}


}

// dart format on
