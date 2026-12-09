// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'add_loan_form_data.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$AddLoanFormData {

 String get name; String get direction; int get principalMinor; double get annualInterestRate; int get tenureMonths; String get interestMethod; String get accountUid; bool get useCustomEmi; int get customEmiMinor; int get reminderDays;
/// Create a copy of AddLoanFormData
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AddLoanFormDataCopyWith<AddLoanFormData> get copyWith => _$AddLoanFormDataCopyWithImpl<AddLoanFormData>(this as AddLoanFormData, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as AddLoanFormData;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AddLoanFormData&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.direction, _this.direction) || other.direction == _this.direction)&&(identical(other.principalMinor, _this.principalMinor) || other.principalMinor == _this.principalMinor)&&(identical(other.annualInterestRate, _this.annualInterestRate) || other.annualInterestRate == _this.annualInterestRate)&&(identical(other.tenureMonths, _this.tenureMonths) || other.tenureMonths == _this.tenureMonths)&&(identical(other.interestMethod, _this.interestMethod) || other.interestMethod == _this.interestMethod)&&(identical(other.accountUid, _this.accountUid) || other.accountUid == _this.accountUid)&&(identical(other.useCustomEmi, _this.useCustomEmi) || other.useCustomEmi == _this.useCustomEmi)&&(identical(other.customEmiMinor, _this.customEmiMinor) || other.customEmiMinor == _this.customEmiMinor)&&(identical(other.reminderDays, _this.reminderDays) || other.reminderDays == _this.reminderDays));
}


@override
int get hashCode {
  final _this = this as AddLoanFormData;
  return Object.hash(runtimeType,_this.name,_this.direction,_this.principalMinor,_this.annualInterestRate,_this.tenureMonths,_this.interestMethod,_this.accountUid,_this.useCustomEmi,_this.customEmiMinor,_this.reminderDays);
}

@override
String toString() {
  final _this = this as AddLoanFormData;
  return 'AddLoanFormData(name: ${_this.name}, direction: ${_this.direction}, principalMinor: ${_this.principalMinor}, annualInterestRate: ${_this.annualInterestRate}, tenureMonths: ${_this.tenureMonths}, interestMethod: ${_this.interestMethod}, accountUid: ${_this.accountUid}, useCustomEmi: ${_this.useCustomEmi}, customEmiMinor: ${_this.customEmiMinor}, reminderDays: ${_this.reminderDays})';
}


}

