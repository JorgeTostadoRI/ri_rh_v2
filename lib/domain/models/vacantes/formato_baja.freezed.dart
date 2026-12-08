// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'formato_baja.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$FormatoBajaDatos {

 String get nombre; String get puesto; String get empresa;@JsonKey(name: 'fecha_ingreso')@FechaSinHoraConverter() DateTime? get fechaIngreso;@JsonKey(name: 'ultimo_dia')@FechaSinHoraConverter() DateTime? get ultimoDia;@JsonKey(name: 'fecha_baja')@FechaSinHoraConverter() DateTime? get fechaBaja;/// Ver [causasTerminacion]; vacío si no se eligió.
 String get causa; String get descripcion;/// Ver [documentosSoporte].
 List<String> get documentos; String get especificar; String get responsable;@JsonKey(name: 'fecha_autorizacion')@FechaSinHoraConverter() DateTime? get fechaAutorizacion;/// "Confirmo que la causa, conceptos y días anteriores son los
/// definitivos autorizados para cálculo."
 bool get confirmacion;
/// Create a copy of FormatoBajaDatos
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$FormatoBajaDatosCopyWith<FormatoBajaDatos> get copyWith => _$FormatoBajaDatosCopyWithImpl<FormatoBajaDatos>(this as FormatoBajaDatos, _$identity);

  /// Serializes this FormatoBajaDatos to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is FormatoBajaDatos&&(identical(other.nombre, nombre) || other.nombre == nombre)&&(identical(other.puesto, puesto) || other.puesto == puesto)&&(identical(other.empresa, empresa) || other.empresa == empresa)&&(identical(other.fechaIngreso, fechaIngreso) || other.fechaIngreso == fechaIngreso)&&(identical(other.ultimoDia, ultimoDia) || other.ultimoDia == ultimoDia)&&(identical(other.fechaBaja, fechaBaja) || other.fechaBaja == fechaBaja)&&(identical(other.causa, causa) || other.causa == causa)&&(identical(other.descripcion, descripcion) || other.descripcion == descripcion)&&const DeepCollectionEquality().equals(other.documentos, documentos)&&(identical(other.especificar, especificar) || other.especificar == especificar)&&(identical(other.responsable, responsable) || other.responsable == responsable)&&(identical(other.fechaAutorizacion, fechaAutorizacion) || other.fechaAutorizacion == fechaAutorizacion)&&(identical(other.confirmacion, confirmacion) || other.confirmacion == confirmacion));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,nombre,puesto,empresa,fechaIngreso,ultimoDia,fechaBaja,causa,descripcion,const DeepCollectionEquality().hash(documentos),especificar,responsable,fechaAutorizacion,confirmacion);

@override
String toString() {
  return 'FormatoBajaDatos(nombre: $nombre, puesto: $puesto, empresa: $empresa, fechaIngreso: $fechaIngreso, ultimoDia: $ultimoDia, fechaBaja: $fechaBaja, causa: $causa, descripcion: $descripcion, documentos: $documentos, especificar: $especificar, responsable: $responsable, fechaAutorizacion: $fechaAutorizacion, confirmacion: $confirmacion)';
}


}

