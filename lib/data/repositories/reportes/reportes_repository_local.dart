import 'package:file_picker/file_picker.dart';
import 'package:ri_rh_v2/data/repositories/reportes/reportes_repository.dart';
import 'package:ri_rh_v2/data/services/local/local_data_service.dart';
import 'package:ri_rh_v2/domain/models/asistencia_daily/asistencia_daily.dart';
import 'package:ri_rh_v2/domain/models/reportes/horas_extra_semana.dart';
import 'package:ri_rh_v2/domain/models/reportes/observaciones_nomina.dart';
import 'package:ri_rh_v2/domain/models/reportes/reporte_asistencia.dart';
import 'package:ri_rh_v2/domain/models/reportes/reporte_incidencia_nomina.dart';
import 'package:ri_rh_v2/domain/models/reportes/semana_nomina.dart';
import 'package:ri_rh_v2/domain/models/user/user.dart';
import 'package:ri_rh_v2/utils/date.dart';
import 'package:ri_rh_v2/utils/datetime_extensions.dart';
import 'package:ri_rh_v2/utils/result.dart';

class ReportesRepositoryLocal extends ReportesRepository {
  final LocalDataService _localDataService;
  
  ReportesRepositoryLocal({
    required this._localDataService,
  });

  @override
  Future<Result<ReporteAsistencia>> getReporteAsistencia(DateTime start, DateTime end) async {
    final users = _localDataService.getUsers();
    final dates = listDaysBetween(start, end);
    final items = _generateMockReporteAsistenciaItems(users, dates);
    
    final reporte = ReporteAsistencia(
      items: items,
      dates: dates,
    );
    return Result.ok(reporte);
  }

  List<ReporteAsistenciaItem> _generateMockReporteAsistenciaItems(List<User> users, List<DateTime> dates) {
    final List<ReporteAsistenciaItem> items = [];

    for (final user in users) {
      final checkins = _generateCheckInsForUser(user, dates);
      items.add(ReporteAsistenciaItem(user: user, asistencia: checkins, totalMinutesLate: 0, isPracticante: false));
    }
    return items;
  }

  static const _mockCodigos = ['A', 'A', 'F', 'R', 'D', 'VAC'];
  // Mismo indice que _mockCodigos -- status real correspondiente a cada codigo mock.
  static const _mockStatuses = ['present', 'present', 'absent', 'late', 'rest', 'vacation'];

  @override
  Future<Result<ReporteIncidenciaNomina>> getReporteIncidenciaNomina(DateTime start, DateTime end) async {
    final users = _localDataService.getUsers();
    final dates = listDaysBetween(start, end);

    final items = <ReporteIncidenciaNominaItem>[
      for (final (index, user) in users.indexed)
        ReporteIncidenciaNominaItem(
          id: user.id,
          username: user.username,
          fullName: user.nombre,
          isPracticante: false,
          departamento: user.departamento,
          codigosPorDia: {
            for (final (dayIdx, day) in dates.indexed)
              day.toShortIsoString(): _mockCodigos[(index + dayIdx) % _mockCodigos.length],
          },
          statusPorDia: {
            for (final (dayIdx, day) in dates.indexed)
              day.toShortIsoString(): _mockStatuses[(index + dayIdx) % _mockStatuses.length],
          },
          minutesLatePorDia: {
            for (final (dayIdx, day) in dates.indexed)
              day.toShortIsoString(): _mockCodigos[(index + dayIdx) % _mockCodigos.length] == 'R' ? 12 : 0,
          },
          minutesLate: _mockCodigos[index % _mockCodigos.length] == 'R' ? 12 : 0,
          extraHours: index % 4 == 0 ? 13 : 0,
          extraHoursReales: index % 4 == 0 ? 18 : 0,
          horasExtraSemanas: [
            if (index % 4 == 0)
              HorasExtraSemana(
                semana: start.subtract(Duration(days: start.weekday - 1)),
                saldoAnterior: 0,
                reales: const [6, 0, 5, 4, 3, 0, 0],
                reporte: const [4, 0, 4, 4, 1, 0, 0],
                saldo: 5,
              ),
          ],
        ),
    ];

    // Semana de nomina como la manda el backend; en modo local siempre de
    // lunes a domingo (el cambio a jueves-miercoles lo decide el backend).
    final lunes = _lunes(start);
    final domingo = lunes.add(const Duration(days: 6));
    final hoy = _lunes(DateTime.now());
    return Result.ok(ReporteIncidenciaNomina(
      dates: dates,
      items: items,
      semana: end.isAfter(domingo)
          ? null
          : SemanaNomina(
              inicio: lunes,
              fin: domingo,
              completa: start == lunes && !end.isBefore(lunes.add(const Duration(days: 4))),
            ),
      semanaActualFin: hoy.add(const Duration(days: 6)),
    ));
  }

