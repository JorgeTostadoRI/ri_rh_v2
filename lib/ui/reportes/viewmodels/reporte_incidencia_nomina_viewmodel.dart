import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:ri_rh_v2/data/repositories/reportes/reportes_repository.dart';
import 'package:ri_rh_v2/data/services/api/api_client.dart';
import 'package:ri_rh_v2/data/services/logger/app_logger.dart';
import 'package:ri_rh_v2/domain/models/reportes/observaciones_nomina.dart';
import 'package:ri_rh_v2/domain/models/reportes/reporte_incidencia_nomina.dart';
import 'package:ri_rh_v2/domain/models/reportes/semana_nomina.dart';
import 'package:ri_rh_v2/utils/command.dart';
import 'package:ri_rh_v2/utils/result.dart';

typedef AsistenciaCorreccionArgs = ({
  int usuarioId,
  DateTime fecha,
  String campo,
  String valor,
});

/// Lo que cambia de un documento de las observaciones: su nombre y/o su
/// archivo (null = se queda igual).
typedef EditarDocumentoArgs = ({int id, String? nombre, PlatformFile? archivo});

class ReporteIncidenciaNominaViewmodel extends ChangeNotifier {
  final AppLogger _log;
  final ReportesRepository _reportesRepository;

  ReporteIncidenciaNominaViewmodel({
    required this._log,
    required this._reportesRepository,
  }) {
    final today = DateTime.now().copyWith(hour: 0, minute: 0, second: 0, millisecond: 0, microsecond: 0);
    _searchRange = DateTimeRange(start: today, end: today);
    load = Command0(_load)..execute();
    corregir = Command1(_corregir);
    generarPdf = Command0(_generarPdf);
    cargarObservaciones = Command0(_cargarObservaciones);
    guardarObservaciones = Command1(_guardarObservaciones);
    subirDocumento = Command1(_subirDocumento);
    editarDocumento = Command1(_editarDocumento);
    borrarDocumento = Command1(_borrarDocumento);
  }

  late final Command0 load;
  late final Command1<void, AsistenciaCorreccionArgs> corregir;
  late final Command0<String?> generarPdf;
  late final Command0 cargarObservaciones;
  late final Command1<void, String> guardarObservaciones;
  // Los documentos de las observaciones se guardan al momento, aparte del
  // texto.
  late final Command1<void, PlatformFile> subirDocumento;
  late final Command1<void, EditarDocumentoArgs> editarDocumento;
  late final Command1<void, int> borrarDocumento;

  late DateTimeRange _searchRange;
  DateTimeRange get searchRange => _searchRange;
  set searchRange(DateTimeRange value) {
    _searchRange = value;
    // El PDF generado (si habia uno) ya no corresponde al rango
    // seleccionado.
    _pdfUrl = null;
    // Las observaciones tambien son de otra semana; se vuelven a cargar
    // junto con el reporte, igual que la semana de nomina del rango.
    _observaciones = null;
    _observacionesError = false;
    _semana = null;
    notifyListeners();
  }

  // Semana de nomina del rango elegido, como la manda el backend con el
  // reporte (ver SemanaNomina): de lunes a domingo, o de jueves a miercoles
  // desde el cambio. Null mientras carga o si el rango abarca mas de una.
  SemanaNomina? _semana;

  // Ultimo dia de la semana de nomina en curso; se conserva entre cargas.
  DateTime? _semanaActualFin;

  /// Hasta que dia se pueden elegir fechas: el fin de la semana de nomina en
  /// curso (domingo, o miercoles en las de jueves a miercoles), para poder
  /// ir adelantando correcciones de sus dias; antes de la primera carga, el
  /// domingo de esta semana.
  DateTime get ultimoDiaElegible {
    final hoy = DateTime.now();
    final domingo = DateTime(hoy.year, hoy.month, hoy.day + DateTime.sunday - hoy.weekday);
    final fin = _semanaActualFin;
    return fin == null ? domingo : DateTime(fin.year, fin.month, fin.day);
  }

  /// Se puede generar el PDF oficial cuando el rango es una semana de nomina
  /// completa: desde su primer dia y al menos hasta su ultimo dia habil (el
  /// viernes, o el miercoles en las de jueves a miercoles) -- asi se puede
  /// regenerar el mismo dia que se envia, sin esperar a que pase el fin de
  /// semana. Lo decide el backend (SemanaNomina.completa); el PDF siempre es
  /// de la semana completa.
  bool get isFullWeekSelected => _semana?.completa ?? false;

