// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'account_form_data.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$AccountFormData {

 String get name; String get bankName; String get typeName; String get currency; int get openingBalanceMinor; int get colorValue; int get accentColorValue;
/// Create a copy of AccountFormData
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AccountFormDataCopyWith<AccountFormData> get copyWith => _$AccountFormDataCopyWithImpl<AccountFormData>(this as AccountFormData, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as AccountFormData;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AccountFormData&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.bankName, _this.bankName) || other.bankName == _this.bankName)&&(identical(other.typeName, _this.typeName) || other.typeName == _this.typeName)&&(identical(other.currency, _this.currency) || other.currency == _this.currency)&&(identical(other.openingBalanceMinor, _this.openingBalanceMinor) || other.openingBalanceMinor == _this.openingBalanceMinor)&&(identical(other.colorValue, _this.colorValue) || other.colorValue == _this.colorValue)&&(identical(other.accentColorValue, _this.accentColorValue) || other.accentColorValue == _this.accentColorValue));
}


@override
int get hashCode {
  final _this = this as AccountFormData;
  return Object.hash(runtimeType,_this.name,_this.bankName,_this.typeName,_this.currency,_this.openingBalanceMinor,_this.colorValue,_this.accentColorValue);
}

@override
String toString() {
  final _this = this as AccountFormData;
  return 'AccountFormData(name: ${_this.name}, bankName: ${_this.bankName}, typeName: ${_this.typeName}, currency: ${_this.currency}, openingBalanceMinor: ${_this.openingBalanceMinor}, colorValue: ${_this.colorValue}, accentColorValue: ${_this.accentColorValue})';
}


}

/// @nodoc
abstract mixin class $AccountFormDataCopyWith<$Res>  {
  factory $AccountFormDataCopyWith(AccountFormData value, $Res Function(AccountFormData) _then) = _$AccountFormDataCopyWithImpl;
@useResult
$Res call({
 String name, String bankName, String typeName, String currency, int openingBalanceMinor, int colorValue, int accentColorValue
});




}
/// @nodoc
class _$AccountFormDataCopyWithImpl<$Res>
    implements $AccountFormDataCopyWith<$Res> {
  _$AccountFormDataCopyWithImpl(this._self, this._then);

  final AccountFormData _self;
  final $Res Function(AccountFormData) _then;

/// Create a copy of AccountFormData
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? name = null,Object? bankName = null,Object? typeName = null,Object? currency = null,Object? openingBalanceMinor = null,Object? colorValue = null,Object? accentColorValue = null,}) {
  return _then(AccountFormData(
name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,bankName: null == bankName ? _self.bankName : bankName // ignore: cast_nullable_to_non_nullable
as String,typeName: null == typeName ? _self.typeName : typeName // ignore: cast_nullable_to_non_nullable
as String,currency: null == currency ? _self.currency : currency // ignore: cast_nullable_to_non_nullable
as String,openingBalanceMinor: null == openingBalanceMinor ? _self.openingBalanceMinor : openingBalanceMinor // ignore: cast_nullable_to_non_nullable
as int,colorValue: null == colorValue ? _self.colorValue : colorValue // ignore: cast_nullable_to_non_nullable
as int,accentColorValue: null == accentColorValue ? _self.accentColorValue : accentColorValue // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [AccountFormData].
extension AccountFormDataPatterns on AccountFormData {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _AccountFormData value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _AccountFormData() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _AccountFormData value)  $default,){
final _that = this;
switch (_that) {
case _AccountFormData():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _AccountFormData value)?  $default,){
final _that = this;
switch (_that) {
case _AccountFormData() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String name,  String bankName,  String typeName,  String currency,  int openingBalanceMinor,  int colorValue,  int accentColorValue)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _AccountFormData() when $default != null:
return $default(_that.name,_that.bankName,_that.typeName,_that.currency,_that.openingBalanceMinor,_that.colorValue,_that.accentColorValue);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String name,  String bankName,  String typeName,  String currency,  int openingBalanceMinor,  int colorValue,  int accentColorValue)  $default,) {final _that = this;
switch (_that) {
case _AccountFormData():
return $default(_that.name,_that.bankName,_that.typeName,_that.currency,_that.openingBalanceMinor,_that.colorValue,_that.accentColorValue);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String name,  String bankName,  String typeName,  String currency,  int openingBalanceMinor,  int colorValue,  int accentColorValue)?  $default,) {final _that = this;
switch (_that) {
case _AccountFormData() when $default != null:
return $default(_that.name,_that.bankName,_that.typeName,_that.currency,_that.openingBalanceMinor,_that.colorValue,_that.accentColorValue);case _:
  return null;

}
}

}