  @override
  Future<Result<void>> corregirAsistencia({
    required int usuarioId,
    required DateTime fecha,
    required String campo,
    required String valor,
  }) async {
    // No hay datos reales que corregir en modo local/mock.
    return Result.ok(null);
  }

  @override
  Future<Result<String?>> generarReporteIncidenciaNomina({
    required DateTime date,
    required bool force,
  }) async {
    // No hay PDF real que generar en modo local/mock.
    return Result.ok(null);
  }

  // En memoria, por semana (lunes).
  final Map<DateTime, String> _observaciones = {};
  final Map<DateTime, List<DocumentoObservaciones>> _documentos = {};
  int _ultimoDocumento = 0;

  DateTime _lunes(DateTime fecha) {
    final dia = DateTime(fecha.year, fecha.month, fecha.day);
    return dia.subtract(Duration(days: dia.weekday - DateTime.monday));
  }

  @override
  Future<Result<ObservacionesNomina>> getObservacionesNomina(DateTime semana) async {
    final lunes = _lunes(semana);
    return Result.ok(ObservacionesNomina(
      semana: lunes,
      texto: _observaciones[lunes] ?? '',
      bajas: const [BajaDeLaSemana(nombre: 'Usuario de prueba', motivo: 'Renuncia voluntaria')],
      documentos: List.of(_documentos[lunes] ?? const []),
    ));
  }

  DocumentoObservaciones _documentoDe(int id, String nombre, PlatformFile archivo) {
    final extension = (archivo.extension ?? '').toLowerCase();
    return DocumentoObservaciones(
      id: id,
      nombre: nombre,
      nombreArchivo: nombre.toLowerCase().endsWith('.$extension') ? nombre : '$nombre.$extension',
      extension: extension,
      url: '',
      tamano: archivo.size,
      subidoPor: 'Usuario de prueba',
      subidoEn: DateTime.now(),
    );
  }

  @override
  Future<Result<ObservacionesNomina>> subirDocumentoObservaciones({
    required DateTime semana,
    required PlatformFile archivo,
  }) async {
    final nombre = archivo.extension == null
        ? archivo.name
        : archivo.name.substring(0, archivo.name.length - archivo.extension!.length - 1);
    (_documentos[_lunes(semana)] ??= []).add(_documentoDe(++_ultimoDocumento, nombre, archivo));
    return getObservacionesNomina(semana);
  }

  @override
  Future<Result<ObservacionesNomina>> editarDocumentoObservaciones({
    required int id,
    String? nombre,
    PlatformFile? archivo,
  }) async {
    for (final MapEntry(key: semana, value: documentos) in _documentos.entries) {
      final i = documentos.indexWhere((documento) => documento.id == id);
      if (i == -1) continue;
      final anterior = documentos[i];
      documentos[i] = archivo == null
          ? anterior.copyWith(nombre: nombre ?? anterior.nombre)
          : _documentoDe(id, nombre ?? anterior.nombre, archivo);
      return getObservacionesNomina(semana);
    }
    return Result.error(Exception('No existe el documento'));
  }

  @override
  Future<Result<ObservacionesNomina>> borrarDocumentoObservaciones(int id) async {
    for (final MapEntry(key: semana, value: documentos) in _documentos.entries) {
      if (documentos.any((documento) => documento.id == id)) {
        documentos.removeWhere((documento) => documento.id == id);
        return getObservacionesNomina(semana);
      }
    }
    return Result.error(Exception('No existe el documento'));
  }

  @override
  Future<Result<ObservacionesNomina>> guardarObservacionesNomina({
    required DateTime semana,
    required String texto,
  }) async {
    _observaciones[_lunes(semana)] = texto.trim();
    return getObservacionesNomina(semana);
  }

  Map<String, AsistenciaDaily> _generateCheckInsForUser(User user, List<DateTime> dates) {
    final Map<String, AsistenciaDaily> asistencia = {};
    for (final day in dates) {
      final dayKey = day.toShortIsoString();
      asistencia[dayKey] = AsistenciaDaily(
        id: 0,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
        user: user,
        attendedAt: day.copyWith(hour: 0, minute: 0, second: 0),
        status: AsistenciaStatus.present,
        minutesLate: 0,
        entryAt: day.copyWith(hour: 7, minute: 0, second: 0),
        exitToLunchAt: day.copyWith(hour: 12, minute: 0, second: 0),
        entryFromLunchAt: day.copyWith(hour: 13, minute: 0, second: 0),
        exitAt: day.copyWith(hour: 17, minute: 0, second: 0),
      );
    }
    return asistencia;
  }
}