  /// Del primer al ultimo dia de la semana de nomina elegida, solo cuando el
  /// rango es esa semana completa (ver isFullWeekSelected); si no, null.
  DateTimeRange? get semanaCompleta {
    final semana = _semana;
    if (semana == null || !semana.completa) return null;
    DateTime dia(DateTime fecha) => DateTime(fecha.year, fecha.month, fecha.day);
    return DateTimeRange(start: dia(semana.inicio), end: dia(semana.fin));
  }

  ReporteIncidenciaNomina? _reporte;
  ReporteIncidenciaNomina get reporte => _reporte!;

  // URL del PDF ya generado para el rango actual, o null si no se ha
  // generado (o el rango cambio despues de generarlo). Vive aqui (no como
  // estado local del widget) para que sobreviva si la vista se
  // desmonta/reconstruye mientras la generacion sigue en curso (ej. el
  // usuario cambia de tab y regresa).
  String? _pdfUrl;
  String? get pdfUrl => _pdfUrl;

  /// Primer dia de la semana de las observaciones del correo de nomina,
  /// solo cuando el rango elegido cae dentro de una misma semana de nomina
  /// (como el dia de hoy, que es lo que se ve al abrir, o la semana
  /// completa). Con un rango de varias semanas no se sabe de cual
  /// mostrarlas: null. Llega con el reporte (ver _semana).
  DateTime? get semanaDeObservaciones {
    final inicio = _semana?.inicio;
    return inicio == null ? null : DateTime(inicio.year, inicio.month, inicio.day);
  }

  ObservacionesNomina? _observaciones;
  ObservacionesNomina? get observaciones => _observaciones;

  bool _observacionesError = false;
  bool get observacionesError => _observacionesError;

  Future<Result<void>> _load() async {
    _log.debug('Search: $_searchRange');

    final requestedRange = _searchRange;
    final result = await _reportesRepository.getReporteIncidenciaNomina(
      requestedRange.start,
      requestedRange.end,
    );
    // Cambio el rango mientras cargaba (el load.execute() de ese cambio se
    // descarta porque este seguia corriendo): la respuesta -- y su semana
    // de nomina, que habilita "Generar PDF" -- es del rango anterior. Se
    // pide la del rango actual.
    if (_searchRange != requestedRange) return _load();
    switch (result) {
      case Error():
        _log.warning(
          'Failed to fetch incidencia nomina report',
          error: result.error,
        );
        return Result.error(result.error);
      case Ok():
    }
    _reporte = result.value;
    _semana = result.value.semana;
    _semanaActualFin = result.value.semanaActualFin ?? _semanaActualFin;

    notifyListeners();
    // Si fallan, el reporte se ve igual; la tarjeta ofrece reintentar.
    await _cargarObservaciones();
    return const Result.ok(null);
  }

  Future<Result<void>> _cargarObservaciones() async {
    final semana = semanaDeObservaciones;
    if (semana == null) {
      _observaciones = null;
      _observacionesError = false;
      notifyListeners();
      return const Result.ok(null);
    }

    final result = await _reportesRepository.getObservacionesNomina(semana);
    // Cambio la semana mientras se cargaban: ya no corresponden.
    if (semanaDeObservaciones != semana) return const Result.ok(null);
    switch (result) {
      case Error():
        _log.warning('Failed to fetch observaciones nomina', error: result.error);
        _observaciones = null;
        _observacionesError = true;
        notifyListeners();
        return Result.error(result.error);
      case Ok():
    }
    _observaciones = result.value;
    _observacionesError = false;
    notifyListeners();
    return const Result.ok(null);
  }

  Future<Result<void>> _guardarObservaciones(String texto) async {
    final semana = _observaciones?.semana ?? semanaDeObservaciones;
    if (semana == null) {
      return Result.error(Exception('Elige una sola semana para escribir sus observaciones'));
    }
    final result = await _reportesRepository.guardarObservacionesNomina(semana: semana, texto: texto);
    switch (result) {
      case Error():
        _log.warning('Failed to save observaciones nomina', error: result.error);
        // Si fue porque el correo ya salio, se recargan para que la
        // tarjeta quede como enviada.
        if (result.error case ApiException(statusCode: 409)) {
          await _cargarObservaciones();
        }
        return Result.error(result.error);
      case Ok():
    }
    if (semanaDeObservaciones == semana) {
      _observaciones = result.value;
      _observacionesError = false;
      notifyListeners();
    }
    return const Result.ok(null);
  }

  /// Mensaje para el usuario cuando no se pudieron guardar.
  static String mensajeAlGuardarObservaciones(Object error) {
    if (error case ApiException(statusCode: 409, data: {'message': final String mensaje})) {
      return mensaje;
    }
    return 'No se pudieron guardar las observaciones';
  }

