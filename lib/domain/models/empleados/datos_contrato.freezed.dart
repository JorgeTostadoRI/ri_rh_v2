// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'datos_contrato.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$DatosContratoCaptura {

 String get nacionalidad; String get sexo; String get estadoCivil; String get tipoJornada; String get rotacionDetalle; String get diasLaborados; String get diaDescanso;/// 'HH:MM:SS', como las guarda el backend.
 String? get horaEntrada; String? get horaComidaInicio; String? get horaComidaFin; String? get horaSalida; String get formaPago; String get modalidadPago; String get bonoAsistencia; String get bonoPuntualidad; bool? get valesDespensaMonedero; bool? get percibeComisiones; String get comisionesDetalle; bool get entregaEquipo; List<CandidatoBeneficiario> get beneficiarios; List<CandidatoEquipo> get equiposEntregados;
/// Create a copy of DatosContratoCaptura
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$DatosContratoCapturaCopyWith<DatosContratoCaptura> get copyWith => _$DatosContratoCapturaCopyWithImpl<DatosContratoCaptura>(this as DatosContratoCaptura, _$identity);

  /// Serializes this DatosContratoCaptura to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is DatosContratoCaptura&&(identical(other.nacionalidad, nacionalidad) || other.nacionalidad == nacionalidad)&&(identical(other.sexo, sexo) || other.sexo == sexo)&&(identical(other.estadoCivil, estadoCivil) || other.estadoCivil == estadoCivil)&&(identical(other.tipoJornada, tipoJornada) || other.tipoJornada == tipoJornada)&&(identical(other.rotacionDetalle, rotacionDetalle) || other.rotacionDetalle == rotacionDetalle)&&(identical(other.diasLaborados, diasLaborados) || other.diasLaborados == diasLaborados)&&(identical(other.diaDescanso, diaDescanso) || other.diaDescanso == diaDescanso)&&(identical(other.horaEntrada, horaEntrada) || other.horaEntrada == horaEntrada)&&(identical(other.horaComidaInicio, horaComidaInicio) || other.horaComidaInicio == horaComidaInicio)&&(identical(other.horaComidaFin, horaComidaFin) || other.horaComidaFin == horaComidaFin)&&(identical(other.horaSalida, horaSalida) || other.horaSalida == horaSalida)&&(identical(other.formaPago, formaPago) || other.formaPago == formaPago)&&(identical(other.modalidadPago, modalidadPago) || other.modalidadPago == modalidadPago)&&(identical(other.bonoAsistencia, bonoAsistencia) || other.bonoAsistencia == bonoAsistencia)&&(identical(other.bonoPuntualidad, bonoPuntualidad) || other.bonoPuntualidad == bonoPuntualidad)&&(identical(other.valesDespensaMonedero, valesDespensaMonedero) || other.valesDespensaMonedero == valesDespensaMonedero)&&(identical(other.percibeComisiones, percibeComisiones) || other.percibeComisiones == percibeComisiones)&&(identical(other.comisionesDetalle, comisionesDetalle) || other.comisionesDetalle == comisionesDetalle)&&(identical(other.entregaEquipo, entregaEquipo) || other.entregaEquipo == entregaEquipo)&&const DeepCollectionEquality().equals(other.beneficiarios, beneficiarios)&&const DeepCollectionEquality().equals(other.equiposEntregados, equiposEntregados));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hashAll([runtimeType,nacionalidad,sexo,estadoCivil,tipoJornada,rotacionDetalle,diasLaborados,diaDescanso,horaEntrada,horaComidaInicio,horaComidaFin,horaSalida,formaPago,modalidadPago,bonoAsistencia,bonoPuntualidad,valesDespensaMonedero,percibeComisiones,comisionesDetalle,entregaEquipo,const DeepCollectionEquality().hash(beneficiarios),const DeepCollectionEquality().hash(equiposEntregados)]);

@override
String toString() {
  return 'DatosContratoCaptura(nacionalidad: $nacionalidad, sexo: $sexo, estadoCivil: $estadoCivil, tipoJornada: $tipoJornada, rotacionDetalle: $rotacionDetalle, diasLaborados: $diasLaborados, diaDescanso: $diaDescanso, horaEntrada: $horaEntrada, horaComidaInicio: $horaComidaInicio, horaComidaFin: $horaComidaFin, horaSalida: $horaSalida, formaPago: $formaPago, modalidadPago: $modalidadPago, bonoAsistencia: $bonoAsistencia, bonoPuntualidad: $bonoPuntualidad, valesDespensaMonedero: $valesDespensaMonedero, percibeComisiones: $percibeComisiones, comisionesDetalle: $comisionesDetalle, entregaEquipo: $entregaEquipo, beneficiarios: $beneficiarios, equiposEntregados: $equiposEntregados)';
}


}

