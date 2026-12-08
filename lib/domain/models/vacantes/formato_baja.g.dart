// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'formato_baja.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_FormatoBajaDatos _$FormatoBajaDatosFromJson(Map<String, dynamic> json) =>
    _FormatoBajaDatos(
      nombre: json['nombre'] as String? ?? '',
      puesto: json['puesto'] as String? ?? '',
      empresa: json['empresa'] as String? ?? '',
      fechaIngreso: const FechaSinHoraConverter().fromJson(
        json['fecha_ingreso'] as String?,
      ),
      ultimoDia: const FechaSinHoraConverter().fromJson(
        json['ultimo_dia'] as String?,
      ),
      fechaBaja: const FechaSinHoraConverter().fromJson(
        json['fecha_baja'] as String?,
      ),
      causa: json['causa'] as String? ?? '',
      descripcion: json['descripcion'] as String? ?? '',
      documentos:
          (json['documentos'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          const <String>[],
      especificar: json['especificar'] as String? ?? '',
      responsable: json['responsable'] as String? ?? '',
      fechaAutorizacion: const FechaSinHoraConverter().fromJson(
        json['fecha_autorizacion'] as String?,
      ),
      confirmacion: json['confirmacion'] as bool? ?? false,
    );

Map<String, dynamic> _$FormatoBajaDatosToJson(
  _FormatoBajaDatos instance,
) => <String, dynamic>{
  'nombre': instance.nombre,
  'puesto': instance.puesto,
  'empresa': instance.empresa,
  'fecha_ingreso': const FechaSinHoraConverter().toJson(instance.fechaIngreso),
  'ultimo_dia': const FechaSinHoraConverter().toJson(instance.ultimoDia),
  'fecha_baja': const FechaSinHoraConverter().toJson(instance.fechaBaja),
  'causa': instance.causa,
  'descripcion': instance.descripcion,
  'documentos': instance.documentos,
  'especificar': instance.especificar,
  'responsable': instance.responsable,
  'fecha_autorizacion': const FechaSinHoraConverter().toJson(
    instance.fechaAutorizacion,
  ),
  'confirmacion': instance.confirmacion,
};

_FormatoBaja _$FormatoBajaFromJson(Map<String, dynamic> json) => _FormatoBaja(
  estado: json['estado'] as String,
  datos: FormatoBajaDatos.fromJson(json['datos'] as Map<String, dynamic>),
  faltantes:
      (json['faltantes'] as List<dynamic>?)?.map((e) => e as String).toList() ??
      const <String>[],
  motivoJefe: json['motivo_jefe'] as String? ?? '',
  enviadoEn: json['enviado_en'] == null
      ? null
      : DateTime.parse(json['enviado_en'] as String),
  formatoUrl: json['formato_url'] as String?,
  formatoLlenoUrl: json['formato_lleno_url'] as String?,
  finiquitoUrl: json['finiquito_url'] as String?,
  finiquitoEnviadoEn: json['finiquito_enviado_en'] == null
      ? null
      : DateTime.parse(json['finiquito_enviado_en'] as String),
  noRenovado: json['no_renovado'] as bool? ?? true,
  motivoBaja: json['motivo_baja'] as String? ?? '',
  cartaRenunciaUrl: json['carta_renuncia_url'] as String?,
);

Map<String, dynamic> _$FormatoBajaToJson(_FormatoBaja instance) =>
    <String, dynamic>{
      'estado': instance.estado,
      'datos': instance.datos,
      'faltantes': instance.faltantes,
      'motivo_jefe': instance.motivoJefe,
      'enviado_en': instance.enviadoEn?.toIso8601String(),
      'formato_url': instance.formatoUrl,
      'formato_lleno_url': instance.formatoLlenoUrl,
      'finiquito_url': instance.finiquitoUrl,
      'finiquito_enviado_en': instance.finiquitoEnviadoEn?.toIso8601String(),
      'no_renovado': instance.noRenovado,
      'motivo_baja': instance.motivoBaja,
      'carta_renuncia_url': instance.cartaRenunciaUrl,
    };
