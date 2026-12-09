// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'transaction_filter_data.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$TransactionFilterData {

 String? get accountUid; String? get categoryUid; String? get type; DateTime? get startDateUtc; DateTime? get endDateUtc; String get searchQuery;
/// Create a copy of TransactionFilterData
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TransactionFilterDataCopyWith<TransactionFilterData> get copyWith => _$TransactionFilterDataCopyWithImpl<TransactionFilterData>(this as TransactionFilterData, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as TransactionFilterData;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is TransactionFilterData&&(identical(other.accountUid, _this.accountUid) || other.accountUid == _this.accountUid)&&(identical(other.categoryUid, _this.categoryUid) || other.categoryUid == _this.categoryUid)&&(identical(other.type, _this.type) || other.type == _this.type)&&(identical(other.startDateUtc, _this.startDateUtc) || other.startDateUtc == _this.startDateUtc)&&(identical(other.endDateUtc, _this.endDateUtc) || other.endDateUtc == _this.endDateUtc)&&(identical(other.searchQuery, _this.searchQuery) || other.searchQuery == _this.searchQuery));
}


@override
int get hashCode {
  final _this = this as TransactionFilterData;
  return Object.hash(runtimeType,_this.accountUid,_this.categoryUid,_this.type,_this.startDateUtc,_this.endDateUtc,_this.searchQuery);
}

@override
String toString() {
  final _this = this as TransactionFilterData;
  return 'TransactionFilterData(accountUid: ${_this.accountUid}, categoryUid: ${_this.categoryUid}, type: ${_this.type}, startDateUtc: ${_this.startDateUtc}, endDateUtc: ${_this.endDateUtc}, searchQuery: ${_this.searchQuery})';
}


}

/// @nodoc
abstract mixin class $TransactionFilterDataCopyWith<$Res>  {
  factory $TransactionFilterDataCopyWith(TransactionFilterData value, $Res Function(TransactionFilterData) _then) = _$TransactionFilterDataCopyWithImpl;
@useResult
$Res call({
 String? accountUid, String? categoryUid, String? type, DateTime? startDateUtc, DateTime? endDateUtc, String searchQuery
});




}
/// @nodoc
class _$TransactionFilterDataCopyWithImpl<$Res>
    implements $TransactionFilterDataCopyWith<$Res> {
  _$TransactionFilterDataCopyWithImpl(this._self, this._then);

  final TransactionFilterData _self;
  final $Res Function(TransactionFilterData) _then;

/// Create a copy of TransactionFilterData
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? accountUid = freezed,Object? categoryUid = freezed,Object? type = freezed,Object? startDateUtc = freezed,Object? endDateUtc = freezed,Object? searchQuery = null,}) {
  return _then(TransactionFilterData(
accountUid: freezed == accountUid ? _self.accountUid : accountUid // ignore: cast_nullable_to_non_nullable
as String?,categoryUid: freezed == categoryUid ? _self.categoryUid : categoryUid // ignore: cast_nullable_to_non_nullable
as String?,type: freezed == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as String?,startDateUtc: freezed == startDateUtc ? _self.startDateUtc : startDateUtc // ignore: cast_nullable_to_non_nullable
as DateTime?,endDateUtc: freezed == endDateUtc ? _self.endDateUtc : endDateUtc // ignore: cast_nullable_to_non_nullable
as DateTime?,searchQuery: null == searchQuery ? _self.searchQuery : searchQuery // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [TransactionFilterData].
extension TransactionFilterDataPatterns on TransactionFilterData {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _TransactionFilterData value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _TransactionFilterData() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _TransactionFilterData value)  $default,){
final _that = this;
switch (_that) {
case _TransactionFilterData():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _TransactionFilterData value)?  $default,){
final _that = this;
switch (_that) {
case _TransactionFilterData() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String? accountUid,  String? categoryUid,  String? type,  DateTime? startDateUtc,  DateTime? endDateUtc,  String searchQuery)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _TransactionFilterData() when $default != null:
return $default(_that.accountUid,_that.categoryUid,_that.type,_that.startDateUtc,_that.endDateUtc,_that.searchQuery);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String? accountUid,  String? categoryUid,  String? type,  DateTime? startDateUtc,  DateTime? endDateUtc,  String searchQuery)  $default,) {final _that = this;
switch (_that) {
case _TransactionFilterData():
return $default(_that.accountUid,_that.categoryUid,_that.type,_that.startDateUtc,_that.endDateUtc,_that.searchQuery);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String? accountUid,  String? categoryUid,  String? type,  DateTime? startDateUtc,  DateTime? endDateUtc,  String searchQuery)?  $default,) {final _that = this;
switch (_that) {
case _TransactionFilterData() when $default != null:
return $default(_that.accountUid,_that.categoryUid,_that.type,_that.startDateUtc,_that.endDateUtc,_that.searchQuery);case _:
  return null;

}
}

}

