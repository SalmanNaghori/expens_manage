// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'report_filter_data.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$ReportFilterData {

 String? get accountUid; String? get categoryUid; DateTime? get startDateUtc; DateTime? get endDateUtc; String get periodPreset;
/// Create a copy of ReportFilterData
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ReportFilterDataCopyWith<ReportFilterData> get copyWith => _$ReportFilterDataCopyWithImpl<ReportFilterData>(this as ReportFilterData, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as ReportFilterData;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ReportFilterData&&(identical(other.accountUid, _this.accountUid) || other.accountUid == _this.accountUid)&&(identical(other.categoryUid, _this.categoryUid) || other.categoryUid == _this.categoryUid)&&(identical(other.startDateUtc, _this.startDateUtc) || other.startDateUtc == _this.startDateUtc)&&(identical(other.endDateUtc, _this.endDateUtc) || other.endDateUtc == _this.endDateUtc)&&(identical(other.periodPreset, _this.periodPreset) || other.periodPreset == _this.periodPreset));
}


@override
int get hashCode {
  final _this = this as ReportFilterData;
  return Object.hash(runtimeType,_this.accountUid,_this.categoryUid,_this.startDateUtc,_this.endDateUtc,_this.periodPreset);
}

@override
String toString() {
  final _this = this as ReportFilterData;
  return 'ReportFilterData(accountUid: ${_this.accountUid}, categoryUid: ${_this.categoryUid}, startDateUtc: ${_this.startDateUtc}, endDateUtc: ${_this.endDateUtc}, periodPreset: ${_this.periodPreset})';
}


}

/// @nodoc
abstract mixin class $ReportFilterDataCopyWith<$Res>  {
  factory $ReportFilterDataCopyWith(ReportFilterData value, $Res Function(ReportFilterData) _then) = _$ReportFilterDataCopyWithImpl;
@useResult
$Res call({
 String? accountUid, String? categoryUid, DateTime? startDateUtc, DateTime? endDateUtc, String periodPreset
});




}
/// @nodoc
class _$ReportFilterDataCopyWithImpl<$Res>
    implements $ReportFilterDataCopyWith<$Res> {
  _$ReportFilterDataCopyWithImpl(this._self, this._then);

  final ReportFilterData _self;
  final $Res Function(ReportFilterData) _then;

/// Create a copy of ReportFilterData
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? accountUid = freezed,Object? categoryUid = freezed,Object? startDateUtc = freezed,Object? endDateUtc = freezed,Object? periodPreset = null,}) {
  return _then(ReportFilterData(
accountUid: freezed == accountUid ? _self.accountUid : accountUid // ignore: cast_nullable_to_non_nullable
as String?,categoryUid: freezed == categoryUid ? _self.categoryUid : categoryUid // ignore: cast_nullable_to_non_nullable
as String?,startDateUtc: freezed == startDateUtc ? _self.startDateUtc : startDateUtc // ignore: cast_nullable_to_non_nullable
as DateTime?,endDateUtc: freezed == endDateUtc ? _self.endDateUtc : endDateUtc // ignore: cast_nullable_to_non_nullable
as DateTime?,periodPreset: null == periodPreset ? _self.periodPreset : periodPreset // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [ReportFilterData].
extension ReportFilterDataPatterns on ReportFilterData {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ReportFilterData value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ReportFilterData() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ReportFilterData value)  $default,){
final _that = this;
switch (_that) {
case _ReportFilterData():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ReportFilterData value)?  $default,){
final _that = this;
switch (_that) {
case _ReportFilterData() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String? accountUid,  String? categoryUid,  DateTime? startDateUtc,  DateTime? endDateUtc,  String periodPreset)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ReportFilterData() when $default != null:
return $default(_that.accountUid,_that.categoryUid,_that.startDateUtc,_that.endDateUtc,_that.periodPreset);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String? accountUid,  String? categoryUid,  DateTime? startDateUtc,  DateTime? endDateUtc,  String periodPreset)  $default,) {final _that = this;
switch (_that) {
case _ReportFilterData():
return $default(_that.accountUid,_that.categoryUid,_that.startDateUtc,_that.endDateUtc,_that.periodPreset);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String? accountUid,  String? categoryUid,  DateTime? startDateUtc,  DateTime? endDateUtc,  String periodPreset)?  $default,) {final _that = this;
switch (_that) {
case _ReportFilterData() when $default != null:
return $default(_that.accountUid,_that.categoryUid,_that.startDateUtc,_that.endDateUtc,_that.periodPreset);case _:
  return null;

}
}

}

/// @nodoc


class _ReportFilterData implements ReportFilterData {
  const _ReportFilterData({this.accountUid, this.categoryUid, this.startDateUtc, this.endDateUtc, this.periodPreset = 'thisMonth'});
  

@override final  String? accountUid;
@override final  String? categoryUid;
@override final  DateTime? startDateUtc;
@override final  DateTime? endDateUtc;
@override@JsonKey() final  String periodPreset;

/// Create a copy of ReportFilterData
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ReportFilterDataCopyWith<_ReportFilterData> get copyWith => __$ReportFilterDataCopyWithImpl<_ReportFilterData>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ReportFilterData&&(identical(other.accountUid, accountUid) || other.accountUid == accountUid)&&(identical(other.categoryUid, categoryUid) || other.categoryUid == categoryUid)&&(identical(other.startDateUtc, startDateUtc) || other.startDateUtc == startDateUtc)&&(identical(other.endDateUtc, endDateUtc) || other.endDateUtc == endDateUtc)&&(identical(other.periodPreset, periodPreset) || other.periodPreset == periodPreset));
}


@override
int get hashCode {
    return Object.hash(runtimeType,accountUid,categoryUid,startDateUtc,endDateUtc,periodPreset);
}

@override
String toString() {
    return 'ReportFilterData(accountUid: $accountUid, categoryUid: $categoryUid, startDateUtc: $startDateUtc, endDateUtc: $endDateUtc, periodPreset: $periodPreset)';
}


}

/// @nodoc
abstract mixin class _$ReportFilterDataCopyWith<$Res> implements $ReportFilterDataCopyWith<$Res> {
  factory _$ReportFilterDataCopyWith(_ReportFilterData value, $Res Function(_ReportFilterData) _then) = __$ReportFilterDataCopyWithImpl;
@override @useResult
$Res call({
 String? accountUid, String? categoryUid, DateTime? startDateUtc, DateTime? endDateUtc, String periodPreset
});




}
/// @nodoc
class __$ReportFilterDataCopyWithImpl<$Res>
    implements _$ReportFilterDataCopyWith<$Res> {
  __$ReportFilterDataCopyWithImpl(this._self, this._then);

  final _ReportFilterData _self;
  final $Res Function(_ReportFilterData) _then;

/// Create a copy of ReportFilterData
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? accountUid = freezed,Object? categoryUid = freezed,Object? startDateUtc = freezed,Object? endDateUtc = freezed,Object? periodPreset = null,}) {
  return _then(_ReportFilterData(
accountUid: freezed == accountUid ? _self.accountUid : accountUid // ignore: cast_nullable_to_non_nullable
as String?,categoryUid: freezed == categoryUid ? _self.categoryUid : categoryUid // ignore: cast_nullable_to_non_nullable
as String?,startDateUtc: freezed == startDateUtc ? _self.startDateUtc : startDateUtc // ignore: cast_nullable_to_non_nullable
as DateTime?,endDateUtc: freezed == endDateUtc ? _self.endDateUtc : endDateUtc // ignore: cast_nullable_to_non_nullable
as DateTime?,periodPreset: null == periodPreset ? _self.periodPreset : periodPreset // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on
