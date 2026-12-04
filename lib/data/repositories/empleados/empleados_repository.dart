import 'package:file_picker/file_picker.dart';
import 'package:ri_rh_v2/data/services/api/api_client.dart';
import 'package:ri_rh_v2/domain/models/credenciales_generadas/credenciales_generadas.dart';
import 'package:ri_rh_v2/domain/models/departamento/departamento.dart';
import 'package:ri_rh_v2/domain/models/empleados/datos_contrato.dart';
import 'package:ri_rh_v2/domain/models/empleados/empleado.dart';
import 'package:ri_rh_v2/domain/models/empleados/tipo_contrato.dart';
import 'package:ri_rh_v2/domain/models/puestos/puesto.dart';
import 'package:ri_rh_v2/domain/models/vacantes/formato_baja.dart';
import 'package:ri_rh_v2/utils/result.dart';
import 'package:ri_rh_v2/domain/models/baja_abandono/revision_abandono.dart';

abstract class EmpleadosRepository {
  Future<Result<List<Empleado>>> getEmpleados();

  Future<Result<Empleado>> getEmpleado(int id);

  /// Forces the next [getEmpleados]/[getEmpleado] call to fetch fresh data
  /// instead of returning a cached result.
  void invalidateCache();

  /// Transitions an empleado through its lifecycle (activo, proceso de
  /// finiquito, finiquitado). Returns a confirmation message from the
  /// backend (e.g. unpaid nominas removed as a side effect). Al pasar a
  /// proceso de finiquito, `motivoBaja` es obligatorio (lo exige el backend).
  Future<Result<String>> cambiarEstatus(int empleadoId, EmpleadoEstatus nuevoEstatus, {
    String? motivoBaja,
    DateTime? fechaBaja,
    PlatformFile? cartaRenuncia,
    PlatformFile? finiquitoFirmado,
    PlatformFile? bajaImss,
    PlatformFile? comprobanteTransferencia,
    PlatformFile? convenioTerminacion,
  });

  /// Da de alta un nuevo Empleado. El backend crea y vincula un Usuarios
  /// automáticamente; si vino generado, el resultado trae
  /// `credencialesGeneradas` poblado (una sola vez).
  Future<Result<Empleado>> createEmpleado(EmpleadoCreateParams params);

  /// Tipo de contrato y fecha de terminación de un empleado dado de alta con
  /// "Nuevo empleado" que no los tiene. Se capturan una sola vez.
  Future<Result<void>> capturarContrato(int empleadoId, TipoContrato tipo, DateTime? fechaTerminacion);

  /// Catálogo de puestos disponibles para el formulario de alta.
  Future<Result<List<Puesto>>> getPuestos();

  /// Crea un puesto nuevo en el catálogo (para cuando no existe el que se
  /// necesita al dar de alta).
  Future<Result<Puesto>> createPuesto(
    String nombre,
    String tipos, {
    String? rol,
    String? responsabilidades,
    List<int>? departamentoIds,
    List<PreguntaPuesto>? preguntas,
  });

  /// Adjunta/reemplaza el archivo de tabulador salarial (Excel) de un
  /// puesto ya creado.
  Future<Result<Puesto>> uploadTabuladorSalarial(int puestoId, PlatformFile file);

  /// Edita un puesto existente del catálogo.
  Future<Result<Puesto>> updatePuesto(
    int id, {
    required String nombre,
    required String tipos,
    String? rol,
    String? responsabilidades,
    List<int>? departamentoIds,
    List<PreguntaPuesto>? preguntas,
  });

  /// Elimina un puesto del catálogo. Falla si tiene empleados o
  /// practicantes/residentes asignados (el backend lo protege).
  Future<Result<void>> deletePuesto(int id);

  /// Catálogo de departamentos, para asignarle uno al Usuarios que se crea
  /// al dar de alta.
  Future<Result<List<Departamento>>> getDepartamentos();

  /// Regenera la contraseña del Usuarios vinculado a este empleado,
  /// invalidando la anterior. Se muestra una sola vez.
  Future<Result<CredencialesGeneradas>> regenerarPassword(int empleadoId);

  /// Últimos 4 días laborables según el checador, para decidir si se puede
  /// "Forzar baja por abandono" (ver RevisionAbandono).
  Future<Result<RevisionAbandono>> revisionAbandono(int empleadoId);

  /// Cierra el proceso de baja sin documentos de separación -- el backend
  /// vuelve a revisar los 4 días y genera la constancia de inasistencias.
  Future<Result<void>> bajaPorAbandono(BajaAbandonoParams params);

  /// Para la pestaña "Altas IMSS" de Reclutamiento: todos los empleados
  /// que vienen de una vacante, cada uno con su paso de Fase 2 (el envío al
  /// contador es automático cada viernes -- no hay botón manual).
  Future<Result<List<AltaImssItem>>> getAltasImssLista();