/// @nodoc
abstract mixin class $FormatoBajaDatosCopyWith<$Res>  {
  factory $FormatoBajaDatosCopyWith(FormatoBajaDatos value, $Res Function(FormatoBajaDatos) _then) = _$FormatoBajaDatosCopyWithImpl;
@useResult
$Res call({
 String nombre, String puesto, String empresa,@JsonKey(name: 'fecha_ingreso')@FechaSinHoraConverter() DateTime? fechaIngreso,@JsonKey(name: 'ultimo_dia')@FechaSinHoraConverter() DateTime? ultimoDia,@JsonKey(name: 'fecha_baja')@FechaSinHoraConverter() DateTime? fechaBaja, String causa, String descripcion, List<String> documentos, String especificar, String responsable,@JsonKey(name: 'fecha_autorizacion')@FechaSinHoraConverter() DateTime? fechaAutorizacion, bool confirmacion
});




}
/// @nodoc
class _$FormatoBajaDatosCopyWithImpl<$Res>
    implements $FormatoBajaDatosCopyWith<$Res> {
  _$FormatoBajaDatosCopyWithImpl(this._self, this._then);

  final FormatoBajaDatos _self;
  final $Res Function(FormatoBajaDatos) _then;

/// Create a copy of FormatoBajaDatos
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? nombre = null,Object? puesto = null,Object? empresa = null,Object? fechaIngreso = freezed,Object? ultimoDia = freezed,Object? fechaBaja = freezed,Object? causa = null,Object? descripcion = null,Object? documentos = null,Object? especificar = null,Object? responsable = null,Object? fechaAutorizacion = freezed,Object? confirmacion = null,}) {
  return _then(FormatoBajaDatos(
nombre: null == nombre ? _self.nombre : nombre // ignore: cast_nullable_to_non_nullable
as String,puesto: null == puesto ? _self.puesto : puesto // ignore: cast_nullable_to_non_nullable
as String,empresa: null == empresa ? _self.empresa : empresa // ignore: cast_nullable_to_non_nullable
as String,fechaIngreso: freezed == fechaIngreso ? _self.fechaIngreso : fechaIngreso // ignore: cast_nullable_to_non_nullable
as DateTime?,ultimoDia: freezed == ultimoDia ? _self.ultimoDia : ultimoDia // ignore: cast_nullable_to_non_nullable
as DateTime?,fechaBaja: freezed == fechaBaja ? _self.fechaBaja : fechaBaja // ignore: cast_nullable_to_non_nullable
as DateTime?,causa: null == causa ? _self.causa : causa // ignore: cast_nullable_to_non_nullable
as String,descripcion: null == descripcion ? _self.descripcion : descripcion // ignore: cast_nullable_to_non_nullable
as String,documentos: null == documentos ? _self.documentos : documentos // ignore: cast_nullable_to_non_nullable
as List<String>,especificar: null == especificar ? _self.especificar : especificar // ignore: cast_nullable_to_non_nullable
as String,responsable: null == responsable ? _self.responsable : responsable // ignore: cast_nullable_to_non_nullable
as String,fechaAutorizacion: freezed == fechaAutorizacion ? _self.fechaAutorizacion : fechaAutorizacion // ignore: cast_nullable_to_non_nullable
as DateTime?,confirmacion: null == confirmacion ? _self.confirmacion : confirmacion // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [FormatoBajaDatos].
extension FormatoBajaDatosPatterns on FormatoBajaDatos {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _FormatoBajaDatos value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _FormatoBajaDatos() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _FormatoBajaDatos value)  $default,){
final _that = this;
switch (_that) {
case _FormatoBajaDatos():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _FormatoBajaDatos value)?  $default,){
final _that = this;
switch (_that) {
case _FormatoBajaDatos() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String nombre,  String puesto,  String empresa, @JsonKey(name: 'fecha_ingreso')@FechaSinHoraConverter()  DateTime? fechaIngreso, @JsonKey(name: 'ultimo_dia')@FechaSinHoraConverter()  DateTime? ultimoDia, @JsonKey(name: 'fecha_baja')@FechaSinHoraConverter()  DateTime? fechaBaja,  String causa,  String descripcion,  List<String> documentos,  String especificar,  String responsable, @JsonKey(name: 'fecha_autorizacion')@FechaSinHoraConverter()  DateTime? fechaAutorizacion,  bool confirmacion)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _FormatoBajaDatos() when $default != null:
return $default(_that.nombre,_that.puesto,_that.empresa,_that.fechaIngreso,_that.ultimoDia,_that.fechaBaja,_that.causa,_that.descripcion,_that.documentos,_that.especificar,_that.responsable,_that.fechaAutorizacion,_that.confirmacion);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String nombre,  String puesto,  String empresa, @JsonKey(name: 'fecha_ingreso')@FechaSinHoraConverter()  DateTime? fechaIngreso, @JsonKey(name: 'ultimo_dia')@FechaSinHoraConverter()  DateTime? ultimoDia, @JsonKey(name: 'fecha_baja')@FechaSinHoraConverter()  DateTime? fechaBaja,  String causa,  String descripcion,  List<String> documentos,  String especificar,  String responsable, @JsonKey(name: 'fecha_autorizacion')@FechaSinHoraConverter()  DateTime? fechaAutorizacion,  bool confirmacion)  $default,) {final _that = this;
switch (_that) {
case _FormatoBajaDatos():
return $default(_that.nombre,_that.puesto,_that.empresa,_that.fechaIngreso,_that.ultimoDia,_that.fechaBaja,_that.causa,_that.descripcion,_that.documentos,_that.especificar,_that.responsable,_that.fechaAutorizacion,_that.confirmacion);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String nombre,  String puesto,  String empresa, @JsonKey(name: 'fecha_ingreso')@FechaSinHoraConverter()  DateTime? fechaIngreso, @JsonKey(name: 'ultimo_dia')@FechaSinHoraConverter()  DateTime? ultimoDia, @JsonKey(name: 'fecha_baja')@FechaSinHoraConverter()  DateTime? fechaBaja,  String causa,  String descripcion,  List<String> documentos,  String especificar,  String responsable, @JsonKey(name: 'fecha_autorizacion')@FechaSinHoraConverter()  DateTime? fechaAutorizacion,  bool confirmacion)?  $default,) {final _that = this;
switch (_that) {
case _FormatoBajaDatos() when $default != null:
return $default(_that.nombre,_that.puesto,_that.empresa,_that.fechaIngreso,_that.ultimoDia,_that.fechaBaja,_that.causa,_that.descripcion,_that.documentos,_that.especificar,_that.responsable,_that.fechaAutorizacion,_that.confirmacion);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _FormatoBajaDatos implements FormatoBajaDatos {
  const _FormatoBajaDatos({this.nombre = '', this.puesto = '', this.empresa = '', @JsonKey(name: 'fecha_ingreso')@FechaSinHoraConverter() this.fechaIngreso, @JsonKey(name: 'ultimo_dia')@FechaSinHoraConverter() this.ultimoDia, @JsonKey(name: 'fecha_baja')@FechaSinHoraConverter() this.fechaBaja, this.causa = '', this.descripcion = '',  List<String> documentos = const <String>[], this.especificar = '', this.responsable = '', @JsonKey(name: 'fecha_autorizacion')@FechaSinHoraConverter() this.fechaAutorizacion, this.confirmacion = false}): _documentos = documentos;
  factory _FormatoBajaDatos.fromJson(Map<String, dynamic> json) => _$FormatoBajaDatosFromJson(json);

@override@JsonKey() final  String nombre;
@override@JsonKey() final  String puesto;
@override@JsonKey() final  String empresa;
@override@JsonKey(name: 'fecha_ingreso')@FechaSinHoraConverter() final  DateTime? fechaIngreso;
@override@JsonKey(name: 'ultimo_dia')@FechaSinHoraConverter() final  DateTime? ultimoDia;
@override@JsonKey(name: 'fecha_baja')@FechaSinHoraConverter() final  DateTime? fechaBaja;
/// Ver [causasTerminacion]; vacío si no se eligió.
@override@JsonKey() final  String causa;
@override@JsonKey() final  String descripcion;
/// Ver [documentosSoporte].
 final  List<String> _documentos;
/// Ver [documentosSoporte].
@override@JsonKey() List<String> get documentos {
  if (_documentos is EqualUnmodifiableListView) return _documentos;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_documentos);
}

@override@JsonKey() final  String especificar;
@override@JsonKey() final  String responsable;
@override@JsonKey(name: 'fecha_autorizacion')@FechaSinHoraConverter() final  DateTime? fechaAutorizacion;
/// "Confirmo que la causa, conceptos y días anteriores son los
/// definitivos autorizados para cálculo."
@override@JsonKey() final  bool confirmacion;

/// Create a copy of FormatoBajaDatos
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$FormatoBajaDatosCopyWith<_FormatoBajaDatos> get copyWith => __$FormatoBajaDatosCopyWithImpl<_FormatoBajaDatos>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$FormatoBajaDatosToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _FormatoBajaDatos&&(identical(other.nombre, nombre) || other.nombre == nombre)&&(identical(other.puesto, puesto) || other.puesto == puesto)&&(identical(other.empresa, empresa) || other.empresa == empresa)&&(identical(other.fechaIngreso, fechaIngreso) || other.fechaIngreso == fechaIngreso)&&(identical(other.ultimoDia, ultimoDia) || other.ultimoDia == ultimoDia)&&(identical(other.fechaBaja, fechaBaja) || other.fechaBaja == fechaBaja)&&(identical(other.causa, causa) || other.causa == causa)&&(identical(other.descripcion, descripcion) || other.descripcion == descripcion)&&const DeepCollectionEquality().equals(other._documentos, _documentos)&&(identical(other.especificar, especificar) || other.especificar == especificar)&&(identical(other.responsable, responsable) || other.responsable == responsable)&&(identical(other.fechaAutorizacion, fechaAutorizacion) || other.fechaAutorizacion == fechaAutorizacion)&&(identical(other.confirmacion, confirmacion) || other.confirmacion == confirmacion));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,nombre,puesto,empresa,fechaIngreso,ultimoDia,fechaBaja,causa,descripcion,const DeepCollectionEquality().hash(_documentos),especificar,responsable,fechaAutorizacion,confirmacion);

@override
String toString() {
  return 'FormatoBajaDatos(nombre: $nombre, puesto: $puesto, empresa: $empresa, fechaIngreso: $fechaIngreso, ultimoDia: $ultimoDia, fechaBaja: $fechaBaja, causa: $causa, descripcion: $descripcion, documentos: $documentos, especificar: $especificar, responsable: $responsable, fechaAutorizacion: $fechaAutorizacion, confirmacion: $confirmacion)';
}


}

