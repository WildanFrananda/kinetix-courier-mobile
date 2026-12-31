// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of '../../../dto/wallet/driver_wallet_response.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$DriverWalletResponse {

 String get ownerPrincipalId; String get ownerType; bool get exists;@LedgerMinorConverter() int get availableBalance;@LedgerMinorConverter() int get heldOrPendingBalance; String get currency; int? get id;
/// Create a copy of DriverWalletResponse
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$DriverWalletResponseCopyWith<DriverWalletResponse> get copyWith => _$DriverWalletResponseCopyWithImpl<DriverWalletResponse>(this as DriverWalletResponse, _$identity);

  /// Serializes this DriverWalletResponse to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is DriverWalletResponse&&(identical(other.ownerPrincipalId, ownerPrincipalId) || other.ownerPrincipalId == ownerPrincipalId)&&(identical(other.ownerType, ownerType) || other.ownerType == ownerType)&&(identical(other.exists, exists) || other.exists == exists)&&(identical(other.availableBalance, availableBalance) || other.availableBalance == availableBalance)&&(identical(other.heldOrPendingBalance, heldOrPendingBalance) || other.heldOrPendingBalance == heldOrPendingBalance)&&(identical(other.currency, currency) || other.currency == currency)&&(identical(other.id, id) || other.id == id));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,ownerPrincipalId,ownerType,exists,availableBalance,heldOrPendingBalance,currency,id);

@override
String toString() {
  return 'DriverWalletResponse(ownerPrincipalId: $ownerPrincipalId, ownerType: $ownerType, exists: $exists, availableBalance: $availableBalance, heldOrPendingBalance: $heldOrPendingBalance, currency: $currency, id: $id)';
}


}

/// @nodoc
abstract mixin class $DriverWalletResponseCopyWith<$Res>  {
  factory $DriverWalletResponseCopyWith(DriverWalletResponse value, $Res Function(DriverWalletResponse) _then) = _$DriverWalletResponseCopyWithImpl;
@useResult
$Res call({
 String ownerPrincipalId, String ownerType, bool exists,@LedgerMinorConverter() int availableBalance,@LedgerMinorConverter() int heldOrPendingBalance, String currency, int? id
});




}
/// @nodoc
class _$DriverWalletResponseCopyWithImpl<$Res>
    implements $DriverWalletResponseCopyWith<$Res> {
  _$DriverWalletResponseCopyWithImpl(this._self, this._then);

  final DriverWalletResponse _self;
  final $Res Function(DriverWalletResponse) _then;

/// Create a copy of DriverWalletResponse
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? ownerPrincipalId = null,Object? ownerType = null,Object? exists = null,Object? availableBalance = null,Object? heldOrPendingBalance = null,Object? currency = null,Object? id = freezed,}) {
  return _then(_self.copyWith(
ownerPrincipalId: null == ownerPrincipalId ? _self.ownerPrincipalId : ownerPrincipalId // ignore: cast_nullable_to_non_nullable
as String,ownerType: null == ownerType ? _self.ownerType : ownerType // ignore: cast_nullable_to_non_nullable
as String,exists: null == exists ? _self.exists : exists // ignore: cast_nullable_to_non_nullable
as bool,availableBalance: null == availableBalance ? _self.availableBalance : availableBalance // ignore: cast_nullable_to_non_nullable
as int,heldOrPendingBalance: null == heldOrPendingBalance ? _self.heldOrPendingBalance : heldOrPendingBalance // ignore: cast_nullable_to_non_nullable
as int,currency: null == currency ? _self.currency : currency // ignore: cast_nullable_to_non_nullable
as String,id: freezed == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}

}


/// Adds pattern-matching-related methods to [DriverWalletResponse].
extension DriverWalletResponsePatterns on DriverWalletResponse {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _DriverWalletResponse value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _DriverWalletResponse() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _DriverWalletResponse value)  $default,){
final _that = this;
switch (_that) {
case _DriverWalletResponse():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _DriverWalletResponse value)?  $default,){
final _that = this;
switch (_that) {
case _DriverWalletResponse() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String ownerPrincipalId,  String ownerType,  bool exists, @LedgerMinorConverter()  int availableBalance, @LedgerMinorConverter()  int heldOrPendingBalance,  String currency,  int? id)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _DriverWalletResponse() when $default != null:
return $default(_that.ownerPrincipalId,_that.ownerType,_that.exists,_that.availableBalance,_that.heldOrPendingBalance,_that.currency,_that.id);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String ownerPrincipalId,  String ownerType,  bool exists, @LedgerMinorConverter()  int availableBalance, @LedgerMinorConverter()  int heldOrPendingBalance,  String currency,  int? id)  $default,) {final _that = this;
switch (_that) {
case _DriverWalletResponse():
return $default(_that.ownerPrincipalId,_that.ownerType,_that.exists,_that.availableBalance,_that.heldOrPendingBalance,_that.currency,_that.id);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String ownerPrincipalId,  String ownerType,  bool exists, @LedgerMinorConverter()  int availableBalance, @LedgerMinorConverter()  int heldOrPendingBalance,  String currency,  int? id)?  $default,) {final _that = this;
switch (_that) {
case _DriverWalletResponse() when $default != null:
return $default(_that.ownerPrincipalId,_that.ownerType,_that.exists,_that.availableBalance,_that.heldOrPendingBalance,_that.currency,_that.id);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _DriverWalletResponse extends DriverWalletResponse {
  const _DriverWalletResponse({required this.ownerPrincipalId, required this.ownerType, required this.exists, @LedgerMinorConverter() required this.availableBalance, @LedgerMinorConverter() required this.heldOrPendingBalance, required this.currency, this.id}): super._();
  factory _DriverWalletResponse.fromJson(Map<String, dynamic> json) => _$DriverWalletResponseFromJson(json);

@override final  String ownerPrincipalId;
@override final  String ownerType;
@override final  bool exists;
@override@LedgerMinorConverter() final  int availableBalance;
@override@LedgerMinorConverter() final  int heldOrPendingBalance;
@override final  String currency;
@override final  int? id;

/// Create a copy of DriverWalletResponse
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$DriverWalletResponseCopyWith<_DriverWalletResponse> get copyWith => __$DriverWalletResponseCopyWithImpl<_DriverWalletResponse>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$DriverWalletResponseToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _DriverWalletResponse&&(identical(other.ownerPrincipalId, ownerPrincipalId) || other.ownerPrincipalId == ownerPrincipalId)&&(identical(other.ownerType, ownerType) || other.ownerType == ownerType)&&(identical(other.exists, exists) || other.exists == exists)&&(identical(other.availableBalance, availableBalance) || other.availableBalance == availableBalance)&&(identical(other.heldOrPendingBalance, heldOrPendingBalance) || other.heldOrPendingBalance == heldOrPendingBalance)&&(identical(other.currency, currency) || other.currency == currency)&&(identical(other.id, id) || other.id == id));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,ownerPrincipalId,ownerType,exists,availableBalance,heldOrPendingBalance,currency,id);

@override
String toString() {
  return 'DriverWalletResponse(ownerPrincipalId: $ownerPrincipalId, ownerType: $ownerType, exists: $exists, availableBalance: $availableBalance, heldOrPendingBalance: $heldOrPendingBalance, currency: $currency, id: $id)';
}


}