/// @nodoc
abstract mixin class $AddLoanFormDataCopyWith<$Res>  {
  factory $AddLoanFormDataCopyWith(AddLoanFormData value, $Res Function(AddLoanFormData) _then) = _$AddLoanFormDataCopyWithImpl;
@useResult
$Res call({
 String name, String direction, int principalMinor, double annualInterestRate, int tenureMonths, String interestMethod, String accountUid, bool useCustomEmi, int customEmiMinor, int reminderDays
});




}
/// @nodoc
class _$AddLoanFormDataCopyWithImpl<$Res>
    implements $AddLoanFormDataCopyWith<$Res> {
  _$AddLoanFormDataCopyWithImpl(this._self, this._then);

  final AddLoanFormData _self;
  final $Res Function(AddLoanFormData) _then;

/// Create a copy of AddLoanFormData
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? name = null,Object? direction = null,Object? principalMinor = null,Object? annualInterestRate = null,Object? tenureMonths = null,Object? interestMethod = null,Object? accountUid = null,Object? useCustomEmi = null,Object? customEmiMinor = null,Object? reminderDays = null,}) {
  return _then(AddLoanFormData(
name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,direction: null == direction ? _self.direction : direction // ignore: cast_nullable_to_non_nullable
as String,principalMinor: null == principalMinor ? _self.principalMinor : principalMinor // ignore: cast_nullable_to_non_nullable
as int,annualInterestRate: null == annualInterestRate ? _self.annualInterestRate : annualInterestRate // ignore: cast_nullable_to_non_nullable
as double,tenureMonths: null == tenureMonths ? _self.tenureMonths : tenureMonths // ignore: cast_nullable_to_non_nullable
as int,interestMethod: null == interestMethod ? _self.interestMethod : interestMethod // ignore: cast_nullable_to_non_nullable
as String,accountUid: null == accountUid ? _self.accountUid : accountUid // ignore: cast_nullable_to_non_nullable
as String,useCustomEmi: null == useCustomEmi ? _self.useCustomEmi : useCustomEmi // ignore: cast_nullable_to_non_nullable
as bool,customEmiMinor: null == customEmiMinor ? _self.customEmiMinor : customEmiMinor // ignore: cast_nullable_to_non_nullable
as int,reminderDays: null == reminderDays ? _self.reminderDays : reminderDays // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [AddLoanFormData].
extension AddLoanFormDataPatterns on AddLoanFormData {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _AddLoanFormData value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _AddLoanFormData() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _AddLoanFormData value)  $default,){
final _that = this;
switch (_that) {
case _AddLoanFormData():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _AddLoanFormData value)?  $default,){
final _that = this;
switch (_that) {
case _AddLoanFormData() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String name,  String direction,  int principalMinor,  double annualInterestRate,  int tenureMonths,  String interestMethod,  String accountUid,  bool useCustomEmi,  int customEmiMinor,  int reminderDays)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _AddLoanFormData() when $default != null:
return $default(_that.name,_that.direction,_that.principalMinor,_that.annualInterestRate,_that.tenureMonths,_that.interestMethod,_that.accountUid,_that.useCustomEmi,_that.customEmiMinor,_that.reminderDays);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String name,  String direction,  int principalMinor,  double annualInterestRate,  int tenureMonths,  String interestMethod,  String accountUid,  bool useCustomEmi,  int customEmiMinor,  int reminderDays)  $default,) {final _that = this;
switch (_that) {
case _AddLoanFormData():
return $default(_that.name,_that.direction,_that.principalMinor,_that.annualInterestRate,_that.tenureMonths,_that.interestMethod,_that.accountUid,_that.useCustomEmi,_that.customEmiMinor,_that.reminderDays);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String name,  String direction,  int principalMinor,  double annualInterestRate,  int tenureMonths,  String interestMethod,  String accountUid,  bool useCustomEmi,  int customEmiMinor,  int reminderDays)?  $default,) {final _that = this;
switch (_that) {
case _AddLoanFormData() when $default != null:
return $default(_that.name,_that.direction,_that.principalMinor,_that.annualInterestRate,_that.tenureMonths,_that.interestMethod,_that.accountUid,_that.useCustomEmi,_that.customEmiMinor,_that.reminderDays);case _:
  return null;

}
}

}

/// @nodoc


class _AddLoanFormData implements AddLoanFormData {
  const _AddLoanFormData({this.name = '', this.direction = 'given', this.principalMinor = 0, this.annualInterestRate = 0.0, this.tenureMonths = 12, this.interestMethod = 'reducing', this.accountUid = '', this.useCustomEmi = false, this.customEmiMinor = 0, this.reminderDays = 1});
  

@override@JsonKey() final  String name;
@override@JsonKey() final  String direction;
@override@JsonKey() final  int principalMinor;
@override@JsonKey() final  double annualInterestRate;
@override@JsonKey() final  int tenureMonths;
@override@JsonKey() final  String interestMethod;
@override@JsonKey() final  String accountUid;
@override@JsonKey() final  bool useCustomEmi;
@override@JsonKey() final  int customEmiMinor;
@override@JsonKey() final  int reminderDays;

/// Create a copy of AddLoanFormData
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AddLoanFormDataCopyWith<_AddLoanFormData> get copyWith => __$AddLoanFormDataCopyWithImpl<_AddLoanFormData>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _AddLoanFormData&&(identical(other.name, name) || other.name == name)&&(identical(other.direction, direction) || other.direction == direction)&&(identical(other.principalMinor, principalMinor) || other.principalMinor == principalMinor)&&(identical(other.annualInterestRate, annualInterestRate) || other.annualInterestRate == annualInterestRate)&&(identical(other.tenureMonths, tenureMonths) || other.tenureMonths == tenureMonths)&&(identical(other.interestMethod, interestMethod) || other.interestMethod == interestMethod)&&(identical(other.accountUid, accountUid) || other.accountUid == accountUid)&&(identical(other.useCustomEmi, useCustomEmi) || other.useCustomEmi == useCustomEmi)&&(identical(other.customEmiMinor, customEmiMinor) || other.customEmiMinor == customEmiMinor)&&(identical(other.reminderDays, reminderDays) || other.reminderDays == reminderDays));
}