/// @nodoc
abstract mixin class _$FormatoBajaDatosCopyWith<$Res> implements $FormatoBajaDatosCopyWith<$Res> {
  factory _$FormatoBajaDatosCopyWith(_FormatoBajaDatos value, $Res Function(_FormatoBajaDatos) _then) = __$FormatoBajaDatosCopyWithImpl;
@override @useResult
$Res call({
 String nombre, String puesto, String empresa,@JsonKey(name: 'fecha_ingreso')@FechaSinHoraConverter() DateTime? fechaIngreso,@JsonKey(name: 'ultimo_dia')@FechaSinHoraConverter() DateTime? ultimoDia,@JsonKey(name: 'fecha_baja')@FechaSinHoraConverter() DateTime? fechaBaja, String causa, String descripcion, List<String> documentos, String especificar, String responsable,@JsonKey(name: 'fecha_autorizacion')@FechaSinHoraConverter() DateTime? fechaAutorizacion, bool confirmacion
});




}
/// @nodoc
class __$FormatoBajaDatosCopyWithImpl<$Res>
    implements _$FormatoBajaDatosCopyWith<$Res> {
  __$FormatoBajaDatosCopyWithImpl(this._self, this._then);

  final _FormatoBajaDatos _self;
  final $Res Function(_FormatoBajaDatos) _then;

/// Create a copy of FormatoBajaDatos
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? nombre = null,Object? puesto = null,Object? empresa = null,Object? fechaIngreso = freezed,Object? ultimoDia = freezed,Object? fechaBaja = freezed,Object? causa = null,Object? descripcion = null,Object? documentos = null,Object? especificar = null,Object? responsable = null,Object? fechaAutorizacion = freezed,Object? confirmacion = null,}) {
  return _then(_FormatoBajaDatos(
nombre: null == nombre ? _self.nombre : nombre // ignore: cast_nullable_to_non_nullable
as String,puesto: null == puesto ? _self.puesto : puesto // ignore: cast_nullable_to_non_nullable
as String,empresa: null == empresa ? _self.empresa : empresa // ignore: cast_nullable_to_non_nullable
as String,fechaIngreso: freezed == fechaIngreso ? _self.fechaIngreso : fechaIngreso // ignore: cast_nullable_to_non_nullable
as DateTime?,ultimoDia: freezed == ultimoDia ? _self.ultimoDia : ultimoDia // ignore: cast_nullable_to_non_nullable
as DateTime?,fechaBaja: freezed == fechaBaja ? _self.fechaBaja : fechaBaja // ignore: cast_nullable_to_non_nullable
as DateTime?,causa: null == causa ? _self.causa : causa // ignore: cast_nullable_to_non_nullable
as String,descripcion: null == descripcion ? _self.descripcion : descripcion // ignore: cast_nullable_to_non_nullable
as String,documentos: null == documentos ? _self._documentos : documentos // ignore: cast_nullable_to_non_nullable
as List<String>,especificar: null == especificar ? _self.especificar : especificar // ignore: cast_nullable_to_non_nullable
as String,responsable: null == responsable ? _self.responsable : responsable // ignore: cast_nullable_to_non_nullable
as String,fechaAutorizacion: freezed == fechaAutorizacion ? _self.fechaAutorizacion : fechaAutorizacion // ignore: cast_nullable_to_non_nullable
as DateTime?,confirmacion: null == confirmacion ? _self.confirmacion : confirmacion // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}


/// @nodoc
mixin _$FormatoBaja {

/// 'pendiente' (RH no lo envía), 'con_abogadas' (falta que suban el punto
/// 3), 'con_contadores' (ya lo subieron y se pidió el finiquito) o
/// 'finiquito_recibido' (los contadores lo subieron y se mandó a las
/// abogadas).
 String get estado; FormatoBajaDatos get datos;/// Campos obligatorios que faltan para poder enviarlo.
 List<String> get faltantes;@JsonKey(name: 'motivo_jefe') String get motivoJefe;@JsonKey(name: 'enviado_en') DateTime? get enviadoEn;/// El que se mandó a las abogadas (punto 3 en blanco).
@JsonKey(name: 'formato_url') String? get formatoUrl;/// El que subieron las abogadas con el punto 3 lleno.
@JsonKey(name: 'formato_lleno_url') String? get formatoLlenoUrl;/// El finiquito que subieron los contadores (PDF o Excel).
@JsonKey(name: 'finiquito_url') String? get finiquitoUrl;@JsonKey(name: 'finiquito_enviado_en') DateTime? get finiquitoEnviadoEn;/// Es una no renovación (el jefe no renovó). Si no (renuncia, mutuo
/// acuerdo... desde la sección Bajas), se muestra [motivoBaja]. Un
/// backend viejo no lo manda: antes solo existía la no renovación.
@JsonKey(name: 'no_renovado') bool get noRenovado;/// El que capturó RH al pasarlo a proceso de finiquito.
@JsonKey(name: 'motivo_baja') String get motivoBaja;/// La carta de renuncia ya subida (va adjunta en el aviso a las abogadas).
@JsonKey(name: 'carta_renuncia_url') String? get cartaRenunciaUrl;
/// Create a copy of FormatoBaja
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$FormatoBajaCopyWith<FormatoBaja> get copyWith => _$FormatoBajaCopyWithImpl<FormatoBaja>(this as FormatoBaja, _$identity);

  /// Serializes this FormatoBaja to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is FormatoBaja&&(identical(other.estado, estado) || other.estado == estado)&&(identical(other.datos, datos) || other.datos == datos)&&const DeepCollectionEquality().equals(other.faltantes, faltantes)&&(identical(other.motivoJefe, motivoJefe) || other.motivoJefe == motivoJefe)&&(identical(other.enviadoEn, enviadoEn) || other.enviadoEn == enviadoEn)&&(identical(other.formatoUrl, formatoUrl) || other.formatoUrl == formatoUrl)&&(identical(other.formatoLlenoUrl, formatoLlenoUrl) || other.formatoLlenoUrl == formatoLlenoUrl)&&(identical(other.finiquitoUrl, finiquitoUrl) || other.finiquitoUrl == finiquitoUrl)&&(identical(other.finiquitoEnviadoEn, finiquitoEnviadoEn) || other.finiquitoEnviadoEn == finiquitoEnviadoEn)&&(identical(other.noRenovado, noRenovado) || other.noRenovado == noRenovado)&&(identical(other.motivoBaja, motivoBaja) || other.motivoBaja == motivoBaja)&&(identical(other.cartaRenunciaUrl, cartaRenunciaUrl) || other.cartaRenunciaUrl == cartaRenunciaUrl));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,estado,datos,const DeepCollectionEquality().hash(faltantes),motivoJefe,enviadoEn,formatoUrl,formatoLlenoUrl,finiquitoUrl,finiquitoEnviadoEn,noRenovado,motivoBaja,cartaRenunciaUrl);

@override
String toString() {
  return 'FormatoBaja(estado: $estado, datos: $datos, faltantes: $faltantes, motivoJefe: $motivoJefe, enviadoEn: $enviadoEn, formatoUrl: $formatoUrl, formatoLlenoUrl: $formatoLlenoUrl, finiquitoUrl: $finiquitoUrl, finiquitoEnviadoEn: $finiquitoEnviadoEn, noRenovado: $noRenovado, motivoBaja: $motivoBaja, cartaRenunciaUrl: $cartaRenunciaUrl)';
}


}

/// @nodoc
abstract mixin class $FormatoBajaCopyWith<$Res>  {
  factory $FormatoBajaCopyWith(FormatoBaja value, $Res Function(FormatoBaja) _then) = _$FormatoBajaCopyWithImpl;
@useResult
$Res call({
 String estado, FormatoBajaDatos datos, List<String> faltantes,@JsonKey(name: 'motivo_jefe') String motivoJefe,@JsonKey(name: 'enviado_en') DateTime? enviadoEn,@JsonKey(name: 'formato_url') String? formatoUrl,@JsonKey(name: 'formato_lleno_url') String? formatoLlenoUrl,@JsonKey(name: 'finiquito_url') String? finiquitoUrl,@JsonKey(name: 'finiquito_enviado_en') DateTime? finiquitoEnviadoEn,@JsonKey(name: 'no_renovado') bool noRenovado,@JsonKey(name: 'motivo_baja') String motivoBaja,@JsonKey(name: 'carta_renuncia_url') String? cartaRenunciaUrl
});


$FormatoBajaDatosCopyWith<$Res> get datos;

}
/// @nodoc
class _$FormatoBajaCopyWithImpl<$Res>
    implements $FormatoBajaCopyWith<$Res> {
  _$FormatoBajaCopyWithImpl(this._self, this._then);

  final FormatoBaja _self;
  final $Res Function(FormatoBaja) _then;

/// Create a copy of FormatoBaja
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? estado = null,Object? datos = null,Object? faltantes = null,Object? motivoJefe = null,Object? enviadoEn = freezed,Object? formatoUrl = freezed,Object? formatoLlenoUrl = freezed,Object? finiquitoUrl = freezed,Object? finiquitoEnviadoEn = freezed,Object? noRenovado = null,Object? motivoBaja = null,Object? cartaRenunciaUrl = freezed,}) {
  return _then(FormatoBaja(
estado: null == estado ? _self.estado : estado // ignore: cast_nullable_to_non_nullable
as String,datos: null == datos ? _self.datos : datos // ignore: cast_nullable_to_non_nullable
as FormatoBajaDatos,faltantes: null == faltantes ? _self.faltantes : faltantes // ignore: cast_nullable_to_non_nullable
as List<String>,motivoJefe: null == motivoJefe ? _self.motivoJefe : motivoJefe // ignore: cast_nullable_to_non_nullable
as String,enviadoEn: freezed == enviadoEn ? _self.enviadoEn : enviadoEn // ignore: cast_nullable_to_non_nullable
as DateTime?,formatoUrl: freezed == formatoUrl ? _self.formatoUrl : formatoUrl // ignore: cast_nullable_to_non_nullable
as String?,formatoLlenoUrl: freezed == formatoLlenoUrl ? _self.formatoLlenoUrl : formatoLlenoUrl // ignore: cast_nullable_to_non_nullable
as String?,finiquitoUrl: freezed == finiquitoUrl ? _self.finiquitoUrl : finiquitoUrl // ignore: cast_nullable_to_non_nullable
as String?,finiquitoEnviadoEn: freezed == finiquitoEnviadoEn ? _self.finiquitoEnviadoEn : finiquitoEnviadoEn // ignore: cast_nullable_to_non_nullable
as DateTime?,noRenovado: null == noRenovado ? _self.noRenovado : noRenovado // ignore: cast_nullable_to_non_nullable
as bool,motivoBaja: null == motivoBaja ? _self.motivoBaja : motivoBaja // ignore: cast_nullable_to_non_nullable
as String,cartaRenunciaUrl: freezed == cartaRenunciaUrl ? _self.cartaRenunciaUrl : cartaRenunciaUrl // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}
/// Create a copy of FormatoBaja
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$FormatoBajaDatosCopyWith<$Res> get datos {
  
  return $FormatoBajaDatosCopyWith<$Res>(_self.datos, (value) {
    return _then(_self.copyWith(datos: value));
  });
}
}


/// Adds pattern-matching-related methods to [FormatoBaja].
extension FormatoBajaPatterns on FormatoBaja {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _FormatoBaja value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _FormatoBaja() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _FormatoBaja value)  $default,){
final _that = this;
switch (_that) {
case _FormatoBaja():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _FormatoBaja value)?  $default,){
final _that = this;
switch (_that) {
case _FormatoBaja() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String estado,  FormatoBajaDatos datos,  List<String> faltantes, @JsonKey(name: 'motivo_jefe')  String motivoJefe, @JsonKey(name: 'enviado_en')  DateTime? enviadoEn, @JsonKey(name: 'formato_url')  String? formatoUrl, @JsonKey(name: 'formato_lleno_url')  String? formatoLlenoUrl, @JsonKey(name: 'finiquito_url')  String? finiquitoUrl, @JsonKey(name: 'finiquito_enviado_en')  DateTime? finiquitoEnviadoEn, @JsonKey(name: 'no_renovado')  bool noRenovado, @JsonKey(name: 'motivo_baja')  String motivoBaja, @JsonKey(name: 'carta_renuncia_url')  String? cartaRenunciaUrl)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _FormatoBaja() when $default != null:
return $default(_that.estado,_that.datos,_that.faltantes,_that.motivoJefe,_that.enviadoEn,_that.formatoUrl,_that.formatoLlenoUrl,_that.finiquitoUrl,_that.finiquitoEnviadoEn,_that.noRenovado,_that.motivoBaja,_that.cartaRenunciaUrl);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String estado,  FormatoBajaDatos datos,  List<String> faltantes, @JsonKey(name: 'motivo_jefe')  String motivoJefe, @JsonKey(name: 'enviado_en')  DateTime? enviadoEn, @JsonKey(name: 'formato_url')  String? formatoUrl, @JsonKey(name: 'formato_lleno_url')  String? formatoLlenoUrl, @JsonKey(name: 'finiquito_url')  String? finiquitoUrl, @JsonKey(name: 'finiquito_enviado_en')  DateTime? finiquitoEnviadoEn, @JsonKey(name: 'no_renovado')  bool noRenovado, @JsonKey(name: 'motivo_baja')  String motivoBaja, @JsonKey(name: 'carta_renuncia_url')  String? cartaRenunciaUrl)  $default,) {final _that = this;
switch (_that) {
case _FormatoBaja():
return $default(_that.estado,_that.datos,_that.faltantes,_that.motivoJefe,_that.enviadoEn,_that.formatoUrl,_that.formatoLlenoUrl,_that.finiquitoUrl,_that.finiquitoEnviadoEn,_that.noRenovado,_that.motivoBaja,_that.cartaRenunciaUrl);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String estado,  FormatoBajaDatos datos,  List<String> faltantes, @JsonKey(name: 'motivo_jefe')  String motivoJefe, @JsonKey(name: 'enviado_en')  DateTime? enviadoEn, @JsonKey(name: 'formato_url')  String? formatoUrl, @JsonKey(name: 'formato_lleno_url')  String? formatoLlenoUrl, @JsonKey(name: 'finiquito_url')  String? finiquitoUrl, @JsonKey(name: 'finiquito_enviado_en')  DateTime? finiquitoEnviadoEn, @JsonKey(name: 'no_renovado')  bool noRenovado, @JsonKey(name: 'motivo_baja')  String motivoBaja, @JsonKey(name: 'carta_renuncia_url')  String? cartaRenunciaUrl)?  $default,) {final _that = this;
switch (_that) {
case _FormatoBaja() when $default != null:
return $default(_that.estado,_that.datos,_that.faltantes,_that.motivoJefe,_that.enviadoEn,_that.formatoUrl,_that.formatoLlenoUrl,_that.finiquitoUrl,_that.finiquitoEnviadoEn,_that.noRenovado,_that.motivoBaja,_that.cartaRenunciaUrl);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _FormatoBaja implements FormatoBaja {
  const _FormatoBaja({required this.estado, required this.datos,  List<String> faltantes = const <String>[], @JsonKey(name: 'motivo_jefe') this.motivoJefe = '', @JsonKey(name: 'enviado_en') this.enviadoEn, @JsonKey(name: 'formato_url') this.formatoUrl, @JsonKey(name: 'formato_lleno_url') this.formatoLlenoUrl, @JsonKey(name: 'finiquito_url') this.finiquitoUrl, @JsonKey(name: 'finiquito_enviado_en') this.finiquitoEnviadoEn, @JsonKey(name: 'no_renovado') this.noRenovado = true, @JsonKey(name: 'motivo_baja') this.motivoBaja = '', @JsonKey(name: 'carta_renuncia_url') this.cartaRenunciaUrl}): _faltantes = faltantes;
  factory _FormatoBaja.fromJson(Map<String, dynamic> json) => _$FormatoBajaFromJson(json);

/// 'pendiente' (RH no lo envía), 'con_abogadas' (falta que suban el punto
/// 3), 'con_contadores' (ya lo subieron y se pidió el finiquito) o
/// 'finiquito_recibido' (los contadores lo subieron y se mandó a las
/// abogadas).
@override final  String estado;
@override final  FormatoBajaDatos datos;
/// Campos obligatorios que faltan para poder enviarlo.
 final  List<String> _faltantes;
/// Campos obligatorios que faltan para poder enviarlo.
@override@JsonKey() List<String> get faltantes {
  if (_faltantes is EqualUnmodifiableListView) return _faltantes;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_faltantes);
}

@override@JsonKey(name: 'motivo_jefe') final  String motivoJefe;
@override@JsonKey(name: 'enviado_en') final  DateTime? enviadoEn;
/// El que se mandó a las abogadas (punto 3 en blanco).
@override@JsonKey(name: 'formato_url') final  String? formatoUrl;
/// El que subieron las abogadas con el punto 3 lleno.
@override@JsonKey(name: 'formato_lleno_url') final  String? formatoLlenoUrl;
/// El finiquito que subieron los contadores (PDF o Excel).
@override@JsonKey(name: 'finiquito_url') final  String? finiquitoUrl;
@override@JsonKey(name: 'finiquito_enviado_en') final  DateTime? finiquitoEnviadoEn;
/// Es una no renovación (el jefe no renovó). Si no (renuncia, mutuo
/// acuerdo... desde la sección Bajas), se muestra [motivoBaja]. Un
/// backend viejo no lo manda: antes solo existía la no renovación.
@override@JsonKey(name: 'no_renovado') final  bool noRenovado;
/// El que capturó RH al pasarlo a proceso de finiquito.
@override@JsonKey(name: 'motivo_baja') final  String motivoBaja;
/// La carta de renuncia ya subida (va adjunta en el aviso a las abogadas).
@override@JsonKey(name: 'carta_renuncia_url') final  String? cartaRenunciaUrl;

/// Create a copy of FormatoBaja
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$FormatoBajaCopyWith<_FormatoBaja> get copyWith => __$FormatoBajaCopyWithImpl<_FormatoBaja>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$FormatoBajaToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _FormatoBaja&&(identical(other.estado, estado) || other.estado == estado)&&(identical(other.datos, datos) || other.datos == datos)&&const DeepCollectionEquality().equals(other._faltantes, _faltantes)&&(identical(other.motivoJefe, motivoJefe) || other.motivoJefe == motivoJefe)&&(identical(other.enviadoEn, enviadoEn) || other.enviadoEn == enviadoEn)&&(identical(other.formatoUrl, formatoUrl) || other.formatoUrl == formatoUrl)&&(identical(other.formatoLlenoUrl, formatoLlenoUrl) || other.formatoLlenoUrl == formatoLlenoUrl)&&(identical(other.finiquitoUrl, finiquitoUrl) || other.finiquitoUrl == finiquitoUrl)&&(identical(other.finiquitoEnviadoEn, finiquitoEnviadoEn) || other.finiquitoEnviadoEn == finiquitoEnviadoEn)&&(identical(other.noRenovado, noRenovado) || other.noRenovado == noRenovado)&&(identical(other.motivoBaja, motivoBaja) || other.motivoBaja == motivoBaja)&&(identical(other.cartaRenunciaUrl, cartaRenunciaUrl) || other.cartaRenunciaUrl == cartaRenunciaUrl));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,estado,datos,const DeepCollectionEquality().hash(_faltantes),motivoJefe,enviadoEn,formatoUrl,formatoLlenoUrl,finiquitoUrl,finiquitoEnviadoEn,noRenovado,motivoBaja,cartaRenunciaUrl);

@override
String toString() {
  return 'FormatoBaja(estado: $estado, datos: $datos, faltantes: $faltantes, motivoJefe: $motivoJefe, enviadoEn: $enviadoEn, formatoUrl: $formatoUrl, formatoLlenoUrl: $formatoLlenoUrl, finiquitoUrl: $finiquitoUrl, finiquitoEnviadoEn: $finiquitoEnviadoEn, noRenovado: $noRenovado, motivoBaja: $motivoBaja, cartaRenunciaUrl: $cartaRenunciaUrl)';
}


}

/// @nodoc
abstract mixin class _$FormatoBajaCopyWith<$Res> implements $FormatoBajaCopyWith<$Res> {
  factory _$FormatoBajaCopyWith(_FormatoBaja value, $Res Function(_FormatoBaja) _then) = __$FormatoBajaCopyWithImpl;
@override @useResult
$Res call({
 String estado, FormatoBajaDatos datos, List<String> faltantes,@JsonKey(name: 'motivo_jefe') String motivoJefe,@JsonKey(name: 'enviado_en') DateTime? enviadoEn,@JsonKey(name: 'formato_url') String? formatoUrl,@JsonKey(name: 'formato_lleno_url') String? formatoLlenoUrl,@JsonKey(name: 'finiquito_url') String? finiquitoUrl,@JsonKey(name: 'finiquito_enviado_en') DateTime? finiquitoEnviadoEn,@JsonKey(name: 'no_renovado') bool noRenovado,@JsonKey(name: 'motivo_baja') String motivoBaja,@JsonKey(name: 'carta_renuncia_url') String? cartaRenunciaUrl
});


@override $FormatoBajaDatosCopyWith<$Res> get datos;

}
/// @nodoc
class __$FormatoBajaCopyWithImpl<$Res>
    implements _$FormatoBajaCopyWith<$Res> {
  __$FormatoBajaCopyWithImpl(this._self, this._then);

  final _FormatoBaja _self;
  final $Res Function(_FormatoBaja) _then;

/// Create a copy of FormatoBaja
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? estado = null,Object? datos = null,Object? faltantes = null,Object? motivoJefe = null,Object? enviadoEn = freezed,Object? formatoUrl = freezed,Object? formatoLlenoUrl = freezed,Object? finiquitoUrl = freezed,Object? finiquitoEnviadoEn = freezed,Object? noRenovado = null,Object? motivoBaja = null,Object? cartaRenunciaUrl = freezed,}) {
  return _then(_FormatoBaja(
estado: null == estado ? _self.estado : estado // ignore: cast_nullable_to_non_nullable
as String,datos: null == datos ? _self.datos : datos // ignore: cast_nullable_to_non_nullable
as FormatoBajaDatos,faltantes: null == faltantes ? _self._faltantes : faltantes // ignore: cast_nullable_to_non_nullable
as List<String>,motivoJefe: null == motivoJefe ? _self.motivoJefe : motivoJefe // ignore: cast_nullable_to_non_nullable
as String,enviadoEn: freezed == enviadoEn ? _self.enviadoEn : enviadoEn // ignore: cast_nullable_to_non_nullable
as DateTime?,formatoUrl: freezed == formatoUrl ? _self.formatoUrl : formatoUrl // ignore: cast_nullable_to_non_nullable
as String?,formatoLlenoUrl: freezed == formatoLlenoUrl ? _self.formatoLlenoUrl : formatoLlenoUrl // ignore: cast_nullable_to_non_nullable
as String?,finiquitoUrl: freezed == finiquitoUrl ? _self.finiquitoUrl : finiquitoUrl // ignore: cast_nullable_to_non_nullable
as String?,finiquitoEnviadoEn: freezed == finiquitoEnviadoEn ? _self.finiquitoEnviadoEn : finiquitoEnviadoEn // ignore: cast_nullable_to_non_nullable
as DateTime?,noRenovado: null == noRenovado ? _self.noRenovado : noRenovado // ignore: cast_nullable_to_non_nullable
as bool,motivoBaja: null == motivoBaja ? _self.motivoBaja : motivoBaja // ignore: cast_nullable_to_non_nullable
as String,cartaRenunciaUrl: freezed == cartaRenunciaUrl ? _self.cartaRenunciaUrl : cartaRenunciaUrl // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

/// Create a copy of FormatoBaja
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$FormatoBajaDatosCopyWith<$Res> get datos {
  
  return $FormatoBajaDatosCopyWith<$Res>(_self.datos, (value) {
    return _then(_self.copyWith(datos: value));
  });
}
}

// dart format on
