// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'semana_nomina.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$SemanaNomina {

 DateTime get inicio; DateTime get fin; bool get completa;
/// Create a copy of SemanaNomina
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SemanaNominaCopyWith<SemanaNomina> get copyWith => _$SemanaNominaCopyWithImpl<SemanaNomina>(this as SemanaNomina, _$identity);

  /// Serializes this SemanaNomina to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SemanaNomina&&(identical(other.inicio, inicio) || other.inicio == inicio)&&(identical(other.fin, fin) || other.fin == fin)&&(identical(other.completa, completa) || other.completa == completa));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,inicio,fin,completa);

@override
String toString() {
  return 'SemanaNomina(inicio: $inicio, fin: $fin, completa: $completa)';
}


}

/// @nodoc
abstract mixin class $SemanaNominaCopyWith<$Res>  {
  factory $SemanaNominaCopyWith(SemanaNomina value, $Res Function(SemanaNomina) _then) = _$SemanaNominaCopyWithImpl;
@useResult
$Res call({
 DateTime inicio, DateTime fin, bool completa
});




}
/// @nodoc
class _$SemanaNominaCopyWithImpl<$Res>
    implements $SemanaNominaCopyWith<$Res> {
  _$SemanaNominaCopyWithImpl(this._self, this._then);

  final SemanaNomina _self;
  final $Res Function(SemanaNomina) _then;

/// Create a copy of SemanaNomina
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? inicio = null,Object? fin = null,Object? completa = null,}) {
  return _then(SemanaNomina(
inicio: null == inicio ? _self.inicio : inicio // ignore: cast_nullable_to_non_nullable
as DateTime,fin: null == fin ? _self.fin : fin // ignore: cast_nullable_to_non_nullable
as DateTime,completa: null == completa ? _self.completa : completa // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [SemanaNomina].
extension SemanaNominaPatterns on SemanaNomina {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _SemanaNomina value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _SemanaNomina() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _SemanaNomina value)  $default,){
final _that = this;
switch (_that) {
case _SemanaNomina():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _SemanaNomina value)?  $default,){
final _that = this;
switch (_that) {
case _SemanaNomina() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( DateTime inicio,  DateTime fin,  bool completa)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _SemanaNomina() when $default != null:
return $default(_that.inicio,_that.fin,_that.completa);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( DateTime inicio,  DateTime fin,  bool completa)  $default,) {final _that = this;
switch (_that) {
case _SemanaNomina():
return $default(_that.inicio,_that.fin,_that.completa);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( DateTime inicio,  DateTime fin,  bool completa)?  $default,) {final _that = this;
switch (_that) {
case _SemanaNomina() when $default != null:
return $default(_that.inicio,_that.fin,_that.completa);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _SemanaNomina implements SemanaNomina {
  const _SemanaNomina({required this.inicio, required this.fin, this.completa = false});
  factory _SemanaNomina.fromJson(Map<String, dynamic> json) => _$SemanaNominaFromJson(json);

@override final  DateTime inicio;
@override final  DateTime fin;
@override@JsonKey() final  bool completa;

/// Create a copy of SemanaNomina
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SemanaNominaCopyWith<_SemanaNomina> get copyWith => __$SemanaNominaCopyWithImpl<_SemanaNomina>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$SemanaNominaToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _SemanaNomina&&(identical(other.inicio, inicio) || other.inicio == inicio)&&(identical(other.fin, fin) || other.fin == fin)&&(identical(other.completa, completa) || other.completa == completa));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,inicio,fin,completa);

@override
String toString() {
  return 'SemanaNomina(inicio: $inicio, fin: $fin, completa: $completa)';
}


}

/// @nodoc
abstract mixin class _$SemanaNominaCopyWith<$Res> implements $SemanaNominaCopyWith<$Res> {
  factory _$SemanaNominaCopyWith(_SemanaNomina value, $Res Function(_SemanaNomina) _then) = __$SemanaNominaCopyWithImpl;
@override @useResult
$Res call({
 DateTime inicio, DateTime fin, bool completa
});




}
/// @nodoc
class __$SemanaNominaCopyWithImpl<$Res>
    implements _$SemanaNominaCopyWith<$Res> {
  __$SemanaNominaCopyWithImpl(this._self, this._then);

  final _SemanaNomina _self;
  final $Res Function(_SemanaNomina) _then;

/// Create a copy of SemanaNomina
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? inicio = null,Object? fin = null,Object? completa = null,}) {
  return _then(_SemanaNomina(
inicio: null == inicio ? _self.inicio : inicio // ignore: cast_nullable_to_non_nullable
as DateTime,fin: null == fin ? _self.fin : fin // ignore: cast_nullable_to_non_nullable
as DateTime,completa: null == completa ? _self.completa : completa // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

// dart format on
