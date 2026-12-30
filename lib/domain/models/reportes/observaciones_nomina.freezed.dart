// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'observaciones_nomina.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$ObservacionesNomina {

 DateTime get semana; DateTime? get fin; String get texto; List<BajaDeLaSemana> get bajas; bool get enviado; DateTime? get enviadoEn; String? get editadoPor; DateTime? get actualizadoEn; DateTime? get seEnvia; List<DocumentoObservaciones> get documentos;
/// Create a copy of ObservacionesNomina
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ObservacionesNominaCopyWith<ObservacionesNomina> get copyWith => _$ObservacionesNominaCopyWithImpl<ObservacionesNomina>(this as ObservacionesNomina, _$identity);

  /// Serializes this ObservacionesNomina to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ObservacionesNomina&&(identical(other.semana, semana) || other.semana == semana)&&(identical(other.fin, fin) || other.fin == fin)&&(identical(other.texto, texto) || other.texto == texto)&&const DeepCollectionEquality().equals(other.bajas, bajas)&&(identical(other.enviado, enviado) || other.enviado == enviado)&&(identical(other.enviadoEn, enviadoEn) || other.enviadoEn == enviadoEn)&&(identical(other.editadoPor, editadoPor) || other.editadoPor == editadoPor)&&(identical(other.actualizadoEn, actualizadoEn) || other.actualizadoEn == actualizadoEn)&&(identical(other.seEnvia, seEnvia) || other.seEnvia == seEnvia)&&const DeepCollectionEquality().equals(other.documentos, documentos));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,semana,fin,texto,const DeepCollectionEquality().hash(bajas),enviado,enviadoEn,editadoPor,actualizadoEn,seEnvia,const DeepCollectionEquality().hash(documentos));

@override
String toString() {
  return 'ObservacionesNomina(semana: $semana, fin: $fin, texto: $texto, bajas: $bajas, enviado: $enviado, enviadoEn: $enviadoEn, editadoPor: $editadoPor, actualizadoEn: $actualizadoEn, seEnvia: $seEnvia, documentos: $documentos)';
}


}

/// @nodoc
abstract mixin class $ObservacionesNominaCopyWith<$Res>  {
  factory $ObservacionesNominaCopyWith(ObservacionesNomina value, $Res Function(ObservacionesNomina) _then) = _$ObservacionesNominaCopyWithImpl;
@useResult
$Res call({
 DateTime semana, DateTime? fin, String texto, List<BajaDeLaSemana> bajas, bool enviado, DateTime? enviadoEn, String? editadoPor, DateTime? actualizadoEn, DateTime? seEnvia, List<DocumentoObservaciones> documentos
});




}
/// @nodoc
class _$ObservacionesNominaCopyWithImpl<$Res>
    implements $ObservacionesNominaCopyWith<$Res> {
  _$ObservacionesNominaCopyWithImpl(this._self, this._then);

  final ObservacionesNomina _self;
  final $Res Function(ObservacionesNomina) _then;

/// Create a copy of ObservacionesNomina
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? semana = null,Object? fin = freezed,Object? texto = null,Object? bajas = null,Object? enviado = null,Object? enviadoEn = freezed,Object? editadoPor = freezed,Object? actualizadoEn = freezed,Object? seEnvia = freezed,Object? documentos = null,}) {
  return _then(ObservacionesNomina(
semana: null == semana ? _self.semana : semana // ignore: cast_nullable_to_non_nullable
as DateTime,fin: freezed == fin ? _self.fin : fin // ignore: cast_nullable_to_non_nullable
as DateTime?,texto: null == texto ? _self.texto : texto // ignore: cast_nullable_to_non_nullable
as String,bajas: null == bajas ? _self.bajas : bajas // ignore: cast_nullable_to_non_nullable
as List<BajaDeLaSemana>,enviado: null == enviado ? _self.enviado : enviado // ignore: cast_nullable_to_non_nullable
as bool,enviadoEn: freezed == enviadoEn ? _self.enviadoEn : enviadoEn // ignore: cast_nullable_to_non_nullable
as DateTime?,editadoPor: freezed == editadoPor ? _self.editadoPor : editadoPor // ignore: cast_nullable_to_non_nullable
as String?,actualizadoEn: freezed == actualizadoEn ? _self.actualizadoEn : actualizadoEn // ignore: cast_nullable_to_non_nullable
as DateTime?,seEnvia: freezed == seEnvia ? _self.seEnvia : seEnvia // ignore: cast_nullable_to_non_nullable
as DateTime?,documentos: null == documentos ? _self.documentos : documentos // ignore: cast_nullable_to_non_nullable
as List<DocumentoObservaciones>,
  ));
}

}


