// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'datos_contrato.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_DatosContratoCaptura _$DatosContratoCapturaFromJson(
  Map<String, dynamic> json,
) => _DatosContratoCaptura(
  nacionalidad: json['nacionalidad'] as String? ?? 'Mexicana',
  sexo: json['sexo'] as String? ?? '',
  estadoCivil: json['estado_civil'] as String? ?? '',
  tipoJornada: json['tipo_jornada'] as String? ?? '',
  rotacionDetalle: json['rotacion_detalle'] as String? ?? '',
  diasLaborados: json['dias_laborados'] as String? ?? '',
  diaDescanso: json['dia_descanso'] as String? ?? '',
  horaEntrada: json['hora_entrada'] as String?,
  horaComidaInicio: json['hora_comida_inicio'] as String?,
  horaComidaFin: json['hora_comida_fin'] as String?,
  horaSalida: json['hora_salida'] as String?,
  formaPago: json['forma_pago'] as String? ?? '',
  modalidadPago: json['modalidad_pago'] as String? ?? '',
  bonoAsistencia: json['bono_asistencia'] as String? ?? '',
  bonoPuntualidad: json['bono_puntualidad'] as String? ?? '',
  valesDespensaMonedero: json['vales_despensa_monedero'] as bool?,
  percibeComisiones: json['percibe_comisiones'] as bool?,
  comisionesDetalle: json['comisiones_detalle'] as String? ?? '',
  entregaEquipo: json['entrega_equipo'] as bool? ?? false,
  beneficiarios:
      (json['beneficiarios'] as List<dynamic>?)
          ?.map(
            (e) => CandidatoBeneficiario.fromJson(e as Map<String, dynamic>),
          )
          .toList() ??
      const <CandidatoBeneficiario>[],
  equiposEntregados:
      (json['equipos_entregados'] as List<dynamic>?)
          ?.map((e) => CandidatoEquipo.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const <CandidatoEquipo>[],
);

Map<String, dynamic> _$DatosContratoCapturaToJson(
  _DatosContratoCaptura instance,
) => <String, dynamic>{
  'nacionalidad': instance.nacionalidad,
  'sexo': instance.sexo,
  'estado_civil': instance.estadoCivil,
  'tipo_jornada': instance.tipoJornada,
  'rotacion_detalle': instance.rotacionDetalle,
  'dias_laborados': instance.diasLaborados,
  'dia_descanso': instance.diaDescanso,
  'hora_entrada': instance.horaEntrada,
  'hora_comida_inicio': instance.horaComidaInicio,
  'hora_comida_fin': instance.horaComidaFin,
  'hora_salida': instance.horaSalida,
  'forma_pago': instance.formaPago,
  'modalidad_pago': instance.modalidadPago,
  'bono_asistencia': instance.bonoAsistencia,
  'bono_puntualidad': instance.bonoPuntualidad,
  'vales_despensa_monedero': instance.valesDespensaMonedero,
  'percibe_comisiones': instance.percibeComisiones,
  'comisiones_detalle': instance.comisionesDetalle,
  'entrega_equipo': instance.entregaEquipo,
  'beneficiarios': instance.beneficiarios.map((e) => e.toJson()).toList(),
  'equipos_entregados': instance.equiposEntregados
      .map((e) => e.toJson())
      .toList(),
};

_ExpedienteContrato _$ExpedienteContratoFromJson(Map<String, dynamic> json) =>
    _ExpedienteContrato(
      nombreCompleto: json['nombre_completo'] as String? ?? '',
      puesto: json['puesto'] as String? ?? '',
      puestoResponsabilidades:
          json['puesto_responsabilidades'] as String? ?? '',
      fechaNacimiento: const FechaSinHoraConverter().fromJson(
        json['fecha_nacimiento'] as String?,
      ),
      curp: json['curp'] as String? ?? '',
      rfc: json['rfc'] as String? ?? '',
      numeroSeguroSocial: json['numero_seguro_social'] as String? ?? '',
      domicilio: json['domicilio'] as String? ?? '',
      correo: json['correo'] as String? ?? '',
      salarioDiario: _decimalFromJson(json['salario_diario']),
      fechaIngreso: const FechaSinHoraConverter().fromJson(
        json['fecha_ingreso'] as String?,
      ),
    );

Map<String, dynamic> _$ExpedienteContratoToJson(
  _ExpedienteContrato instance,
) => <String, dynamic>{
  'nombre_completo': instance.nombreCompleto,
  'puesto': instance.puesto,
  'puesto_responsabilidades': instance.puestoResponsabilidades,
  'fecha_nacimiento': const FechaSinHoraConverter().toJson(
    instance.fechaNacimiento,
  ),
  'curp': instance.curp,
  'rfc': instance.rfc,
  'numero_seguro_social': instance.numeroSeguroSocial,
  'domicilio': instance.domicilio,
  'correo': instance.correo,
  'salario_diario': instance.salarioDiario,
  'fecha_ingreso': const FechaSinHoraConverter().toJson(instance.fechaIngreso),
};