  /// Genera (o regenera) solo el PDF individual de "Solicitud de alta de
  /// trabajador" de un empleado, para revisar/descargar sin mandar nada.
  Future<Result<VistaPreviaAltaImss>> obtenerVistaPreviaAltaImss(int empleadoId);

  /// RH sube el acuse de aceptación de alta del IMSS que le mandó el
  /// contador por fuera del sistema -- se archiva en el expediente.
  Future<Result<void>> subirAltaImss(int empleadoId, PlatformFile archivo);

  /// Actividad 18: RH sube y archiva el contrato definitivo ya firmado
  /// (solo aplica a empleados con contrato "determinado", una vez vencido
  /// su periodo de prueba/capacitación).
  Future<Result<void>> subirContratoDefinitivo(int empleadoId, PlatformFile archivo);

  /// Actividad 15: cuántos empleados con contrato "determinado" están a 7
  /// días o menos de que venza su periodo de prueba/capacitación y todavía
  /// no contesta el jefe -- para el badge de "Reclutamiento" en el sidebar.
  /// `total` es el del menú; `faltas`, el de la pestaña "Faltas" (3 o más
  /// faltas en 30 días sin vacante pedida), y el resto es de "Pendientes".
  Future<Result<PendientesReclutamiento>> getEvaluacionesPendientesCount();

  /// Pestaña "Contratos por vencer" de Reclutamiento (solo líder de RH): los
  /// empleados de alta manual con contrato que vence, el más próximo
  /// primero, en qué va su evaluación y qué contestó el jefe.
  Future<Result<List<ContratoPorVencerItem>>> getContratosPorVencer();

  /// Pendientes de Reclutamiento: los empleados de alta manual de los que el
  /// usuario en sesión es jefe directo y que esperan su evaluación.
  Future<Result<List<EmpleadoPorEvaluarItem>>> getMisEvaluacionesPendientes();

  /// "Datos del contrato" de un empleado de alta manual al que su jefe le
  /// contestó "renovar": lo que RH captura + lo que ya trae el expediente.
  Future<Result<DatosContratoEmpleado>> getDatosContrato(int empleadoId);

  /// Guarda lo capturado (aunque falten datos) sin mandar nada.
  Future<Result<DatosContratoEmpleado>> guardarDatosContrato(int empleadoId, DatosContratoCaptura captura);

  /// El Word que se mandaría a las abogadas, con lo ya guardado.
  Future<Result<VistaPreviaAltaImss>> vistaPreviaDatosContrato(int empleadoId);

  /// Manda a las abogadas la solicitud del contrato nuevo (indeterminado).
  Future<Result<DatosContratoEmpleado>> solicitarContratoManual(int empleadoId);

  /// Formato de baja de un empleado de alta manual al que su jefe no
  /// renovó -- mismo flujo que el de un candidato contratado.
  Future<Result<FormatoBaja>> getFormatoBaja(int empleadoId);

  /// Lo guarda sin enviarlo.
  Future<Result<FormatoBaja>> guardarFormatoBaja(int empleadoId, FormatoBajaDatos datos);

  /// El PDF con lo que está en pantalla, sin guardar ni mandar nada.
  Future<Result<VistaPreviaAltaImss>> vistaPreviaFormatoBaja(int empleadoId, FormatoBajaDatos datos);

  /// Lo genera y se lo manda a las abogadas (o se los reenvía corregido).
  Future<Result<FormatoBaja>> enviarFormatoBaja(int empleadoId, FormatoBajaDatos datos);

  /// Actividad 16: el jefe directo consulta, desde su propia pantalla,
  /// los datos de la evaluación pendiente de un empleado (por el token que
  /// le llegó por correo o por el botón "Evaluación pendiente" del panel
  /// de RH). `publica`: sin sesión, solo para la jefa que contesta desde el
  /// link del correo (ver ri_rh/evaluacion_sin_sesion.py en el backend).
  Future<Result<EvaluacionDetalle>> getEvaluacionDetalle(String token, {bool publica = false});

  /// Actividad 16: el jefe contesta -- "renovar" le pide de inmediato el
  /// contrato nuevo a los abogados; "no renovar" deja pendiente que RH suba
  /// el formato de baja (con eso se les avisa). `motivo` es
  /// obligatorio cuando `respuesta` es `noRenovar`.
  Future<Result<void>> responderEvaluacion(String token, EvaluacionRespuesta respuesta, {String? motivo, bool publica = false});
}

/// Paso de "Fase 2" (seguimiento posterior a la contratación) en el que va
/// un empleado -- separado de los 6 pasos de reclutamiento (`CandidatoStage`).
/// Los pasos 3 (`evaluacionPendiente`/`evaluacionRespondida`) y 4
/// (`contratoFirmado`/`bajaIniciada`) solo aplican cuando
/// `AltaImssItem.fase2TotalSteps` es 4 (contrato "determinado"); con 2
/// pasos el seguimiento termina en `archivado`.
enum Fase2Stage {
  pendienteEnvio,
  enviado,
  archivado,
  evaluacionPendiente,
  evaluacionRespondida,
  contratoFirmado,
  bajaIniciada,
}

