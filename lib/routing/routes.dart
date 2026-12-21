import 'package:ri_rh_v2/domain/models/empleados/empleado.dart';
import 'package:ri_rh_v2/domain/models/incidencias/incidencia.dart';
import 'package:ri_rh_v2/domain/models/practicante/practicante.dart';

abstract final class Routes {
  static const home = '/';
  static const login = '/login';
  static const ingreso = '/ingreso';
  static const ingresoManual = '$ingreso/manual';
  static const incidencias = '/incidencias';
  static const pendingIncidencias = '$incidencias-pending';
  static const misIncidencias = '$incidencias-mine';
  static const newIncidencia = ':categoriaId/new';
  static const avisos = '/avisos';
  static const empleados = '/empleados';
  static const newEmpleado = 'new';
  static const expedienteEmpleado = ':empleadoId';
  static const huellas = 'huellas';
  static const practicantes = '/practicantes';
  static const newPracticante = 'new';
  static const expedientePracticante = ':practicanteId';
  static const reportes = '/reportes';
  static const diasFestivos = '/dias-festivos';
  static const reclutamiento = '/reclutamiento';
  // Sección Bajas (solo el líder de RH).
  static const bajas = '/bajas';
  // Uso de la IA de RH (solo usuarios de RH_USO_IA_USUARIOS en el servidor).
  static const usoIA = '/uso-ia';
  static const formatoBajaDeBaja = ':empleadoId/formato-baja';
  static const revisionCandidato = 'candidatos/:candidatoId';
  // Empleado de alta manual que renueva: RH captura sus datos del contrato.
  static const datosContrato = 'contratos/:empleadoId/datos';
  // Empleado de alta manual no renovado: su formato de baja.
  static const formatoBajaEmpleado = 'contratos/:empleadoId/formato-baja';
  // Abre Reclutamiento en la pestaña "Contratos por vencer" (link del correo a RH).
  static const pestanaContratos = 'contratos';
  // Abre Reclutamiento en la pestaña "Faltas" (al volver del reporte).
  static const pestanaFaltas = 'faltas';
  static const evaluacion = '/evaluacion';
  static const evaluacionToken = ':token';
  static const evaluacionPracticante = '/evaluacion-practicante';
  // Sin sesión: solo la jefa que contesta desde el link del correo.
  static const evaluacionPublica = '/evaluacion-publica';
  static const evaluacionPracticantePublica = '/evaluacion-practicante-publica';
  static String newIncidenciaOfCategory(IncidenciaCategory category) => '$incidencias/${category.url}/new';
  static String expedienteOfEmpleado(Empleado empleado) => '$empleados/${empleado.base.id}';
  static String expedienteOfEmpleadoId(int empleadoId) => '$empleados/$empleadoId';
  static String huellasOfEmpleado(Empleado empleado) => '$empleados/${empleado.base.id}/$huellas';
  static String expedienteOfPracticante(Practicante practicante) => '$practicantes/${practicante.base.id}';
  static String huellasOfPracticante(Practicante practicante) => '$practicantes/${practicante.base.id}/$huellas';
  /// `formatoBaja`: abre Revisar directo en la tarjeta del formato de baja.
  static String revisionOfCandidato(int candidatoId, {bool formatoBaja = false}) =>
      '$reclutamiento/candidatos/$candidatoId${formatoBaja ? '?seccion=formato-baja' : ''}';
  static String datosContratoOfEmpleado(int empleadoId) => '$reclutamiento/contratos/$empleadoId/datos';
  static String formatoBajaOfEmpleado(int empleadoId) => '$reclutamiento/contratos/$empleadoId/formato-baja';
  /// El formato de baja de un empleado desde la sección Bajas.
  static String formatoBajaEnBajas(int empleadoId) => '$bajas/$empleadoId/formato-baja';
  static String evaluacionOfToken(String token) => '$evaluacion/$token';
  /// Reporte de asistencia ya en ese día y esa persona (vista Empleados),
  /// con "Volver a Faltas" (Reclutamiento > Faltas > ventana del día).
  static String reporteAsistenciaDeFalta({required int usuarioId, required String nombre, required DateTime fecha}) =>
      Uri(path: reportes, queryParameters: {
        'fecha': '${fecha.year}-${fecha.month.toString().padLeft(2, '0')}-${fecha.day.toString().padLeft(2, '0')}',
        'usuario': '$usuarioId',
        'nombre': nombre,
        'volver': pestanaFaltas,
      }).toString();
  static String evaluacionPracticanteOfToken(String token) => '$evaluacionPracticante/$token';
  /// El login, para regresar a `destino` al iniciar sesion (ver
  /// router.dart::_destinoTrasLogin, que solo acepta Incidencias por revisar
  /// y Mis incidencias).
  static String loginRegresandoA(String destino) =>
      Uri(path: login, queryParameters: {'from': destino}).toString();
}