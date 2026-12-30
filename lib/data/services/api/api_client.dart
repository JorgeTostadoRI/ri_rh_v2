import 'dart:io';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:file_picker/file_picker.dart';
import 'package:http_parser/http_parser.dart';
import 'package:ri_rh_v2/data/services/api/models/asistencia/asistencia_api_model.dart';
import 'package:ri_rh_v2/data/services/api/models/empleado/empleado_api_model.dart';
import 'package:ri_rh_v2/data/services/api/models/huella/huella_api_model.dart';
import 'package:ri_rh_v2/data/services/api/models/incidencia/incidencia_api_model.dart';
import 'package:ri_rh_v2/domain/models/incidencias/hora_por_hora_resumen.dart';
import 'package:ri_rh_v2/data/services/api/models/practicante/practicante_api_model.dart';
import 'package:ri_rh_v2/data/services/api/models/reportes/asistencia/reporte_asistencia_response.dart';
import 'package:ri_rh_v2/data/services/api/models/reportes/incidencia_nomina/reporte_incidencia_nomina_response.dart';
import 'package:ri_rh_v2/domain/models/avisos/aviso.dart';
import 'package:ri_rh_v2/domain/models/bajas/baja.dart';
import 'package:ri_rh_v2/domain/models/uso_ia/uso_ia.dart';
import 'package:ri_rh_v2/domain/models/baja_abandono/revision_abandono.dart';
import 'package:ri_rh_v2/domain/models/credenciales_generadas/credenciales_generadas.dart';
import 'package:ri_rh_v2/domain/models/departamento/departamento.dart';
import 'package:ri_rh_v2/domain/models/dias_festivos/dia_festivo.dart';
import 'package:ri_rh_v2/domain/models/empleados/datos_contrato.dart';
import 'package:ri_rh_v2/domain/models/empleados/empleado.dart';
import 'package:ri_rh_v2/domain/models/empleados/tipo_contrato.dart';
import 'package:ri_rh_v2/domain/models/horario/horario.dart';
import 'package:ri_rh_v2/domain/models/practicante/practicante.dart';
import 'package:ri_rh_v2/domain/models/puestos/puesto.dart';
import 'package:ri_rh_v2/domain/models/reportes/observaciones_nomina.dart';
import 'package:ri_rh_v2/domain/models/query/incidencia/incidencia_query.dart';
import 'package:ri_rh_v2/domain/models/query/user/user_query.dart';
import 'package:ri_rh_v2/domain/models/signature/signature.dart';
import 'package:ri_rh_v2/domain/models/universidad/universidad.dart';
import 'package:ri_rh_v2/domain/models/user/user.dart';
import 'package:ri_rh_v2/domain/models/vacantes/formato_baja.dart';
import 'package:ri_rh_v2/data/repositories/empleados/empleados_repository.dart';
import 'package:ri_rh_v2/data/repositories/practicantes/practicantes_repository.dart';
import 'package:ri_rh_v2/data/repositories/vacantes/vacantes_repository.dart';
import 'package:ri_rh_v2/domain/models/vacantes/candidato_detalle.dart';
import 'package:ri_rh_v2/domain/models/vacantes/solicitud_vacante.dart';
import 'package:ri_rh_v2/utils/datetime_extensions.dart';
import 'package:ri_rh_v2/utils/mediatype.dart';
import 'package:ri_rh_v2/utils/result.dart';

typedef AuthHeaderProvider = String? Function();

/// Datos para dar de alta un nuevo Empleado. Agrupa los 13 campos que el
/// backend exige + correo opcional (solo se usa para crear el Usuarios
/// vinculado, no se persiste en el Empleado) + los 17 documentos opcionales
/// del alta (no incluye los 5 exclusivos del flujo de finiquito).
class EmpleadoCreateParams {
  EmpleadoCreateParams({
    required this.nombreCompleto,
    required this.fechaNacimiento,
    required this.escolaridad,
    required this.salarioDiario,
    required this.clabeInterbancaria,
    required this.numeroContacto,
    required this.contactoEmergencia,
    required this.rfc,
    required this.curp,
    required this.numeroSeguroSocial,
    required this.direccionCompleta,
    required this.montoRetencionInfonavit,
    required this.puestoId,
    required this.telefono,
    this.correo,
    this.departamentoIds,
    this.rol,
    this.fechaAlta,
    required this.fechaIngreso,
    this.tipoContrato,
    this.fechaTerminacionContrato,
    this.identificacionOficial,
    this.actaNacimiento,
    this.constanciaEstudio,
    this.estadoCuenta,
    this.constanciaSituacionFiscal,
    this.pdfCurp,
    this.comprobanteNss,
    this.altaImss,
    this.comprobanteDomicilio,
    this.avisoRetencionInfonavit,
    this.cartaRecomendacion1,
    this.cartaRecomendacion2,
    this.cartaRecomendacion3,
    this.cartaNoAntecedentesPenales,
    this.contratoLaboral,
    this.curriculumVitae,
    this.cartaOferta,
    this.examenMedico,
  });

  final String nombreCompleto;
  final DateTime fechaNacimiento;
  final Escolaridad escolaridad;
  final double salarioDiario;
  final String clabeInterbancaria;
  final String numeroContacto;
  final String contactoEmergencia;
  final String rfc;
  final String curp;
  final String numeroSeguroSocial;
  final String direccionCompleta;
  final double montoRetencionInfonavit;
  final int puestoId;
  /// Teléfono propio del Usuarios que se crea y vincula al dar de alta. No
  /// es un campo del Empleado (numero_contacto/contacto_emergencia son del
  /// contacto de emergencia, no del propio empleado).
  final String telefono;
  final String? correo;
  /// IDs de Departamento (permitidos) para el Usuarios que se crea y vincula
  /// al dar de alta. No es un campo del Empleado. El primero de la lista se
  /// usa también como departamento principal del Usuarios.
  final List<int>? departamentoIds;
  /// Rol (de `Usuarios.PUESTOS`) para ese mismo Usuarios. No es un campo del
  /// Empleado.
  final String? rol;
  /// Por default el backend usa la fecha de hoy si se omite.
  final DateTime? fechaAlta;
  /// Primer día que trabaja (no antes de [fechaAlta]). Antes de esa fecha
  /// el cálculo de asistencia no le marca faltas.
  final DateTime fechaIngreso;
  final TipoContrato? tipoContrato;
  /// Solo si el contrato vence.
  final DateTime? fechaTerminacionContrato;

  final PlatformFile? identificacionOficial;
  final PlatformFile? actaNacimiento;
  final PlatformFile? constanciaEstudio;
  final PlatformFile? estadoCuenta;
  final PlatformFile? constanciaSituacionFiscal;
  final PlatformFile? pdfCurp;
  final PlatformFile? comprobanteNss;
  final PlatformFile? altaImss;
  final PlatformFile? comprobanteDomicilio;
  final PlatformFile? avisoRetencionInfonavit;
  final PlatformFile? cartaRecomendacion1;
  final PlatformFile? cartaRecomendacion2;
  final PlatformFile? cartaRecomendacion3;
  final PlatformFile? cartaNoAntecedentesPenales;
  final PlatformFile? contratoLaboral;
  final PlatformFile? curriculumVitae;
  final PlatformFile? cartaOferta;
  final PlatformFile? examenMedico;
}

/// Datos para dar de alta un nuevo Practicante/Residente. Mismo criterio que
/// [EmpleadoCreateParams]: 13 campos requeridos + correo opcional + los 9
/// documentos opcionales del alta (no incluye carta_liberacion, exclusiva
/// del flujo de baja).
class PracticanteCreateParams {
  PracticanteCreateParams({
    required this.nombreCompleto,
    required this.tipo,
    required this.universidadId,
    required this.puestoId,
    required this.fechaNacimiento,
    required this.salarioDiario,
    required this.clabeInterbancaria,
    required this.numeroContacto,
    required this.contactoEmergencia,
    required this.rfc,
    required this.curp,
    required this.numeroSeguroSocial,
    required this.direccionCompleta,
    required this.telefono,
    required this.fechaTerminacion,
    this.correo,
    this.departamentoId,
    this.rol,
    this.fechaAlta,
    required this.fechaIngreso,
    this.identificacionOficial,
    this.actaNacimiento,
    this.estadoCuenta,
    this.pdfRfc,
    this.pdfCurp,
    this.pdfNumeroSeguroSocial,
    this.comprobanteDomicilio,
    this.cartaPresentacion,
    this.curriculumVitae,
  });

  final String nombreCompleto;
  final TypePracticante tipo;
  final int universidadId;
  final int puestoId;
  final DateTime fechaNacimiento;
  final double salarioDiario;
  final String clabeInterbancaria;
  final String numeroContacto;
  final String contactoEmergencia;
  final String rfc;
  final String curp;
  final String numeroSeguroSocial;
  final String direccionCompleta;
  /// Teléfono propio del Usuarios que se crea y vincula al dar de alta. No
  /// es un campo del PracticanteResidente (numero_contacto/contacto_emergencia
  /// son del contacto de emergencia, no del propio practicante/residente).
  final String telefono;
  final String? correo;
  /// ID de Departamento para el Usuarios que se crea y vincula al dar de
  /// alta. No es un campo del PracticanteResidente.
  final int? departamentoId;
  /// Rol (de `Usuarios.PUESTOS`) para ese mismo Usuarios. No es un campo del
  /// PracticanteResidente.
  final String? rol;
  /// Por default el backend usa la fecha de hoy si se omite.
  final DateTime? fechaAlta;
  /// Primer día que trabaja (no antes de [fechaAlta]). Antes de esa fecha
  /// el cálculo de asistencia no le marca faltas.
  final DateTime fechaIngreso;
  /// Fin de sus prácticas -- obligatoria al dar de alta y posterior a
  /// [fechaIngreso]. Después solo se corrige desde el admin de Django.
  final DateTime fechaTerminacion;

  final PlatformFile? identificacionOficial;
  final PlatformFile? actaNacimiento;
  final PlatformFile? estadoCuenta;
  final PlatformFile? pdfRfc;
  final PlatformFile? pdfCurp;
  final PlatformFile? pdfNumeroSeguroSocial;
  final PlatformFile? comprobanteDomicilio;
  final PlatformFile? cartaPresentacion;
  final PlatformFile? curriculumVitae;
}

class ApiClient {
  ApiClient({
    Dio Function()? dioFactory,
  })
    // En la app real, `dependencies.dart` inyecta su propio dioFactory con
    // estos mismos valores (`_dioClient`) — este default solo aplica cuando
    // se construye ApiClient() sin pasar uno explícito (ej. en pruebas).
    : _dioFactory = dioFactory ?? (() => Dio(BaseOptions(
        connectTimeout: const Duration(seconds: 15),
        receiveTimeout: const Duration(seconds: 15),
        sendTimeout: const Duration(seconds: 60),
      )));

  final Dio Function() _dioFactory;

  AuthHeaderProvider? _authHeaderProvider;

  set authHeaderProvider(AuthHeaderProvider authHeaderProvider) {
    _authHeaderProvider = authHeaderProvider;
  }

  void _authHeader(Dio dio) async {
    final header = _authHeaderProvider?.call();
    if (header != null) {
      dio.options.headers[HttpHeaders.authorizationHeader] = header;
    }
  }

  Future<Result<AsistenciaApiModel>> postAsistencia(AsistenciaApiModel asistencia) async {
    final dio = _dioFactory();
    try {
      _authHeader(dio);

      final photoBytes = await asistencia.photoFile?.readAsBytes();
      final formData = FormData.fromMap({
        'usuario': asistencia.userRef,
        if (photoBytes != null)
          'photo': MultipartFile.fromBytes(
            photoBytes,
            filename: '${DateTime.now().toIso8601String()}.jpeg',
            contentType: DioMediaType('image', 'jpeg'),
          )
      });
      final response = await dio.post('/api/rh/asistencias/', data: formData);
      return Result.ok(AsistenciaApiModel.fromJson(response.data));
    } on DioException catch (e) {
      return Result.error(ApiException.fromDioException(e));
    } on Exception catch (e) {
      return Result.error(e);
    } finally {
      dio.close();
    }
  }

  /// Límite para enviar una incidencia. Los remotos mandan un video de hasta
  /// 60 s que con datos móviles tarda más que el límite normal de la app; en
  /// el navegador dio corta TODA la solicitud (subida incluida) a
  /// connectTimeout + receiveTimeout, así que con 15 + 15 s se cancelaba.
  static const tiempoEnvioIncidencia = Duration(minutes: 2);

