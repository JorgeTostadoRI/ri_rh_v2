import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:ri_rh_v2/domain/models/vacantes/candidato_detalle.dart';
import 'package:ri_rh_v2/domain/models/vacantes/formato_baja.dart';

part 'datos_contrato.freezed.dart';
part 'datos_contrato.g.dart';

double? _decimalFromJson(Object? valor) {
  if (valor == null) return null;
  if (valor is num) return valor.toDouble();
  return double.tryParse(valor.toString());
}

/// Lo que RH captura de un empleado de alta manual para pedirle a las
/// abogadas su contrato nuevo (lo que el expediente no tiene). Mismos
/// campos que "Detalles de contratación" de Reclutamiento -- van al mismo
/// Word. Es también lo que se manda al guardar.
@freezed
abstract class DatosContratoCaptura with _$DatosContratoCaptura {
  @JsonSerializable(explicitToJson: true)
  const factory DatosContratoCaptura({
    @Default('Mexicana') String nacionalidad,
    @Default('') String sexo,
    @Default('') String estadoCivil,
    @Default('') String tipoJornada,
    @Default('') String rotacionDetalle,
    @Default('') String diasLaborados,
    @Default('') String diaDescanso,
    /// 'HH:MM:SS', como las guarda el backend.
    String? horaEntrada,
    String? horaComidaInicio,
    String? horaComidaFin,
    String? horaSalida,
    @Default('') String formaPago,
    @Default('') String modalidadPago,
    @Default('') String bonoAsistencia,
    @Default('') String bonoPuntualidad,
    bool? valesDespensaMonedero,
    bool? percibeComisiones,
    @Default('') String comisionesDetalle,
    @Default(false) bool entregaEquipo,
    @Default(<CandidatoBeneficiario>[]) List<CandidatoBeneficiario> beneficiarios,
    @Default(<CandidatoEquipo>[]) List<CandidatoEquipo> equiposEntregados,
  }) = _DatosContratoCaptura;

  factory DatosContratoCaptura.fromJson(Map<String, Object?> json) => _$DatosContratoCapturaFromJson(json);
}

/// Lo que ya tiene el expediente del empleado y va tal cual al Word (solo
/// lectura en la pantalla; se corrige desde el expediente).
@freezed
abstract class ExpedienteContrato with _$ExpedienteContrato {
  const factory ExpedienteContrato({
    @Default('') String nombreCompleto,
    @Default('') String puesto,
    @Default('') String puestoResponsabilidades,
    @FechaSinHoraConverter() DateTime? fechaNacimiento,
    @Default('') String curp,
    @Default('') String rfc,
    @Default('') String numeroSeguroSocial,
    @Default('') String domicilio,
    @Default('') String correo,
    @JsonKey(fromJson: _decimalFromJson) double? salarioDiario,
    @FechaSinHoraConverter() DateTime? fechaIngreso,
  }) = _ExpedienteContrato;

  factory ExpedienteContrato.fromJson(Map<String, Object?> json) => _$ExpedienteContratoFromJson(json);
}

/// Pantalla "Datos del contrato" de un empleado de alta manual, como la
/// manda el servidor.
class DatosContratoEmpleado {
  const DatosContratoEmpleado({
    required this.captura,
    required this.expediente,
    this.turnoSugerido,
    this.faltantes = const [],
    this.contratoSolicitadoEn,
  });

  factory DatosContratoEmpleado.fromJson(Map<String, Object?> json) => DatosContratoEmpleado(
    captura: DatosContratoCaptura.fromJson(json),
    expediente: ExpedienteContrato.fromJson((json['expediente'] as Map).cast<String, Object?>()),
    turnoSugerido: json['turno_sugerido'] == null
        ? null
        : TurnoSugerido.fromJson((json['turno_sugerido'] as Map).cast<String, Object?>()),
    faltantes: [for (final f in (json['faltantes'] as List? ?? const [])) f as String],
    contratoSolicitadoEn: json['contrato_solicitado_en'] == null
        ? null
        : DateTime.parse(json['contrato_solicitado_en'] as String).toLocal(),
  );

  final DatosContratoCaptura captura;
  final ExpedienteContrato expediente;

  /// El horario uniforme de su usuario: se sugiere mientras RH no haya
  /// guardado la jornada.
  final TurnoSugerido? turnoSugerido;

  /// Lo que falta para poder mandar la solicitud (vacío = lista).
  final List<String> faltantes;

  /// Cuándo se mandó la solicitud a las abogadas; desde ahí es solo lectura.
  final DateTime? contratoSolicitadoEn;
}
