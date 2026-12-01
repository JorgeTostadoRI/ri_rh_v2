// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'candidato.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$Candidato {

 int? get id; String get nombre; String get correo; CandidatoEstado get estado;@JsonKey(name: 'fecha_expiracion') DateTime? get fechaExpiracion;@JsonKey(name: 'created_at') DateTime? get createdAt;@JsonKey(name: 'contrato_solicitado_en') DateTime? get contratoSolicitadoEn; int? get empleado;/// Link de la evaluación pendiente de este empleado -- el backend solo lo
/// manda si quien ve la solicitud es su jefe directo (el que la
/// contesta); para cualquier otro usuario viene null.
@JsonKey(name: 'evaluacion_token_jefe') String? get evaluacionTokenJefe;/// Estatus del empleado que resultó de este candidato ('activo',
/// 'proceso_finiquito', 'finiquitado'); null si no se contrató.
@JsonKey(name: 'empleado_estatus') String? get empleadoEstatus;/// El jefe contestó "no renovar" en la evaluación del empleado.
@JsonKey(name: 'no_renovado') bool get noRenovado;/// Paso de Fase 2 (los pasos azules) en el que va o se quedó su empleado,
/// tal como lo manda el servidor (ej. 'baja_iniciada'); null si no se
/// contrató. Se usa cuando ya no labora: entonces no viene en la lista de
/// Altas IMSS.
@JsonKey(name: 'fase2_stage') String? get fase2Stage;@JsonKey(name: 'fase2_total_steps') int? get fase2TotalSteps;/// No se renovó y RH todavía no envía el formato de baja a los abogados
/// -- también si ya no labora.
@JsonKey(name: 'formato_baja_pendiente') bool get formatoBajaPendiente;/// En qué va el formato de baja ('pendiente', 'con_abogadas',
/// 'con_contadores', 'finiquito_recibido'), tal como lo manda el servidor.
@JsonKey(name: 'formato_baja_estado') String? get formatoBajaEstado;/// El formato lleno que se mandó a los contadores.
@JsonKey(name: 'formato_baja_lleno_url') String? get formatoBajaLlenoUrl;/// El motivo que dio el jefe al no renovar (estatus de la evaluación).
@JsonKey(name: 'motivo_no_renovacion') String? get motivoNoRenovacion;/// El finiquito que subieron los contadores (PDF o Excel).
@JsonKey(name: 'finiquito_url') String? get finiquitoUrl;
/// Create a copy of Candidato
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CandidatoCopyWith<Candidato> get copyWith => _$CandidatoCopyWithImpl<Candidato>(this as Candidato, _$identity);

  /// Serializes this Candidato to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Candidato&&(identical(other.id, id) || other.id == id)&&(identical(other.nombre, nombre) || other.nombre == nombre)&&(identical(other.correo, correo) || other.correo == correo)&&(identical(other.estado, estado) || other.estado == estado)&&(identical(other.fechaExpiracion, fechaExpiracion) || other.fechaExpiracion == fechaExpiracion)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.contratoSolicitadoEn, contratoSolicitadoEn) || other.contratoSolicitadoEn == contratoSolicitadoEn)&&(identical(other.empleado, empleado) || other.empleado == empleado)&&(identical(other.evaluacionTokenJefe, evaluacionTokenJefe) || other.evaluacionTokenJefe == evaluacionTokenJefe)&&(identical(other.empleadoEstatus, empleadoEstatus) || other.empleadoEstatus == empleadoEstatus)&&(identical(other.noRenovado, noRenovado) || other.noRenovado == noRenovado)&&(identical(other.fase2Stage, fase2Stage) || other.fase2Stage == fase2Stage)&&(identical(other.fase2TotalSteps, fase2TotalSteps) || other.fase2TotalSteps == fase2TotalSteps)&&(identical(other.formatoBajaPendiente, formatoBajaPendiente) || other.formatoBajaPendiente == formatoBajaPendiente)&&(identical(other.formatoBajaEstado, formatoBajaEstado) || other.formatoBajaEstado == formatoBajaEstado)&&(identical(other.formatoBajaLlenoUrl, formatoBajaLlenoUrl) || other.formatoBajaLlenoUrl == formatoBajaLlenoUrl)&&(identical(other.motivoNoRenovacion, motivoNoRenovacion) || other.motivoNoRenovacion == motivoNoRenovacion)&&(identical(other.finiquitoUrl, finiquitoUrl) || other.finiquitoUrl == finiquitoUrl));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,nombre,correo,estado,fechaExpiracion,createdAt,contratoSolicitadoEn,empleado,evaluacionTokenJefe,empleadoEstatus,noRenovado,fase2Stage,fase2TotalSteps,formatoBajaPendiente,formatoBajaEstado,formatoBajaLlenoUrl,motivoNoRenovacion,finiquitoUrl);

