// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of '../../../models/order/courier_dispatch_page.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$CourierDispatchPage {

 List<Order> get orders; int? get nextCursor;
/// Create a copy of CourierDispatchPage
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CourierDispatchPageCopyWith<CourierDispatchPage> get copyWith => _$CourierDispatchPageCopyWithImpl<CourierDispatchPage>(this as CourierDispatchPage, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CourierDispatchPage&&const DeepCollectionEquality().equals(other.orders, orders)&&(identical(other.nextCursor, nextCursor) || other.nextCursor == nextCursor));
}


@override
int get hashCode => Object.hash(runtimeType,const DeepCollectionEquality().hash(orders),nextCursor);

@override
String toString() {
  return 'CourierDispatchPage(orders: $orders, nextCursor: $nextCursor)';
}


}

/// @nodoc
abstract mixin class $CourierDispatchPageCopyWith<$Res>  {
  factory $CourierDispatchPageCopyWith(CourierDispatchPage value, $Res Function(CourierDispatchPage) _then) = _$CourierDispatchPageCopyWithImpl;
@useResult
$Res call({
 List<Order> orders, int? nextCursor
});




}
/// @nodoc
class _$CourierDispatchPageCopyWithImpl<$Res>
    implements $CourierDispatchPageCopyWith<$Res> {
  _$CourierDispatchPageCopyWithImpl(this._self, this._then);

  final CourierDispatchPage _self;
  final $Res Function(CourierDispatchPage) _then;

/// Create a copy of CourierDispatchPage
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? orders = null,Object? nextCursor = freezed,}) {
  return _then(_self.copyWith(
orders: null == orders ? _self.orders : orders // ignore: cast_nullable_to_non_nullable
as List<Order>,nextCursor: freezed == nextCursor ? _self.nextCursor : nextCursor // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}

}


/// Adds pattern-matching-related methods to [CourierDispatchPage].
extension CourierDispatchPagePatterns on CourierDispatchPage {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _CourierDispatchPage value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _CourierDispatchPage() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _CourierDispatchPage value)  $default,){
final _that = this;
switch (_that) {
case _CourierDispatchPage():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _CourierDispatchPage value)?  $default,){
final _that = this;
switch (_that) {
case _CourierDispatchPage() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( List<Order> orders,  int? nextCursor)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _CourierDispatchPage() when $default != null:
return $default(_that.orders,_that.nextCursor);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( List<Order> orders,  int? nextCursor)  $default,) {final _that = this;
switch (_that) {
case _CourierDispatchPage():
return $default(_that.orders,_that.nextCursor);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( List<Order> orders,  int? nextCursor)?  $default,) {final _that = this;
switch (_that) {
case _CourierDispatchPage() when $default != null:
return $default(_that.orders,_that.nextCursor);case _:
  return null;

}
}

}

/// @nodoc


class _CourierDispatchPage implements CourierDispatchPage {
  const _CourierDispatchPage({required final  List<Order> orders, this.nextCursor}): _orders = orders;
  

 final  List<Order> _orders;
@override List<Order> get orders {
  if (_orders is EqualUnmodifiableListView) return _orders;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_orders);
}

@override final  int? nextCursor;

/// Create a copy of CourierDispatchPage
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CourierDispatchPageCopyWith<_CourierDispatchPage> get copyWith => __$CourierDispatchPageCopyWithImpl<_CourierDispatchPage>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _CourierDispatchPage&&const DeepCollectionEquality().equals(other._orders, _orders)&&(identical(other.nextCursor, nextCursor) || other.nextCursor == nextCursor));
}


@override
int get hashCode => Object.hash(runtimeType,const DeepCollectionEquality().hash(_orders),nextCursor);

@override
String toString() {
  return 'CourierDispatchPage(orders: $orders, nextCursor: $nextCursor)';
}


}

/// @nodoc
abstract mixin class _$CourierDispatchPageCopyWith<$Res> implements $CourierDispatchPageCopyWith<$Res> {
  factory _$CourierDispatchPageCopyWith(_CourierDispatchPage value, $Res Function(_CourierDispatchPage) _then) = __$CourierDispatchPageCopyWithImpl;
@override @useResult
$Res call({
 List<Order> orders, int? nextCursor
});




}
/// @nodoc
class __$CourierDispatchPageCopyWithImpl<$Res>
    implements _$CourierDispatchPageCopyWith<$Res> {
  __$CourierDispatchPageCopyWithImpl(this._self, this._then);

  final _CourierDispatchPage _self;
  final $Res Function(_CourierDispatchPage) _then;

/// Create a copy of CourierDispatchPage
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? orders = null,Object? nextCursor = freezed,}) {
  return _then(_CourierDispatchPage(
orders: null == orders ? _self._orders : orders // ignore: cast_nullable_to_non_nullable
as List<Order>,nextCursor: freezed == nextCursor ? _self.nextCursor : nextCursor // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}


}

// dart format on
