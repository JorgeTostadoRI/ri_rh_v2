import 'package:freezed_annotation/freezed_annotation.dart';

part 'horas_extra_semana.freezed.dart';
part 'horas_extra_semana.g.dart';

/// Horas extra de una persona en una semana, con los topes del reporte de
/// nómina ya aplicados (los calcula el backend, ri_rh/horas_extra_topes.py).
@freezed
abstract class HorasExtraSemana with _$HorasExtraSemana {
  const factory HorasExtraSemana({
    // Lunes de la semana en que se trabajaron.
    required DateTime semana,
    // Las que traía guardadas de semanas anteriores.
    @JsonKey(name: 'saldo_anterior') required double saldoAnterior,
    // Siete valores, de lunes a domingo: lo que hizo y lo que sale en el
    // reporte.
    required List<double> reales,
    required List<double> reporte,
    // Las que quedan guardadas para la siguiente semana.
    required double saldo,
  }) = _HorasExtraSemana;

  factory HorasExtraSemana.fromJson(Map<String, Object?> json) => _$HorasExtraSemanaFromJson(json);
}