  Future<Result<IncidenciaApiModel>> postIncidencia(IncidenciaApiModel incidencia) async {
    final dio = _dioFactory();
    try {
      _authHeader(dio);

      final uploadList = incidencia.files.map((f) {
        final file = f.file!;
        return MultipartFile.fromBytes(
          file.bytes!,
          filename: file.name,
          contentType: getMediaTypeFromExtension(file.extension!),
        );
      }).toList();
      final videoBytes = await incidencia.videoFile?.readAsBytes();
      final formData = FormData.fromMap({
        'start': incidencia.start.toIso8601String(),
        'end': incidencia.end.toIso8601String(),
        'reason': incidencia.reason,
        'solicitor': incidencia.solicitorRef,
        'uploaded_files': uploadList,
        if (incidencia.horasPorHoraRefs != null) 'horas_por_hora': incidencia.horasPorHoraRefs,
        if (videoBytes != null)
          'video': MultipartFile.fromBytes(
            videoBytes,
            filename: '${DateTime.now().toIso8601String()}.webm',
            contentType: DioMediaType('video', 'webm'),
          ),
      });

      final category = incidencia.category.url;
      final response = await dio.post(
        '/api/rh/$category/',
        data: formData,
        options: Options(
          sendTimeout: tiempoEnvioIncidencia,
          receiveTimeout: tiempoEnvioIncidencia,
        ),
      );
      final result = IncidenciaApiModel.fromJson(response.data);
      return Result.ok(result);
    } on DioException catch (e) {
      return Result.error(ApiException.fromDioException(e));
    } on Exception catch (e) {
      return Result.error(e);
    } finally {
      dio.close();
    }
  }

  Future<Result<List<IncidenciaApiModel>>> getIncidencias({IncidenciaQuery? query}) async {
    final dio = _dioFactory();
    try {
      _authHeader(dio);

      final response = await dio.get('/api/rh/incidencias/', queryParameters: query?.toMap());
      final result = (response.data as List)
        .map((json) => IncidenciaApiModel.fromJson(json))
        .toList();
      return Result.ok(result);
    } on DioException catch (e) {
      return Result.error(ApiException.fromDioException(e));
    } on Exception catch (e) {
      return Result.error(e);
    } finally {
      dio.close();
    }
  }

  Future<Result<List<IncidenciaApiModel>>> getIncidenciasToReview({IncidenciaQuery? query}) async {
    final dio = _dioFactory();
    try {
      _authHeader(dio);

      final response = await dio.get('/api/rh/incidencias/pending-review/', queryParameters: query?.toMap());
      final result = (response.data as List)
        .map((json) => IncidenciaApiModel.fromJson(json))
        .toList();
      return Result.ok(result);
    } on DioException catch (e) {
      return Result.error(ApiException.fromDioException(e));
    } on Exception catch (e) {
      return Result.error(e);
    } finally {
      dio.close();
    }
  }

  Future<Result<IncidenciaApiModel>> approveIncidencia(String category, int id, {bool? conGoce, String? conGoceJustificacion}) async {
    final dio = _dioFactory();
    try {
      _authHeader(dio);

      final data = conGoce != null
        ? FormData.fromMap({
            'con_goce': conGoce,
            if (conGoceJustificacion != null) 'con_goce_justificacion': conGoceJustificacion,
          })
        : null;
      final response = await dio.post('/api/rh/$category/$id/approve/', data: data);
      final result = IncidenciaApiModel.fromJson(response.data);
      return Result.ok(result);
    } on DioException catch (e) {
      return Result.error(ApiException.fromDioException(e));
    } on Exception catch (e) {
      return Result.error(e);
    } finally {
      dio.close();
    }
  }

  Future<Result<IncidenciaApiModel>> rejectIncidencia(
    int id,
    {
      required String category,
      required String rejectionReason,
    }
  ) async {
    final dio = _dioFactory();
    try {
      _authHeader(dio);

      final response = await dio.post('/api/rh/$category/$id/reject/', data: {
        'rejection_reason': rejectionReason,
      });
      final result = IncidenciaApiModel.fromJson(response.data);
      return Result.ok(result);
    } on DioException catch (e) {
      return Result.error(ApiException.fromDioException(e));
    } on Exception catch (e) {
      return Result.error(e);
    } finally {
      dio.close();
    }
  }

  Future<Result<List<HoraPorHoraResumen>>> getHorasPorHoraDisponibles() async {
    final dio = _dioFactory();
    try {
      _authHeader(dio);

      final response = await dio.get('/api/rh/horas-por-hora/disponibles/');
      final result = (response.data as List)
        .map((json) => HoraPorHoraResumen.fromJson(json))
        .toList();
      return Result.ok(result);
    } on DioException catch (e) {
      return Result.error(ApiException.fromDioException(e));
    } on Exception catch (e) {
      return Result.error(e);
    } finally {
      dio.close();
    }
  }

  Future<Result<int>> getIncidenciasPendingCount() async {
    final dio = _dioFactory();
    try {
      _authHeader(dio);

      final response = await dio.get('/api/rh/incidencias/pending-review-count/');
      final result = (response.data['total'] as num).toInt();
      return Result.ok(result);
    } on DioException catch (e) {
      return Result.error(ApiException.fromDioException(e));
    } on Exception catch (e) {
      return Result.error(e);
    } finally {
      dio.close();
    }
  }

  Future<Result<IncidenciaApiModel>> generateIncidenciaPDF(int id, String category, [bool force = false]) async {
    final dio = _dioFactory();
    try {
      _authHeader(dio);

      final response = await dio.post('/api/rh/$category/$id/generate-pdf/', data: {'force': force});
      final result = IncidenciaApiModel.fromJson(response.data);
      return Result.ok(result);
    } on DioException catch (e) {
      return Result.error(ApiException.fromDioException(e));
    } on Exception catch (e) {
      return Result.error(e);
    } finally {
      dio.close();
    }
  }

  // AVISOS
  Future<Result<List<Aviso>>> getAvisos({DateTime? query}) async {
    final dio = _dioFactory();
    try {
      final Map<String, dynamic> queryParams = {};
      if (query != null) {
        queryParams.addAll({
          'show_at': query.toShortIsoString(),
        });
      }
      final response = await dio.get(
        '/api/rh/avisos/',
        queryParameters: queryParams,
      );
      final result = (response.data as List)
        .map((json) => Aviso.fromJson(json))
        .toList();
      return Result.ok(result);
    } on DioException catch (e) {
      return Result.error(ApiException.fromDioException(e));
    } on Exception catch (e) {
      return Result.error(e);
    } finally {
      dio.close();
    }
  }

  Future<Result<Aviso>> postAviso(Aviso aviso) async {
    final dio = _dioFactory();
    try {
      _authHeader(dio);

      final formData = FormData.fromMap({
        'content': aviso.content,
        'show_at': aviso.showAt.toShortIsoString(),
        if (aviso.attachmentFile != null)
          'attachment': MultipartFile.fromBytes(
            aviso.attachmentFile!.bytes!,
            filename: aviso.attachmentFile!.name,
            contentType: getMediaTypeFromExtension(aviso.attachmentFile!.extension!),
          ),
      });
      final response = await dio.post('/api/rh/avisos/', data: formData);
      final result = Aviso.fromJson(response.data);
      return Result.ok(result);
    } on DioException catch (e) {
      return Result.error(ApiException.fromDioException(e));
    } on Exception catch (e) {
      return Result.error(e);
    } finally {
      dio.close();
    }
  }

  Future<Result<Aviso>> patchAviso(Aviso aviso) async {
    final dio = _dioFactory();
    try {
      _authHeader(dio);

      final formData = FormData.fromMap({
        'content': aviso.content,
        'show_at': aviso.showAt.toShortIsoString(),
        'attachment': aviso.attachmentFile == null ? null : MultipartFile.fromBytes(
          aviso.attachmentFile!.bytes!,
          filename: aviso.attachmentFile!.name,
          contentType: getMediaTypeFromExtension(aviso.attachmentFile!.extension!),
        ),
      });
      final response = await dio.patch('/api/rh/avisos/${aviso.id}/', data: formData);
      final result = Aviso.fromJson(response.data);
      return Result.ok(result);
    } on DioException catch (e) {
      return Result.error(ApiException.fromDioException(e));
    } on Exception catch (e) {
      return Result.error(e);
    } finally {
      dio.close();
    }
  }

  Future<Result<void>> deleteAviso(int id) async {
    final dio = _dioFactory();
    try {
      _authHeader(dio);
      await dio.delete('/api/rh/avisos/$id/');
      return Result.ok(null);
    } on DioException catch (e) {
      return Result.error(ApiException.fromDioException(e));
    } on Exception catch (e) {
      return Result.error(e);
    } finally {
      dio.close();
    }
  }

  // DIAS FESTIVOS
  Future<Result<List<DiaFestivo>>> getDiasFestivos() async {
    final dio = _dioFactory();
    try {
      _authHeader(dio);
      final response = await dio.get('/api/rh/dias-festivos/');
      final result = (response.data as List)
        .map((json) => DiaFestivo.fromJson(json))
        .toList();
      return Result.ok(result);
    } on DioException catch (e) {
      return Result.error(ApiException.fromDioException(e));
    } on Exception catch (e) {
      return Result.error(e);
    } finally {
      dio.close();
    }
  }

  Future<Result<DiaFestivo>> postDiaFestivo(DiaFestivo diaFestivo) async {
    final dio = _dioFactory();
    try {
      _authHeader(dio);
      final response = await dio.post('/api/rh/dias-festivos/', data: {
        'fecha': diaFestivo.fecha.toShortIsoString(),
        'nombre': diaFestivo.nombre,
      });
      final result = DiaFestivo.fromJson(response.data);
      return Result.ok(result);
    } on DioException catch (e) {
      return Result.error(ApiException.fromDioException(e));
    } on Exception catch (e) {
      return Result.error(e);
    } finally {
      dio.close();
    }
  }

  Future<Result<void>> deleteDiaFestivo(int id) async {
    final dio = _dioFactory();
    try {
      _authHeader(dio);
      await dio.delete('/api/rh/dias-festivos/$id/');
      return const Result.ok(null);
    } on DioException catch (e) {
      return Result.error(ApiException.fromDioException(e));
    } on Exception catch (e) {
      return Result.error(e);
    } finally {
      dio.close();
    }
  }

  // --- Uso de la IA de RH (solo usuarios de RH_USO_IA_USUARIOS) ---

  Future<Result<UsoIA>> getUsoIA() async {
    final dio = _dioFactory();
    try {
      _authHeader(dio);
      final response = await dio.get('/api/rh/uso-ia/');
      return Result.ok(UsoIA.fromJson(response.data as Map<String, dynamic>));
    } on DioException catch (e) {
      return Result.error(ApiException.fromDioException(e));
    } on Exception catch (e) {
      return Result.error(e);
    } finally {
      dio.close();
    }
  }

  Future<Result<bool>> getUsoIAAcceso() async {
    final dio = _dioFactory();
    try {
      _authHeader(dio);
      final response = await dio.get('/api/rh/uso-ia/acceso/');
      return Result.ok(response.data['puede_ver'] == true);
    } on DioException catch (e) {
      return Result.error(ApiException.fromDioException(e));
    } on Exception catch (e) {
      return Result.error(e);
    } finally {
      dio.close();
    }
  }

  // SOLICITUDES DE VACANTE
  // --- Sección "Bajas" (feat/2207) ---

  Future<Result<List<Baja>>> getBajas(VistaBajas vista) async {
    final dio = _dioFactory();
    try {
      _authHeader(dio);
      final response = await dio.get('/api/rh/bajas/', queryParameters: {'vista': vista.valor});
      final bajas = (response.data as Map<String, dynamic>)['bajas'] as List;
      return Result.ok([for (final baja in bajas.cast<Map<String, dynamic>>()) Baja.fromJson(baja)]);
    } on DioException catch (e) {
      return Result.error(ApiException.fromDioException(e));
    } on Exception catch (e) {
      return Result.error(e);
    } finally {
      dio.close();
    }
  }

  Future<Result<int>> getBajasPendientesCount() async {
    final dio = _dioFactory();
    try {
      _authHeader(dio);
      final response = await dio.get('/api/rh/bajas/pendientes-count/');
      return Result.ok((response.data['total'] as num).toInt());
    } on DioException catch (e) {
      return Result.error(ApiException.fromDioException(e));
    } on Exception catch (e) {
      return Result.error(e);
    } finally {
      dio.close();
    }
  }

