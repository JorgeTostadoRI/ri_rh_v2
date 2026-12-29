import 'package:freezed_annotation/freezed_annotation.dart';

part 'observaciones_nomina.freezed.dart';
part 'observaciones_nomina.g.dart';

/// Observaciones del correo de incidencias de nómina de una semana: el texto
/// que escribe RH y las bajas que el sistema agrega solo (ver
/// ri_rh/observaciones_nomina.py en el backend).
@freezed
abstract class ObservacionesNomina with _$ObservacionesNomina {
  const factory ObservacionesNomina({
    // Primer día de la semana de nómina (lunes, o jueves desde el cambio).
    required DateTime semana,
    // Último día de esa semana: el domingo, o el miércoles; la semana corta
    // de la transición acaba el miércoles 30 de diciembre. Null si el
    // backend todavía no lo manda (ver tituloSemana).
    DateTime? fin,
    @Default('') String texto,
    @Default([]) List<BajaDeLaSemana> bajas,
    // El correo de esa semana ya salió: ya no se puede editar.
    @Default(false) bool enviado,
    DateTime? enviadoEn,
    String? editadoPor,
    DateTime? actualizadoEn,
    // Cuándo sale el correo de esa semana: el viernes a las 7:20, salvo la
    // semana corta de la transición, que sale el miércoles 30 de diciembre.
    // Null si el backend todavía no lo manda.
    DateTime? seEnvia,
  }) = _ObservacionesNomina;

  factory ObservacionesNomina.fromJson(Map<String, Object?> json) => _$ObservacionesNominaFromJson(json);
}

@freezed
abstract class BajaDeLaSemana with _$BajaDeLaSemana {
  const factory BajaDeLaSemana({
    required String nombre,
    required String motivo,
  }) = _BajaDeLaSemana;

  factory BajaDeLaSemana.fromJson(Map<String, Object?> json) => _$BajaDeLaSemanaFromJson(json);
}