/// @nodoc
abstract mixin class $DatosContratoCapturaCopyWith<$Res>  {
  factory $DatosContratoCapturaCopyWith(DatosContratoCaptura value, $Res Function(DatosContratoCaptura) _then) = _$DatosContratoCapturaCopyWithImpl;
@useResult
$Res call({
 String nacionalidad, String sexo, String estadoCivil, String tipoJornada, String rotacionDetalle, String diasLaborados, String diaDescanso, String? horaEntrada, String? horaComidaInicio, String? horaComidaFin, String? horaSalida, String formaPago, String modalidadPago, String bonoAsistencia, String bonoPuntualidad, bool? valesDespensaMonedero, bool? percibeComisiones, String comisionesDetalle, bool entregaEquipo, List<CandidatoBeneficiario> beneficiarios, List<CandidatoEquipo> equiposEntregados
});




}
/// @nodoc
class _$DatosContratoCapturaCopyWithImpl<$Res>
    implements $DatosContratoCapturaCopyWith<$Res> {
  _$DatosContratoCapturaCopyWithImpl(this._self, this._then);

  final DatosContratoCaptura _self;
  final $Res Function(DatosContratoCaptura) _then;

/// Create a copy of DatosContratoCaptura
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? nacionalidad = null,Object? sexo = null,Object? estadoCivil = null,Object? tipoJornada = null,Object? rotacionDetalle = null,Object? diasLaborados = null,Object? diaDescanso = null,Object? horaEntrada = freezed,Object? horaComidaInicio = freezed,Object? horaComidaFin = freezed,Object? horaSalida = freezed,Object? formaPago = null,Object? modalidadPago = null,Object? bonoAsistencia = null,Object? bonoPuntualidad = null,Object? valesDespensaMonedero = freezed,Object? percibeComisiones = freezed,Object? comisionesDetalle = null,Object? entregaEquipo = null,Object? beneficiarios = null,Object? equiposEntregados = null,}) {
  return _then(DatosContratoCaptura(
nacionalidad: null == nacionalidad ? _self.nacionalidad : nacionalidad // ignore: cast_nullable_to_non_nullable
as String,sexo: null == sexo ? _self.sexo : sexo // ignore: cast_nullable_to_non_nullable
as String,estadoCivil: null == estadoCivil ? _self.estadoCivil : estadoCivil // ignore: cast_nullable_to_non_nullable
as String,tipoJornada: null == tipoJornada ? _self.tipoJornada : tipoJornada // ignore: cast_nullable_to_non_nullable
as String,rotacionDetalle: null == rotacionDetalle ? _self.rotacionDetalle : rotacionDetalle // ignore: cast_nullable_to_non_nullable
as String,diasLaborados: null == diasLaborados ? _self.diasLaborados : diasLaborados // ignore: cast_nullable_to_non_nullable
as String,diaDescanso: null == diaDescanso ? _self.diaDescanso : diaDescanso // ignore: cast_nullable_to_non_nullable
as String,horaEntrada: freezed == horaEntrada ? _self.horaEntrada : horaEntrada // ignore: cast_nullable_to_non_nullable
as String?,horaComidaInicio: freezed == horaComidaInicio ? _self.horaComidaInicio : horaComidaInicio // ignore: cast_nullable_to_non_nullable
as String?,horaComidaFin: freezed == horaComidaFin ? _self.horaComidaFin : horaComidaFin // ignore: cast_nullable_to_non_nullable
as String?,horaSalida: freezed == horaSalida ? _self.horaSalida : horaSalida // ignore: cast_nullable_to_non_nullable
as String?,formaPago: null == formaPago ? _self.formaPago : formaPago // ignore: cast_nullable_to_non_nullable
as String,modalidadPago: null == modalidadPago ? _self.modalidadPago : modalidadPago // ignore: cast_nullable_to_non_nullable
as String,bonoAsistencia: null == bonoAsistencia ? _self.bonoAsistencia : bonoAsistencia // ignore: cast_nullable_to_non_nullable
as String,bonoPuntualidad: null == bonoPuntualidad ? _self.bonoPuntualidad : bonoPuntualidad // ignore: cast_nullable_to_non_nullable
as String,valesDespensaMonedero: freezed == valesDespensaMonedero ? _self.valesDespensaMonedero : valesDespensaMonedero // ignore: cast_nullable_to_non_nullable
as bool?,percibeComisiones: freezed == percibeComisiones ? _self.percibeComisiones : percibeComisiones // ignore: cast_nullable_to_non_nullable
as bool?,comisionesDetalle: null == comisionesDetalle ? _self.comisionesDetalle : comisionesDetalle // ignore: cast_nullable_to_non_nullable
as String,entregaEquipo: null == entregaEquipo ? _self.entregaEquipo : entregaEquipo // ignore: cast_nullable_to_non_nullable
as bool,beneficiarios: null == beneficiarios ? _self.beneficiarios : beneficiarios // ignore: cast_nullable_to_non_nullable
as List<CandidatoBeneficiario>,equiposEntregados: null == equiposEntregados ? _self.equiposEntregados : equiposEntregados // ignore: cast_nullable_to_non_nullable
as List<CandidatoEquipo>,
  ));
}

}