/// @nodoc


class _TransactionFilterData implements TransactionFilterData {
  const _TransactionFilterData({this.accountUid, this.categoryUid, this.type, this.startDateUtc, this.endDateUtc, this.searchQuery = ''});
  

@override final  String? accountUid;
@override final  String? categoryUid;
@override final  String? type;
@override final  DateTime? startDateUtc;
@override final  DateTime? endDateUtc;
@override@JsonKey() final  String searchQuery;

/// Create a copy of TransactionFilterData
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$TransactionFilterDataCopyWith<_TransactionFilterData> get copyWith => __$TransactionFilterDataCopyWithImpl<_TransactionFilterData>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _TransactionFilterData&&(identical(other.accountUid, accountUid) || other.accountUid == accountUid)&&(identical(other.categoryUid, categoryUid) || other.categoryUid == categoryUid)&&(identical(other.type, type) || other.type == type)&&(identical(other.startDateUtc, startDateUtc) || other.startDateUtc == startDateUtc)&&(identical(other.endDateUtc, endDateUtc) || other.endDateUtc == endDateUtc)&&(identical(other.searchQuery, searchQuery) || other.searchQuery == searchQuery));
}


@override
int get hashCode {
    return Object.hash(runtimeType,accountUid,categoryUid,type,startDateUtc,endDateUtc,searchQuery);
}

@override
String toString() {
    return 'TransactionFilterData(accountUid: $accountUid, categoryUid: $categoryUid, type: $type, startDateUtc: $startDateUtc, endDateUtc: $endDateUtc, searchQuery: $searchQuery)';
}


}

/// @nodoc
abstract mixin class _$TransactionFilterDataCopyWith<$Res> implements $TransactionFilterDataCopyWith<$Res> {
  factory _$TransactionFilterDataCopyWith(_TransactionFilterData value, $Res Function(_TransactionFilterData) _then) = __$TransactionFilterDataCopyWithImpl;
@override @useResult
$Res call({
 String? accountUid, String? categoryUid, String? type, DateTime? startDateUtc, DateTime? endDateUtc, String searchQuery
});




}
/// @nodoc
class __$TransactionFilterDataCopyWithImpl<$Res>
    implements _$TransactionFilterDataCopyWith<$Res> {
  __$TransactionFilterDataCopyWithImpl(this._self, this._then);

  final _TransactionFilterData _self;
  final $Res Function(_TransactionFilterData) _then;

/// Create a copy of TransactionFilterData
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? accountUid = freezed,Object? categoryUid = freezed,Object? type = freezed,Object? startDateUtc = freezed,Object? endDateUtc = freezed,Object? searchQuery = null,}) {
  return _then(_TransactionFilterData(
accountUid: freezed == accountUid ? _self.accountUid : accountUid // ignore: cast_nullable_to_non_nullable
as String?,categoryUid: freezed == categoryUid ? _self.categoryUid : categoryUid // ignore: cast_nullable_to_non_nullable
as String?,type: freezed == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as String?,startDateUtc: freezed == startDateUtc ? _self.startDateUtc : startDateUtc // ignore: cast_nullable_to_non_nullable
as DateTime?,endDateUtc: freezed == endDateUtc ? _self.endDateUtc : endDateUtc // ignore: cast_nullable_to_non_nullable
as DateTime?,searchQuery: null == searchQuery ? _self.searchQuery : searchQuery // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on
