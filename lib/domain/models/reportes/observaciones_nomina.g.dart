// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'observaciones_nomina.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_ObservacionesNomina _$ObservacionesNominaFromJson(Map<String, dynamic> json) =>
    _ObservacionesNomina(
      semana: DateTime.parse(json['semana'] as String),
      fin: json['fin'] == null ? null : DateTime.parse(json['fin'] as String),
      texto: json['texto'] as String? ?? '',
      bajas:
          (json['bajas'] as List<dynamic>?)
              ?.map((e) => BajaDeLaSemana.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const [],
      enviado: json['enviado'] as bool? ?? false,
      enviadoEn: json['enviado_en'] == null
          ? null
          : DateTime.parse(json['enviado_en'] as String),
      editadoPor: json['editado_por'] as String?,
      actualizadoEn: json['actualizado_en'] == null
          ? null
          : DateTime.parse(json['actualizado_en'] as String),
      seEnvia: json['se_envia'] == null
          ? null
          : DateTime.parse(json['se_envia'] as String),
      documentos:
          (json['documentos'] as List<dynamic>?)
              ?.map(
                (e) =>
                    DocumentoObservaciones.fromJson(e as Map<String, dynamic>),
              )
              .toList() ??
          const [],
    );

Map<String, dynamic> _$ObservacionesNominaToJson(
  _ObservacionesNomina instance,
) => <String, dynamic>{
  'semana': instance.semana.toIso8601String(),
  'fin': instance.fin?.toIso8601String(),
  'texto': instance.texto,
  'bajas': instance.bajas,
  'enviado': instance.enviado,
  'enviado_en': instance.enviadoEn?.toIso8601String(),
  'editado_por': instance.editadoPor,
  'actualizado_en': instance.actualizadoEn?.toIso8601String(),
  'se_envia': instance.seEnvia?.toIso8601String(),
  'documentos': instance.documentos,
};

_BajaDeLaSemana _$BajaDeLaSemanaFromJson(Map<String, dynamic> json) =>
    _BajaDeLaSemana(
      nombre: json['nombre'] as String,
      motivo: json['motivo'] as String,
    );

Map<String, dynamic> _$BajaDeLaSemanaToJson(_BajaDeLaSemana instance) =>
    <String, dynamic>{'nombre': instance.nombre, 'motivo': instance.motivo};

_DocumentoObservaciones _$DocumentoObservacionesFromJson(
  Map<String, dynamic> json,
) => _DocumentoObservaciones(
  id: (json['id'] as num).toInt(),
  nombre: json['nombre'] as String,
  nombreArchivo: json['nombre_archivo'] as String,
  extension: json['extension'] as String? ?? '',
  url: json['url'] as String,
  tamano: (json['tamano'] as num?)?.toInt(),
  subidoPor: json['subido_por'] as String?,
  subidoEn: json['subido_en'] == null
      ? null
      : DateTime.parse(json['subido_en'] as String),
);

Map<String, dynamic> _$DocumentoObservacionesToJson(
  _DocumentoObservaciones instance,
) => <String, dynamic>{
  'id': instance.id,
  'nombre': instance.nombre,
  'nombre_archivo': instance.nombreArchivo,
  'extension': instance.extension,
  'url': instance.url,
  'tamano': instance.tamano,
  'subido_por': instance.subidoPor,
  'subido_en': instance.subidoEn?.toIso8601String(),
};