@override
int get hashCode {
    return Object.hash(runtimeType,name,direction,principalMinor,annualInterestRate,tenureMonths,interestMethod,accountUid,useCustomEmi,customEmiMinor,reminderDays);
}

@override
String toString() {
    return 'AddLoanFormData(name: $name, direction: $direction, principalMinor: $principalMinor, annualInterestRate: $annualInterestRate, tenureMonths: $tenureMonths, interestMethod: $interestMethod, accountUid: $accountUid, useCustomEmi: $useCustomEmi, customEmiMinor: $customEmiMinor, reminderDays: $reminderDays)';
}


}

/// @nodoc
abstract mixin class _$AddLoanFormDataCopyWith<$Res> implements $AddLoanFormDataCopyWith<$Res> {
  factory _$AddLoanFormDataCopyWith(_AddLoanFormData value, $Res Function(_AddLoanFormData) _then) = __$AddLoanFormDataCopyWithImpl;
@override @useResult
$Res call({
 String name, String direction, int principalMinor, double annualInterestRate, int tenureMonths, String interestMethod, String accountUid, bool useCustomEmi, int customEmiMinor, int reminderDays
});




}
/// @nodoc
class __$AddLoanFormDataCopyWithImpl<$Res>
    implements _$AddLoanFormDataCopyWith<$Res> {
  __$AddLoanFormDataCopyWithImpl(this._self, this._then);

  final _AddLoanFormData _self;
  final $Res Function(_AddLoanFormData) _then;

/// Create a copy of AddLoanFormData
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? name = null,Object? direction = null,Object? principalMinor = null,Object? annualInterestRate = null,Object? tenureMonths = null,Object? interestMethod = null,Object? accountUid = null,Object? useCustomEmi = null,Object? customEmiMinor = null,Object? reminderDays = null,}) {
  return _then(_AddLoanFormData(
name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,direction: null == direction ? _self.direction : direction // ignore: cast_nullable_to_non_nullable
as String,principalMinor: null == principalMinor ? _self.principalMinor : principalMinor // ignore: cast_nullable_to_non_nullable
as int,annualInterestRate: null == annualInterestRate ? _self.annualInterestRate : annualInterestRate // ignore: cast_nullable_to_non_nullable
as double,tenureMonths: null == tenureMonths ? _self.tenureMonths : tenureMonths // ignore: cast_nullable_to_non_nullable
as int,interestMethod: null == interestMethod ? _self.interestMethod : interestMethod // ignore: cast_nullable_to_non_nullable
as String,accountUid: null == accountUid ? _self.accountUid : accountUid // ignore: cast_nullable_to_non_nullable
as String,useCustomEmi: null == useCustomEmi ? _self.useCustomEmi : useCustomEmi // ignore: cast_nullable_to_non_nullable
as bool,customEmiMinor: null == customEmiMinor ? _self.customEmiMinor : customEmiMinor // ignore: cast_nullable_to_non_nullable
as int,reminderDays: null == reminderDays ? _self.reminderDays : reminderDays // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

// dart format on