/// @nodoc


class _AccountFormData implements AccountFormData {
  const _AccountFormData({this.name = '', this.bankName = '', this.typeName = 'savings', this.currency = 'INR', this.openingBalanceMinor = 0, this.colorValue = 0xFFC93D22, this.accentColorValue = 0});
  

@override@JsonKey() final  String name;
@override@JsonKey() final  String bankName;
@override@JsonKey() final  String typeName;
@override@JsonKey() final  String currency;
@override@JsonKey() final  int openingBalanceMinor;
@override@JsonKey() final  int colorValue;
@override@JsonKey() final  int accentColorValue;

/// Create a copy of AccountFormData
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AccountFormDataCopyWith<_AccountFormData> get copyWith => __$AccountFormDataCopyWithImpl<_AccountFormData>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _AccountFormData&&(identical(other.name, name) || other.name == name)&&(identical(other.bankName, bankName) || other.bankName == bankName)&&(identical(other.typeName, typeName) || other.typeName == typeName)&&(identical(other.currency, currency) || other.currency == currency)&&(identical(other.openingBalanceMinor, openingBalanceMinor) || other.openingBalanceMinor == openingBalanceMinor)&&(identical(other.colorValue, colorValue) || other.colorValue == colorValue)&&(identical(other.accentColorValue, accentColorValue) || other.accentColorValue == accentColorValue));
}


@override
int get hashCode {
    return Object.hash(runtimeType,name,bankName,typeName,currency,openingBalanceMinor,colorValue,accentColorValue);
}

@override
String toString() {
    return 'AccountFormData(name: $name, bankName: $bankName, typeName: $typeName, currency: $currency, openingBalanceMinor: $openingBalanceMinor, colorValue: $colorValue, accentColorValue: $accentColorValue)';
}


}

/// @nodoc
abstract mixin class _$AccountFormDataCopyWith<$Res> implements $AccountFormDataCopyWith<$Res> {
  factory _$AccountFormDataCopyWith(_AccountFormData value, $Res Function(_AccountFormData) _then) = __$AccountFormDataCopyWithImpl;
@override @useResult
$Res call({
 String name, String bankName, String typeName, String currency, int openingBalanceMinor, int colorValue, int accentColorValue
});




}
/// @nodoc
class __$AccountFormDataCopyWithImpl<$Res>
    implements _$AccountFormDataCopyWith<$Res> {
  __$AccountFormDataCopyWithImpl(this._self, this._then);

  final _AccountFormData _self;
  final $Res Function(_AccountFormData) _then;

/// Create a copy of AccountFormData
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? name = null,Object? bankName = null,Object? typeName = null,Object? currency = null,Object? openingBalanceMinor = null,Object? colorValue = null,Object? accentColorValue = null,}) {
  return _then(_AccountFormData(
name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,bankName: null == bankName ? _self.bankName : bankName // ignore: cast_nullable_to_non_nullable
as String,typeName: null == typeName ? _self.typeName : typeName // ignore: cast_nullable_to_non_nullable
as String,currency: null == currency ? _self.currency : currency // ignore: cast_nullable_to_non_nullable
as String,openingBalanceMinor: null == openingBalanceMinor ? _self.openingBalanceMinor : openingBalanceMinor // ignore: cast_nullable_to_non_nullable
as int,colorValue: null == colorValue ? _self.colorValue : colorValue // ignore: cast_nullable_to_non_nullable
as int,accentColorValue: null == accentColorValue ? _self.accentColorValue : accentColorValue // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

// dart format on