/// Adds pattern-matching-related methods to [DatosContratoCaptura].
extension DatosContratoCapturaPatterns on DatosContratoCaptura {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _DatosContratoCaptura value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _DatosContratoCaptura() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _DatosContratoCaptura value)  $default,){
final _that = this;
switch (_that) {
case _DatosContratoCaptura():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _DatosContratoCaptura value)?  $default,){
final _that = this;
switch (_that) {
case _DatosContratoCaptura() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String nacionalidad,  String sexo,  String estadoCivil,  String tipoJornada,  String rotacionDetalle,  String diasLaborados,  String diaDescanso,  String? horaEntrada,  String? horaComidaInicio,  String? horaComidaFin,  String? horaSalida,  String formaPago,  String modalidadPago,  String bonoAsistencia,  String bonoPuntualidad,  bool? valesDespensaMonedero,  bool? percibeComisiones,  String comisionesDetalle,  bool entregaEquipo,  List<CandidatoBeneficiario> beneficiarios,  List<CandidatoEquipo> equiposEntregados)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _DatosContratoCaptura() when $default != null:
return $default(_that.nacionalidad,_that.sexo,_that.estadoCivil,_that.tipoJornada,_that.rotacionDetalle,_that.diasLaborados,_that.diaDescanso,_that.horaEntrada,_that.horaComidaInicio,_that.horaComidaFin,_that.horaSalida,_that.formaPago,_that.modalidadPago,_that.bonoAsistencia,_that.bonoPuntualidad,_that.valesDespensaMonedero,_that.percibeComisiones,_that.comisionesDetalle,_that.entregaEquipo,_that.beneficiarios,_that.equiposEntregados);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String nacionalidad,  String sexo,  String estadoCivil,  String tipoJornada,  String rotacionDetalle,  String diasLaborados,  String diaDescanso,  String? horaEntrada,  String? horaComidaInicio,  String? horaComidaFin,  String? horaSalida,  String formaPago,  String modalidadPago,  String bonoAsistencia,  String bonoPuntualidad,  bool? valesDespensaMonedero,  bool? percibeComisiones,  String comisionesDetalle,  bool entregaEquipo,  List<CandidatoBeneficiario> beneficiarios,  List<CandidatoEquipo> equiposEntregados)  $default,) {final _that = this;
switch (_that) {
case _DatosContratoCaptura():
return $default(_that.nacionalidad,_that.sexo,_that.estadoCivil,_that.tipoJornada,_that.rotacionDetalle,_that.diasLaborados,_that.diaDescanso,_that.horaEntrada,_that.horaComidaInicio,_that.horaComidaFin,_that.horaSalida,_that.formaPago,_that.modalidadPago,_that.bonoAsistencia,_that.bonoPuntualidad,_that.valesDespensaMonedero,_that.percibeComisiones,_that.comisionesDetalle,_that.entregaEquipo,_that.beneficiarios,_that.equiposEntregados);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String nacionalidad,  String sexo,  String estadoCivil,  String tipoJornada,  String rotacionDetalle,  String diasLaborados,  String diaDescanso,  String? horaEntrada,  String? horaComidaInicio,  String? horaComidaFin,  String? horaSalida,  String formaPago,  String modalidadPago,  String bonoAsistencia,  String bonoPuntualidad,  bool? valesDespensaMonedero,  bool? percibeComisiones,  String comisionesDetalle,  bool entregaEquipo,  List<CandidatoBeneficiario> beneficiarios,  List<CandidatoEquipo> equiposEntregados)?  $default,) {final _that = this;
switch (_that) {
case _DatosContratoCaptura() when $default != null:
return $default(_that.nacionalidad,_that.sexo,_that.estadoCivil,_that.tipoJornada,_that.rotacionDetalle,_that.diasLaborados,_that.diaDescanso,_that.horaEntrada,_that.horaComidaInicio,_that.horaComidaFin,_that.horaSalida,_that.formaPago,_that.modalidadPago,_that.bonoAsistencia,_that.bonoPuntualidad,_that.valesDespensaMonedero,_that.percibeComisiones,_that.comisionesDetalle,_that.entregaEquipo,_that.beneficiarios,_that.equiposEntregados);case _:
  return null;

}
}

}

/// @nodoc

