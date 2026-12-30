// ignore_for_file: unused_field

import 'package:file_picker/file_picker.dart';
import 'package:ri_rh_v2/data/repositories/reportes/reportes_repository.dart';
import 'package:ri_rh_v2/data/services/api/api_client.dart';
import 'package:ri_rh_v2/data/services/logger/app_logger.dart';
import 'package:ri_rh_v2/domain/models/departamento/departamento.dart';
import 'package:ri_rh_v2/domain/models/reportes/observaciones_nomina.dart';
import 'package:ri_rh_v2/domain/models/reportes/reporte_asistencia.dart';
import 'package:ri_rh_v2/domain/models/reportes/reporte_incidencia_nomina.dart';
import 'package:ri_rh_v2/utils/date.dart';
import 'package:ri_rh_v2/utils/result.dart';

class ReportesRepositoryRemote extends ReportesRepository {
  final AppLogger _log;
  final ApiClient _apiClient;
  
  ReportesRepositoryRemote({
    required this._log,
    required this._apiClient,
  });

  List<Departamento>? _cachedDepartamentos;

  @override
  Future<Result<ReporteAsistencia>> getReporteAsistencia(DateTime start, DateTime end) async {
    if (_cachedDepartamentos == null) {
      final resultDepartamentos = await _apiClient.getDepartamentos();
      switch (resultDepartamentos) {
        case Error():
          return Result.error(resultDepartamentos.error);
        case Ok():
      }
      _cachedDepartamentos = resultDepartamentos.value;
    }

    final resultReporte = await _apiClient.getReporteAsistencia(start, end);
    switch (resultReporte) {
      case Error():
        return Result.error(resultReporte.error);
      case Ok():
    }

    final List<ReporteAsistenciaItem> reporteItems = [];
    final dates = listDaysBetween(start, end);
    for (final userReport in resultReporte.value.items) {
      final item = ReporteAsistenciaItem.fromApiModel(userReport, departamentos: _cachedDepartamentos!);
      reporteItems.add(item);
    }

    final reporte = ReporteAsistencia(
      items: reporteItems,
      dates: dates,
    );
    return Result.ok(reporte);
  }

  @override
  Future<Result<ReporteIncidenciaNomina>> getReporteIncidenciaNomina(DateTime start, DateTime end) async {
    if (_cachedDepartamentos == null) {
      final resultDepartamentos = await _apiClient.getDepartamentos();
      switch (resultDepartamentos) {
        case Error():
          return Result.error(resultDepartamentos.error);
        case Ok():
      }
      _cachedDepartamentos = resultDepartamentos.value;
    }

    final resultReporte = await _apiClient.getReporteIncidenciaNomina(start, end);
    switch (resultReporte) {
      case Error():
        return Result.error(resultReporte.error);
      case Ok():
    }

    final items = resultReporte.value.items
        .map((model) => ReporteIncidenciaNominaItem.fromApiModel(model, departamentos: _cachedDepartamentos!))
        .toList();

    final reporte = ReporteIncidenciaNomina(
      dates: listDaysBetween(start, end),
      items: items,
      semana: resultReporte.value.semanaNomina,
      semanaActualFin: resultReporte.value.semanaActualFin,
    );
    return Result.ok(reporte);
  }

  @override
  Future<Result<void>> corregirAsistencia({
    required int usuarioId,
    required DateTime fecha,
    required String campo,
    required String valor,
  }) {
    return _apiClient.patchAsistenciaCorreccion(
      usuarioId: usuarioId,
      fecha: fecha,
      campo: campo,
      valor: valor,
    );
  }

  @override
  Future<Result<String?>> generarReporteIncidenciaNomina({
    required DateTime date,
    required bool force,
  }) {
    return _apiClient.postGenerateIncidenciaNomina(date: date, force: force);
  }

  @override
  Future<Result<ObservacionesNomina>> getObservacionesNomina(DateTime semana) {
    return _apiClient.getObservacionesNomina(semana);
  }

  @override
  Future<Result<ObservacionesNomina>> guardarObservacionesNomina({
    required DateTime semana,
    required String texto,
  }) {
    return _apiClient.putObservacionesNomina(semana: semana, texto: texto);
  }

  @override
  Future<Result<ObservacionesNomina>> subirDocumentoObservaciones({
    required DateTime semana,
    required PlatformFile archivo,
  }) {
    return _apiClient.postDocumentoObservaciones(semana: semana, archivo: archivo);
  }

  @override
  Future<Result<ObservacionesNomina>> editarDocumentoObservaciones({
    required int id,
    String? nombre,
    PlatformFile? archivo,
  }) {
    return _apiClient.patchDocumentoObservaciones(id: id, nombre: nombre, archivo: archivo);
  }

  @override
  Future<Result<ObservacionesNomina>> borrarDocumentoObservaciones(int id) {
    return _apiClient.deleteDocumentoObservaciones(id);
  }
}