@override
String toString() {
  return 'Candidato(id: $id, nombre: $nombre, correo: $correo, estado: $estado, fechaExpiracion: $fechaExpiracion, createdAt: $createdAt, contratoSolicitadoEn: $contratoSolicitadoEn, empleado: $empleado, evaluacionTokenJefe: $evaluacionTokenJefe, empleadoEstatus: $empleadoEstatus, noRenovado: $noRenovado, fase2Stage: $fase2Stage, fase2TotalSteps: $fase2TotalSteps, formatoBajaPendiente: $formatoBajaPendiente, formatoBajaEstado: $formatoBajaEstado, formatoBajaLlenoUrl: $formatoBajaLlenoUrl, motivoNoRenovacion: $motivoNoRenovacion, finiquitoUrl: $finiquitoUrl)';
}


}

/// @nodoc
abstract mixin class $CandidatoCopyWith<$Res>  {
  factory $CandidatoCopyWith(Candidato value, $Res Function(Candidato) _then) = _$CandidatoCopyWithImpl;
@useResult
$Res call({
 int? id, String nombre, String correo, CandidatoEstado estado,@JsonKey(name: 'fecha_expiracion') DateTime? fechaExpiracion,@JsonKey(name: 'created_at') DateTime? createdAt,@JsonKey(name: 'contrato_solicitado_en') DateTime? contratoSolicitadoEn, int? empleado,@JsonKey(name: 'evaluacion_token_jefe') String? evaluacionTokenJefe,@JsonKey(name: 'empleado_estatus') String? empleadoEstatus,@JsonKey(name: 'no_renovado') bool noRenovado,@JsonKey(name: 'fase2_stage') String? fase2Stage,@JsonKey(name: 'fase2_total_steps') int? fase2TotalSteps,@JsonKey(name: 'formato_baja_pendiente') bool formatoBajaPendiente,@JsonKey(name: 'formato_baja_estado') String? formatoBajaEstado,@JsonKey(name: 'formato_baja_lleno_url') String? formatoBajaLlenoUrl,@JsonKey(name: 'motivo_no_renovacion') String? motivoNoRenovacion,@JsonKey(name: 'finiquito_url') String? finiquitoUrl
});




}
/// @nodoc
class _$CandidatoCopyWithImpl<$Res>
    implements $CandidatoCopyWith<$Res> {
  _$CandidatoCopyWithImpl(this._self, this._then);

  final Candidato _self;
  final $Res Function(Candidato) _then;

/// Create a copy of Candidato
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = freezed,Object? nombre = null,Object? correo = null,Object? estado = null,Object? fechaExpiracion = freezed,Object? createdAt = freezed,Object? contratoSolicitadoEn = freezed,Object? empleado = freezed,Object? evaluacionTokenJefe = freezed,Object? empleadoEstatus = freezed,Object? noRenovado = null,Object? fase2Stage = freezed,Object? fase2TotalSteps = freezed,Object? formatoBajaPendiente = null,Object? formatoBajaEstado = freezed,Object? formatoBajaLlenoUrl = freezed,Object? motivoNoRenovacion = freezed,Object? finiquitoUrl = freezed,}) {
  return _then(Candidato(
id: freezed == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int?,nombre: null == nombre ? _self.nombre : nombre // ignore: cast_nullable_to_non_nullable
as String,correo: null == correo ? _self.correo : correo // ignore: cast_nullable_to_non_nullable
as String,estado: null == estado ? _self.estado : estado // ignore: cast_nullable_to_non_nullable
as CandidatoEstado,fechaExpiracion: freezed == fechaExpiracion ? _self.fechaExpiracion : fechaExpiracion // ignore: cast_nullable_to_non_nullable
as DateTime?,createdAt: freezed == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime?,contratoSolicitadoEn: freezed == contratoSolicitadoEn ? _self.contratoSolicitadoEn : contratoSolicitadoEn // ignore: cast_nullable_to_non_nullable
as DateTime?,empleado: freezed == empleado ? _self.empleado : empleado // ignore: cast_nullable_to_non_nullable
as int?,evaluacionTokenJefe: freezed == evaluacionTokenJefe ? _self.evaluacionTokenJefe : evaluacionTokenJefe // ignore: cast_nullable_to_non_nullable
as String?,empleadoEstatus: freezed == empleadoEstatus ? _self.empleadoEstatus : empleadoEstatus // ignore: cast_nullable_to_non_nullable
as String?,noRenovado: null == noRenovado ? _self.noRenovado : noRenovado // ignore: cast_nullable_to_non_nullable
as bool,fase2Stage: freezed == fase2Stage ? _self.fase2Stage : fase2Stage // ignore: cast_nullable_to_non_nullable
as String?,fase2TotalSteps: freezed == fase2TotalSteps ? _self.fase2TotalSteps : fase2TotalSteps // ignore: cast_nullable_to_non_nullable
as int?,formatoBajaPendiente: null == formatoBajaPendiente ? _self.formatoBajaPendiente : formatoBajaPendiente // ignore: cast_nullable_to_non_nullable
as bool,formatoBajaEstado: freezed == formatoBajaEstado ? _self.formatoBajaEstado : formatoBajaEstado // ignore: cast_nullable_to_non_nullable
as String?,formatoBajaLlenoUrl: freezed == formatoBajaLlenoUrl ? _self.formatoBajaLlenoUrl : formatoBajaLlenoUrl // ignore: cast_nullable_to_non_nullable
as String?,motivoNoRenovacion: freezed == motivoNoRenovacion ? _self.motivoNoRenovacion : motivoNoRenovacion // ignore: cast_nullable_to_non_nullable
as String?,finiquitoUrl: freezed == finiquitoUrl ? _self.finiquitoUrl : finiquitoUrl // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [Candidato].
extension CandidatoPatterns on Candidato {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Candidato value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Candidato() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Candidato value)  $default,){
final _that = this;
switch (_that) {
case _Candidato():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Candidato value)?  $default,){
final _that = this;
switch (_that) {
case _Candidato() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int? id,  String nombre,  String correo,  CandidatoEstado estado, @JsonKey(name: 'fecha_expiracion')  DateTime? fechaExpiracion, @JsonKey(name: 'created_at')  DateTime? createdAt, @JsonKey(name: 'contrato_solicitado_en')  DateTime? contratoSolicitadoEn,  int? empleado, @JsonKey(name: 'evaluacion_token_jefe')  String? evaluacionTokenJefe, @JsonKey(name: 'empleado_estatus')  String? empleadoEstatus, @JsonKey(name: 'no_renovado')  bool noRenovado, @JsonKey(name: 'fase2_stage')  String? fase2Stage, @JsonKey(name: 'fase2_total_steps')  int? fase2TotalSteps, @JsonKey(name: 'formato_baja_pendiente')  bool formatoBajaPendiente, @JsonKey(name: 'formato_baja_estado')  String? formatoBajaEstado, @JsonKey(name: 'formato_baja_lleno_url')  String? formatoBajaLlenoUrl, @JsonKey(name: 'motivo_no_renovacion')  String? motivoNoRenovacion, @JsonKey(name: 'finiquito_url')  String? finiquitoUrl)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Candidato() when $default != null:
return $default(_that.id,_that.nombre,_that.correo,_that.estado,_that.fechaExpiracion,_that.createdAt,_that.contratoSolicitadoEn,_that.empleado,_that.evaluacionTokenJefe,_that.empleadoEstatus,_that.noRenovado,_that.fase2Stage,_that.fase2TotalSteps,_that.formatoBajaPendiente,_that.formatoBajaEstado,_that.formatoBajaLlenoUrl,_that.motivoNoRenovacion,_that.finiquitoUrl);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int? id,  String nombre,  String correo,  CandidatoEstado estado, @JsonKey(name: 'fecha_expiracion')  DateTime? fechaExpiracion, @JsonKey(name: 'created_at')  DateTime? createdAt, @JsonKey(name: 'contrato_solicitado_en')  DateTime? contratoSolicitadoEn,  int? empleado, @JsonKey(name: 'evaluacion_token_jefe')  String? evaluacionTokenJefe, @JsonKey(name: 'empleado_estatus')  String? empleadoEstatus, @JsonKey(name: 'no_renovado')  bool noRenovado, @JsonKey(name: 'fase2_stage')  String? fase2Stage, @JsonKey(name: 'fase2_total_steps')  int? fase2TotalSteps, @JsonKey(name: 'formato_baja_pendiente')  bool formatoBajaPendiente, @JsonKey(name: 'formato_baja_estado')  String? formatoBajaEstado, @JsonKey(name: 'formato_baja_lleno_url')  String? formatoBajaLlenoUrl, @JsonKey(name: 'motivo_no_renovacion')  String? motivoNoRenovacion, @JsonKey(name: 'finiquito_url')  String? finiquitoUrl)  $default,) {final _that = this;
switch (_that) {
case _Candidato():
return $default(_that.id,_that.nombre,_that.correo,_that.estado,_that.fechaExpiracion,_that.createdAt,_that.contratoSolicitadoEn,_that.empleado,_that.evaluacionTokenJefe,_that.empleadoEstatus,_that.noRenovado,_that.fase2Stage,_that.fase2TotalSteps,_that.formatoBajaPendiente,_that.formatoBajaEstado,_that.formatoBajaLlenoUrl,_that.motivoNoRenovacion,_that.finiquitoUrl);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int? id,  String nombre,  String correo,  CandidatoEstado estado, @JsonKey(name: 'fecha_expiracion')  DateTime? fechaExpiracion, @JsonKey(name: 'created_at')  DateTime? createdAt, @JsonKey(name: 'contrato_solicitado_en')  DateTime? contratoSolicitadoEn,  int? empleado, @JsonKey(name: 'evaluacion_token_jefe')  String? evaluacionTokenJefe, @JsonKey(name: 'empleado_estatus')  String? empleadoEstatus, @JsonKey(name: 'no_renovado')  bool noRenovado, @JsonKey(name: 'fase2_stage')  String? fase2Stage, @JsonKey(name: 'fase2_total_steps')  int? fase2TotalSteps, @JsonKey(name: 'formato_baja_pendiente')  bool formatoBajaPendiente, @JsonKey(name: 'formato_baja_estado')  String? formatoBajaEstado, @JsonKey(name: 'formato_baja_lleno_url')  String? formatoBajaLlenoUrl, @JsonKey(name: 'motivo_no_renovacion')  String? motivoNoRenovacion, @JsonKey(name: 'finiquito_url')  String? finiquitoUrl)?  $default,) {final _that = this;
switch (_that) {
case _Candidato() when $default != null:
return $default(_that.id,_that.nombre,_that.correo,_that.estado,_that.fechaExpiracion,_that.createdAt,_that.contratoSolicitadoEn,_that.empleado,_that.evaluacionTokenJefe,_that.empleadoEstatus,_that.noRenovado,_that.fase2Stage,_that.fase2TotalSteps,_that.formatoBajaPendiente,_that.formatoBajaEstado,_that.formatoBajaLlenoUrl,_that.motivoNoRenovacion,_that.finiquitoUrl);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _Candidato implements Candidato {
  const _Candidato({this.id, required this.nombre, required this.correo, this.estado = CandidatoEstado.iniciado, @JsonKey(name: 'fecha_expiracion') this.fechaExpiracion, @JsonKey(name: 'created_at') this.createdAt, @JsonKey(name: 'contrato_solicitado_en') this.contratoSolicitadoEn, this.empleado, @JsonKey(name: 'evaluacion_token_jefe') this.evaluacionTokenJefe, @JsonKey(name: 'empleado_estatus') this.empleadoEstatus, @JsonKey(name: 'no_renovado') this.noRenovado = false, @JsonKey(name: 'fase2_stage') this.fase2Stage, @JsonKey(name: 'fase2_total_steps') this.fase2TotalSteps, @JsonKey(name: 'formato_baja_pendiente') this.formatoBajaPendiente = false, @JsonKey(name: 'formato_baja_estado') this.formatoBajaEstado, @JsonKey(name: 'formato_baja_lleno_url') this.formatoBajaLlenoUrl, @JsonKey(name: 'motivo_no_renovacion') this.motivoNoRenovacion, @JsonKey(name: 'finiquito_url') this.finiquitoUrl});
  factory _Candidato.fromJson(Map<String, dynamic> json) => _$CandidatoFromJson(json);

@override final  int? id;
@override final  String nombre;
@override final  String correo;
@override@JsonKey() final  CandidatoEstado estado;
@override@JsonKey(name: 'fecha_expiracion') final  DateTime? fechaExpiracion;
@override@JsonKey(name: 'created_at') final  DateTime? createdAt;
@override@JsonKey(name: 'contrato_solicitado_en') final  DateTime? contratoSolicitadoEn;
@override final  int? empleado;
/// Link de la evaluación pendiente de este empleado -- el backend solo lo
/// manda si quien ve la solicitud es su jefe directo (el que la
/// contesta); para cualquier otro usuario viene null.
@override@JsonKey(name: 'evaluacion_token_jefe') final  String? evaluacionTokenJefe;
/// Estatus del empleado que resultó de este candidato ('activo',
/// 'proceso_finiquito', 'finiquitado'); null si no se contrató.
@override@JsonKey(name: 'empleado_estatus') final  String? empleadoEstatus;
/// El jefe contestó "no renovar" en la evaluación del empleado.
@override@JsonKey(name: 'no_renovado') final  bool noRenovado;
/// Paso de Fase 2 (los pasos azules) en el que va o se quedó su empleado,
/// tal como lo manda el servidor (ej. 'baja_iniciada'); null si no se
/// contrató. Se usa cuando ya no labora: entonces no viene en la lista de
/// Altas IMSS.
@override@JsonKey(name: 'fase2_stage') final  String? fase2Stage;
@override@JsonKey(name: 'fase2_total_steps') final  int? fase2TotalSteps;
/// No se renovó y RH todavía no envía el formato de baja a los abogados
/// -- también si ya no labora.
@override@JsonKey(name: 'formato_baja_pendiente') final  bool formatoBajaPendiente;
/// En qué va el formato de baja ('pendiente', 'con_abogadas',
/// 'con_contadores', 'finiquito_recibido'), tal como lo manda el servidor.
@override@JsonKey(name: 'formato_baja_estado') final  String? formatoBajaEstado;
/// El formato lleno que se mandó a los contadores.
@override@JsonKey(name: 'formato_baja_lleno_url') final  String? formatoBajaLlenoUrl;
/// El motivo que dio el jefe al no renovar (estatus de la evaluación).
@override@JsonKey(name: 'motivo_no_renovacion') final  String? motivoNoRenovacion;
/// El finiquito que subieron los contadores (PDF o Excel).
@override@JsonKey(name: 'finiquito_url') final  String? finiquitoUrl;

/// Create a copy of Candidato
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CandidatoCopyWith<_Candidato> get copyWith => __$CandidatoCopyWithImpl<_Candidato>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$CandidatoToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _Candidato&&(identical(other.id, id) || other.id == id)&&(identical(other.nombre, nombre) || other.nombre == nombre)&&(identical(other.correo, correo) || other.correo == correo)&&(identical(other.estado, estado) || other.estado == estado)&&(identical(other.fechaExpiracion, fechaExpiracion) || other.fechaExpiracion == fechaExpiracion)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.contratoSolicitadoEn, contratoSolicitadoEn) || other.contratoSolicitadoEn == contratoSolicitadoEn)&&(identical(other.empleado, empleado) || other.empleado == empleado)&&(identical(other.evaluacionTokenJefe, evaluacionTokenJefe) || other.evaluacionTokenJefe == evaluacionTokenJefe)&&(identical(other.empleadoEstatus, empleadoEstatus) || other.empleadoEstatus == empleadoEstatus)&&(identical(other.noRenovado, noRenovado) || other.noRenovado == noRenovado)&&(identical(other.fase2Stage, fase2Stage) || other.fase2Stage == fase2Stage)&&(identical(other.fase2TotalSteps, fase2TotalSteps) || other.fase2TotalSteps == fase2TotalSteps)&&(identical(other.formatoBajaPendiente, formatoBajaPendiente) || other.formatoBajaPendiente == formatoBajaPendiente)&&(identical(other.formatoBajaEstado, formatoBajaEstado) || other.formatoBajaEstado == formatoBajaEstado)&&(identical(other.formatoBajaLlenoUrl, formatoBajaLlenoUrl) || other.formatoBajaLlenoUrl == formatoBajaLlenoUrl)&&(identical(other.motivoNoRenovacion, motivoNoRenovacion) || other.motivoNoRenovacion == motivoNoRenovacion)&&(identical(other.finiquitoUrl, finiquitoUrl) || other.finiquitoUrl == finiquitoUrl));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,nombre,correo,estado,fechaExpiracion,createdAt,contratoSolicitadoEn,empleado,evaluacionTokenJefe,empleadoEstatus,noRenovado,fase2Stage,fase2TotalSteps,formatoBajaPendiente,formatoBajaEstado,formatoBajaLlenoUrl,motivoNoRenovacion,finiquitoUrl);

