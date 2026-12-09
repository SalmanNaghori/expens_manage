// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'add_transaction_args.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$AddTransactionArgs {

 String? get initialType; String? get preselectedAccountUid; String? get preselectedCategoryUid; String? get editingTransactionUid;
/// Create a copy of AddTransactionArgs
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AddTransactionArgsCopyWith<AddTransactionArgs> get copyWith => _$AddTransactionArgsCopyWithImpl<AddTransactionArgs>(this as AddTransactionArgs, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as AddTransactionArgs;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AddTransactionArgs&&(identical(other.initialType, _this.initialType) || other.initialType == _this.initialType)&&(identical(other.preselectedAccountUid, _this.preselectedAccountUid) || other.preselectedAccountUid == _this.preselectedAccountUid)&&(identical(other.preselectedCategoryUid, _this.preselectedCategoryUid) || other.preselectedCategoryUid == _this.preselectedCategoryUid)&&(identical(other.editingTransactionUid, _this.editingTransactionUid) || other.editingTransactionUid == _this.editingTransactionUid));
}


@override
int get hashCode {
  final _this = this as AddTransactionArgs;
  return Object.hash(runtimeType,_this.initialType,_this.preselectedAccountUid,_this.preselectedCategoryUid,_this.editingTransactionUid);
}

@override
String toString() {
  final _this = this as AddTransactionArgs;
  return 'AddTransactionArgs(initialType: ${_this.initialType}, preselectedAccountUid: ${_this.preselectedAccountUid}, preselectedCategoryUid: ${_this.preselectedCategoryUid}, editingTransactionUid: ${_this.editingTransactionUid})';
}


}

/// @nodoc
abstract mixin class $AddTransactionArgsCopyWith<$Res>  {
  factory $AddTransactionArgsCopyWith(AddTransactionArgs value, $Res Function(AddTransactionArgs) _then) = _$AddTransactionArgsCopyWithImpl;
@useResult
$Res call({
 String? initialType, String? preselectedAccountUid, String? preselectedCategoryUid, String? editingTransactionUid
});




}
/// @nodoc
class _$AddTransactionArgsCopyWithImpl<$Res>
    implements $AddTransactionArgsCopyWith<$Res> {
  _$AddTransactionArgsCopyWithImpl(this._self, this._then);

  final AddTransactionArgs _self;
  final $Res Function(AddTransactionArgs) _then;

/// Create a copy of AddTransactionArgs
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? initialType = freezed,Object? preselectedAccountUid = freezed,Object? preselectedCategoryUid = freezed,Object? editingTransactionUid = freezed,}) {
  return _then(AddTransactionArgs(
initialType: freezed == initialType ? _self.initialType : initialType // ignore: cast_nullable_to_non_nullable
as String?,preselectedAccountUid: freezed == preselectedAccountUid ? _self.preselectedAccountUid : preselectedAccountUid // ignore: cast_nullable_to_non_nullable
as String?,preselectedCategoryUid: freezed == preselectedCategoryUid ? _self.preselectedCategoryUid : preselectedCategoryUid // ignore: cast_nullable_to_non_nullable
as String?,editingTransactionUid: freezed == editingTransactionUid ? _self.editingTransactionUid : editingTransactionUid // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [AddTransactionArgs].
extension AddTransactionArgsPatterns on AddTransactionArgs {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _AddTransactionArgs value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _AddTransactionArgs() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _AddTransactionArgs value)  $default,){
final _that = this;
switch (_that) {
case _AddTransactionArgs():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _AddTransactionArgs value)?  $default,){
final _that = this;
switch (_that) {
case _AddTransactionArgs() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String? initialType,  String? preselectedAccountUid,  String? preselectedCategoryUid,  String? editingTransactionUid)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _AddTransactionArgs() when $default != null:
return $default(_that.initialType,_that.preselectedAccountUid,_that.preselectedCategoryUid,_that.editingTransactionUid);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String? initialType,  String? preselectedAccountUid,  String? preselectedCategoryUid,  String? editingTransactionUid)  $default,) {final _that = this;
switch (_that) {
case _AddTransactionArgs():
return $default(_that.initialType,_that.preselectedAccountUid,_that.preselectedCategoryUid,_that.editingTransactionUid);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String? initialType,  String? preselectedAccountUid,  String? preselectedCategoryUid,  String? editingTransactionUid)?  $default,) {final _that = this;
switch (_that) {
case _AddTransactionArgs() when $default != null:
return $default(_that.initialType,_that.preselectedAccountUid,_that.preselectedCategoryUid,_that.editingTransactionUid);case _:
  return null;

}
}

}