/// Adds pattern-matching-related methods to [ObservacionesNomina].
extension ObservacionesNominaPatterns on ObservacionesNomina {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ObservacionesNomina value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ObservacionesNomina() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ObservacionesNomina value)  $default,){
final _that = this;
switch (_that) {
case _ObservacionesNomina():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ObservacionesNomina value)?  $default,){
final _that = this;
switch (_that) {
case _ObservacionesNomina() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( DateTime semana,  DateTime? fin,  String texto,  List<BajaDeLaSemana> bajas,  bool enviado,  DateTime? enviadoEn,  String? editadoPor,  DateTime? actualizadoEn,  DateTime? seEnvia,  List<DocumentoObservaciones> documentos)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ObservacionesNomina() when $default != null:
return $default(_that.semana,_that.fin,_that.texto,_that.bajas,_that.enviado,_that.enviadoEn,_that.editadoPor,_that.actualizadoEn,_that.seEnvia,_that.documentos);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( DateTime semana,  DateTime? fin,  String texto,  List<BajaDeLaSemana> bajas,  bool enviado,  DateTime? enviadoEn,  String? editadoPor,  DateTime? actualizadoEn,  DateTime? seEnvia,  List<DocumentoObservaciones> documentos)  $default,) {final _that = this;
switch (_that) {
case _ObservacionesNomina():
return $default(_that.semana,_that.fin,_that.texto,_that.bajas,_that.enviado,_that.enviadoEn,_that.editadoPor,_that.actualizadoEn,_that.seEnvia,_that.documentos);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( DateTime semana,  DateTime? fin,  String texto,  List<BajaDeLaSemana> bajas,  bool enviado,  DateTime? enviadoEn,  String? editadoPor,  DateTime? actualizadoEn,  DateTime? seEnvia,  List<DocumentoObservaciones> documentos)?  $default,) {final _that = this;
switch (_that) {
case _ObservacionesNomina() when $default != null:
return $default(_that.semana,_that.fin,_that.texto,_that.bajas,_that.enviado,_that.enviadoEn,_that.editadoPor,_that.actualizadoEn,_that.seEnvia,_that.documentos);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ObservacionesNomina implements ObservacionesNomina {
  const _ObservacionesNomina({required this.semana, this.fin, this.texto = '',  List<BajaDeLaSemana> bajas = const [], this.enviado = false, this.enviadoEn, this.editadoPor, this.actualizadoEn, this.seEnvia,  List<DocumentoObservaciones> documentos = const []}): _bajas = bajas,_documentos = documentos;
  factory _ObservacionesNomina.fromJson(Map<String, dynamic> json) => _$ObservacionesNominaFromJson(json);

@override final  DateTime semana;
@override final  DateTime? fin;
@override@JsonKey() final  String texto;
 final  List<BajaDeLaSemana> _bajas;
@override@JsonKey() List<BajaDeLaSemana> get bajas {
  if (_bajas is EqualUnmodifiableListView) return _bajas;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_bajas);
}

@override@JsonKey() final  bool enviado;
@override final  DateTime? enviadoEn;
@override final  String? editadoPor;
@override final  DateTime? actualizadoEn;
@override final  DateTime? seEnvia;
 final  List<DocumentoObservaciones> _documentos;
@override@JsonKey() List<DocumentoObservaciones> get documentos {
  if (_documentos is EqualUnmodifiableListView) return _documentos;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_documentos);
}


/// Create a copy of ObservacionesNomina
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ObservacionesNominaCopyWith<_ObservacionesNomina> get copyWith => __$ObservacionesNominaCopyWithImpl<_ObservacionesNomina>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ObservacionesNominaToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _ObservacionesNomina&&(identical(other.semana, semana) || other.semana == semana)&&(identical(other.fin, fin) || other.fin == fin)&&(identical(other.texto, texto) || other.texto == texto)&&const DeepCollectionEquality().equals(other._bajas, _bajas)&&(identical(other.enviado, enviado) || other.enviado == enviado)&&(identical(other.enviadoEn, enviadoEn) || other.enviadoEn == enviadoEn)&&(identical(other.editadoPor, editadoPor) || other.editadoPor == editadoPor)&&(identical(other.actualizadoEn, actualizadoEn) || other.actualizadoEn == actualizadoEn)&&(identical(other.seEnvia, seEnvia) || other.seEnvia == seEnvia)&&const DeepCollectionEquality().equals(other._documentos, _documentos));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,semana,fin,texto,const DeepCollectionEquality().hash(_bajas),enviado,enviadoEn,editadoPor,actualizadoEn,seEnvia,const DeepCollectionEquality().hash(_documentos));

@override
String toString() {
  return 'ObservacionesNomina(semana: $semana, fin: $fin, texto: $texto, bajas: $bajas, enviado: $enviado, enviadoEn: $enviadoEn, editadoPor: $editadoPor, actualizadoEn: $actualizadoEn, seEnvia: $seEnvia, documentos: $documentos)';
}


}

