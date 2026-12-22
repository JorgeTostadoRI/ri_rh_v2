import 'package:freezed_annotation/freezed_annotation.dart';

part 'semana_nomina.freezed.dart';
part 'semana_nomina.g.dart';

/// Semana del reporte de incidencias de nómina que contiene el rango elegido
/// (la calcula el backend, ri_rh/semana_nomina.py): de lunes a domingo, o de
/// jueves a miércoles desde el cambio.
@freezed
abstract class SemanaNomina with _$SemanaNomina {
  const factory SemanaNomina({
    required DateTime inicio,
    required DateTime fin,
    // El rango va desde su primer día y al menos hasta su último día hábil:
    // se puede generar su PDF.
    @Default(false) bool completa,
  }) = _SemanaNomina;

  factory SemanaNomina.fromJson(Map<String, Object?> json) => _$SemanaNominaFromJson(json);
}