@override
String toString() {
  return 'Candidato(id: $id, nombre: $nombre, correo: $correo, estado: $estado, fechaExpiracion: $fechaExpiracion, createdAt: $createdAt, contratoSolicitadoEn: $contratoSolicitadoEn, empleado: $empleado, evaluacionTokenJefe: $evaluacionTokenJefe, empleadoEstatus: $empleadoEstatus, noRenovado: $noRenovado, fase2Stage: $fase2Stage, fase2TotalSteps: $fase2TotalSteps, formatoBajaPendiente: $formatoBajaPendiente, formatoBajaEstado: $formatoBajaEstado, formatoBajaLlenoUrl: $formatoBajaLlenoUrl, motivoNoRenovacion: $motivoNoRenovacion, finiquitoUrl: $finiquitoUrl)';
}


}

/// @nodoc
abstract mixin class _$CandidatoCopyWith<$Res> implements $CandidatoCopyWith<$Res> {
  factory _$CandidatoCopyWith(_Candidato value, $Res Function(_Candidato) _then) = __$CandidatoCopyWithImpl;
@override @useResult
$Res call({
 int? id, String nombre, String correo, CandidatoEstado estado,@JsonKey(name: 'fecha_expiracion') DateTime? fechaExpiracion,@JsonKey(name: 'created_at') DateTime? createdAt,@JsonKey(name: 'contrato_solicitado_en') DateTime? contratoSolicitadoEn, int? empleado,@JsonKey(name: 'evaluacion_token_jefe') String? evaluacionTokenJefe,@JsonKey(name: 'empleado_estatus') String? empleadoEstatus,@JsonKey(name: 'no_renovado') bool noRenovado,@JsonKey(name: 'fase2_stage') String? fase2Stage,@JsonKey(name: 'fase2_total_steps') int? fase2TotalSteps,@JsonKey(name: 'formato_baja_pendiente') bool formatoBajaPendiente,@JsonKey(name: 'formato_baja_estado') String? formatoBajaEstado,@JsonKey(name: 'formato_baja_lleno_url') String? formatoBajaLlenoUrl,@JsonKey(name: 'motivo_no_renovacion') String? motivoNoRenovacion,@JsonKey(name: 'finiquito_url') String? finiquitoUrl
});




}
/// @nodoc
class __$CandidatoCopyWithImpl<$Res>
    implements _$CandidatoCopyWith<$Res> {
  __$CandidatoCopyWithImpl(this._self, this._then);

  final _Candidato _self;
  final $Res Function(_Candidato) _then;

/// Create a copy of Candidato
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = freezed,Object? nombre = null,Object? correo = null,Object? estado = null,Object? fechaExpiracion = freezed,Object? createdAt = freezed,Object? contratoSolicitadoEn = freezed,Object? empleado = freezed,Object? evaluacionTokenJefe = freezed,Object? empleadoEstatus = freezed,Object? noRenovado = null,Object? fase2Stage = freezed,Object? fase2TotalSteps = freezed,Object? formatoBajaPendiente = null,Object? formatoBajaEstado = freezed,Object? formatoBajaLlenoUrl = freezed,Object? motivoNoRenovacion = freezed,Object? finiquitoUrl = freezed,}) {
  return _then(_Candidato(
id: freezed == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int?,nombre: null == nombre ? _self.nombre : nombre // ignore: cast_nullable_to_non_nullable
as String,correo: null == correo ? _self.correo : correo // ignore: cast_nullable_to_non_nullable
as String,estado: null == estado ? _self.estado : estado // ignore: cast_nullable_to_non_nullable
as CandidatoEstado,fechaExpiracion: freezed == fechaExpiracion ? _self.fechaExpiracion : fechaExpiracion // ignore: cast_nullable_to_non_nullable
as DateTime?,createdAt: freezed == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime?,contratoSolicitadoEn: freezed == contratoSolicitadoEn ? _self.contratoSolicitadoEn : contratoSolicitadoEn // ignore: cast_nullable_to_non_nullable
as DateTime?,empleado: freezed == empleado ? _self.empleado : empleado // ignore: cast_nullable_to_non_nullable
as int?,evaluacionTokenJefe: freezed == evaluacionTokenJefe ? _self.evaluacionTokenJefe : evaluacionTokenJefe // ignore: cast_nullable_to_non_nullable
as String?,empleadoEstatus: freezed == empleadoEstatus ? _self.empleadoEstatus : empleadoEstatus // ignore: cast_nullable_to_non_nullable
as String?,noRenovado: null == noRenovado ? _self.noRenovado : noRenovado // ignore: cast_nullable_to_non_nullable
as bool,fase2Stage: freezed == fase2Stage ? _self.fase2Stage : fase2Stage // ignore: cast_nullable_to_non_nullable
as String?,fase2TotalSteps: freezed == fase2TotalSteps ? _self.fase2TotalSteps : fase2TotalSteps // ignore: cast_nullable_to_non_nullable
as int?,formatoBajaPendiente: null == formatoBajaPendiente ? _self.formatoBajaPendiente : formatoBajaPendiente // ignore: cast_nullable_to_non_nullable
as bool,formatoBajaEstado: freezed == formatoBajaEstado ? _self.formatoBajaEstado : formatoBajaEstado // ignore: cast_nullable_to_non_nullable
as String?,formatoBajaLlenoUrl: freezed == formatoBajaLlenoUrl ? _self.formatoBajaLlenoUrl : formatoBajaLlenoUrl // ignore: cast_nullable_to_non_nullable
as String?,motivoNoRenovacion: freezed == motivoNoRenovacion ? _self.motivoNoRenovacion : motivoNoRenovacion // ignore: cast_nullable_to_non_nullable
as String?,finiquitoUrl: freezed == finiquitoUrl ? _self.finiquitoUrl : finiquitoUrl // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
