// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'add_loan_args.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$AddLoanArgs {

 List<Account> get accounts; Loan? get existingLoan; LoansCubit? get cubit;
/// Create a copy of AddLoanArgs
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AddLoanArgsCopyWith<AddLoanArgs> get copyWith => _$AddLoanArgsCopyWithImpl<AddLoanArgs>(this as AddLoanArgs, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as AddLoanArgs;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AddLoanArgs&&const DeepCollectionEquality().equals(other.accounts, _this.accounts)&&(identical(other.existingLoan, _this.existingLoan) || other.existingLoan == _this.existingLoan)&&(identical(other.cubit, _this.cubit) || other.cubit == _this.cubit));
}


@override
int get hashCode {
  final _this = this as AddLoanArgs;
  return Object.hash(runtimeType,const DeepCollectionEquality().hash(_this.accounts),_this.existingLoan,_this.cubit);
}

@override
String toString() {
  final _this = this as AddLoanArgs;
  return 'AddLoanArgs(accounts: ${_this.accounts}, existingLoan: ${_this.existingLoan}, cubit: ${_this.cubit})';
}


}

/// @nodoc
abstract mixin class $AddLoanArgsCopyWith<$Res>  {
  factory $AddLoanArgsCopyWith(AddLoanArgs value, $Res Function(AddLoanArgs) _then) = _$AddLoanArgsCopyWithImpl;
@useResult
$Res call({
 List<Account> accounts, Loan? existingLoan, LoansCubit? cubit
});




}
/// @nodoc
class _$AddLoanArgsCopyWithImpl<$Res>
    implements $AddLoanArgsCopyWith<$Res> {
  _$AddLoanArgsCopyWithImpl(this._self, this._then);

  final AddLoanArgs _self;
  final $Res Function(AddLoanArgs) _then;

/// Create a copy of AddLoanArgs
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? accounts = null,Object? existingLoan = freezed,Object? cubit = freezed,}) {
  return _then(AddLoanArgs(
accounts: null == accounts ? _self.accounts : accounts // ignore: cast_nullable_to_non_nullable
as List<Account>,existingLoan: freezed == existingLoan ? _self.existingLoan : existingLoan // ignore: cast_nullable_to_non_nullable
as Loan?,cubit: freezed == cubit ? _self.cubit : cubit // ignore: cast_nullable_to_non_nullable
as LoansCubit?,
  ));
}

}


/// Adds pattern-matching-related methods to [AddLoanArgs].
extension AddLoanArgsPatterns on AddLoanArgs {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _AddLoanArgs value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _AddLoanArgs() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _AddLoanArgs value)  $default,){
final _that = this;
switch (_that) {
case _AddLoanArgs():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _AddLoanArgs value)?  $default,){
final _that = this;
switch (_that) {
case _AddLoanArgs() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( List<Account> accounts,  Loan? existingLoan,  LoansCubit? cubit)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _AddLoanArgs() when $default != null:
return $default(_that.accounts,_that.existingLoan,_that.cubit);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( List<Account> accounts,  Loan? existingLoan,  LoansCubit? cubit)  $default,) {final _that = this;
switch (_that) {
case _AddLoanArgs():
return $default(_that.accounts,_that.existingLoan,_that.cubit);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( List<Account> accounts,  Loan? existingLoan,  LoansCubit? cubit)?  $default,) {final _that = this;
switch (_that) {
case _AddLoanArgs() when $default != null:
return $default(_that.accounts,_that.existingLoan,_that.cubit);case _:
  return null;

}
}

}

/// @nodoc


class _AddLoanArgs implements AddLoanArgs {
  const _AddLoanArgs({ List<Account> accounts = const <Account>[], this.existingLoan, this.cubit}): _accounts = accounts;
  

 final  List<Account> _accounts;
@override@JsonKey() List<Account> get accounts {
  if (_accounts is EqualUnmodifiableListView) return _accounts;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_accounts);
}

@override final  Loan? existingLoan;
@override final  LoansCubit? cubit;

/// Create a copy of AddLoanArgs
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AddLoanArgsCopyWith<_AddLoanArgs> get copyWith => __$AddLoanArgsCopyWithImpl<_AddLoanArgs>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _AddLoanArgs&&const DeepCollectionEquality().equals(other.accounts, _accounts)&&(identical(other.existingLoan, existingLoan) || other.existingLoan == existingLoan)&&(identical(other.cubit, cubit) || other.cubit == cubit));
}


@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(_accounts),existingLoan,cubit);
}

@override
String toString() {
    return 'AddLoanArgs(accounts: $accounts, existingLoan: $existingLoan, cubit: $cubit)';
}


}

/// @nodoc
abstract mixin class _$AddLoanArgsCopyWith<$Res> implements $AddLoanArgsCopyWith<$Res> {
  factory _$AddLoanArgsCopyWith(_AddLoanArgs value, $Res Function(_AddLoanArgs) _then) = __$AddLoanArgsCopyWithImpl;
@override @useResult
$Res call({
 List<Account> accounts, Loan? existingLoan, LoansCubit? cubit
});




}
/// @nodoc
class __$AddLoanArgsCopyWithImpl<$Res>
    implements _$AddLoanArgsCopyWith<$Res> {
  __$AddLoanArgsCopyWithImpl(this._self, this._then);

  final _AddLoanArgs _self;
  final $Res Function(_AddLoanArgs) _then;

/// Create a copy of AddLoanArgs
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? accounts = null,Object? existingLoan = freezed,Object? cubit = freezed,}) {
  return _then(_AddLoanArgs(
accounts: null == accounts ? _self._accounts : accounts // ignore: cast_nullable_to_non_nullable
as List<Account>,existingLoan: freezed == existingLoan ? _self.existingLoan : existingLoan // ignore: cast_nullable_to_non_nullable
as Loan?,cubit: freezed == cubit ? _self.cubit : cubit // ignore: cast_nullable_to_non_nullable
as LoansCubit?,
  ));
}


}

// dart format on
