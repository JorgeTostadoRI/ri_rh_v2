import 'package:freezed_annotation/freezed_annotation.dart';

part 'candidato.freezed.dart';
part 'candidato.g.dart';

enum CandidatoEstado {
  iniciado,
  completado,
  expirado,
  cancelado,
  contratado;
}

/// Candidato concreto que RH decide avanzar para una SolicitudVacante (Fase
/// E). Puede haber varios por solicitud si `cantidad > 1`.
@freezed
abstract class Candidato with _$Candidato {
  const factory Candidato({
    int? id,
    required String nombre,
    required String correo,
    @Default(CandidatoEstado.iniciado) CandidatoEstado estado,
    @JsonKey(name: 'fecha_expiracion') DateTime? fechaExpiracion,
    @JsonKey(name: 'created_at') DateTime? createdAt,
    @JsonKey(name: 'contrato_solicitado_en') DateTime? contratoSolicitadoEn,
    int? empleado,
    /// Link de la evaluación pendiente de este empleado -- el backend solo lo
    /// manda si quien ve la solicitud es su jefe directo (el que la
    /// contesta); para cualquier otro usuario viene null.
    @JsonKey(name: 'evaluacion_token_jefe') String? evaluacionTokenJefe,
    /// Estatus del empleado que resultó de este candidato ('activo',
    /// 'proceso_finiquito', 'finiquitado'); null si no se contrató.
    @JsonKey(name: 'empleado_estatus') String? empleadoEstatus,
    /// El jefe contestó "no renovar" en la evaluación del empleado.
    @JsonKey(name: 'no_renovado') @Default(false) bool noRenovado,
    /// Paso de Fase 2 (los pasos azules) en el que va o se quedó su empleado,
    /// tal como lo manda el servidor (ej. 'baja_iniciada'); null si no se
    /// contrató. Se usa cuando ya no labora: entonces no viene en la lista de
    /// Altas IMSS.
    @JsonKey(name: 'fase2_stage') String? fase2Stage,
    @JsonKey(name: 'fase2_total_steps') int? fase2TotalSteps,
    /// No se renovó y RH todavía no envía el formato de baja a los abogados
    /// -- también si ya no labora.
    @JsonKey(name: 'formato_baja_pendiente') @Default(false) bool formatoBajaPendiente,
    /// En qué va el formato de baja ('pendiente', 'con_abogadas',
    /// 'con_contadores', 'finiquito_recibido'), tal como lo manda el servidor.
    @JsonKey(name: 'formato_baja_estado') String? formatoBajaEstado,
    /// El formato lleno que se mandó a los contadores.
    @JsonKey(name: 'formato_baja_lleno_url') String? formatoBajaLlenoUrl,
    /// El motivo que dio el jefe al no renovar (estatus de la evaluación).
    @JsonKey(name: 'motivo_no_renovacion') String? motivoNoRenovacion,
    /// El finiquito que subieron los contadores (PDF o Excel).
    @JsonKey(name: 'finiquito_url') String? finiquitoUrl,
  }) = _Candidato;

  factory Candidato.fromJson(Map<String, Object?> json) => _$CandidatoFromJson(json);
}

/// Progreso de UN candidato dentro del flujo completo de la solicitud --
/// los dos primeros pasos siempre están "hechos" (un Candidato solo existe
/// si la solicitud ya fue aceptada), y los últimos tres reflejan su propio
/// avance (no el de los demás candidatos de la misma solicitud).
enum CandidatoStage {
  pendiente,
  aceptada,
  iniciado,
  completado,
  contratoSolicitado,
  contratado,
}

extension CandidatoStageGetters on Candidato {
  /// Si ocupa uno de los lugares (`cantidad`) de su solicitud. Lo sueltan
  /// los que quedaron fuera (link vencido o cancelado) y el contratado que
  /// no pasó su periodo de prueba (el jefe contestó "no renovar"): RH puede
  /// iniciar a otro candidato en su lugar. Mismo criterio que el servidor
  /// (q_candidato_ocupa_lugar).
  bool get ocupaLugar {
    if (estado == CandidatoEstado.expirado || estado == CandidatoEstado.cancelado) return false;
    return !(estado == CandidatoEstado.contratado && noRenovado);
  }

  /// Aviso de la tarjeta cuando el empleado contratado ya no labora (ej.
  /// "No se renovó · Proceso de finiquito"); null mientras siga activo o si
  /// no se contrató. Al dejar de estar activo su seguimiento (alta IMSS,
  /// evaluación) ya no viene en la lista de Altas IMSS.
  String? get avisoBaja {
    final estatus = switch (empleadoEstatus) {
      'proceso_finiquito' => 'Proceso de finiquito',
      'finiquitado' => 'Finiquitado',
      _ => null,
    };
    if (estatus == null) return null;
    return '${noRenovado ? 'No se renovó' : 'Ya no labora'} · $estatus';
  }

  CandidatoStage get stage {
    if (estado == CandidatoEstado.contratado) return CandidatoStage.contratado;
    if (contratoSolicitadoEn != null) return CandidatoStage.contratoSolicitado;
    if (estado == CandidatoEstado.completado) return CandidatoStage.completado;
    return CandidatoStage.iniciado;
  }
}