/// @nodoc


class _AddTransactionArgs implements AddTransactionArgs {
  const _AddTransactionArgs({this.initialType, this.preselectedAccountUid, this.preselectedCategoryUid, this.editingTransactionUid});
  

@override final  String? initialType;
@override final  String? preselectedAccountUid;
@override final  String? preselectedCategoryUid;
@override final  String? editingTransactionUid;

/// Create a copy of AddTransactionArgs
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AddTransactionArgsCopyWith<_AddTransactionArgs> get copyWith => __$AddTransactionArgsCopyWithImpl<_AddTransactionArgs>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _AddTransactionArgs&&(identical(other.initialType, initialType) || other.initialType == initialType)&&(identical(other.preselectedAccountUid, preselectedAccountUid) || other.preselectedAccountUid == preselectedAccountUid)&&(identical(other.preselectedCategoryUid, preselectedCategoryUid) || other.preselectedCategoryUid == preselectedCategoryUid)&&(identical(other.editingTransactionUid, editingTransactionUid) || other.editingTransactionUid == editingTransactionUid));
}


@override
int get hashCode {
    return Object.hash(runtimeType,initialType,preselectedAccountUid,preselectedCategoryUid,editingTransactionUid);
}

@override
String toString() {
    return 'AddTransactionArgs(initialType: $initialType, preselectedAccountUid: $preselectedAccountUid, preselectedCategoryUid: $preselectedCategoryUid, editingTransactionUid: $editingTransactionUid)';
}


}

/// @nodoc
abstract mixin class _$AddTransactionArgsCopyWith<$Res> implements $AddTransactionArgsCopyWith<$Res> {
  factory _$AddTransactionArgsCopyWith(_AddTransactionArgs value, $Res Function(_AddTransactionArgs) _then) = __$AddTransactionArgsCopyWithImpl;
@override @useResult
$Res call({
 String? initialType, String? preselectedAccountUid, String? preselectedCategoryUid, String? editingTransactionUid
});




}
/// @nodoc
class __$AddTransactionArgsCopyWithImpl<$Res>
    implements _$AddTransactionArgsCopyWith<$Res> {
  __$AddTransactionArgsCopyWithImpl(this._self, this._then);

  final _AddTransactionArgs _self;
  final $Res Function(_AddTransactionArgs) _then;

/// Create a copy of AddTransactionArgs
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? initialType = freezed,Object? preselectedAccountUid = freezed,Object? preselectedCategoryUid = freezed,Object? editingTransactionUid = freezed,}) {
  return _then(_AddTransactionArgs(
initialType: freezed == initialType ? _self.initialType : initialType // ignore: cast_nullable_to_non_nullable
as String?,preselectedAccountUid: freezed == preselectedAccountUid ? _self.preselectedAccountUid : preselectedAccountUid // ignore: cast_nullable_to_non_nullable
as String?,preselectedCategoryUid: freezed == preselectedCategoryUid ? _self.preselectedCategoryUid : preselectedCategoryUid // ignore: cast_nullable_to_non_nullable
as String?,editingTransactionUid: freezed == editingTransactionUid ? _self.editingTransactionUid : editingTransactionUid // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
