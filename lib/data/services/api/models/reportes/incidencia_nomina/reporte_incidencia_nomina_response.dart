import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:ri_rh_v2/domain/models/reportes/horas_extra_semana.dart';

part 'reporte_incidencia_nomina_response.freezed.dart';
part 'reporte_incidencia_nomina_response.g.dart';

@freezed
abstract class ReporteIncidenciaNominaResponse
    with _$ReporteIncidenciaNominaResponse {
  const factory ReporteIncidenciaNominaResponse({
    @JsonKey(name: 'start_date') required DateTime startDate,
    @JsonKey(name: 'end_date') required DateTime endDate,
    required List<ReporteIncidenciaNominaResponseItem> items,
  }) = _ReporteIncidenciaNominaResponse;

  factory ReporteIncidenciaNominaResponse.fromJson(Map<String, Object?> json) =>
      _$ReporteIncidenciaNominaResponseFromJson(json);
}

@freezed
abstract class ReporteIncidenciaNominaResponseItem
    with _$ReporteIncidenciaNominaResponseItem {
  const factory ReporteIncidenciaNominaResponseItem({
    required int id,
    required String username,
    required String nombre,
    @JsonKey(name: 'full_name') required String fullName,
    @JsonKey(name: 'is_practicante') required bool isPracticante,
    @JsonKey(name: 'departamento') int? departamentoRef,
    required List<ReporteIncidenciaNominaResponseDia> dias,
    @JsonKey(name: 'minutes_late') required int minutesLate,
    @JsonKey(name: 'extra_hours') required double extraHours,
    @JsonKey(name: 'extra_hours_reales') double? extraHoursReales,
    @JsonKey(name: 'horas_extra_semanas') @Default([]) List<HorasExtraSemana> horasExtraSemanas,
    // Solo en la semana en que un practicante pasó a empleado (sale en dos
    // filas): qué días le tocan a esta fila y la fecha del cambio.
    DateTime? desde,
    DateTime? hasta,
    @JsonKey(name: 'cambio_a_empleado') DateTime? cambioAEmpleado,
    // Practicante con "B" esta semana porque RH inició su contratación como
    // empleado: el día en que se inició.
    @JsonKey(name: 'inicio_contratacion') DateTime? inicioContratacion,
  }) = _ReporteIncidenciaNominaResponseItem;

  factory ReporteIncidenciaNominaResponseItem.fromJson(
    Map<String, Object?> json,
  ) => _$ReporteIncidenciaNominaResponseItemFromJson(json);
}

@freezed
abstract class ReporteIncidenciaNominaResponseDia
    with _$ReporteIncidenciaNominaResponseDia {
  const factory ReporteIncidenciaNominaResponseDia({
    required DateTime date,
    required String codigo,
    required String status,
    @JsonKey(name: 'minutes_late') required int minutesLate,
  }) = _ReporteIncidenciaNominaResponseDia;

  factory ReporteIncidenciaNominaResponseDia.fromJson(
    Map<String, Object?> json,
  ) => _$ReporteIncidenciaNominaResponseDiaFromJson(json);
}
