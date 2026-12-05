import 'package:file_picker/file_picker.dart';
import 'package:ri_rh_v2/domain/models/credenciales_generadas/credenciales_generadas.dart';
import 'package:ri_rh_v2/domain/models/vacantes/candidato_detalle.dart';
import 'package:ri_rh_v2/domain/models/vacantes/formato_baja.dart';
import 'package:ri_rh_v2/domain/models/vacantes/solicitud_vacante.dart';
import 'package:ri_rh_v2/utils/result.dart';

typedef DetalleContratacionParams = ({
  int id,
  double? salarioDiario,
  double? montoRetencionInfonavit,
  DateTime? fechaIngreso,
  String tipoContrato,
  /// Solo para tipoContrato "determinado".
  int? duracionDias,
  String tipoJornada,
  String rotacionDetalle,
  String diasLaborados,
  String diaDescanso,
  String? horaEntrada,
  String? horaComidaInicio,
  String? horaComidaFin,
  String? horaSalida,
  String formaPago,
  String modalidadPago,
  String bonoAsistencia,
  String bonoPuntualidad,
  bool? valesDespensaMonedero,
  bool? percibeComisiones,
  String comisionesDetalle,
  String herramientas,
  bool entregaEquipo,
  List<CandidatoEquipo> equiposEntregados,
});

/// Reclutamiento > Faltas: una persona con faltas injustificadas en los
/// últimos 30 días (ver ri_rh/faltas.py en el backend). Trae lo necesario
/// para prellenar la solicitud de vacante para reemplazarla.
typedef FaltasPersona = ({
  int usuarioId,
  String nombre,
  /// 'empleado' o 'practicante'.
  String tipo,
  int? puestoId,
  String puestoNombre,
  String rol,
  String area,
  int? turnoId,
  String turnoNombre,
  /// null: no tiene jefe directo asignado (no se puede pedir la vacante).
  int? jefeId,
  String jefeNombre,
  List<DateTime> faltas,
  /// Vacante de reemplazo ya pedida en el periodo (sin contar rechazadas).
  ({int id, String estatus})? vacante,
});

typedef Faltas30Dias = ({DateTime desde, DateTime hasta, int umbral, List<FaltasPersona> personas});

/// Detalle de un día de una persona (ventana al tocar la fecha de una falta).
typedef FaltaDia = ({
  DateTime fecha,
  String nombre,
  /// Código de AsistenciaDaily (ej. 'absent'); null si no hay registro.
  String? estatus,
  String estatusNombre,
  List<({String tipoNombre, String hora})> checadas,
  List<({String tipo, String estado, DateTime inicio, DateTime fin, String motivo})> incidencias,
  List<({String campo, String anterior, String nuevo, String editadoPor, DateTime creada})> correcciones,
});

abstract class VacantesRepository {
  /// Solicitudes de vacante hechas por el usuario en sesión (Dirección/admin
  /// ve todas; cualquier otro líder solo ve las propias — lo decide el
  /// backend).
  Future<Result<List<SolicitudVacante>>> getSolicitudes();

  /// Cuántas solicitudes esperan que Dirección las apruebe o rechace -- la
  /// notificación de "Reclutamiento" de Dirección (solo Dirección).
  Future<Result<int>> getSolicitudesPendientesCount();

  /// Reclutamiento > Faltas (solo RH).
  Future<Result<Faltas30Dias>> getFaltas30Dias();

  /// Detalle de [fecha] de [usuarioId] (solo RH).
  Future<Result<FaltaDia>> getFaltaDia(int usuarioId, DateTime fecha);

  /// Pide la vacante para reemplazar a [usuarioId] (4+ faltas en 30 días).
  /// La solicitud queda a nombre de su jefe directo aunque la pida RH.
  Future<Result<SolicitudVacante>> solicitarVacanteReemplazo({
    required int usuarioId,
    required int puestoId,
    required String rol,
    required int cantidad,
    required String area,
    required int turnoId,
    required String justificacion,
  });

  /// Solicita una vacante para un puesto. El backend asigna el solicitante
  /// (usuario en sesión) y el estatus inicial ('pendiente').
  Future<Result<SolicitudVacante>> createSolicitud({
    required int puestoId,
    required String rol,
    required int cantidad,
    required String area,
    required int turnoId,
    required String justificacion,
  });

  /// Edita los campos de una solicitud ya creada. Solo Dirección puede
  /// hacerlo (lo valida el backend).
  Future<Result<SolicitudVacante>> updateSolicitud({
    required int id,
    required int puestoId,
    required String rol,
    required int cantidad,
    required String area,
    required int turnoId,
    required String justificacion,
  });