  /// `archivos`: campo del backend (ej. `carta_renuncia`) → archivo.
  Future<Result<Baja>> subirDocumentosSeparacion(int empleadoId, Map<String, PlatformFile> archivos) async {
    final dio = _dioFactory();
    try {
      _authHeader(dio);
      final formData = FormData.fromMap({
        for (final MapEntry(key: campo, value: archivo) in archivos.entries)
          campo: MultipartFile.fromBytes(
            archivo.bytes!,
            filename: archivo.name,
            contentType: getMediaTypeFromExtension(archivo.extension!),
          ),
      });
      final response = await dio.post('/api/rh/empleados/$empleadoId/documentos-separacion/', data: formData);
      return Result.ok(Baja.fromJson(response.data as Map<String, dynamic>));
    } on DioException catch (e) {
      return Result.error(ApiException.fromDioException(e));
    } on Exception catch (e) {
      return Result.error(e);
    } finally {
      dio.close();
    }
  }

  Future<Result<int>> getSolicitudesVacantePendientesCount() async {
    final dio = _dioFactory();
    try {
      _authHeader(dio);
      final response = await dio.get('/api/rh/solicitudes-vacante/pendientes-count/');
      return Result.ok((response.data['total'] as num).toInt());
    } on DioException catch (e) {
      return Result.error(ApiException.fromDioException(e));
    } on Exception catch (e) {
      return Result.error(e);
    } finally {
      dio.close();
    }
  }

  Future<Result<List<SolicitudVacante>>> getSolicitudesVacante() async {
    final dio = _dioFactory();
    try {
      _authHeader(dio);
      final response = await dio.get('/api/rh/solicitudes-vacante/');
      final result = (response.data as List)
        .map((json) => SolicitudVacante.fromJson(json))
        .toList();
      return Result.ok(result);
    } on DioException catch (e) {
      return Result.error(ApiException.fromDioException(e));
    } on Exception catch (e) {
      return Result.error(e);
    } finally {
      dio.close();
    }
  }

  Future<Result<Faltas30Dias>> getFaltas30Dias() async {
    final dio = _dioFactory();
    try {
      _authHeader(dio);
      final response = await dio.get('/api/rh/faltas-30-dias/');
      final data = response.data as Map<String, dynamic>;
      FaltasPersona parsePersona(Map<String, dynamic> json) {
        final vacante = json['vacante'] as Map<String, dynamic>?;
        return (
          usuarioId: json['usuario'] as int,
          nombre: json['nombre'] as String? ?? '',
          tipo: json['tipo'] as String? ?? 'empleado',
          puestoId: json['puesto'] as int?,
          puestoNombre: json['puesto_nombre'] as String? ?? '',
          rol: json['rol'] as String? ?? '',
          area: json['area'] as String? ?? '',
          turnoId: json['turno'] as int?,
          turnoNombre: json['turno_nombre'] as String? ?? '',
          jefeId: json['jefe'] as int?,
          jefeNombre: json['jefe_nombre'] as String? ?? '',
          faltas: [for (final fecha in json['faltas'] as List) DateTime.parse(fecha as String)],
          vacante: vacante == null ? null : (id: vacante['id'] as int, estatus: vacante['estatus'] as String),
        );
      }

      return Result.ok((
        desde: DateTime.parse(data['desde'] as String),
        hasta: DateTime.parse(data['hasta'] as String),
        umbral: data['umbral'] as int,
        personas: [for (final persona in data['personas'] as List) parsePersona(persona as Map<String, dynamic>)],
      ));
    } on DioException catch (e) {
      return Result.error(ApiException.fromDioException(e));
    } on Exception catch (e) {
      return Result.error(e);
    } finally {
      dio.close();
    }
  }

  Future<Result<FaltaDia>> getFaltaDia(int usuarioId, DateTime fecha) async {
    final dio = _dioFactory();
    try {
      _authHeader(dio);
      final dia = '${fecha.year}-${fecha.month.toString().padLeft(2, '0')}-${fecha.day.toString().padLeft(2, '0')}';
      final response = await dio.get('/api/rh/faltas-30-dias/$usuarioId/dia/', queryParameters: {'fecha': dia});
      final data = response.data as Map<String, dynamic>;
      DateTime local(Object? valor) => DateTime.parse(valor as String).toLocal();
      return Result.ok((
        fecha: DateTime.parse(data['fecha'] as String),
        nombre: data['nombre'] as String? ?? '',
        estatus: data['estatus'] as String?,
        estatusNombre: data['estatus_nombre'] as String? ?? '',
        checadas: [
          for (final checada in (data['checadas'] as List).cast<Map<String, dynamic>>())
            (tipoNombre: checada['tipo_nombre'] as String? ?? '', hora: checada['hora'] as String? ?? ''),
        ],
        incidencias: [
          for (final incidencia in (data['incidencias'] as List).cast<Map<String, dynamic>>())
            (
              tipo: incidencia['tipo'] as String? ?? '',
              estado: incidencia['estado'] as String? ?? '',
              inicio: local(incidencia['inicio']),
              fin: local(incidencia['fin']),
              motivo: incidencia['motivo'] as String? ?? '',
            ),
        ],
        correcciones: [
          for (final correccion in (data['correcciones'] as List).cast<Map<String, dynamic>>())
            (
              campo: correccion['campo'] as String? ?? '',
              anterior: correccion['anterior'] as String? ?? '',
              nuevo: correccion['nuevo'] as String? ?? '',
              editadoPor: correccion['editado_por'] as String? ?? '',
              creada: local(correccion['creada']),
            ),
        ],
      ));
    } on DioException catch (e) {
      return Result.error(ApiException.fromDioException(e));
    } on Exception catch (e) {
      return Result.error(e);
    } finally {
      dio.close();
    }
  }

  Future<Result<SolicitudVacante>> solicitarVacanteReemplazo({
    required int usuarioId,
    required int puestoId,
    required String rol,
    required int cantidad,
    required String area,
    required int turnoId,
    required String justificacion,
  }) async {
    final dio = _dioFactory();
    try {
      _authHeader(dio);
      final response = await dio.post('/api/rh/faltas-30-dias/$usuarioId/solicitar-vacante/', data: {
        'puesto': puestoId,
        'rol': rol,
        'cantidad': cantidad,
        'area': area,
        'turno': turnoId,
        'justificacion': justificacion,
      });
      return Result.ok(SolicitudVacante.fromJson(response.data));
    } on DioException catch (e) {
      return Result.error(ApiException.fromDioException(e));
    } on Exception catch (e) {
      return Result.error(e);
    } finally {
      dio.close();
    }
  }

  Future<Result<SolicitudVacante>> createSolicitudVacante({
    required int puestoId,
    required String rol,
    required int cantidad,
    required String area,
    required int turnoId,
    required String justificacion,
  }) async {
    final dio = _dioFactory();
    try {
      _authHeader(dio);
      final response = await dio.post('/api/rh/solicitudes-vacante/', data: {
        'puesto': puestoId,
        'rol': rol,
        'cantidad': cantidad,
        'area': area,
        'turno': turnoId,
        'justificacion': justificacion,
      });
      final result = SolicitudVacante.fromJson(response.data);
      return Result.ok(result);
    } on DioException catch (e) {
      return Result.error(ApiException.fromDioException(e));
    } on Exception catch (e) {
      return Result.error(e);
    } finally {
      dio.close();
    }
  }

  Future<Result<SolicitudVacante>> updateSolicitudVacante(
    int id, {
    required int puestoId,
    required String rol,
    required int cantidad,
    required String area,
    required int turnoId,
    required String justificacion,
  }) async {
    final dio = _dioFactory();
    try {
      _authHeader(dio);
      final response = await dio.patch('/api/rh/solicitudes-vacante/$id/', data: {
        'puesto': puestoId,
        'rol': rol,
        'cantidad': cantidad,
        'area': area,
        'turno': turnoId,
        'justificacion': justificacion,
      });
      final result = SolicitudVacante.fromJson(response.data);
      return Result.ok(result);
    } on DioException catch (e) {
      return Result.error(ApiException.fromDioException(e));
    } on Exception catch (e) {
      return Result.error(e);
    } finally {
      dio.close();
    }
  }

  Future<Result<SolicitudVacante>> cambiarEstatusSolicitudVacante(int id, String estatus) async {
    final dio = _dioFactory();
    try {
      _authHeader(dio);
      final response = await dio.patch('/api/rh/solicitudes-vacante/$id/cambiar-estatus/', data: {
        'estatus': estatus,
      });
      final result = SolicitudVacante.fromJson(response.data);
      return Result.ok(result);
    } on DioException catch (e) {
      return Result.error(ApiException.fromDioException(e));
    } on Exception catch (e) {
      return Result.error(e);
    } finally {
      dio.close();
    }
  }

  Future<Result<SolicitudVacante>> retroalimentarSolicitudVacante(int id, String comentario) async {
    final dio = _dioFactory();
    try {
      _authHeader(dio);
      final response = await dio.post('/api/rh/solicitudes-vacante/$id/retroalimentacion/', data: {
        'comentario': comentario,
      });
      return Result.ok(SolicitudVacante.fromJson(response.data));
    } on DioException catch (e) {
      return Result.error(ApiException.fromDioException(e));
    } on Exception catch (e) {
      return Result.error(e);
    } finally {
      dio.close();
    }
  }

  Future<Result<SolicitudVacante>> iniciarCandidato(
    int solicitudId, {
    required String nombre,
    required String correo,
    required PlatformFile cartaOferta,
  }) async {
    final dio = _dioFactory();
    try {
      _authHeader(dio);
      final formData = FormData.fromMap({
        'nombre': nombre,
        'correo': correo,
        'carta_oferta': MultipartFile.fromBytes(
          cartaOferta.bytes!,
          filename: cartaOferta.name,
          contentType: getMediaTypeFromExtension(cartaOferta.extension!),
        ),
      });
      final response = await dio.post('/api/rh/solicitudes-vacante/$solicitudId/iniciar-candidato/', data: formData);
      final result = SolicitudVacante.fromJson(response.data);
      return Result.ok(result);
    } on DioException catch (e) {
      return Result.error(ApiException.fromDioException(e));
    } on Exception catch (e) {
      return Result.error(e);
    } finally {
      dio.close();
    }
  }

  Future<Result<CandidatoDetalle>> getCandidatoDetalle(int id) async {
    final dio = _dioFactory();
    try {
      _authHeader(dio);
      final response = await dio.get('/api/rh/candidatos/$id/');
      final result = CandidatoDetalle.fromJson(response.data);
      return Result.ok(result);
    } on DioException catch (e) {
      return Result.error(ApiException.fromDioException(e));
    } on Exception catch (e) {
      return Result.error(e);
    } finally {
      dio.close();
    }
  }

  Future<Result<CandidatoDetalle>> actualizarDetalleContratacion(DetalleContratacionParams params) async {
    final dio = _dioFactory();
    try {
      _authHeader(dio);
      final response = await dio.patch('/api/rh/candidatos/${params.id}/', data: {
        'salario_diario': params.salarioDiario,
        'monto_retencion_infonavit': params.montoRetencionInfonavit,
        'fecha_ingreso': params.fechaIngreso?.toShortIsoString(),
        'tipo_contrato': params.tipoContrato,
        'duracion_dias': params.duracionDias,
        'tipo_jornada': params.tipoJornada,
        'rotacion_detalle': params.rotacionDetalle,
        'dias_laborados': params.diasLaborados,
        'dia_descanso': params.diaDescanso,
        'hora_entrada': params.horaEntrada,
        'hora_comida_inicio': params.horaComidaInicio,
        'hora_comida_fin': params.horaComidaFin,
        'hora_salida': params.horaSalida,
        'forma_pago': params.formaPago,
        'modalidad_pago': params.modalidadPago,
        'bono_asistencia': params.bonoAsistencia,
        'bono_puntualidad': params.bonoPuntualidad,
        'vales_despensa_monedero': params.valesDespensaMonedero,
        'percibe_comisiones': params.percibeComisiones,
        'comisiones_detalle': params.comisionesDetalle,
        'herramientas': params.herramientas,
        'entrega_equipo': params.entregaEquipo,
        'equipos_entregados': params.equiposEntregados
            .map((e) => {
                  'descripcion': e.descripcion,
                  'marca': e.marca,
                  'modelo': e.modelo,
                  'numero_serie': e.numeroSerie,
                  'accesorios': e.accesorios,
                  'condiciones_entrega': e.condicionesEntrega,
                })
            .toList(),
      });
      final result = CandidatoDetalle.fromJson(response.data);
      return Result.ok(result);
    } on DioException catch (e) {
      return Result.error(ApiException.fromDioException(e));
    } on Exception catch (e) {
      return Result.error(e);
    } finally {
      dio.close();
    }
  }

