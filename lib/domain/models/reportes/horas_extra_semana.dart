import 'package:freezed_annotation/freezed_annotation.dart';

part 'horas_extra_semana.freezed.dart';
part 'horas_extra_semana.g.dart';

/// Horas extra de una persona en una semana, con los topes del reporte de
/// nómina ya aplicados (los calcula el backend, ri_rh/horas_extra_topes.py).
@freezed
abstract class HorasExtraSemana with _$HorasExtraSemana {
  const factory HorasExtraSemana({
    // Primer día de la semana en que se trabajaron (lunes, o jueves en las
    // de jueves a miércoles).
    required DateTime semana,
    // Su último día; la última de lunes a domingo acaba antes del domingo
    // (ver ri_rh/semana_nomina.py). Null si el backend no lo manda: seis
    // días después de `semana`.
    DateTime? hasta,
    // Las que traía guardadas de semanas anteriores.
    @JsonKey(name: 'saldo_anterior') required double saldoAnterior,
    // Siete valores por día de la semana (0 = lunes ... 6 = domingo, sin
    // importar en qué día empiece): lo que hizo y lo que sale en el reporte.
    required List<double> reales,
    required List<double> reporte,
    // Las que quedan guardadas para la siguiente semana.
    required double saldo,
  }) = _HorasExtraSemana;

  factory HorasExtraSemana.fromJson(Map<String, Object?> json) => _$HorasExtraSemanaFromJson(json);
}