/// Actividad 16: respuesta del jefe directo sobre un contrato "determinado"
/// que está por vencer -- null mientras no haya contestado.
enum EvaluacionRespuesta { renovar, noRenovar }

/// En qué va el formato de baja de un no renovado: RH lo tiene que subir,
/// las abogadas lo tienen que llenar (desde el link de su correo), o ya se
/// mandó lleno a los contadores. null si no aplica o si se avisó a las
/// abogadas antes de que existiera el formato.
enum FormatoBajaEstado {
  pendiente('pendiente'),
  conAbogadas('con_abogadas'),
  /// Ya con el punto 3: se les pidió el finiquito a los contadores.
  conContadores('con_contadores'),
  /// Los contadores subieron el finiquito y se mandó a las abogadas.
  finiquitoRecibido('finiquito_recibido');

  const FormatoBajaEstado(this.valor);

  final String valor;

  static FormatoBajaEstado? deValor(Object? valor) {
    for (final estado in values) {
      if (estado.valor == valor) return estado;
    }
    return null;
  }
}

typedef AltaImssItem = ({
  int id,
  String nombreCompleto,
  String puesto,
  DateTime fechaAlta,
  Fase2Stage fase2Stage,
  int fase2TotalSteps,
  DateTime? fechaVencimientoPeriodo,
  bool evaluacionPendiente,
  EvaluacionRespuesta? evaluacionRespuesta,
  String evaluacionMotivoNoRenovacion,
  DateTime? evaluacionRespondidaEn,
  String evaluacionToken,
  FormatoBajaEstado? formatoBaja,
  /// El formato lleno que se mandó a los contadores.
  String? formatoBajaLlenoUrl,
  /// El finiquito que subieron los contadores (PDF o Excel).
  String? finiquitoUrl,
});

typedef VistaPreviaAltaImss = ({String url, String nombreArchivo});

typedef EvaluacionDetalle = ({
  String nombreCompleto,
  String puesto,
  DateTime? fechaVencimientoPeriodo,
  EvaluacionRespuesta? evaluacionRespuesta,
  String evaluacionMotivoNoRenovacion,
  DateTime? evaluacionRespondidaEn,
  // False si se dio de alta a mano: "renovar" no le pide el contrato a las
  // abogadas de inmediato, RH completa sus datos antes.
  bool vieneDeReclutamiento,
});

/// En qué va un empleado de alta manual con contrato que vence: todavía
/// lejos de vencer (`enCurso`), a 7 días o menos sin respuesta del jefe
/// (`evaluacionPendiente`), o ya con su respuesta.
enum EtapaContratoPorVencer { enCurso, evaluacionPendiente, renovar, noRenovar }

/// Números de Reclutamiento para RH (ver getEvaluacionesPendientesCount).
typedef PendientesReclutamiento = ({int total, int faltas});

typedef ContratoPorVencerItem = ({
  int id,
  String nombreCompleto,
  String puesto,
  TipoContrato? tipoContrato,
  DateTime fechaTerminacion,
  String jefe,
  EtapaContratoPorVencer etapa,
  DateTime? evaluacionNotificadaEn,
  String evaluacionMotivo,
  DateTime? evaluacionRespondidaEn,
  /// "Renovar": cuándo se le mandó a las abogadas la solicitud del contrato
  /// nuevo; null mientras RH no complete sus datos del contrato.
  DateTime? contratoSolicitadoEn,
  /// "No renovar": en qué va su formato de baja.
  FormatoBajaEstado? formatoBaja,
  /// El formato lleno por las abogadas que se mandó a los contadores.
  String? formatoBajaLlenoUrl,
  /// El finiquito que subieron los contadores.
  String? finiquitoUrl,
  /// No renovado que ya pasó a proceso de finiquito (sigue en la lista
  /// hasta que se le da de baja).
  bool enProcesoFiniquito,
  /// Solo para su jefe directo y mientras la evaluación esté pendiente:
  /// el chip "Evaluación pendiente" para contestarla.
  String? evaluacionTokenJefe,
  /// Su fecha de alta en el sistema y el turno (Horario) que tiene
  /// asignado -- el encabezado de su tarjeta en Pendientes.
  DateTime? fechaAlta,
  int? turno,
});

/// Empleado de alta manual que espera la evaluación del usuario en sesión
/// (su jefe directo); en Pendientes se dibuja como la tarjeta de una
/// solicitud con su candidato.
typedef EmpleadoPorEvaluarItem = ({
  int id,
  String nombreCompleto,
  String puesto,
  TipoContrato? tipoContrato,
  DateTime? fechaTerminacion,
  String evaluacionToken,
  /// Su fecha de alta en el sistema y el turno (Horario) que tiene
  /// asignado -- van en el encabezado, como en una solicitud.
  DateTime? fechaAlta,
  int? turno,
});