/// @nodoc
abstract mixin class _$ObservacionesNominaCopyWith<$Res> implements $ObservacionesNominaCopyWith<$Res> {
  factory _$ObservacionesNominaCopyWith(_ObservacionesNomina value, $Res Function(_ObservacionesNomina) _then) = __$ObservacionesNominaCopyWithImpl;
@override @useResult
$Res call({
 DateTime semana, DateTime? fin, String texto, List<BajaDeLaSemana> bajas, bool enviado, DateTime? enviadoEn, String? editadoPor, DateTime? actualizadoEn, DateTime? seEnvia, List<DocumentoObservaciones> documentos
});




}
/// @nodoc
class __$ObservacionesNominaCopyWithImpl<$Res>
    implements _$ObservacionesNominaCopyWith<$Res> {
  __$ObservacionesNominaCopyWithImpl(this._self, this._then);

  final _ObservacionesNomina _self;
  final $Res Function(_ObservacionesNomina) _then;

/// Create a copy of ObservacionesNomina
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? semana = null,Object? fin = freezed,Object? texto = null,Object? bajas = null,Object? enviado = null,Object? enviadoEn = freezed,Object? editadoPor = freezed,Object? actualizadoEn = freezed,Object? seEnvia = freezed,Object? documentos = null,}) {
  return _then(_ObservacionesNomina(
semana: null == semana ? _self.semana : semana // ignore: cast_nullable_to_non_nullable
as DateTime,fin: freezed == fin ? _self.fin : fin // ignore: cast_nullable_to_non_nullable
as DateTime?,texto: null == texto ? _self.texto : texto // ignore: cast_nullable_to_non_nullable
as String,bajas: null == bajas ? _self._bajas : bajas // ignore: cast_nullable_to_non_nullable
as List<BajaDeLaSemana>,enviado: null == enviado ? _self.enviado : enviado // ignore: cast_nullable_to_non_nullable
as bool,enviadoEn: freezed == enviadoEn ? _self.enviadoEn : enviadoEn // ignore: cast_nullable_to_non_nullable
as DateTime?,editadoPor: freezed == editadoPor ? _self.editadoPor : editadoPor // ignore: cast_nullable_to_non_nullable
as String?,actualizadoEn: freezed == actualizadoEn ? _self.actualizadoEn : actualizadoEn // ignore: cast_nullable_to_non_nullable
as DateTime?,seEnvia: freezed == seEnvia ? _self.seEnvia : seEnvia // ignore: cast_nullable_to_non_nullable
as DateTime?,documentos: null == documentos ? _self._documentos : documentos // ignore: cast_nullable_to_non_nullable
as List<DocumentoObservaciones>,
  ));
}


}


/// @nodoc
mixin _$BajaDeLaSemana {

 String get nombre; String get motivo;
/// Create a copy of BajaDeLaSemana
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$BajaDeLaSemanaCopyWith<BajaDeLaSemana> get copyWith => _$BajaDeLaSemanaCopyWithImpl<BajaDeLaSemana>(this as BajaDeLaSemana, _$identity);

  /// Serializes this BajaDeLaSemana to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is BajaDeLaSemana&&(identical(other.nombre, nombre) || other.nombre == nombre)&&(identical(other.motivo, motivo) || other.motivo == motivo));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,nombre,motivo);

@override
String toString() {
  return 'BajaDeLaSemana(nombre: $nombre, motivo: $motivo)';
}


}