@JsonSerializable(explicitToJson: true)
class _DatosContratoCaptura implements DatosContratoCaptura {
  const _DatosContratoCaptura({this.nacionalidad = 'Mexicana', this.sexo = '', this.estadoCivil = '', this.tipoJornada = '', this.rotacionDetalle = '', this.diasLaborados = '', this.diaDescanso = '', this.horaEntrada, this.horaComidaInicio, this.horaComidaFin, this.horaSalida, this.formaPago = '', this.modalidadPago = '', this.bonoAsistencia = '', this.bonoPuntualidad = '', this.valesDespensaMonedero, this.percibeComisiones, this.comisionesDetalle = '', this.entregaEquipo = false,  List<CandidatoBeneficiario> beneficiarios = const <CandidatoBeneficiario>[],  List<CandidatoEquipo> equiposEntregados = const <CandidatoEquipo>[]}): _beneficiarios = beneficiarios,_equiposEntregados = equiposEntregados;
  factory _DatosContratoCaptura.fromJson(Map<String, dynamic> json) => _$DatosContratoCapturaFromJson(json);

@override@JsonKey() final  String nacionalidad;
@override@JsonKey() final  String sexo;
@override@JsonKey() final  String estadoCivil;
@override@JsonKey() final  String tipoJornada;
@override@JsonKey() final  String rotacionDetalle;
@override@JsonKey() final  String diasLaborados;
@override@JsonKey() final  String diaDescanso;
/// 'HH:MM:SS', como las guarda el backend.
@override final  String? horaEntrada;
@override final  String? horaComidaInicio;
@override final  String? horaComidaFin;
@override final  String? horaSalida;
@override@JsonKey() final  String formaPago;
@override@JsonKey() final  String modalidadPago;
@override@JsonKey() final  String bonoAsistencia;
@override@JsonKey() final  String bonoPuntualidad;
@override final  bool? valesDespensaMonedero;
@override final  bool? percibeComisiones;
@override@JsonKey() final  String comisionesDetalle;
@override@JsonKey() final  bool entregaEquipo;
 final  List<CandidatoBeneficiario> _beneficiarios;
@override@JsonKey() List<CandidatoBeneficiario> get beneficiarios {
  if (_beneficiarios is EqualUnmodifiableListView) return _beneficiarios;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_beneficiarios);
}

 final  List<CandidatoEquipo> _equiposEntregados;
@override@JsonKey() List<CandidatoEquipo> get equiposEntregados {
  if (_equiposEntregados is EqualUnmodifiableListView) return _equiposEntregados;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_equiposEntregados);
}


/// Create a copy of DatosContratoCaptura
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$DatosContratoCapturaCopyWith<_DatosContratoCaptura> get copyWith => __$DatosContratoCapturaCopyWithImpl<_DatosContratoCaptura>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$DatosContratoCapturaToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _DatosContratoCaptura&&(identical(other.nacionalidad, nacionalidad) || other.nacionalidad == nacionalidad)&&(identical(other.sexo, sexo) || other.sexo == sexo)&&(identical(other.estadoCivil, estadoCivil) || other.estadoCivil == estadoCivil)&&(identical(other.tipoJornada, tipoJornada) || other.tipoJornada == tipoJornada)&&(identical(other.rotacionDetalle, rotacionDetalle) || other.rotacionDetalle == rotacionDetalle)&&(identical(other.diasLaborados, diasLaborados) || other.diasLaborados == diasLaborados)&&(identical(other.diaDescanso, diaDescanso) || other.diaDescanso == diaDescanso)&&(identical(other.horaEntrada, horaEntrada) || other.horaEntrada == horaEntrada)&&(identical(other.horaComidaInicio, horaComidaInicio) || other.horaComidaInicio == horaComidaInicio)&&(identical(other.horaComidaFin, horaComidaFin) || other.horaComidaFin == horaComidaFin)&&(identical(other.horaSalida, horaSalida) || other.horaSalida == horaSalida)&&(identical(other.formaPago, formaPago) || other.formaPago == formaPago)&&(identical(other.modalidadPago, modalidadPago) || other.modalidadPago == modalidadPago)&&(identical(other.bonoAsistencia, bonoAsistencia) || other.bonoAsistencia == bonoAsistencia)&&(identical(other.bonoPuntualidad, bonoPuntualidad) || other.bonoPuntualidad == bonoPuntualidad)&&(identical(other.valesDespensaMonedero, valesDespensaMonedero) || other.valesDespensaMonedero == valesDespensaMonedero)&&(identical(other.percibeComisiones, percibeComisiones) || other.percibeComisiones == percibeComisiones)&&(identical(other.comisionesDetalle, comisionesDetalle) || other.comisionesDetalle == comisionesDetalle)&&(identical(other.entregaEquipo, entregaEquipo) || other.entregaEquipo == entregaEquipo)&&const DeepCollectionEquality().equals(other._beneficiarios, _beneficiarios)&&const DeepCollectionEquality().equals(other._equiposEntregados, _equiposEntregados));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hashAll([runtimeType,nacionalidad,sexo,estadoCivil,tipoJornada,rotacionDetalle,diasLaborados,diaDescanso,horaEntrada,horaComidaInicio,horaComidaFin,horaSalida,formaPago,modalidadPago,bonoAsistencia,bonoPuntualidad,valesDespensaMonedero,percibeComisiones,comisionesDetalle,entregaEquipo,const DeepCollectionEquality().hash(_beneficiarios),const DeepCollectionEquality().hash(_equiposEntregados)]);