  Future<Result<CandidatoDetalle>> solicitarContrato(int id) async {
    final dio = _dioFactory();
    try {
      _authHeader(dio);
      final response = await dio.post('/api/rh/candidatos/$id/solicitar-contrato/');
      final result = CandidatoDetalle.fromJson(response.data);
      return Result.ok(result);
    } on DioException catch (e) {
      return Result.error(ApiException.fromDioException(e));
    } on Exception catch (e) {
      return Result.error(e);
    } finally {
      dio.close();
    }
  }

  Future<Result<CandidatoDetalle>> rechazarDocumentacion(int id, String motivo) async {
    final dio = _dioFactory();
    try {
      _authHeader(dio);
      final response = await dio.post(
        '/api/rh/candidatos/$id/rechazar-documentacion/',
        data: {'motivo': motivo},
      );
      final result = CandidatoDetalle.fromJson(response.data);
      return Result.ok(result);
    } on DioException catch (e) {
      return Result.error(ApiException.fromDioException(e));
    } on Exception catch (e) {
      return Result.error(e);
    } finally {
      dio.close();
    }
  }

  Future<Result<SolicitudVacante>> reenviarInvitacionCandidato(int id) async {
    final dio = _dioFactory();
    try {
      _authHeader(dio);
      final response = await dio.post('/api/rh/candidatos/$id/reenviar-invitacion/');
      return Result.ok(SolicitudVacante.fromJson(response.data));
    } on DioException catch (e) {
      return Result.error(ApiException.fromDioException(e));
    } on Exception catch (e) {
      return Result.error(e);
    } finally {
      dio.close();
    }
  }

  Future<Result<SolicitudVacante>> cancelarCandidato(int id) async {
    final dio = _dioFactory();
    try {
      _authHeader(dio);
      final response = await dio.post('/api/rh/candidatos/$id/cancelar/');
      return Result.ok(SolicitudVacante.fromJson(response.data));
    } on DioException catch (e) {
      return Result.error(ApiException.fromDioException(e));
    } on Exception catch (e) {
      return Result.error(e);
    } finally {
      dio.close();
    }
  }

  Future<Result<VistaPreviaDocumentos>> obtenerVistaPreviaDocumentos(int id) async {
    final dio = _dioFactory();
    try {
      _authHeader(dio);
      final response = await dio.get('/api/rh/candidatos/$id/vista-previa-documentos/');
      final data = response.data as Map;
      return Result.ok((url: data['url'] as String, nombreArchivo: data['nombre_archivo'] as String));
    } on DioException catch (e) {
      return Result.error(ApiException.fromDioException(e));
    } on Exception catch (e) {
      return Result.error(e);
    } finally {
      dio.close();
    }
  }

  Future<Result<AltaCompletada>> completarAltaCandidato(int id, CompletarAltaParams params) async {
    final dio = _dioFactory();
    try {
      _authHeader(dio);
      final formData = FormData.fromMap({
        'contrato_firmado': MultipartFile.fromBytes(
          params.contratoFirmado.bytes!,
          filename: params.contratoFirmado.name,
          contentType: getMediaTypeFromExtension(params.contratoFirmado.extension!),
        ),
        if (params.fechaAlta != null) 'fecha_alta': params.fechaAlta!.toShortIsoString(),
      });
      final response = await dio.post('/api/rh/candidatos/$id/completar-alta/', data: formData);
      final data = response.data as Map;
      final credencialesData = data['credenciales_generadas'] as Map?;
      return Result.ok((
        empleadoId: data['id'] as int,
        nombreCompleto: data['nombre_completo'] as String,
        credenciales: credencialesData == null
            ? null
            : CredencialesGeneradas.fromJson(credencialesData.cast<String, Object?>()),
      ));
    } on DioException catch (e) {
      return Result.error(ApiException.fromDioException(e));
    } on Exception catch (e) {
      return Result.error(e);
    } finally {
      dio.close();
    }
  }

  // HUELLAS
  Future<Result<List<HuellaApiModel>>> getHuellas({int? userId}) async {
    final dio = _dioFactory();
    try {
      _authHeader(dio);
      final Map<String, dynamic> queryParams = {};
      if (userId != null) {
        queryParams.addAll({
          'usuario': userId,
        });
      }
      final response = await dio.get('/api/rh/huellas/', queryParameters: queryParams);
      final result = (response.data as List)
      .map((json) => HuellaApiModel.fromJson(json))
      .toList();
      return Result.ok(result);
    } on DioException catch (e) {
      return Result.error(ApiException.fromDioException(e));
    } on Exception catch (e) {
      return Result.error(e);
    } finally {
      dio.close();
    }
  }

  Future<Result<HuellaApiModel>> postHuella(HuellaApiModel huella) async {
    final dio = _dioFactory();
    try {
      _authHeader(dio);
      final response = await dio.post('/api/rh/huellas/', data: huella.toJson());
      final result = HuellaApiModel.fromJson(response.data);
      return Result.ok(result);
    } on DioException catch (e) {
      return Result.error(ApiException.fromDioException(e));
    } on Exception catch (e) {
      return Result.error(e);
    } finally {
      dio.close();
    }
  }

  Future<Result<void>> deleteHuella(int id) async {
    final dio = _dioFactory();
    try {
      _authHeader(dio);
      await dio.delete('/api/rh/huellas/$id/');
      return const Result.ok(null);
    } on DioException catch (e) {
      return Result.error(ApiException.fromDioException(e));
    } on Exception catch (e) {
      return Result.error(e);
    } finally {
      dio.close();
    }
  }

  // EMPLEADOS
  Future<Result<EmpleadoApiModel>> getEmpleado(int id) async {
    final dio = _dioFactory();
    try {
      _authHeader(dio);
      final response = await dio.get('/api/rh/empleados/$id/');
      final result = EmpleadoApiModel.fromJson(response.data);
      return Result.ok(result);
    } on DioException catch (e) {
      return Result.error(ApiException.fromDioException(e));
    } on Exception catch (e) {
      return Result.error(e);
    } finally {
      dio.close();
    }
  }

  Future<Result<String>> cambiarEstatusEmpleado(int id, {
    required String estatus,
    String? motivoBaja,
    DateTime? fechaBaja,
    PlatformFile? cartaRenuncia,
    PlatformFile? finiquitoFirmado,
    PlatformFile? bajaImss,
    PlatformFile? comprobanteTransferencia,
    PlatformFile? convenioTerminacion,
  }) async {
    final dio = _dioFactory();
    try {
      _authHeader(dio);
      MultipartFile? toMultipart(PlatformFile? file) => file == null ? null : MultipartFile.fromBytes(
        file.bytes!,
        filename: file.name,
        contentType: getMediaTypeFromExtension(file.extension!),
      );
      final formData = FormData.fromMap({
        'estatus': estatus,
        if (motivoBaja != null) 'motivo_baja': motivoBaja,
        if (fechaBaja != null) 'fecha_baja': fechaBaja.toShortIsoString(),
        'carta_renuncia': toMultipart(cartaRenuncia),
        'finiquito_firmado': toMultipart(finiquitoFirmado),
        'baja_imss': toMultipart(bajaImss),
        'comprobante_transferencia_finiquito': toMultipart(comprobanteTransferencia),
        'convenio_terminacion': toMultipart(convenioTerminacion),
      });
      final response = await dio.patch('/api/rh/empleados/$id/cambiar-estatus/', data: formData);
      final data = response.data as Map<String, dynamic>;
      final message = (data['detalle'] ?? data['status'] ?? 'Estatus actualizado correctamente') as String;
      return Result.ok(message);
    } on DioException catch (e) {
      return Result.error(ApiException.fromDioException(e));
    } on Exception catch (e) {
      return Result.error(e);
    } finally {
      dio.close();
    }
  }

  Future<Result<List<EmpleadoApiModel>>> getEmpleados() async {
    final dio = _dioFactory();
    try {
      _authHeader(dio);
      final response = await dio.get('/api/rh/empleados/');
      final result = (response.data as List)
      .map((json) => EmpleadoApiModel.fromJson(json))
      .toList();
      return Result.ok(result);
    } on DioException catch (e) {
      return Result.error(ApiException.fromDioException(e));
    } on Exception catch (e) {
      return Result.error(e);
    } finally {
      dio.close();
    }
  }

  Future<Result<EmpleadoApiModel>> createEmpleado(EmpleadoCreateParams params) async {
    final dio = _dioFactory();
    try {
      _authHeader(dio);
      MultipartFile? toMultipart(PlatformFile? file) => file == null ? null : MultipartFile.fromBytes(
        file.bytes!,
        filename: file.name,
        contentType: getMediaTypeFromExtension(file.extension!),
      );
      final formData = FormData.fromMap({
        'nombre_completo': params.nombreCompleto,
        'fecha_nacimiento': params.fechaNacimiento.toShortIsoString(),
        'escolaridad': params.escolaridad.name,
        'salario_diario': params.salarioDiario.toString(),
        'clabe_interbancaria': params.clabeInterbancaria,
        'numero_contacto': params.numeroContacto,
        'contacto_emergencia': params.contactoEmergencia,
        'rfc': params.rfc,
        'curp': params.curp,
        'numero_seguro_social': params.numeroSeguroSocial,
        'direccion_completa': params.direccionCompleta,
        'monto_retencion_infonavit': params.montoRetencionInfonavit.toString(),
        'puesto': params.puestoId,
        'telefono': params.telefono,
        if (params.correo != null) 'correo': params.correo,
        if (params.departamentoIds != null) 'departamentos_permitidos': params.departamentoIds,
        if (params.rol != null) 'rol': params.rol,
        if (params.fechaAlta != null) 'fecha_alta': params.fechaAlta!.toShortIsoString(),
        'fecha_ingreso': params.fechaIngreso.toShortIsoString(),
        if (params.tipoContrato != null) 'tipo_contrato': params.tipoContrato!.valor,
        if (params.fechaTerminacionContrato != null)
          'fecha_terminacion_contrato': params.fechaTerminacionContrato!.toShortIsoString(),
        'identificacion_oficial': toMultipart(params.identificacionOficial),
        'acta_nacimiento': toMultipart(params.actaNacimiento),
        'constancia_estudio': toMultipart(params.constanciaEstudio),
        'estado_cuenta': toMultipart(params.estadoCuenta),
        'constancia_situacion_fiscal': toMultipart(params.constanciaSituacionFiscal),
        'pdf_curp': toMultipart(params.pdfCurp),
        'comprobante_nss': toMultipart(params.comprobanteNss),
        'alta_imss': toMultipart(params.altaImss),
        'comprobante_domicilio': toMultipart(params.comprobanteDomicilio),
        'aviso_retencion_infonavit': toMultipart(params.avisoRetencionInfonavit),
        'carta_recomendacion_1': toMultipart(params.cartaRecomendacion1),
        'carta_recomendacion_2': toMultipart(params.cartaRecomendacion2),
        'carta_recomendacion_3': toMultipart(params.cartaRecomendacion3),
        'carta_no_antecedentes_penales': toMultipart(params.cartaNoAntecedentesPenales),
        'contrato_laboral': toMultipart(params.contratoLaboral),
        'curriculum_vitae': toMultipart(params.curriculumVitae),
        'carta_oferta': toMultipart(params.cartaOferta),
        'examen_medico': toMultipart(params.examenMedico),
      });
      final response = await dio.post('/api/rh/empleados/', data: formData);
      final result = EmpleadoApiModel.fromJson(response.data);
      return Result.ok(result);
    } on DioException catch (e) {
      return Result.error(ApiException.fromDioException(e));
    } on Exception catch (e) {
      return Result.error(e);
    } finally {
      dio.close();
    }
  }

  Future<Result<CredencialesGeneradas>> regenerarPasswordEmpleado(int id) async {
    final dio = _dioFactory();
    try {
      _authHeader(dio);
      final response = await dio.post('/api/rh/empleados/$id/regenerar-password/');
      final result = CredencialesGeneradas.fromJson(response.data);
      return Result.ok(result);
    } on DioException catch (e) {
      return Result.error(ApiException.fromDioException(e));
    } on Exception catch (e) {
      return Result.error(e);
    } finally {
      dio.close();
    }
  }

