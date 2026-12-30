import 'package:freezed_annotation/freezed_annotation.dart';

part 'observaciones_nomina.freezed.dart';
part 'observaciones_nomina.g.dart';

/// Observaciones del correo de incidencias de nómina de una semana: el texto
/// que escribe RH, las bajas que el sistema agrega solo y los documentos que
/// RH adjunta (ver ri_rh/observaciones_nomina.py en el backend).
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
    // El correo de esa semana ya salió. Se puede seguir editando, pero ese
    // correo no se vuelve a mandar solo.
    @Default(false) bool enviado,
    DateTime? enviadoEn,
    String? editadoPor,
    DateTime? actualizadoEn,
    // Cuándo sale el correo de esa semana: el viernes a las 7:20, salvo la
    // semana corta de la transición, que sale el miércoles 30 de diciembre.
    // Null si el backend todavía no lo manda.
    DateTime? seEnvia,
    // Los que RH adjuntó, en el orden en que se subieron.
    @Default([]) List<DocumentoObservaciones> documentos,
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

/// Documento que RH adjunta a las observaciones de la semana (PDF, imagen,
/// Word o Excel).
@freezed
abstract class DocumentoObservaciones with _$DocumentoObservaciones {
  const factory DocumentoObservaciones({
    required int id,
    required String nombre,
    // El nombre con la extensión de su archivo, para descargarlo.
    required String nombreArchivo,
    // "pdf", "jpg", "docx"...
    @Default('') String extension,
    required String url,
    // Bytes; null si el archivo no está en el servidor.
    int? tamano,
    String? subidoPor,
    DateTime? subidoEn,
  }) = _DocumentoObservaciones;

  factory DocumentoObservaciones.fromJson(Map<String, Object?> json) => _$DocumentoObservacionesFromJson(json);
}