@override
String toString() {
  return 'DatosContratoCaptura(nacionalidad: $nacionalidad, sexo: $sexo, estadoCivil: $estadoCivil, tipoJornada: $tipoJornada, rotacionDetalle: $rotacionDetalle, diasLaborados: $diasLaborados, diaDescanso: $diaDescanso, horaEntrada: $horaEntrada, horaComidaInicio: $horaComidaInicio, horaComidaFin: $horaComidaFin, horaSalida: $horaSalida, formaPago: $formaPago, modalidadPago: $modalidadPago, bonoAsistencia: $bonoAsistencia, bonoPuntualidad: $bonoPuntualidad, valesDespensaMonedero: $valesDespensaMonedero, percibeComisiones: $percibeComisiones, comisionesDetalle: $comisionesDetalle, entregaEquipo: $entregaEquipo, beneficiarios: $beneficiarios, equiposEntregados: $equiposEntregados)';
}


}

/// @nodoc
abstract mixin class _$DatosContratoCapturaCopyWith<$Res> implements $DatosContratoCapturaCopyWith<$Res> {
  factory _$DatosContratoCapturaCopyWith(_DatosContratoCaptura value, $Res Function(_DatosContratoCaptura) _then) = __$DatosContratoCapturaCopyWithImpl;
@override @useResult
$Res call({
 String nacionalidad, String sexo, String estadoCivil, String tipoJornada, String rotacionDetalle, String diasLaborados, String diaDescanso, String? horaEntrada, String? horaComidaInicio, String? horaComidaFin, String? horaSalida, String formaPago, String modalidadPago, String bonoAsistencia, String bonoPuntualidad, bool? valesDespensaMonedero, bool? percibeComisiones, String comisionesDetalle, bool entregaEquipo, List<CandidatoBeneficiario> beneficiarios, List<CandidatoEquipo> equiposEntregados
});




}
/// @nodoc
class __$DatosContratoCapturaCopyWithImpl<$Res>
    implements _$DatosContratoCapturaCopyWith<$Res> {
  __$DatosContratoCapturaCopyWithImpl(this._self, this._then);

  final _DatosContratoCaptura _self;
  final $Res Function(_DatosContratoCaptura) _then;

/// Create a copy of DatosContratoCaptura
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? nacionalidad = null,Object? sexo = null,Object? estadoCivil = null,Object? tipoJornada = null,Object? rotacionDetalle = null,Object? diasLaborados = null,Object? diaDescanso = null,Object? horaEntrada = freezed,Object? horaComidaInicio = freezed,Object? horaComidaFin = freezed,Object? horaSalida = freezed,Object? formaPago = null,Object? modalidadPago = null,Object? bonoAsistencia = null,Object? bonoPuntualidad = null,Object? valesDespensaMonedero = freezed,Object? percibeComisiones = freezed,Object? comisionesDetalle = null,Object? entregaEquipo = null,Object? beneficiarios = null,Object? equiposEntregados = null,}) {
  return _then(_DatosContratoCaptura(
nacionalidad: null == nacionalidad ? _self.nacionalidad : nacionalidad // ignore: cast_nullable_to_non_nullable
as String,sexo: null == sexo ? _self.sexo : sexo // ignore: cast_nullable_to_non_nullable
as String,estadoCivil: null == estadoCivil ? _self.estadoCivil : estadoCivil // ignore: cast_nullable_to_non_nullable
as String,tipoJornada: null == tipoJornada ? _self.tipoJornada : tipoJornada // ignore: cast_nullable_to_non_nullable
as String,rotacionDetalle: null == rotacionDetalle ? _self.rotacionDetalle : rotacionDetalle // ignore: cast_nullable_to_non_nullable
as String,diasLaborados: null == diasLaborados ? _self.diasLaborados : diasLaborados // ignore: cast_nullable_to_non_nullable
as String,diaDescanso: null == diaDescanso ? _self.diaDescanso : diaDescanso // ignore: cast_nullable_to_non_nullable
as String,horaEntrada: freezed == horaEntrada ? _self.horaEntrada : horaEntrada // ignore: cast_nullable_to_non_nullable
as String?,horaComidaInicio: freezed == horaComidaInicio ? _self.horaComidaInicio : horaComidaInicio // ignore: cast_nullable_to_non_nullable
as String?,horaComidaFin: freezed == horaComidaFin ? _self.horaComidaFin : horaComidaFin // ignore: cast_nullable_to_non_nullable
as String?,horaSalida: freezed == horaSalida ? _self.horaSalida : horaSalida // ignore: cast_nullable_to_non_nullable
as String?,formaPago: null == formaPago ? _self.formaPago : formaPago // ignore: cast_nullable_to_non_nullable
as String,modalidadPago: null == modalidadPago ? _self.modalidadPago : modalidadPago // ignore: cast_nullable_to_non_nullable
as String,bonoAsistencia: null == bonoAsistencia ? _self.bonoAsistencia : bonoAsistencia // ignore: cast_nullable_to_non_nullable
as String,bonoPuntualidad: null == bonoPuntualidad ? _self.bonoPuntualidad : bonoPuntualidad // ignore: cast_nullable_to_non_nullable
as String,valesDespensaMonedero: freezed == valesDespensaMonedero ? _self.valesDespensaMonedero : valesDespensaMonedero // ignore: cast_nullable_to_non_nullable
as bool?,percibeComisiones: freezed == percibeComisiones ? _self.percibeComisiones : percibeComisiones // ignore: cast_nullable_to_non_nullable
as bool?,comisionesDetalle: null == comisionesDetalle ? _self.comisionesDetalle : comisionesDetalle // ignore: cast_nullable_to_non_nullable
as String,entregaEquipo: null == entregaEquipo ? _self.entregaEquipo : entregaEquipo // ignore: cast_nullable_to_non_nullable
as bool,beneficiarios: null == beneficiarios ? _self._beneficiarios : beneficiarios // ignore: cast_nullable_to_non_nullable
as List<CandidatoBeneficiario>,equiposEntregados: null == equiposEntregados ? _self._equiposEntregados : equiposEntregados // ignore: cast_nullable_to_non_nullable
as List<CandidatoEquipo>,
  ));
}


}