  /// Acepta o rechaza una solicitud. Solo Dirección puede hacerlo (lo
  /// valida el backend).
  Future<Result<SolicitudVacante>> cambiarEstatus(int id, String estatus);

  /// Inicia un candidato (Fase E) para una solicitud ya aceptada: adjunta su
  /// carta oferta y encola el correo con el link para que llene sus datos.
  /// Se puede llamar varias veces sobre la misma solicitud si `cantidad > 1`.
  /// Solo líder de RH puede hacerlo (lo valida el backend).
  Future<Result<SolicitudVacante>> iniciarCandidato({
    required int id,
    required String nombre,
    required String correo,
    required PlatformFile cartaOferta,
  });

  /// Candidato que todavía no completa su formulario (link vigente o ya
  /// vencido): le da otros 3 días y le vuelve a mandar el correo, sin
  /// perder lo que ya capturó. Regresa la solicitud actualizada.
  Future<Result<SolicitudVacante>> reenviarInvitacion(int candidatoId);

  /// Candidato que ya no sigue: libera su lugar en la vacante y su link
  /// deja de funcionar. Regresa la solicitud actualizada.
  Future<Result<SolicitudVacante>> cancelarCandidato(int candidatoId);

  /// Solo en la contratación de un practicante: en vez de aprobar o
  /// rechazar, Dirección le regresa la evaluación al jefe con un comentario.
  Future<Result<SolicitudVacante>> retroalimentar(int id, String comentario);

  /// Dirección ya aprobó contratar a un practicante: RH le manda el link al
  /// portal, prellenado con su expediente (en vez de "Iniciar candidato").
  Future<Result<SolicitudVacante>> iniciarContratacionPracticante({
    required int id,
    required String correo,
    required PlatformFile cartaOferta,
  });

  /// Fase F: detalle completo de un candidato (sus datos/documentos ya
  /// llenados, de solo lectura, más los "Detalles de contratación") para
  /// que RH lo revise.
  Future<Result<CandidatoDetalle>> getCandidatoDetalle(int id);

  /// Guarda los "Detalles de contratación" que RH llena antes de solicitar
  /// el contrato (salario, fecha de alta, horario, equipo a entregar, etc.).
  Future<Result<CandidatoDetalle>> actualizarDetalleContratacion(DetalleContratacionParams params);

  /// Genera la solicitud de contrato y la manda por correo a los abogados. Solo se puede hacer una vez por candidato.
  Future<Result<CandidatoDetalle>> solicitarContrato(int id);

  /// Rechaza manualmente la documentación de un candidato ya completado
  /// (independiente de la IA) -- lo regresa a "iniciado", con el link
  /// reabierto y el motivo visible para que lo corrija.
  Future<Result<CandidatoDetalle>> rechazarDocumentacion(int id, String motivo);

  /// Genera la Solicitud de contrato con lo que ya esté guardado y regresa
  /// dónde descargarla -- para que RH la revise antes de decidir solicitar el contrato de verdad. No manda
  /// correo ni marca nada, se puede llamar las veces que haga falta.
  Future<Result<VistaPreviaDocumentos>> obtenerVistaPreviaDocumentos(int id);

  /// Fase G: RH sube el contrato ya firmado -- crea el Empleado (y su
  /// Usuarios vinculado) real a partir de todo lo que el candidato ya trae.
  /// Rol y departamento(s) no se piden aquí, el backend los resuelve solo
  /// desde la solicitud/puesto. Solo se puede hacer una vez por candidato.
  Future<Result<AltaCompletada>> completarAltaCandidato(int id, CompletarAltaParams params);

  /// Formato de BAJAS de un contratado al que su jefe no renovó: con lo que
  /// RH ya guardó o, la primera vez, lo que ya tiene el sistema.
  Future<Result<FormatoBaja>> getFormatoBaja(int id);

  /// Guarda lo que lleva RH del formato, sin enviarlo.
  Future<Result<FormatoBaja>> guardarFormatoBaja(int id, FormatoBajaDatos datos);

  /// Genera el PDF con estos datos para revisarlo; no guarda ni manda nada.
  Future<Result<VistaPreviaDocumentos>> vistaPreviaFormatoBaja(int id, FormatoBajaDatos datos);

  /// Genera el formato (punto 3 en blanco) y se lo manda a las abogadas. Si
  /// ya se les había mandado, se reenvía corregido y el link anterior deja
  /// de servir.
  Future<Result<FormatoBaja>> enviarFormatoBaja(int id, FormatoBajaDatos datos);
}

typedef VistaPreviaDocumentos = ({String url, String nombreArchivo});

typedef CompletarAltaParams = ({PlatformFile contratoFirmado, DateTime? fechaAlta});

typedef AltaCompletada = ({int empleadoId, String nombreCompleto, CredencialesGeneradas? credenciales});