/// @nodoc
abstract mixin class $BajaDeLaSemanaCopyWith<$Res>  {
  factory $BajaDeLaSemanaCopyWith(BajaDeLaSemana value, $Res Function(BajaDeLaSemana) _then) = _$BajaDeLaSemanaCopyWithImpl;
@useResult
$Res call({
 String nombre, String motivo
});




}
/// @nodoc
class _$BajaDeLaSemanaCopyWithImpl<$Res>
    implements $BajaDeLaSemanaCopyWith<$Res> {
  _$BajaDeLaSemanaCopyWithImpl(this._self, this._then);

  final BajaDeLaSemana _self;
  final $Res Function(BajaDeLaSemana) _then;

/// Create a copy of BajaDeLaSemana
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? nombre = null,Object? motivo = null,}) {
  return _then(BajaDeLaSemana(
nombre: null == nombre ? _self.nombre : nombre // ignore: cast_nullable_to_non_nullable
as String,motivo: null == motivo ? _self.motivo : motivo // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [BajaDeLaSemana].
extension BajaDeLaSemanaPatterns on BajaDeLaSemana {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _BajaDeLaSemana value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _BajaDeLaSemana() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _BajaDeLaSemana value)  $default,){
final _that = this;
switch (_that) {
case _BajaDeLaSemana():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _BajaDeLaSemana value)?  $default,){
final _that = this;
switch (_that) {
case _BajaDeLaSemana() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String nombre,  String motivo)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _BajaDeLaSemana() when $default != null:
return $default(_that.nombre,_that.motivo);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String nombre,  String motivo)  $default,) {final _that = this;
switch (_that) {
case _BajaDeLaSemana():
return $default(_that.nombre,_that.motivo);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String nombre,  String motivo)?  $default,) {final _that = this;
switch (_that) {
case _BajaDeLaSemana() when $default != null:
return $default(_that.nombre,_that.motivo);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _BajaDeLaSemana implements BajaDeLaSemana {
  const _BajaDeLaSemana({required this.nombre, required this.motivo});
  factory _BajaDeLaSemana.fromJson(Map<String, dynamic> json) => _$BajaDeLaSemanaFromJson(json);

@override final  String nombre;
@override final  String motivo;

/// Create a copy of BajaDeLaSemana
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$BajaDeLaSemanaCopyWith<_BajaDeLaSemana> get copyWith => __$BajaDeLaSemanaCopyWithImpl<_BajaDeLaSemana>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$BajaDeLaSemanaToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _BajaDeLaSemana&&(identical(other.nombre, nombre) || other.nombre == nombre)&&(identical(other.motivo, motivo) || other.motivo == motivo));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,nombre,motivo);

@override
String toString() {
  return 'BajaDeLaSemana(nombre: $nombre, motivo: $motivo)';
}


}

/// @nodoc
abstract mixin class _$BajaDeLaSemanaCopyWith<$Res> implements $BajaDeLaSemanaCopyWith<$Res> {
  factory _$BajaDeLaSemanaCopyWith(_BajaDeLaSemana value, $Res Function(_BajaDeLaSemana) _then) = __$BajaDeLaSemanaCopyWithImpl;
@override @useResult
$Res call({
 String nombre, String motivo
});




}
/// @nodoc
class __$BajaDeLaSemanaCopyWithImpl<$Res>
    implements _$BajaDeLaSemanaCopyWith<$Res> {
  __$BajaDeLaSemanaCopyWithImpl(this._self, this._then);

  final _BajaDeLaSemana _self;
  final $Res Function(_BajaDeLaSemana) _then;

/// Create a copy of BajaDeLaSemana
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? nombre = null,Object? motivo = null,}) {
  return _then(_BajaDeLaSemana(
nombre: null == nombre ? _self.nombre : nombre // ignore: cast_nullable_to_non_nullable
as String,motivo: null == motivo ? _self.motivo : motivo // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}


/// @nodoc
mixin _$DocumentoObservaciones {

 int get id; String get nombre; String get nombreArchivo; String get extension; String get url; int? get tamano; String? get subidoPor; DateTime? get subidoEn;
/// Create a copy of DocumentoObservaciones
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$DocumentoObservacionesCopyWith<DocumentoObservaciones> get copyWith => _$DocumentoObservacionesCopyWithImpl<DocumentoObservaciones>(this as DocumentoObservaciones, _$identity);

  /// Serializes this DocumentoObservaciones to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is DocumentoObservaciones&&(identical(other.id, id) || other.id == id)&&(identical(other.nombre, nombre) || other.nombre == nombre)&&(identical(other.nombreArchivo, nombreArchivo) || other.nombreArchivo == nombreArchivo)&&(identical(other.extension, extension) || other.extension == extension)&&(identical(other.url, url) || other.url == url)&&(identical(other.tamano, tamano) || other.tamano == tamano)&&(identical(other.subidoPor, subidoPor) || other.subidoPor == subidoPor)&&(identical(other.subidoEn, subidoEn) || other.subidoEn == subidoEn));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,nombre,nombreArchivo,extension,url,tamano,subidoPor,subidoEn);

@override
String toString() {
  return 'DocumentoObservaciones(id: $id, nombre: $nombre, nombreArchivo: $nombreArchivo, extension: $extension, url: $url, tamano: $tamano, subidoPor: $subidoPor, subidoEn: $subidoEn)';
}


}

/// @nodoc
abstract mixin class $DocumentoObservacionesCopyWith<$Res>  {
  factory $DocumentoObservacionesCopyWith(DocumentoObservaciones value, $Res Function(DocumentoObservaciones) _then) = _$DocumentoObservacionesCopyWithImpl;
@useResult
$Res call({
 int id, String nombre, String nombreArchivo, String extension, String url, int? tamano, String? subidoPor, DateTime? subidoEn
});




}
/// @nodoc
class _$DocumentoObservacionesCopyWithImpl<$Res>
    implements $DocumentoObservacionesCopyWith<$Res> {
  _$DocumentoObservacionesCopyWithImpl(this._self, this._then);

  final DocumentoObservaciones _self;
  final $Res Function(DocumentoObservaciones) _then;

/// Create a copy of DocumentoObservaciones
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? nombre = null,Object? nombreArchivo = null,Object? extension = null,Object? url = null,Object? tamano = freezed,Object? subidoPor = freezed,Object? subidoEn = freezed,}) {
  return _then(DocumentoObservaciones(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,nombre: null == nombre ? _self.nombre : nombre // ignore: cast_nullable_to_non_nullable
as String,nombreArchivo: null == nombreArchivo ? _self.nombreArchivo : nombreArchivo // ignore: cast_nullable_to_non_nullable
as String,extension: null == extension ? _self.extension : extension // ignore: cast_nullable_to_non_nullable
as String,url: null == url ? _self.url : url // ignore: cast_nullable_to_non_nullable
as String,tamano: freezed == tamano ? _self.tamano : tamano // ignore: cast_nullable_to_non_nullable
as int?,subidoPor: freezed == subidoPor ? _self.subidoPor : subidoPor // ignore: cast_nullable_to_non_nullable
as String?,subidoEn: freezed == subidoEn ? _self.subidoEn : subidoEn // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}

}


/// Adds pattern-matching-related methods to [DocumentoObservaciones].
extension DocumentoObservacionesPatterns on DocumentoObservaciones {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _DocumentoObservaciones value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _DocumentoObservaciones() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _DocumentoObservaciones value)  $default,){
final _that = this;
switch (_that) {
case _DocumentoObservaciones():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _DocumentoObservaciones value)?  $default,){
final _that = this;
switch (_that) {
case _DocumentoObservaciones() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int id,  String nombre,  String nombreArchivo,  String extension,  String url,  int? tamano,  String? subidoPor,  DateTime? subidoEn)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _DocumentoObservaciones() when $default != null:
return $default(_that.id,_that.nombre,_that.nombreArchivo,_that.extension,_that.url,_that.tamano,_that.subidoPor,_that.subidoEn);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int id,  String nombre,  String nombreArchivo,  String extension,  String url,  int? tamano,  String? subidoPor,  DateTime? subidoEn)  $default,) {final _that = this;
switch (_that) {
case _DocumentoObservaciones():
return $default(_that.id,_that.nombre,_that.nombreArchivo,_that.extension,_that.url,_that.tamano,_that.subidoPor,_that.subidoEn);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int id,  String nombre,  String nombreArchivo,  String extension,  String url,  int? tamano,  String? subidoPor,  DateTime? subidoEn)?  $default,) {final _that = this;
switch (_that) {
case _DocumentoObservaciones() when $default != null:
return $default(_that.id,_that.nombre,_that.nombreArchivo,_that.extension,_that.url,_that.tamano,_that.subidoPor,_that.subidoEn);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _DocumentoObservaciones implements DocumentoObservaciones {
  const _DocumentoObservaciones({required this.id, required this.nombre, required this.nombreArchivo, this.extension = '', required this.url, this.tamano, this.subidoPor, this.subidoEn});
  factory _DocumentoObservaciones.fromJson(Map<String, dynamic> json) => _$DocumentoObservacionesFromJson(json);

@override final  int id;
@override final  String nombre;
@override final  String nombreArchivo;
@override@JsonKey() final  String extension;
@override final  String url;
@override final  int? tamano;
@override final  String? subidoPor;
@override final  DateTime? subidoEn;

/// Create a copy of DocumentoObservaciones
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$DocumentoObservacionesCopyWith<_DocumentoObservaciones> get copyWith => __$DocumentoObservacionesCopyWithImpl<_DocumentoObservaciones>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$DocumentoObservacionesToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _DocumentoObservaciones&&(identical(other.id, id) || other.id == id)&&(identical(other.nombre, nombre) || other.nombre == nombre)&&(identical(other.nombreArchivo, nombreArchivo) || other.nombreArchivo == nombreArchivo)&&(identical(other.extension, extension) || other.extension == extension)&&(identical(other.url, url) || other.url == url)&&(identical(other.tamano, tamano) || other.tamano == tamano)&&(identical(other.subidoPor, subidoPor) || other.subidoPor == subidoPor)&&(identical(other.subidoEn, subidoEn) || other.subidoEn == subidoEn));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,nombre,nombreArchivo,extension,url,tamano,subidoPor,subidoEn);

@override
String toString() {
  return 'DocumentoObservaciones(id: $id, nombre: $nombre, nombreArchivo: $nombreArchivo, extension: $extension, url: $url, tamano: $tamano, subidoPor: $subidoPor, subidoEn: $subidoEn)';
}


}

/// @nodoc
abstract mixin class _$DocumentoObservacionesCopyWith<$Res> implements $DocumentoObservacionesCopyWith<$Res> {
  factory _$DocumentoObservacionesCopyWith(_DocumentoObservaciones value, $Res Function(_DocumentoObservaciones) _then) = __$DocumentoObservacionesCopyWithImpl;
@override @useResult
$Res call({
 int id, String nombre, String nombreArchivo, String extension, String url, int? tamano, String? subidoPor, DateTime? subidoEn
});




}
/// @nodoc
class __$DocumentoObservacionesCopyWithImpl<$Res>
    implements _$DocumentoObservacionesCopyWith<$Res> {
  __$DocumentoObservacionesCopyWithImpl(this._self, this._then);

  final _DocumentoObservaciones _self;
  final $Res Function(_DocumentoObservaciones) _then;

/// Create a copy of DocumentoObservaciones
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? nombre = null,Object? nombreArchivo = null,Object? extension = null,Object? url = null,Object? tamano = freezed,Object? subidoPor = freezed,Object? subidoEn = freezed,}) {
  return _then(_DocumentoObservaciones(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,nombre: null == nombre ? _self.nombre : nombre // ignore: cast_nullable_to_non_nullable
as String,nombreArchivo: null == nombreArchivo ? _self.nombreArchivo : nombreArchivo // ignore: cast_nullable_to_non_nullable
as String,extension: null == extension ? _self.extension : extension // ignore: cast_nullable_to_non_nullable
as String,url: null == url ? _self.url : url // ignore: cast_nullable_to_non_nullable
as String,tamano: freezed == tamano ? _self.tamano : tamano // ignore: cast_nullable_to_non_nullable
as int?,subidoPor: freezed == subidoPor ? _self.subidoPor : subidoPor // ignore: cast_nullable_to_non_nullable
as String?,subidoEn: freezed == subidoEn ? _self.subidoEn : subidoEn // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}


}

// dart format on