/// @nodoc
mixin _$ExpedienteContrato {

 String get nombreCompleto; String get puesto; String get puestoResponsabilidades;@FechaSinHoraConverter() DateTime? get fechaNacimiento; String get curp; String get rfc; String get numeroSeguroSocial; String get domicilio; String get correo;@JsonKey(fromJson: _decimalFromJson) double? get salarioDiario;@FechaSinHoraConverter() DateTime? get fechaIngreso;
/// Create a copy of ExpedienteContrato
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ExpedienteContratoCopyWith<ExpedienteContrato> get copyWith => _$ExpedienteContratoCopyWithImpl<ExpedienteContrato>(this as ExpedienteContrato, _$identity);

  /// Serializes this ExpedienteContrato to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ExpedienteContrato&&(identical(other.nombreCompleto, nombreCompleto) || other.nombreCompleto == nombreCompleto)&&(identical(other.puesto, puesto) || other.puesto == puesto)&&(identical(other.puestoResponsabilidades, puestoResponsabilidades) || other.puestoResponsabilidades == puestoResponsabilidades)&&(identical(other.fechaNacimiento, fechaNacimiento) || other.fechaNacimiento == fechaNacimiento)&&(identical(other.curp, curp) || other.curp == curp)&&(identical(other.rfc, rfc) || other.rfc == rfc)&&(identical(other.numeroSeguroSocial, numeroSeguroSocial) || other.numeroSeguroSocial == numeroSeguroSocial)&&(identical(other.domicilio, domicilio) || other.domicilio == domicilio)&&(identical(other.correo, correo) || other.correo == correo)&&(identical(other.salarioDiario, salarioDiario) || other.salarioDiario == salarioDiario)&&(identical(other.fechaIngreso, fechaIngreso) || other.fechaIngreso == fechaIngreso));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,nombreCompleto,puesto,puestoResponsabilidades,fechaNacimiento,curp,rfc,numeroSeguroSocial,domicilio,correo,salarioDiario,fechaIngreso);

@override
String toString() {
  return 'ExpedienteContrato(nombreCompleto: $nombreCompleto, puesto: $puesto, puestoResponsabilidades: $puestoResponsabilidades, fechaNacimiento: $fechaNacimiento, curp: $curp, rfc: $rfc, numeroSeguroSocial: $numeroSeguroSocial, domicilio: $domicilio, correo: $correo, salarioDiario: $salarioDiario, fechaIngreso: $fechaIngreso)';
}


}

