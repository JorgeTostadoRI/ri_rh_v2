// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'horas_extra_semana.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$HorasExtraSemana {

 DateTime get semana; DateTime? get hasta;@JsonKey(name: 'saldo_anterior') double get saldoAnterior; List<double> get reales; List<double> get reporte; double get saldo;
/// Create a copy of HorasExtraSemana
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$HorasExtraSemanaCopyWith<HorasExtraSemana> get copyWith => _$HorasExtraSemanaCopyWithImpl<HorasExtraSemana>(this as HorasExtraSemana, _$identity);

  /// Serializes this HorasExtraSemana to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is HorasExtraSemana&&(identical(other.semana, semana) || other.semana == semana)&&(identical(other.hasta, hasta) || other.hasta == hasta)&&(identical(other.saldoAnterior, saldoAnterior) || other.saldoAnterior == saldoAnterior)&&const DeepCollectionEquality().equals(other.reales, reales)&&const DeepCollectionEquality().equals(other.reporte, reporte)&&(identical(other.saldo, saldo) || other.saldo == saldo));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,semana,hasta,saldoAnterior,const DeepCollectionEquality().hash(reales),const DeepCollectionEquality().hash(reporte),saldo);

@override
String toString() {
  return 'HorasExtraSemana(semana: $semana, hasta: $hasta, saldoAnterior: $saldoAnterior, reales: $reales, reporte: $reporte, saldo: $saldo)';
}


}

/// @nodoc
abstract mixin class $HorasExtraSemanaCopyWith<$Res>  {
  factory $HorasExtraSemanaCopyWith(HorasExtraSemana value, $Res Function(HorasExtraSemana) _then) = _$HorasExtraSemanaCopyWithImpl;
@useResult
$Res call({
 DateTime semana, DateTime? hasta,@JsonKey(name: 'saldo_anterior') double saldoAnterior, List<double> reales, List<double> reporte, double saldo
});




}
/// @nodoc
class _$HorasExtraSemanaCopyWithImpl<$Res>
    implements $HorasExtraSemanaCopyWith<$Res> {
  _$HorasExtraSemanaCopyWithImpl(this._self, this._then);

  final HorasExtraSemana _self;
  final $Res Function(HorasExtraSemana) _then;

/// Create a copy of HorasExtraSemana
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? semana = null,Object? hasta = freezed,Object? saldoAnterior = null,Object? reales = null,Object? reporte = null,Object? saldo = null,}) {
  return _then(HorasExtraSemana(
semana: null == semana ? _self.semana : semana // ignore: cast_nullable_to_non_nullable
as DateTime,hasta: freezed == hasta ? _self.hasta : hasta // ignore: cast_nullable_to_non_nullable
as DateTime?,saldoAnterior: null == saldoAnterior ? _self.saldoAnterior : saldoAnterior // ignore: cast_nullable_to_non_nullable
as double,reales: null == reales ? _self.reales : reales // ignore: cast_nullable_to_non_nullable
as List<double>,reporte: null == reporte ? _self.reporte : reporte // ignore: cast_nullable_to_non_nullable
as List<double>,saldo: null == saldo ? _self.saldo : saldo // ignore: cast_nullable_to_non_nullable
as double,
  ));
}

}