  Future<Result<List<AltaImssItem>>> getAltasImssLista() async {
    final dio = _dioFactory();
    try {
      _authHeader(dio);
      final response = await dio.get('/api/rh/empleados/altas-imss-lista/');
      const stageByValue = {
        'pendiente_envio': Fase2Stage.pendienteEnvio,
        'enviado': Fase2Stage.enviado,
        'archivado': Fase2Stage.archivado,
        'evaluacion_pendiente': Fase2Stage.evaluacionPendiente,
        'evaluacion_respondida': Fase2Stage.evaluacionRespondida,
        'contrato_firmado': Fase2Stage.contratoFirmado,
        'baja_iniciada': Fase2Stage.bajaIniciada,
      };
      AltaImssItem parseItem(Map<String, dynamic> json) => (
        id: json['id'] as int,
        nombreCompleto: json['nombre_completo'] as String,
        puesto: json['puesto'] as String,
        fechaAlta: DateTime.parse(json['fecha_alta'] as String),
        fase2Stage: stageByValue[json['fase2_stage']]!,
        fase2TotalSteps: json['fase2_total_steps'] as int,
        fechaVencimientoPeriodo: json['fecha_vencimiento_periodo'] == null
            ? null
            : DateTime.parse(json['fecha_vencimiento_periodo'] as String),
        evaluacionPendiente: json['evaluacion_pendiente'] as bool,
        evaluacionRespuesta: switch (json['evaluacion_respuesta']) {
          'renovar' => EvaluacionRespuesta.renovar,
          'no_renovar' => EvaluacionRespuesta.noRenovar,
          _ => null,
        },
        evaluacionMotivoNoRenovacion: json['evaluacion_motivo_no_renovacion'] as String? ?? '',
        evaluacionRespondidaEn: json['evaluacion_respondida_en'] == null
            ? null
            : DateTime.parse(json['evaluacion_respondida_en'] as String),
        evaluacionToken: json['evaluacion_token'] as String,
        // Un servidor sin las abogadas en el flujo solo manda si está pendiente.
        formatoBaja: FormatoBajaEstado.deValor(json['formato_baja_estado']) ??
            (json['formato_baja_pendiente'] == true ? FormatoBajaEstado.pendiente : null),
        formatoBajaLlenoUrl: json['formato_baja_lleno_url'] as String?,
        finiquitoUrl: json['finiquito_url'] as String?,
      );
      return Result.ok((response.data['empleados'] as List).map((e) => parseItem(e)).toList());
    } on DioException catch (e) {
      return Result.error(ApiException.fromDioException(e));
    } on Exception catch (e) {
      return Result.error(e);
    } finally {
      dio.close();
    }
  }

  Future<Result<PendientesReclutamiento>> getEvaluacionesPendientesCount() async {
    final dio = _dioFactory();
    try {
      _authHeader(dio);
      final response = await dio.get('/api/rh/empleados/evaluaciones-pending-count/');
      return Result.ok((
        total: (response.data['total'] as num).toInt(),
        // Un backend anterior a la pestaña "Faltas" no lo manda.
        faltas: (response.data['faltas'] as num?)?.toInt() ?? 0,
      ));
    } on DioException catch (e) {
      return Result.error(ApiException.fromDioException(e));
    } on Exception catch (e) {
      return Result.error(e);
    } finally {
      dio.close();
    }
  }

  Future<Result<List<ContratoPorVencerItem>>> getContratosPorVencer() async {
    final dio = _dioFactory();
    try {
      _authHeader(dio);
      final response = await dio.get('/api/rh/empleados/contratos-por-vencer/');
      const etapaByValue = {
        'en_curso': EtapaContratoPorVencer.enCurso,
        'evaluacion_pendiente': EtapaContratoPorVencer.evaluacionPendiente,
        'renovar': EtapaContratoPorVencer.renovar,
        'no_renovar': EtapaContratoPorVencer.noRenovar,
      };
      DateTime? fechaHora(Object? valor) => valor == null ? null : DateTime.parse(valor as String).toLocal();
      ContratoPorVencerItem parseItem(Map<String, dynamic> json) => (
        id: json['id'] as int,
        nombreCompleto: json['nombre_completo'] as String,
        puesto: json['puesto'] as String? ?? '',
        tipoContrato: TipoContrato.deValor(json['tipo_contrato'] as String?),
        fechaTerminacion: DateTime.parse(json['fecha_terminacion'] as String),
        jefe: json['jefe'] as String? ?? '',
        // Un valor que esta versión no conoce se muestra como "En curso".
        etapa: etapaByValue[json['etapa']] ?? EtapaContratoPorVencer.enCurso,
        evaluacionNotificadaEn: fechaHora(json['evaluacion_notificada_en']),
        evaluacionMotivo: json['evaluacion_motivo'] as String? ?? '',
        evaluacionRespondidaEn: fechaHora(json['evaluacion_respondida_en']),
        contratoSolicitadoEn: fechaHora(json['contrato_solicitado_en']),
        formatoBaja: FormatoBajaEstado.deValor(json['formato_baja']),
        formatoBajaLlenoUrl: json['formato_baja_lleno_url'] as String?,
        finiquitoUrl: json['finiquito_url'] as String?,
        enProcesoFiniquito: json['en_proceso_finiquito'] as bool? ?? false,
        evaluacionTokenJefe: json['evaluacion_token_jefe'] as String?,
        fechaAlta: json['fecha_alta'] == null ? null : DateTime.parse(json['fecha_alta'] as String),
        turno: json['turno'] as int?,
      );
      return Result.ok((response.data['empleados'] as List).map((e) => parseItem(e)).toList());
    } on DioException catch (e) {
      return Result.error(ApiException.fromDioException(e));
    } on Exception catch (e) {
      return Result.error(e);
    } finally {
      dio.close();
    }
  }

  Future<Result<List<EmpleadoPorEvaluarItem>>> getMisEvaluacionesPendientes() async {
    final dio = _dioFactory();
    try {
      _authHeader(dio);
      final response = await dio.get('/api/rh/empleados/mis-evaluaciones-pendientes/');
      EmpleadoPorEvaluarItem parseItem(Map<String, dynamic> json) => (
        id: json['id'] as int,
        nombreCompleto: json['nombre_completo'] as String,
        puesto: json['puesto'] as String? ?? '',
        tipoContrato: TipoContrato.deValor(json['tipo_contrato'] as String?),
        fechaTerminacion: json['fecha_terminacion'] == null ? null : DateTime.parse(json['fecha_terminacion'] as String),
        evaluacionToken: json['evaluacion_token'] as String,
        fechaAlta: json['fecha_alta'] == null ? null : DateTime.parse(json['fecha_alta'] as String),
        turno: json['turno'] as int?,
      );
      return Result.ok((response.data['empleados'] as List).map((e) => parseItem(e)).toList());
    } on DioException catch (e) {
      return Result.error(ApiException.fromDioException(e));
    } on Exception catch (e) {
      return Result.error(e);
    } finally {
      dio.close();
    }
  }

  /// "Datos del contrato" de un empleado de alta manual (Fase 2 de
  /// feat/2204): GET los trae, PUT los guarda, `solicitar/` los manda a las
  /// abogadas.
  Future<Result<DatosContratoEmpleado>> getDatosContrato(int empleadoId) =>
      _datosContrato((dio) => dio.get('/api/rh/empleados/$empleadoId/datos-contrato/'));

  Future<Result<DatosContratoEmpleado>> guardarDatosContrato(int empleadoId, DatosContratoCaptura captura) =>
      _datosContrato((dio) => dio.put('/api/rh/empleados/$empleadoId/datos-contrato/', data: captura.toJson()));

  Future<Result<DatosContratoEmpleado>> solicitarContratoManual(int empleadoId) =>
      _datosContrato((dio) => dio.post('/api/rh/empleados/$empleadoId/datos-contrato/solicitar/'));

  Future<Result<DatosContratoEmpleado>> _datosContrato(Future<Response<dynamic>> Function(Dio dio) peticion) async {
    final dio = _dioFactory();
    try {
      _authHeader(dio);
      final response = await peticion(dio);
      return Result.ok(DatosContratoEmpleado.fromJson((response.data as Map).cast<String, Object?>()));
    } on DioException catch (e) {
      return Result.error(ApiException.fromDioException(e));
    } on Exception catch (e) {
      return Result.error(e);
    } finally {
      dio.close();
    }
  }

  Future<Result<VistaPreviaAltaImss>> vistaPreviaDatosContrato(int empleadoId) async {
    final dio = _dioFactory();
    try {
      _authHeader(dio);
      final response = await dio.get('/api/rh/empleados/$empleadoId/datos-contrato/vista-previa/');
      final data = response.data as Map;
      return Result.ok((url: data['url'] as String, nombreArchivo: data['nombre_archivo'] as String));
    } on DioException catch (e) {
      return Result.error(ApiException.fromDioException(e));
    } on Exception catch (e) {
      return Result.error(e);
    } finally {
      dio.close();
    }
  }

  Future<Result<VistaPreviaAltaImss>> obtenerVistaPreviaAltaImss(int empleadoId) async {
    final dio = _dioFactory();
    try {
      _authHeader(dio);
      final response = await dio.get('/api/rh/empleados/$empleadoId/vista-previa-alta-imss/');
      final data = response.data as Map;
      return Result.ok((url: data['url'] as String, nombreArchivo: data['nombre_archivo'] as String));
    } on DioException catch (e) {
      return Result.error(ApiException.fromDioException(e));
    } on Exception catch (e) {
      return Result.error(e);
    } finally {
      dio.close();
    }
  }

  Future<Result<void>> subirAltaImss(int empleadoId, PlatformFile archivo) async {
    final dio = _dioFactory();
    try {
      _authHeader(dio);
      final formData = FormData.fromMap({
        'alta_imss': MultipartFile.fromBytes(
          archivo.bytes!,
          filename: archivo.name,
          contentType: getMediaTypeFromExtension(archivo.extension!),
        ),
      });
      await dio.post('/api/rh/empleados/$empleadoId/subir-alta-imss/', data: formData);
      return const Result.ok(null);
    } on DioException catch (e) {
      return Result.error(ApiException.fromDioException(e));
    } on Exception catch (e) {
      return Result.error(e);
    } finally {
      dio.close();
    }
  }

  Future<Result<void>> subirContratoDefinitivo(int empleadoId, PlatformFile archivo) async {
    final dio = _dioFactory();
    try {
      _authHeader(dio);
      final formData = FormData.fromMap({
        'contrato_definitivo': MultipartFile.fromBytes(
          archivo.bytes!,
          filename: archivo.name,
          contentType: getMediaTypeFromExtension(archivo.extension!),
        ),
      });
      await dio.post('/api/rh/empleados/$empleadoId/subir-contrato-definitivo/', data: formData);
      return const Result.ok(null);
    } on DioException catch (e) {
      return Result.error(ApiException.fromDioException(e));
    } on Exception catch (e) {
      return Result.error(e);
    } finally {
      dio.close();
    }
  }

  /// Formato de BAJAS de un candidato contratado al que su jefe no renovó:
  /// GET lo trae, PUT lo guarda sin enviarlo. `empleado`: `id` es de un
  /// empleado de alta manual (pestaña "Contratos por vencer"), mismo flujo.
  Future<Result<FormatoBaja>> getFormatoBaja(int candidatoId, {bool empleado = false}) =>
      _formatoBaja(candidatoId, (dio) => dio.get(_rutaFormatoBaja(candidatoId, empleado)));

  Future<Result<FormatoBaja>> guardarFormatoBaja(int candidatoId, FormatoBajaDatos datos, {bool empleado = false}) =>
      _formatoBaja(candidatoId, (dio) => dio.put(_rutaFormatoBaja(candidatoId, empleado), data: datos.toJson()));

  /// Lo genera y se lo manda a las abogadas (o se los reenvía corregido).
  Future<Result<FormatoBaja>> enviarFormatoBaja(int candidatoId, FormatoBajaDatos datos, {bool empleado = false}) =>
      _formatoBaja(
        candidatoId,
        (dio) => dio.post('${_rutaFormatoBaja(candidatoId, empleado)}enviar/', data: datos.toJson()),
      );

  String _rutaFormatoBaja(int id, bool empleado) =>
      '/api/rh/${empleado ? 'empleados' : 'candidatos'}/$id/formato-baja/';