/// @nodoc
abstract mixin class $ExpedienteContratoCopyWith<$Res>  {
  factory $ExpedienteContratoCopyWith(ExpedienteContrato value, $Res Function(ExpedienteContrato) _then) = _$ExpedienteContratoCopyWithImpl;
@useResult
$Res call({
 String nombreCompleto, String puesto, String puestoResponsabilidades,@FechaSinHoraConverter() DateTime? fechaNacimiento, String curp, String rfc, String numeroSeguroSocial, String domicilio, String correo,@JsonKey(fromJson: _decimalFromJson) double? salarioDiario,@FechaSinHoraConverter() DateTime? fechaIngreso
});




}
/// @nodoc
class _$ExpedienteContratoCopyWithImpl<$Res>
    implements $ExpedienteContratoCopyWith<$Res> {
  _$ExpedienteContratoCopyWithImpl(this._self, this._then);

  final ExpedienteContrato _self;
  final $Res Function(ExpedienteContrato) _then;

/// Create a copy of ExpedienteContrato
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? nombreCompleto = null,Object? puesto = null,Object? puestoResponsabilidades = null,Object? fechaNacimiento = freezed,Object? curp = null,Object? rfc = null,Object? numeroSeguroSocial = null,Object? domicilio = null,Object? correo = null,Object? salarioDiario = freezed,Object? fechaIngreso = freezed,}) {
  return _then(ExpedienteContrato(
nombreCompleto: null == nombreCompleto ? _self.nombreCompleto : nombreCompleto // ignore: cast_nullable_to_non_nullable
as String,puesto: null == puesto ? _self.puesto : puesto // ignore: cast_nullable_to_non_nullable
as String,puestoResponsabilidades: null == puestoResponsabilidades ? _self.puestoResponsabilidades : puestoResponsabilidades // ignore: cast_nullable_to_non_nullable
as String,fechaNacimiento: freezed == fechaNacimiento ? _self.fechaNacimiento : fechaNacimiento // ignore: cast_nullable_to_non_nullable
as DateTime?,curp: null == curp ? _self.curp : curp // ignore: cast_nullable_to_non_nullable
as String,rfc: null == rfc ? _self.rfc : rfc // ignore: cast_nullable_to_non_nullable
as String,numeroSeguroSocial: null == numeroSeguroSocial ? _self.numeroSeguroSocial : numeroSeguroSocial // ignore: cast_nullable_to_non_nullable
as String,domicilio: null == domicilio ? _self.domicilio : domicilio // ignore: cast_nullable_to_non_nullable
as String,correo: null == correo ? _self.correo : correo // ignore: cast_nullable_to_non_nullable
as String,salarioDiario: freezed == salarioDiario ? _self.salarioDiario : salarioDiario // ignore: cast_nullable_to_non_nullable
as double?,fechaIngreso: freezed == fechaIngreso ? _self.fechaIngreso : fechaIngreso // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}

}


/// Adds pattern-matching-related methods to [ExpedienteContrato].
extension ExpedienteContratoPatterns on ExpedienteContrato {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ExpedienteContrato value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ExpedienteContrato() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ExpedienteContrato value)  $default,){
final _that = this;
switch (_that) {
case _ExpedienteContrato():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ExpedienteContrato value)?  $default,){
final _that = this;
switch (_that) {
case _ExpedienteContrato() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String nombreCompleto,  String puesto,  String puestoResponsabilidades, @FechaSinHoraConverter()  DateTime? fechaNacimiento,  String curp,  String rfc,  String numeroSeguroSocial,  String domicilio,  String correo, @JsonKey(fromJson: _decimalFromJson)  double? salarioDiario, @FechaSinHoraConverter()  DateTime? fechaIngreso)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ExpedienteContrato() when $default != null:
return $default(_that.nombreCompleto,_that.puesto,_that.puestoResponsabilidades,_that.fechaNacimiento,_that.curp,_that.rfc,_that.numeroSeguroSocial,_that.domicilio,_that.correo,_that.salarioDiario,_that.fechaIngreso);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String nombreCompleto,  String puesto,  String puestoResponsabilidades, @FechaSinHoraConverter()  DateTime? fechaNacimiento,  String curp,  String rfc,  String numeroSeguroSocial,  String domicilio,  String correo, @JsonKey(fromJson: _decimalFromJson)  double? salarioDiario, @FechaSinHoraConverter()  DateTime? fechaIngreso)  $default,) {final _that = this;
switch (_that) {
case _ExpedienteContrato():
return $default(_that.nombreCompleto,_that.puesto,_that.puestoResponsabilidades,_that.fechaNacimiento,_that.curp,_that.rfc,_that.numeroSeguroSocial,_that.domicilio,_that.correo,_that.salarioDiario,_that.fechaIngreso);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String nombreCompleto,  String puesto,  String puestoResponsabilidades, @FechaSinHoraConverter()  DateTime? fechaNacimiento,  String curp,  String rfc,  String numeroSeguroSocial,  String domicilio,  String correo, @JsonKey(fromJson: _decimalFromJson)  double? salarioDiario, @FechaSinHoraConverter()  DateTime? fechaIngreso)?  $default,) {final _that = this;
switch (_that) {
case _ExpedienteContrato() when $default != null:
return $default(_that.nombreCompleto,_that.puesto,_that.puestoResponsabilidades,_that.fechaNacimiento,_that.curp,_that.rfc,_that.numeroSeguroSocial,_that.domicilio,_that.correo,_that.salarioDiario,_that.fechaIngreso);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ExpedienteContrato implements ExpedienteContrato {
  const _ExpedienteContrato({this.nombreCompleto = '', this.puesto = '', this.puestoResponsabilidades = '', @FechaSinHoraConverter() this.fechaNacimiento, this.curp = '', this.rfc = '', this.numeroSeguroSocial = '', this.domicilio = '', this.correo = '', @JsonKey(fromJson: _decimalFromJson) this.salarioDiario, @FechaSinHoraConverter() this.fechaIngreso});
  factory _ExpedienteContrato.fromJson(Map<String, dynamic> json) => _$ExpedienteContratoFromJson(json);

@override@JsonKey() final  String nombreCompleto;
@override@JsonKey() final  String puesto;
@override@JsonKey() final  String puestoResponsabilidades;
@override@FechaSinHoraConverter() final  DateTime? fechaNacimiento;
@override@JsonKey() final  String curp;
@override@JsonKey() final  String rfc;
@override@JsonKey() final  String numeroSeguroSocial;
@override@JsonKey() final  String domicilio;
@override@JsonKey() final  String correo;
@override@JsonKey(fromJson: _decimalFromJson) final  double? salarioDiario;
@override@FechaSinHoraConverter() final  DateTime? fechaIngreso;

/// Create a copy of ExpedienteContrato
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ExpedienteContratoCopyWith<_ExpedienteContrato> get copyWith => __$ExpedienteContratoCopyWithImpl<_ExpedienteContrato>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ExpedienteContratoToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _ExpedienteContrato&&(identical(other.nombreCompleto, nombreCompleto) || other.nombreCompleto == nombreCompleto)&&(identical(other.puesto, puesto) || other.puesto == puesto)&&(identical(other.puestoResponsabilidades, puestoResponsabilidades) || other.puestoResponsabilidades == puestoResponsabilidades)&&(identical(other.fechaNacimiento, fechaNacimiento) || other.fechaNacimiento == fechaNacimiento)&&(identical(other.curp, curp) || other.curp == curp)&&(identical(other.rfc, rfc) || other.rfc == rfc)&&(identical(other.numeroSeguroSocial, numeroSeguroSocial) || other.numeroSeguroSocial == numeroSeguroSocial)&&(identical(other.domicilio, domicilio) || other.domicilio == domicilio)&&(identical(other.correo, correo) || other.correo == correo)&&(identical(other.salarioDiario, salarioDiario) || other.salarioDiario == salarioDiario)&&(identical(other.fechaIngreso, fechaIngreso) || other.fechaIngreso == fechaIngreso));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,nombreCompleto,puesto,puestoResponsabilidades,fechaNacimiento,curp,rfc,numeroSeguroSocial,domicilio,correo,salarioDiario,fechaIngreso);

@override
String toString() {
  return 'ExpedienteContrato(nombreCompleto: $nombreCompleto, puesto: $puesto, puestoResponsabilidades: $puestoResponsabilidades, fechaNacimiento: $fechaNacimiento, curp: $curp, rfc: $rfc, numeroSeguroSocial: $numeroSeguroSocial, domicilio: $domicilio, correo: $correo, salarioDiario: $salarioDiario, fechaIngreso: $fechaIngreso)';
}


}