  Future<Result<void>> _subirDocumento(PlatformFile archivo) {
    final semana = _observaciones?.semana ?? semanaDeObservaciones;
    if (semana == null) {
      return Future.value(Result.error(Exception('Elige una sola semana para adjuntarle documentos')));
    }
    return _conDocumentos(
      semana,
      _reportesRepository.subirDocumentoObservaciones(semana: semana, archivo: archivo),
      'Failed to upload documento observaciones nomina',
    );
  }

  Future<Result<void>> _editarDocumento(EditarDocumentoArgs args) {
    final semana = _observaciones?.semana;
    if (semana == null) return Future.value(Result.error(Exception('No hay observaciones cargadas')));
    return _conDocumentos(
      semana,
      _reportesRepository.editarDocumentoObservaciones(id: args.id, nombre: args.nombre, archivo: args.archivo),
      'Failed to edit documento observaciones nomina',
    );
  }

  Future<Result<void>> _borrarDocumento(int id) {
    final semana = _observaciones?.semana;
    if (semana == null) return Future.value(Result.error(Exception('No hay observaciones cargadas')));
    return _conDocumentos(
      semana,
      _reportesRepository.borrarDocumentoObservaciones(id),
      'Failed to delete documento observaciones nomina',
    );
  }

  // El backend regresa las observaciones completas (texto y documentos); se
  // toman si siguen siendo de la semana que se ve.
  Future<Result<void>> _conDocumentos(
    DateTime semana,
    Future<Result<ObservacionesNomina>> pedido,
    String alFallar,
  ) async {
    final result = await pedido;
    switch (result) {
      case Error():
        _log.warning(alFallar, error: result.error);
        return Result.error(result.error);
      case Ok():
    }
    if (semanaDeObservaciones == semana) {
      _observaciones = result.value;
      _observacionesError = false;
      notifyListeners();
    }
    return const Result.ok(null);
  }

  /// Mensaje para el usuario cuando falla algo con un documento: el que
  /// manda el backend (ej. "Ese tipo de archivo no se acepta") o [siNo].
  static String mensajeDeDocumento(Object error, String siNo) {
    if (error case ApiException(data: {'message': final String mensaje})) return mensaje;
    return siNo;
  }

  Future<Result<void>> _corregir(AsistenciaCorreccionArgs args) async {
    final result = await _reportesRepository.corregirAsistencia(
      usuarioId: args.usuarioId,
      fecha: args.fecha,
      campo: args.campo,
      valor: args.valor,
    );
    switch (result) {
      case Error():
        _log.warning('Failed to correct asistencia', error: result.error);
        return Result.error(result.error);
      case Ok():
    }

    // No se usa load.execute() aqui a proposito: load y corregir son
    // Commands separados con su propio candado de reentrancia -- si un
    // usuario cambia el rango de fechas (dispara load.execute() desde la
    // UI) mientras una correccion sigue guardando, ese load quedaria
    // silenciosamente descartado por seguir "corriendo" el de aqui adentro.
    // Se refresca directo contra el repositorio en su lugar.
    final reloadResult = await _reportesRepository.getReporteIncidenciaNomina(
      _searchRange.start,
      _searchRange.end,
    );
    switch (reloadResult) {
      case Error():
        // La correccion en si ya se guardo del lado del backend en este
        // punto -- si solo el refresco posterior falla, no se debe
        // reportar la correccion como fallida (el usuario reintentaria y
        // crearia una correccion duplicada para un cambio que ya aplico).
        // La tabla se queda mostrando el valor viejo hasta el proximo
        // refresco exitoso.
        _log.warning('Failed to refresh incidencia nomina report after correction', error: reloadResult.error);
        return const Result.ok(null);
      case Ok():
    }
    _reporte = reloadResult.value;
    notifyListeners();

    return const Result.ok(null);
  }

  Future<Result<String?>> _generarPdf() async {
    // Se captura el rango vigente al iniciar la solicitud: si cambia antes
    // de que la respuesta llegue, el PDF generado ya no corresponde al
    // rango que se esta viendo y no debe mostrarse.
    final requestedRange = _searchRange;
    final result = await _reportesRepository.generarReporteIncidenciaNomina(
      date: requestedRange.start,
      force: true,
    );
    switch (result) {
      case Error():
        _log.warning('Failed to generate incidencia nomina PDF', error: result.error);
        return Result.error(result.error);
      case Ok():
    }
    if (_searchRange == requestedRange) {
      _pdfUrl = result.value;
      notifyListeners();
    }
    return Result.ok(result.value);
  }
}