/// @nodoc
abstract mixin class _$DriverWalletResponseCopyWith<$Res> implements $DriverWalletResponseCopyWith<$Res> {
  factory _$DriverWalletResponseCopyWith(_DriverWalletResponse value, $Res Function(_DriverWalletResponse) _then) = __$DriverWalletResponseCopyWithImpl;
@override @useResult
$Res call({
 String ownerPrincipalId, String ownerType, bool exists,@LedgerMinorConverter() int availableBalance,@LedgerMinorConverter() int heldOrPendingBalance, String currency, int? id
});




}
/// @nodoc
class __$DriverWalletResponseCopyWithImpl<$Res>
    implements _$DriverWalletResponseCopyWith<$Res> {
  __$DriverWalletResponseCopyWithImpl(this._self, this._then);

  final _DriverWalletResponse _self;
  final $Res Function(_DriverWalletResponse) _then;

/// Create a copy of DriverWalletResponse
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? ownerPrincipalId = null,Object? ownerType = null,Object? exists = null,Object? availableBalance = null,Object? heldOrPendingBalance = null,Object? currency = null,Object? id = freezed,}) {
  return _then(_DriverWalletResponse(
ownerPrincipalId: null == ownerPrincipalId ? _self.ownerPrincipalId : ownerPrincipalId // ignore: cast_nullable_to_non_nullable
as String,ownerType: null == ownerType ? _self.ownerType : ownerType // ignore: cast_nullable_to_non_nullable
as String,exists: null == exists ? _self.exists : exists // ignore: cast_nullable_to_non_nullable
as bool,availableBalance: null == availableBalance ? _self.availableBalance : availableBalance // ignore: cast_nullable_to_non_nullable
as int,heldOrPendingBalance: null == heldOrPendingBalance ? _self.heldOrPendingBalance : heldOrPendingBalance // ignore: cast_nullable_to_non_nullable
as int,currency: null == currency ? _self.currency : currency // ignore: cast_nullable_to_non_nullable
as String,id: freezed == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}


}

// dart format on
