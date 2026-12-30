import 'package:file_picker/file_picker.dart';
import 'package:ri_rh_v2/domain/models/reportes/observaciones_nomina.dart';
import 'package:ri_rh_v2/domain/models/reportes/reporte_asistencia.dart';
import 'package:ri_rh_v2/domain/models/reportes/reporte_incidencia_nomina.dart';
import 'package:ri_rh_v2/utils/result.dart';

abstract class ReportesRepository {
  Future<Result<ReporteAsistencia>> getReporteAsistencia(DateTime start, DateTime end);
  Future<Result<ReporteIncidenciaNomina>> getReporteIncidenciaNomina(DateTime start, DateTime end);

  Future<Result<void>> corregirAsistencia({
    required int usuarioId,
    required DateTime fecha,
    required String campo,
    required String valor,
  });

  /// Regresa la URL del PDF generado cuando `force` es true, o null si se
  /// proceso en segundo plano (disparo automatico de los viernes).
  Future<Result<String?>> generarReporteIncidenciaNomina({
    required DateTime date,
    required bool force,
  });

  /// Observaciones del correo de nómina de la semana de [semana].
  Future<Result<ObservacionesNomina>> getObservacionesNomina(DateTime semana);

  /// Guarda el texto, aunque el correo de esa semana ya haya salido.
  Future<Result<ObservacionesNomina>> guardarObservacionesNomina({
    required DateTime semana,
    required String texto,
  });

  /// Adjunta [archivo] a las observaciones de la semana de [semana].
  Future<Result<ObservacionesNomina>> subirDocumentoObservaciones({
    required DateTime semana,
    required PlatformFile archivo,
  });

  /// Le cambia el nombre ([nombre]) y/o reemplaza el archivo ([archivo]) del
  /// documento [id].
  Future<Result<ObservacionesNomina>> editarDocumentoObservaciones({
    required int id,
    String? nombre,
    PlatformFile? archivo,
  });

  Future<Result<ObservacionesNomina>> borrarDocumentoObservaciones(int id);
}