  Future<Result<FormatoBaja>> _formatoBaja(int candidatoId, Future<Response<dynamic>> Function(Dio) peticion) async {
    final dio = _dioFactory();
    try {
      _authHeader(dio);
      final response = await peticion(dio);
      return Result.ok(FormatoBaja.fromJson((response.data as Map).cast<String, Object?>()));
    } on DioException catch (e) {
      return Result.error(ApiException.fromDioException(e));
    } on Exception catch (e) {
      return Result.error(e);
    } finally {
      dio.close();
    }
  }

  /// El PDF con lo que está en pantalla, sin guardar ni mandar nada.
  Future<Result<({String url, String nombreArchivo})>> vistaPreviaFormatoBaja(
    int candidatoId,
    FormatoBajaDatos datos, {
    bool empleado = false,
  }) async {
    final dio = _dioFactory();
    try {
      _authHeader(dio);
      final response = await dio.post(
        '${_rutaFormatoBaja(candidatoId, empleado)}vista-previa/',
        data: datos.toJson(),
      );
      final data = response.data as Map;
      return Result.ok((url: data['url'] as String, nombreArchivo: data['nombre_archivo'] as String));
    } on DioException catch (e) {
      return Result.error(ApiException.fromDioException(e));
    } on Exception catch (e) {
      return Result.error(e);
    } finally {
      dio.close();
    }
  }

  Future<Result<EvaluacionDetalle>> getEvaluacionDetalle(String token, {bool publica = false}) async {
    final dio = _dioFactory();
    try {
      _authHeader(dio);
      final ruta = publica ? 'evaluacion-publica' : 'evaluacion';
      final response = await dio.get('/api/rh/empleados/$ruta/$token/');
      final data = response.data as Map;
      return Result.ok((
        nombreCompleto: data['nombre_completo'] as String,
        puesto: data['puesto'] as String,
        fechaVencimientoPeriodo: data['fecha_vencimiento_periodo'] == null
            ? null
            : DateTime.parse(data['fecha_vencimiento_periodo'] as String),
        evaluacionRespuesta: switch (data['evaluacion_respuesta']) {
          'renovar' => EvaluacionRespuesta.renovar,
          'no_renovar' => EvaluacionRespuesta.noRenovar,
          _ => null,
        },
        evaluacionMotivoNoRenovacion: data['evaluacion_motivo_no_renovacion'] as String? ?? '',
        evaluacionRespondidaEn: data['evaluacion_respondida_en'] == null
            ? null
            : DateTime.parse(data['evaluacion_respondida_en'] as String),
        // Un servidor anterior no lo manda: ahí todos venían de Reclutamiento.
        vieneDeReclutamiento: data['viene_de_reclutamiento'] as bool? ?? true,
      ));
    } on DioException catch (e) {
      return Result.error(ApiException.fromDioException(e));
    } on Exception catch (e) {
      return Result.error(e);
    } finally {
      dio.close();
    }
  }

  Future<Result<void>> responderEvaluacion(
    String token,
    EvaluacionRespuesta respuesta, {
    String? motivo,
    bool publica = false,
  }) async {
    final dio = _dioFactory();
    try {
      _authHeader(dio);
      await dio.post(
        '/api/rh/empleados/${publica ? 'evaluacion-publica' : 'evaluacion'}/$token/responder/',
        data: {
          'respuesta': respuesta == EvaluacionRespuesta.renovar ? 'renovar' : 'no_renovar',
          if (motivo != null) 'motivo': motivo,
        },
      );
      return const Result.ok(null);
    } on DioException catch (e) {
      return Result.error(ApiException.fromDioException(e));
    } on Exception catch (e) {
      return Result.error(e);
    } finally {
      dio.close();
    }
  }

  // PRACTICANTES
  Future<Result<List<PracticanteApiModel>>> getPracticantes() async {
    final dio = _dioFactory();
    try {
      _authHeader(dio);
      final response = await dio.get('/api/rh/PracticantesResidentes/');
      final result = (response.data as List)
      .map((json) => PracticanteApiModel.fromJson(json))
      .toList();
      return Result.ok(result);
    } on DioException catch (e) {
      return Result.error(ApiException.fromDioException(e));
    } on Exception catch (e) {
      return Result.error(e);
    } finally {
      dio.close();
    }
  }

  Future<Result<PracticanteApiModel>> getPracticante(int id) async {
    final dio = _dioFactory();
    try {
      _authHeader(dio);
      final response = await dio.get('/api/rh/PracticantesResidentes/$id/');
      final result = PracticanteApiModel.fromJson(response.data);
      return Result.ok(result);
    } on DioException catch (e) {
      return Result.error(ApiException.fromDioException(e));
    } on Exception catch (e) {
      return Result.error(e);
    } finally {
      dio.close();
    }
  }

  Future<Result<String>> cambiarEstadoPracticante(int id, {
    required String estado,
    String? motivoBaja,
    DateTime? fechaBaja,
    PlatformFile? cartaLiberacion,
  }) async {
    final dio = _dioFactory();
    try {
      _authHeader(dio);
      final formData = FormData.fromMap({
        'estado': estado,
        if (motivoBaja != null) 'motivo_baja': motivoBaja,
        if (fechaBaja != null) 'fecha_baja': fechaBaja.toShortIsoString(),
        if (cartaLiberacion != null) 'carta_liberacion': MultipartFile.fromBytes(
          cartaLiberacion.bytes!,
          filename: cartaLiberacion.name,
          contentType: getMediaTypeFromExtension(cartaLiberacion.extension!),
        ),
      });
      final response = await dio.patch('/api/rh/PracticantesResidentes/$id/cambiar-estado/', data: formData);
      final data = response.data as Map<String, dynamic>;
      final message = (data['detalle'] ?? data['message'] ?? 'Estado actualizado correctamente') as String;
      return Result.ok(message);
    } on DioException catch (e) {
      return Result.error(ApiException.fromDioException(e));
    } on Exception catch (e) {
      return Result.error(e);
    } finally {
      dio.close();
    }
  }

  // "Forzar baja por abandono": `base` es la ruta del empleado o practicante
  // (mismas acciones en los dos ViewSets del backend).
  Future<Result<RevisionAbandono>> _revisionAbandono(String base) async {
    final dio = _dioFactory();
    try {
      _authHeader(dio);
      final response = await dio.get('$base/revision-abandono/');
      return Result.ok(RevisionAbandono.fromJson(response.data));
    } on DioException catch (e) {
      return Result.error(ApiException.fromDioException(e));
    } on Exception catch (e) {
      return Result.error(e);
    } finally {
      dio.close();
    }
  }

  Future<Result<void>> _bajaPorAbandono(String base, BajaAbandonoParams params) async {
    final dio = _dioFactory();
    try {
      _authHeader(dio);
      final formData = FormData.fromMap({
        'fecha_baja': params.fechaBaja.toShortIsoString(),
        'justificacion': params.justificacion,
        'nota': params.nota,
      });
      for (final evidencia in params.evidencias) {
        formData.files.add(MapEntry('evidencias', MultipartFile.fromBytes(
          evidencia.bytes!,
          filename: evidencia.name,
          contentType: getMediaTypeFromExtension(evidencia.extension!),
        )));
      }
      await dio.post('$base/baja-por-abandono/', data: formData);
      return const Result.ok(null);
    } on DioException catch (e) {
      return Result.error(ApiException.fromDioException(e));
    } on Exception catch (e) {
      return Result.error(e);
    } finally {
      dio.close();
    }
  }

  Future<Result<RevisionAbandono>> revisionAbandonoEmpleado(int id) =>
      _revisionAbandono('/api/rh/empleados/$id');

  Future<Result<void>> bajaPorAbandonoEmpleado(BajaAbandonoParams params) =>
      _bajaPorAbandono('/api/rh/empleados/${params.id}', params);

  Future<Result<RevisionAbandono>> revisionAbandonoPracticante(int id) =>
      _revisionAbandono('/api/rh/PracticantesResidentes/$id');

  Future<Result<void>> bajaPorAbandonoPracticante(BajaAbandonoParams params) =>
      _bajaPorAbandono('/api/rh/PracticantesResidentes/${params.id}', params);

  Future<Result<PracticanteApiModel>> createPracticante(PracticanteCreateParams params) async {
    final dio = _dioFactory();
    try {
      _authHeader(dio);
      MultipartFile? toMultipart(PlatformFile? file) => file == null ? null : MultipartFile.fromBytes(
        file.bytes!,
        filename: file.name,
        contentType: getMediaTypeFromExtension(file.extension!),
      );
      final formData = FormData.fromMap({
        'nombre_completo': params.nombreCompleto,
        'tipo': params.tipo.name,
        'universidad': params.universidadId,
        'puesto': params.puestoId,
        'fecha_nacimiento': params.fechaNacimiento.toShortIsoString(),
        'salario_diario': params.salarioDiario.toString(),
        'clabe_interbancaria': params.clabeInterbancaria,
        'numero_contacto': params.numeroContacto,
        'contacto_emergencia': params.contactoEmergencia,
        'rfc': params.rfc,
        'curp': params.curp,
        'numero_seguro_social': params.numeroSeguroSocial,
        'direccion_completa': params.direccionCompleta,
        'telefono': params.telefono,
        if (params.correo != null) 'correo': params.correo,
        if (params.departamentoId != null) 'departamento': params.departamentoId,
        if (params.rol != null) 'rol': params.rol,
        if (params.fechaAlta != null) 'fecha_alta': params.fechaAlta!.toShortIsoString(),
        'fecha_ingreso': params.fechaIngreso.toShortIsoString(),
        'fecha_terminacion': params.fechaTerminacion.toShortIsoString(),
        'identificacion_oficial': toMultipart(params.identificacionOficial),
        'acta_nacimiento': toMultipart(params.actaNacimiento),
        'estado_cuenta': toMultipart(params.estadoCuenta),
        'pdf_rfc': toMultipart(params.pdfRfc),
        'pdf_curp': toMultipart(params.pdfCurp),
        'pdf_numero_seguro_social': toMultipart(params.pdfNumeroSeguroSocial),
        'comprobante_domicilio': toMultipart(params.comprobanteDomicilio),
        'carta_presentacion': toMultipart(params.cartaPresentacion),
        'curriculum_vitae': toMultipart(params.curriculumVitae),
      });
      final response = await dio.post('/api/rh/PracticantesResidentes/', data: formData);
      final result = PracticanteApiModel.fromJson(response.data);
      return Result.ok(result);
    } on DioException catch (e) {
      return Result.error(ApiException.fromDioException(e));
    } on Exception catch (e) {
      return Result.error(e);
    } finally {
      dio.close();
    }
  }

  /// Captura el tipo de contrato y la fecha de terminación de un empleado
  /// dado de alta con "Nuevo empleado" que no los tiene. El backend lo
  /// rechaza si ya los tenía (solo se corrigen desde el admin), si viene de
  /// Reclutamiento o si quien lo manda no es de RH.
  Future<Result<void>> capturarContratoEmpleado(int id, TipoContrato tipo, DateTime? fechaTerminacion) async {
    final dio = _dioFactory();
    try {
      _authHeader(dio);
      await dio.patch('/api/rh/empleados/$id/', data: FormData.fromMap({
        'tipo_contrato': tipo.valor,
        if (fechaTerminacion != null) 'fecha_terminacion_contrato': fechaTerminacion.toShortIsoString(),
      }));
      return const Result.ok(null);
    } on DioException catch (e) {
      return Result.error(ApiException.fromDioException(e));
    } on Exception catch (e) {
      return Result.error(e);
    } finally {
      dio.close();
    }
  }

  /// Asigna la fecha de terminación a un practicante que no la tiene. El
  /// backend la rechaza si ya tenía una (solo se corrige desde el admin) o
  /// si quien la manda no es de RH.
  Future<Result<void>> asignarFechaTerminacionPracticante(int id, DateTime fecha) async {
    final dio = _dioFactory();
    try {
      _authHeader(dio);
      await dio.patch('/api/rh/PracticantesResidentes/$id/', data: {
        'fecha_terminacion': fecha.toShortIsoString(),
      });
      return const Result.ok(null);
    } on DioException catch (e) {
      return Result.error(ApiException.fromDioException(e));
    } on Exception catch (e) {
      return Result.error(e);
    } finally {
      dio.close();
    }
  }

