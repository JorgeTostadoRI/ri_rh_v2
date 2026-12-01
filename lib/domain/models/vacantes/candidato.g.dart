// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'candidato.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_Candidato _$CandidatoFromJson(Map<String, dynamic> json) => _Candidato(
  id: (json['id'] as num?)?.toInt(),
  nombre: json['nombre'] as String,
  correo: json['correo'] as String,
  estado:
      $enumDecodeNullable(_$CandidatoEstadoEnumMap, json['estado']) ??
      CandidatoEstado.iniciado,
  fechaExpiracion: json['fecha_expiracion'] == null
      ? null
      : DateTime.parse(json['fecha_expiracion'] as String),
  createdAt: json['created_at'] == null
      ? null
      : DateTime.parse(json['created_at'] as String),
  contratoSolicitadoEn: json['contrato_solicitado_en'] == null
      ? null
      : DateTime.parse(json['contrato_solicitado_en'] as String),
  empleado: (json['empleado'] as num?)?.toInt(),
  evaluacionTokenJefe: json['evaluacion_token_jefe'] as String?,
  empleadoEstatus: json['empleado_estatus'] as String?,
  noRenovado: json['no_renovado'] as bool? ?? false,
  fase2Stage: json['fase2_stage'] as String?,
  fase2TotalSteps: (json['fase2_total_steps'] as num?)?.toInt(),
  formatoBajaPendiente: json['formato_baja_pendiente'] as bool? ?? false,
  formatoBajaEstado: json['formato_baja_estado'] as String?,
  formatoBajaLlenoUrl: json['formato_baja_lleno_url'] as String?,
  motivoNoRenovacion: json['motivo_no_renovacion'] as String?,
  finiquitoUrl: json['finiquito_url'] as String?,
);

Map<String, dynamic> _$CandidatoToJson(
  _Candidato instance,
) => <String, dynamic>{
  'id': instance.id,
  'nombre': instance.nombre,
  'correo': instance.correo,
  'estado': _$CandidatoEstadoEnumMap[instance.estado]!,
  'fecha_expiracion': instance.fechaExpiracion?.toIso8601String(),
  'created_at': instance.createdAt?.toIso8601String(),
  'contrato_solicitado_en': instance.contratoSolicitadoEn?.toIso8601String(),
  'empleado': instance.empleado,
  'evaluacion_token_jefe': instance.evaluacionTokenJefe,
  'empleado_estatus': instance.empleadoEstatus,
  'no_renovado': instance.noRenovado,
  'fase2_stage': instance.fase2Stage,
  'fase2_total_steps': instance.fase2TotalSteps,
  'formato_baja_pendiente': instance.formatoBajaPendiente,
  'formato_baja_estado': instance.formatoBajaEstado,
  'formato_baja_lleno_url': instance.formatoBajaLlenoUrl,
  'motivo_no_renovacion': instance.motivoNoRenovacion,
  'finiquito_url': instance.finiquitoUrl,
};

const _$CandidatoEstadoEnumMap = {
  CandidatoEstado.iniciado: 'iniciado',
  CandidatoEstado.completado: 'completado',
  CandidatoEstado.expirado: 'expirado',
  CandidatoEstado.cancelado: 'cancelado',
  CandidatoEstado.contratado: 'contratado',
};