/// Adds pattern-matching-related methods to [HorasExtraSemana].
extension HorasExtraSemanaPatterns on HorasExtraSemana {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _HorasExtraSemana value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _HorasExtraSemana() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _HorasExtraSemana value)  $default,){
final _that = this;
switch (_that) {
case _HorasExtraSemana():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _HorasExtraSemana value)?  $default,){
final _that = this;
switch (_that) {
case _HorasExtraSemana() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( DateTime semana,  DateTime? hasta, @JsonKey(name: 'saldo_anterior')  double saldoAnterior,  List<double> reales,  List<double> reporte,  double saldo)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _HorasExtraSemana() when $default != null:
return $default(_that.semana,_that.hasta,_that.saldoAnterior,_that.reales,_that.reporte,_that.saldo);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( DateTime semana,  DateTime? hasta, @JsonKey(name: 'saldo_anterior')  double saldoAnterior,  List<double> reales,  List<double> reporte,  double saldo)  $default,) {final _that = this;
switch (_that) {
case _HorasExtraSemana():
return $default(_that.semana,_that.hasta,_that.saldoAnterior,_that.reales,_that.reporte,_that.saldo);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( DateTime semana,  DateTime? hasta, @JsonKey(name: 'saldo_anterior')  double saldoAnterior,  List<double> reales,  List<double> reporte,  double saldo)?  $default,) {final _that = this;
switch (_that) {
case _HorasExtraSemana() when $default != null:
return $default(_that.semana,_that.hasta,_that.saldoAnterior,_that.reales,_that.reporte,_that.saldo);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _HorasExtraSemana implements HorasExtraSemana {
  const _HorasExtraSemana({required this.semana, this.hasta, @JsonKey(name: 'saldo_anterior') required this.saldoAnterior, required  List<double> reales, required  List<double> reporte, required this.saldo}): _reales = reales,_reporte = reporte;
  factory _HorasExtraSemana.fromJson(Map<String, dynamic> json) => _$HorasExtraSemanaFromJson(json);

@override final  DateTime semana;
@override final  DateTime? hasta;
@override@JsonKey(name: 'saldo_anterior') final  double saldoAnterior;
 final  List<double> _reales;
@override List<double> get reales {
  if (_reales is EqualUnmodifiableListView) return _reales;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_reales);
}

 final  List<double> _reporte;
@override List<double> get reporte {
  if (_reporte is EqualUnmodifiableListView) return _reporte;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_reporte);
}

@override final  double saldo;

/// Create a copy of HorasExtraSemana
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$HorasExtraSemanaCopyWith<_HorasExtraSemana> get copyWith => __$HorasExtraSemanaCopyWithImpl<_HorasExtraSemana>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$HorasExtraSemanaToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _HorasExtraSemana&&(identical(other.semana, semana) || other.semana == semana)&&(identical(other.hasta, hasta) || other.hasta == hasta)&&(identical(other.saldoAnterior, saldoAnterior) || other.saldoAnterior == saldoAnterior)&&const DeepCollectionEquality().equals(other._reales, _reales)&&const DeepCollectionEquality().equals(other._reporte, _reporte)&&(identical(other.saldo, saldo) || other.saldo == saldo));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,semana,hasta,saldoAnterior,const DeepCollectionEquality().hash(_reales),const DeepCollectionEquality().hash(_reporte),saldo);

@override
String toString() {
  return 'HorasExtraSemana(semana: $semana, hasta: $hasta, saldoAnterior: $saldoAnterior, reales: $reales, reporte: $reporte, saldo: $saldo)';
}


}

/// @nodoc
abstract mixin class _$HorasExtraSemanaCopyWith<$Res> implements $HorasExtraSemanaCopyWith<$Res> {
  factory _$HorasExtraSemanaCopyWith(_HorasExtraSemana value, $Res Function(_HorasExtraSemana) _then) = __$HorasExtraSemanaCopyWithImpl;
@override @useResult
$Res call({
 DateTime semana, DateTime? hasta,@JsonKey(name: 'saldo_anterior') double saldoAnterior, List<double> reales, List<double> reporte, double saldo
});




}
/// @nodoc
class __$HorasExtraSemanaCopyWithImpl<$Res>
    implements _$HorasExtraSemanaCopyWith<$Res> {
  __$HorasExtraSemanaCopyWithImpl(this._self, this._then);

  final _HorasExtraSemana _self;
  final $Res Function(_HorasExtraSemana) _then;

/// Create a copy of HorasExtraSemana
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? semana = null,Object? hasta = freezed,Object? saldoAnterior = null,Object? reales = null,Object? reporte = null,Object? saldo = null,}) {
  return _then(_HorasExtraSemana(
semana: null == semana ? _self.semana : semana // ignore: cast_nullable_to_non_nullable
as DateTime,hasta: freezed == hasta ? _self.hasta : hasta // ignore: cast_nullable_to_non_nullable
as DateTime?,saldoAnterior: null == saldoAnterior ? _self.saldoAnterior : saldoAnterior // ignore: cast_nullable_to_non_nullable
as double,reales: null == reales ? _self._reales : reales // ignore: cast_nullable_to_non_nullable
as List<double>,reporte: null == reporte ? _self._reporte : reporte // ignore: cast_nullable_to_non_nullable
as List<double>,saldo: null == saldo ? _self.saldo : saldo // ignore: cast_nullable_to_non_nullable
as double,
  ));
}


}

// dart format on