  Future<Result<EvaluacionPracticanteDetalle>> getEvaluacionPracticante(String token, {bool publica = false}) async {
    final dio = _dioFactory();
    try {
      _authHeader(dio);
      final ruta = publica ? 'evaluacion-publica' : 'evaluacion';
      final response = await dio.get('/api/rh/PracticantesResidentes/$ruta/$token/');
      final json = response.data as Map<String, dynamic>;
      return Result.ok((
        nombreCompleto: json['nombre_completo'] as String,
        tipo: json['tipo'] as String,
        puesto: json['puesto'] as String,
        fechaTerminacion: json['fecha_terminacion'] == null
            ? null
            : DateTime.parse(json['fecha_terminacion'] as String),
        evaluacionRespuesta: _parseEvaluacionPracticanteRespuesta(json['evaluacion_respuesta']),
        evaluacionMotivo: json['evaluacion_motivo'] as String? ?? '',
        evaluacionRespondidaEn: json['evaluacion_respondida_en'] == null
            ? null
            : DateTime.parse(json['evaluacion_respondida_en'] as String).toLocal(),
        puestos: [
          for (final p in json['puestos'] as List? ?? const [])
            (id: (p as Map)['id'] as int, nombre: p['nombre'] as String, rol: p['rol'] as String?),
        ],
        puestoId: json['puesto_id'] as int?,
        rol: json['rol'] as String?,
        justificacion: json['justificacion'] as String? ?? '',
        solicitudEstatus: json['solicitud_estatus'] as String?,
        comentarioDireccion: json['comentario_direccion'] as String? ?? '',
        requiereAprobacionDireccion: json['requiere_aprobacion_direccion'] as bool? ?? true,
      ));
    } on DioException catch (e) {
      return Result.error(ApiException.fromDioException(e));
    } on Exception catch (e) {
      return Result.error(e);
    } finally {
      dio.close();
    }
  }

  Future<Result<void>> responderEvaluacionPracticante(
    String token,
    EvaluacionPracticanteRespuesta respuesta, {
    String? motivo,
    PropuestaContratacion? contratacion,
    bool publica = false,
  }) async {
    final dio = _dioFactory();
    try {
      _authHeader(dio);
      await dio.post(
        '/api/rh/PracticantesResidentes/${publica ? 'evaluacion-publica' : 'evaluacion'}/$token/responder/',
        data: {
          'respuesta': respuesta == EvaluacionPracticanteRespuesta.contratar ? 'contratar' : 'terminar',
          if (motivo != null) 'motivo': motivo,
          if (contratacion != null) ...{
            'puesto': contratacion.puestoId,
            'rol': contratacion.rol,
            'justificacion': contratacion.justificacion,
          },
        },
      );
      return const Result.ok(null);
    } on DioException catch (e) {
      return Result.error(ApiException.fromDioException(e));
    } on Exception catch (e) {
      return Result.error(e);
    } finally {
      dio.close();
    }
  }

  Future<Result<List<PracticantePorEvaluarItem>>> getMisEvaluacionesPendientesPracticantes() async {
    final dio = _dioFactory();
    try {
      _authHeader(dio);
      final response = await dio.get('/api/rh/PracticantesResidentes/mis-evaluaciones-pendientes/');
      PracticantePorEvaluarItem parseItem(Map<String, dynamic> json) => (
        id: json['id'] as int,
        nombreCompleto: json['nombre_completo'] as String,
        tipo: json['tipo'] as String,
        puesto: json['puesto'] as String,
        fechaTerminacion: DateTime.parse(json['fecha_terminacion'] as String),
        evaluacionToken: json['evaluacion_token'] as String,
      );
      return Result.ok((response.data['practicantes'] as List).map((e) => parseItem(e)).toList());
    } on DioException catch (e) {
      return Result.error(ApiException.fromDioException(e));
    } on Exception catch (e) {
      return Result.error(e);
    } finally {
      dio.close();
    }
  }

  Future<Result<List<SeguimientoPracticanteItem>>> getSeguimientoEvaluacionesPracticantes() async {
    final dio = _dioFactory();
    try {
      _authHeader(dio);
      final response = await dio.get('/api/rh/PracticantesResidentes/seguimiento-evaluaciones/');
      const etapaByValue = {
        'en_curso': EtapaSeguimientoPracticante.enCurso,
        'evaluacion_pendiente': EtapaSeguimientoPracticante.evaluacionPendiente,
        'contratar': EtapaSeguimientoPracticante.contratar,
        'terminar': EtapaSeguimientoPracticante.terminar,
      };
      SeguimientoPracticanteItem parseItem(Map<String, dynamic> json) => (
        id: json['id'] as int,
        nombreCompleto: json['nombre_completo'] as String,
        tipo: json['tipo'] as String,
        puesto: json['puesto'] as String,
        jefe: json['jefe'] as String,
        fechaTerminacion: DateTime.parse(json['fecha_terminacion'] as String),
        etapa: etapaByValue[json['etapa']]!,
        evaluacionNotificadaEn: json['evaluacion_notificada_en'] == null
            ? null
            : DateTime.parse(json['evaluacion_notificada_en'] as String).toLocal(),
        evaluacionMotivo: json['evaluacion_motivo'] as String? ?? '',
        evaluacionRespondidaEn: json['evaluacion_respondida_en'] == null
            ? null
            : DateTime.parse(json['evaluacion_respondida_en'] as String).toLocal(),
        solicitudEstatus: (json['solicitud'] as Map?)?['estatus'] as String?,
        comentarioDireccion: (json['solicitud'] as Map?)?['comentario_direccion'] as String? ?? '',
        candidatoEstado: (json['candidato'] as Map?)?['estado'] as String?,
        contratoSolicitado: (json['candidato'] as Map?)?['contrato_solicitado'] as bool? ?? false,
      );
      return Result.ok((response.data['practicantes'] as List).map((e) => parseItem(e)).toList());
    } on DioException catch (e) {
      return Result.error(ApiException.fromDioException(e));
    } on Exception catch (e) {
      return Result.error(e);
    } finally {
      dio.close();
    }
  }

  Future<Result<SolicitudVacante>> iniciarContratacionPracticante(
    int solicitudId, {
    required String correo,
    required PlatformFile cartaOferta,
  }) async {
    final dio = _dioFactory();
    try {
      _authHeader(dio);
      final formData = FormData.fromMap({
        'correo': correo,
        'carta_oferta': MultipartFile.fromBytes(
          cartaOferta.bytes!,
          filename: cartaOferta.name,
          contentType: getMediaTypeFromExtension(cartaOferta.extension!),
        ),
      });
      final response = await dio.post(
        '/api/rh/solicitudes-vacante/$solicitudId/iniciar-contratacion-practicante/',
        data: formData,
      );
      return Result.ok(SolicitudVacante.fromJson(response.data));
    } on DioException catch (e) {
      return Result.error(ApiException.fromDioException(e));
    } on Exception catch (e) {
      return Result.error(e);
    } finally {
      dio.close();
    }
  }

  EvaluacionPracticanteRespuesta? _parseEvaluacionPracticanteRespuesta(Object? value) => switch (value) {
    'contratar' => EvaluacionPracticanteRespuesta.contratar,
    'terminar' => EvaluacionPracticanteRespuesta.terminar,
    _ => null,
  };

  Future<Result<CredencialesGeneradas>> regenerarPasswordPracticante(int id) async {
    final dio = _dioFactory();
    try {
      _authHeader(dio);
      final response = await dio.post('/api/rh/PracticantesResidentes/$id/regenerar-password/');
      final result = CredencialesGeneradas.fromJson(response.data);
      return Result.ok(result);
    } on DioException catch (e) {
      return Result.error(ApiException.fromDioException(e));
    } on Exception catch (e) {
      return Result.error(e);
    } finally {
      dio.close();
    }
  }

  // UNIVERSIDADES
  Future<Result<List<Universidad>>> getUniversidades() async {
    final dio = _dioFactory();
    try {
      _authHeader(dio);
      final response = await dio.get('/api/rh/Universidad/');
      final result = (response.data as List)
      .map((json) => Universidad.fromJson(json))
      .toList();
      return Result.ok(result);
    } on DioException catch (e) {
      return Result.error(ApiException.fromDioException(e));
    } on Exception catch (e) {
      return Result.error(e);
    } finally {
      dio.close();
    }
  }

  Future<Result<Universidad>> createUniversidad(String nombre, String direccion, String numeroContacto) async {
    final dio = _dioFactory();
    try {
      _authHeader(dio);
      final response = await dio.post('/api/rh/Universidad/', data: {
        'nombre': nombre,
        'direccion': direccion,
        'numero_contacto': numeroContacto,
      });
      final result = Universidad.fromJson(response.data);
      return Result.ok(result);
    } on DioException catch (e) {
      return Result.error(ApiException.fromDioException(e));
    } on Exception catch (e) {
      return Result.error(e);
    } finally {
      dio.close();
    }
  }

  // PUESTOS
  Future<Result<List<Puesto>>> getPuestos() async {
    final dio = _dioFactory();
    try {
      _authHeader(dio);
      final response = await dio.get('/api/rh/puesto/');
      final result = (response.data as List)
      .map((json) => Puesto.fromJson(json))
      .toList();
      return Result.ok(result);
    } on DioException catch (e) {
      return Result.error(ApiException.fromDioException(e));
    } on Exception catch (e) {
      return Result.error(e);
    } finally {
      dio.close();
    }
  }

  Future<Result<Puesto>> createPuesto(
    String nombre,
    String tipos, {
    String? rol,
    String? responsabilidades,
    List<int>? departamentoIds,
    List<PreguntaPuesto>? preguntas,
    bool? requiereInformacionCompleta,
  }) async {
    final dio = _dioFactory();
    try {
      _authHeader(dio);
      final response = await dio.post('/api/rh/puesto/', data: {
        'nombre': nombre,
        'tipos': tipos,
        if (rol != null) 'rol': rol,
        if (responsabilidades != null) 'responsabilidades': responsabilidades,
        if (departamentoIds != null) 'departamentos': departamentoIds,
        if (preguntas != null) 'preguntas': preguntas.map((p) => p.toJson()).toList(),
        if (requiereInformacionCompleta != null) 'requiere_informacion_completa': requiereInformacionCompleta,
      });
      final result = Puesto.fromJson(response.data);
      return Result.ok(result);
    } on DioException catch (e) {
      return Result.error(ApiException.fromDioException(e));
    } on Exception catch (e) {
      return Result.error(e);
    } finally {
      dio.close();
    }
  }

  Future<Result<Puesto>> updatePuesto(
    int id, {
    required String nombre,
    required String tipos,
    String? rol,
    String? responsabilidades,
    List<int>? departamentoIds,
    List<PreguntaPuesto>? preguntas,
  }) async {
    final dio = _dioFactory();
    try {
      _authHeader(dio);
      final response = await dio.patch('/api/rh/puesto/$id/', data: {
        'nombre': nombre,
        'tipos': tipos,
        if (rol != null) 'rol': rol,
        if (responsabilidades != null) 'responsabilidades': responsabilidades,
        if (departamentoIds != null) 'departamentos': departamentoIds,
        if (preguntas != null) 'preguntas': preguntas.map((p) => p.toJson()).toList(),
      });
      final result = Puesto.fromJson(response.data);
      return Result.ok(result);
    } on DioException catch (e) {
      return Result.error(ApiException.fromDioException(e));
    } on Exception catch (e) {
      return Result.error(e);
    } finally {
      dio.close();
    }
  }

  Future<Result<void>> deletePuesto(int id) async {
    final dio = _dioFactory();
    try {
      _authHeader(dio);
      await dio.delete('/api/rh/puesto/$id/');
      return const Result.ok(null);
    } on DioException catch (e) {
      return Result.error(ApiException.fromDioException(e));
    } on Exception catch (e) {
      return Result.error(e);
    } finally {
      dio.close();
    }
  }

  Future<Result<Puesto>> uploadTabuladorSalarial(int puestoId, PlatformFile file) async {
    final dio = _dioFactory();
    try {
      _authHeader(dio);
      final formData = FormData.fromMap({
        'tabulador_salarial': MultipartFile.fromBytes(
          file.bytes!,
          filename: file.name,
          contentType: getMediaTypeFromExtension(file.extension!),
        ),
      });
      final response = await dio.patch('/api/rh/puesto/$puestoId/', data: formData);
      final result = Puesto.fromJson(response.data);
      return Result.ok(result);
    } on DioException catch (e) {
      return Result.error(ApiException.fromDioException(e));
    } on Exception catch (e) {
      return Result.error(e);
    } finally {
      dio.close();
    }
  }