/// @nodoc
abstract mixin class _$ExpedienteContratoCopyWith<$Res> implements $ExpedienteContratoCopyWith<$Res> {
  factory _$ExpedienteContratoCopyWith(_ExpedienteContrato value, $Res Function(_ExpedienteContrato) _then) = __$ExpedienteContratoCopyWithImpl;
@override @useResult
$Res call({
 String nombreCompleto, String puesto, String puestoResponsabilidades,@FechaSinHoraConverter() DateTime? fechaNacimiento, String curp, String rfc, String numeroSeguroSocial, String domicilio, String correo,@JsonKey(fromJson: _decimalFromJson) double? salarioDiario,@FechaSinHoraConverter() DateTime? fechaIngreso
});




}
/// @nodoc
class __$ExpedienteContratoCopyWithImpl<$Res>
    implements _$ExpedienteContratoCopyWith<$Res> {
  __$ExpedienteContratoCopyWithImpl(this._self, this._then);

  final _ExpedienteContrato _self;
  final $Res Function(_ExpedienteContrato) _then;

/// Create a copy of ExpedienteContrato
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? nombreCompleto = null,Object? puesto = null,Object? puestoResponsabilidades = null,Object? fechaNacimiento = freezed,Object? curp = null,Object? rfc = null,Object? numeroSeguroSocial = null,Object? domicilio = null,Object? correo = null,Object? salarioDiario = freezed,Object? fechaIngreso = freezed,}) {
  return _then(_ExpedienteContrato(
nombreCompleto: null == nombreCompleto ? _self.nombreCompleto : nombreCompleto // ignore: cast_nullable_to_non_nullable
as String,puesto: null == puesto ? _self.puesto : puesto // ignore: cast_nullable_to_non_nullable
as String,puestoResponsabilidades: null == puestoResponsabilidades ? _self.puestoResponsabilidades : puestoResponsabilidades // ignore: cast_nullable_to_non_nullable
as String,fechaNacimiento: freezed == fechaNacimiento ? _self.fechaNacimiento : fechaNacimiento // ignore: cast_nullable_to_non_nullable
as DateTime?,curp: null == curp ? _self.curp : curp // ignore: cast_nullable_to_non_nullable
as String,rfc: null == rfc ? _self.rfc : rfc // ignore: cast_nullable_to_non_nullable
as String,numeroSeguroSocial: null == numeroSeguroSocial ? _self.numeroSeguroSocial : numeroSeguroSocial // ignore: cast_nullable_to_non_nullable
as String,domicilio: null == domicilio ? _self.domicilio : domicilio // ignore: cast_nullable_to_non_nullable
as String,correo: null == correo ? _self.correo : correo // ignore: cast_nullable_to_non_nullable
as String,salarioDiario: freezed == salarioDiario ? _self.salarioDiario : salarioDiario // ignore: cast_nullable_to_non_nullable
as double?,fechaIngreso: freezed == fechaIngreso ? _self.fechaIngreso : fechaIngreso // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}


}

// dart format on