  // USUARIOS
  Future<Result<List<User>>> getUsers({UserQuery? query}) async {
    final dio = _dioFactory();
    try {
      _authHeader(dio);
      final response = await dio.get('/api/usuarios/all/', queryParameters: query?.toMap());
      final result = (response.data as List)
      .map((json) => User.fromJson(json))
      .toList();
      return Result.ok(result);
    } on DioException catch (e) {
      return Result.error(ApiException.fromDioException(e));
    } on Exception catch (e) {
      return Result.error(e);
    } finally {
      dio.close();
    }
  }

  Future<Result<User>> getCurrentUser() async {
    final dio = _dioFactory();
    try {
      _authHeader(dio);
      final response = await dio.get('/api/loginbytoken/');
      final result = User.fromJson(response.data['user']);
      return Result.ok(result);
    } on DioException catch (e) {
      return Result.error(ApiException.fromDioException(e));
    } on Exception catch (e) {
      return Result.error(e);
    } catch (e) {
      return Result.error(Exception('$e'));
    } finally {
      dio.close();
    }
  }

  Future<Result<User>> patchUser(int id, Map<String, Object?> patchValues) async {
    final dio = _dioFactory();
    try {
      _authHeader(dio);
      final response = await dio.patch('/api/usuarios/$id/', data: patchValues);
      final result = User.fromJson(response.data);
      return Result.ok(result);
    } on DioException catch (e) {
      return Result.error(ApiException.fromDioException(e));
    } on Exception catch (e) {
      return Result.error(e);
    } catch (e) {
      return Result.error(Exception('$e'));
    } finally {
      dio.close();
    }
  }

  // HORARIOS
  Future<Result<List<Horario>>> getHorarios() async {
    final dio = _dioFactory();
    try {
      _authHeader(dio);
      final response = await dio.get('/api/rh/horarios/');
      final result = (response.data as List)
      .map((json) => Horario.fromJson(json))
      .toList();
      return Result.ok(result);
    } on DioException catch (e) {
      return Result.error(ApiException.fromDioException(e));
    } on Exception catch (e) {
      return Result.error(e);
    } finally {
      dio.close();
    }
  }

  Future<Result<Horario>> createHorario(Horario horario) async {
    final dio = _dioFactory();
    try {
      _authHeader(dio);
      final response = await dio.post('/api/rh/horarios/', data: horario.toJson());
      final result = Horario.fromJson(response.data);
      return Result.ok(result);
    } on DioException catch (e) {
      return Result.error(ApiException.fromDioException(e));
    } on Exception catch (e) {
      return Result.error(e);
    } finally {
      dio.close();
    }
  }

  // DEPARTAMENTOS
  Future<Result<List<Departamento>>> getDepartamentos() async {
    final dio = _dioFactory();
    try {
      _authHeader(dio);
      final response = await dio.get('/api/departamentos/');
      final result = (response.data as List)
      .map((json) => Departamento.fromJson(json))
      .toList();
      return Result.ok(result);
    } on DioException catch (e) {
      return Result.error(ApiException.fromDioException(e));
    } on Exception catch (e) {
      return Result.error(e);
    } finally {
      dio.close();
    }
  }

  // REPORTES
  Future<Result<ReporteAsistenciaResponse>> getReporteAsistencia(DateTime start, DateTime end) async {
    final dio = _dioFactory();
    try {
      _authHeader(dio);
      final Map<String, dynamic> queryParams = {
        'start_date': start.toIso8601String(),
        'end_date': end.toIso8601String(),
      };
      final response = await dio.get('/api/rh/reportes/asistencias/', queryParameters: queryParams);
      final result = ReporteAsistenciaResponse.fromJson(response.data);
      return Result.ok(result);
    } on DioException catch (e) {
      return Result.error(ApiException.fromDioException(e));
    } on Exception catch (e) {
      return Result.error(e);
    } finally {
      dio.close();
    }
  }

  Future<Result<ReporteIncidenciaNominaResponse>> getReporteIncidenciaNomina(DateTime start, DateTime end) async {
    final dio = _dioFactory();
    try {
      _authHeader(dio);
      final response = await dio.get(
        '/api/rh/reportes/incidencias-nomina/',
        queryParameters: {
          'start_date': start.toShortIsoString(),
          'end_date': end.toShortIsoString(),
        },
      );
      final result = ReporteIncidenciaNominaResponse.fromJson(response.data);
      return Result.ok(result);
    } on DioException catch (e) {
      return Result.error(ApiException.fromDioException(e));
    } on Exception catch (e) {
      return Result.error(e);
    } finally {
      dio.close();
    }
  }

  Future<Result<void>> patchAsistenciaCorreccion({
    required int usuarioId,
    required DateTime fecha,
    required String campo,
    required String valor,
  }) async {
    final dio = _dioFactory();
    try {
      _authHeader(dio);
      await dio.patch(
        '/api/rh/reportes/incidencias-nomina/',
        data: {
          'usuario': usuarioId,
          'fecha': fecha.toShortIsoString(),
          'campo': campo,
          'valor': valor,
        },
      );
      return Result.ok(null);
    } on DioException catch (e) {
      return Result.error(ApiException.fromDioException(e));
    } on Exception catch (e) {
      return Result.error(e);
    } finally {
      dio.close();
    }
  }

  /// Genera el PDF semanal de incidencias de nomina. Regresa la URL del PDF
  /// cuando `force` es true (la generacion es sincrona en ese caso, por lo
  /// que puede tardar mas que el timeout normal de la app para nominas con
  /// muchos empleados -- se le da un timeout propio mas largo); en otro
  /// caso regresa null (se procesa en segundo plano, como el disparo
  /// automatico de los viernes).
  Future<Result<String?>> postGenerateIncidenciaNomina({
    required DateTime date,
    required bool force,
  }) async {
    final dio = _dioFactory();
    try {
      _authHeader(dio);
      final response = await dio.post(
        '/api/rh/reportes/incidencias-nomina/',
        data: {
          'date': date.toShortIsoString(),
          'force': force,
        },
        options: force
            ? Options(receiveTimeout: const Duration(seconds: 120))
            : null,
      );
      final data = response.data;
      final pdf = data is Map ? data['pdf'] : null;
      return Result.ok(pdf is String ? pdf : null);
    } on DioException catch (e) {
      return Result.error(ApiException.fromDioException(e));
    } on Exception catch (e) {
      return Result.error(e);
    } finally {
      dio.close();
    }
  }

  /// Observaciones del correo de nómina de la semana de [semana] (cualquier
  /// día de ella): el texto de RH y las bajas que agrega el sistema.
  Future<Result<ObservacionesNomina>> getObservacionesNomina(DateTime semana) async {
    final dio = _dioFactory();
    try {
      _authHeader(dio);
      final response = await dio.get(
        '/api/rh/reportes/incidencias-nomina/observaciones/',
        queryParameters: {'semana': semana.toShortIsoString()},
      );
      return Result.ok(ObservacionesNomina.fromJson(response.data));
    } on DioException catch (e) {
      return Result.error(ApiException.fromDioException(e));
    } on Exception catch (e) {
      return Result.error(e);
    } finally {
      dio.close();
    }
  }

  /// Guarda el texto, aunque el correo de esa semana ya haya salido.
  Future<Result<ObservacionesNomina>> putObservacionesNomina({
    required DateTime semana,
    required String texto,
  }) async {
    final dio = _dioFactory();
    try {
      _authHeader(dio);
      final response = await dio.put(
        '/api/rh/reportes/incidencias-nomina/observaciones/',
        data: {'semana': semana.toShortIsoString(), 'texto': texto},
      );
      return Result.ok(ObservacionesNomina.fromJson(response.data));
    } on DioException catch (e) {
      return Result.error(ApiException.fromDioException(e));
    } on Exception catch (e) {
      return Result.error(e);
    } finally {
      dio.close();
    }
  }

  MultipartFile _documentoObservaciones(PlatformFile archivo) => MultipartFile.fromBytes(
    archivo.bytes!,
    filename: archivo.name,
    contentType: getMediaTypeFromExtension(archivo.extension ?? ''),
  );

  /// Adjunta un documento a las observaciones de la semana; regresa las
  /// observaciones completas.
  Future<Result<ObservacionesNomina>> postDocumentoObservaciones({
    required DateTime semana,
    required PlatformFile archivo,
  }) async {
    final dio = _dioFactory();
    try {
      _authHeader(dio);
      final response = await dio.post(
        '/api/rh/reportes/incidencias-nomina/observaciones/documentos/',
        data: FormData.fromMap({'semana': semana.toShortIsoString(), 'archivo': _documentoObservaciones(archivo)}),
      );
      return Result.ok(ObservacionesNomina.fromJson(response.data));
    } on DioException catch (e) {
      return Result.error(ApiException.fromDioException(e));
    } on Exception catch (e) {
      return Result.error(e);
    } finally {
      dio.close();
    }
  }

  /// Le cambia el nombre y/o reemplaza el archivo de un documento de las
  /// observaciones; regresa las observaciones completas.
  Future<Result<ObservacionesNomina>> patchDocumentoObservaciones({
    required int id,
    String? nombre,
    PlatformFile? archivo,
  }) async {
    final dio = _dioFactory();
    try {
      _authHeader(dio);
      final response = await dio.patch(
        '/api/rh/reportes/incidencias-nomina/observaciones/documentos/$id/',
        data: FormData.fromMap({
          'nombre': ?nombre,
          if (archivo != null) 'archivo': _documentoObservaciones(archivo),
        }),
      );
      return Result.ok(ObservacionesNomina.fromJson(response.data));
    } on DioException catch (e) {
      return Result.error(ApiException.fromDioException(e));
    } on Exception catch (e) {
      return Result.error(e);
    } finally {
      dio.close();
    }
  }

  /// Borra un documento de las observaciones; regresa las observaciones
  /// completas.
  Future<Result<ObservacionesNomina>> deleteDocumentoObservaciones(int id) async {
    final dio = _dioFactory();
    try {
      _authHeader(dio);
      final response = await dio.delete('/api/rh/reportes/incidencias-nomina/observaciones/documentos/$id/');
      return Result.ok(ObservacionesNomina.fromJson(response.data));
    } on DioException catch (e) {
      return Result.error(ApiException.fromDioException(e));
    } on Exception catch (e) {
      return Result.error(e);
    } finally {
      dio.close();
    }
  }

  // FIRMAS
  Future<Result<Signature>> postSignature(User user, Uint8List imageBytes) async {
    final dio = _dioFactory();
    try {
      _authHeader(dio);
      
      final formData = FormData.fromMap({
        'image': MultipartFile.fromBytes(
          imageBytes,
          filename: 'fingerprint-signature.jpg',
          contentType: MediaType('image', 'jpg'),
        ),
        'usuario': user.id,
      });
      final response = await dio.post('/api/rh/signatures/', data: formData);
      final result = Signature.fromJson(response.data);
      return Result.ok(result);
    } on DioException catch (e) {
      return Result.error(ApiException.fromDioException(e));
    } on Exception catch (e) {
      return Result.error(e);
    } finally {
      dio.close();
    }
  }
}

class ApiException implements Exception {
  final String message;
  final int statusCode;
  final String? errorCode;
  /// Cuerpo JSON de la respuesta de error, para leer campos extra que manda
  /// el backend junto con [errorCode] (ej. `hora_permitida` en `early_entry`).
  final Map<String, dynamic>? data;
  /// La solicitud se canceló por tardar demasiado (al conectar, al enviar o
  /// al esperar la respuesta), normalmente por mala conexión.
  final bool tiempoAgotado;

  const ApiException(
    this.message,
    this.statusCode,
    {
      this.errorCode,
      this.data,
      this.tiempoAgotado = false,
    }
  );

  @override
  String toString() {
    return 'ApiException: [$statusCode] $message';
  }

  factory ApiException.fromDioException(DioException e) {
    String? errorCode;
    Map<String, dynamic>? data;

    try {
      if (e.response != null && e.response!.data is Map<String, dynamic>) {
        final json = e.response!.data;
        data = json;
        if (json.containsKey('code')) {
          errorCode = json['code'] as String;
        }
      }
    } catch (e) {
      // Response wasn't json or code wasn't a string
      errorCode = null;
    }

    return ApiException(
      e.response?.data?.toString() ?? e.message ?? 'No message provided',
      e.response?.statusCode ?? 0,
      errorCode: errorCode,
      data: data,
      tiempoAgotado: const {
        DioExceptionType.connectionTimeout,
        DioExceptionType.sendTimeout,
        DioExceptionType.receiveTimeout,
      }.contains(e.type),
    );
  }
}