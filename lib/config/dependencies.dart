import 'package:dio/dio.dart';
import 'package:provider/provider.dart';
import 'package:provider/single_child_widget.dart';
import 'package:ri_rh_v2/data/repositories/asistencia/asistencia_repository.dart';
import 'package:ri_rh_v2/data/repositories/asistencia/asistencia_repository_local.dart';
import 'package:ri_rh_v2/data/repositories/asistencia/asistencia_repository_remote.dart';
import 'package:ri_rh_v2/data/repositories/auth/auth_repository.dart';
import 'package:ri_rh_v2/data/repositories/auth/auth_repository_dev.dart';
import 'package:ri_rh_v2/data/repositories/auth/auth_repository_remote.dart';
import 'package:ri_rh_v2/data/repositories/avisos/avisos_repository.dart';
import 'package:ri_rh_v2/data/repositories/avisos/avisos_repository_local.dart';
import 'package:ri_rh_v2/data/repositories/avisos/avisos_repository_remote.dart';
import 'package:ri_rh_v2/data/repositories/bajas/bajas_repository.dart';
import 'package:ri_rh_v2/data/repositories/bajas/bajas_repository_local.dart';
import 'package:ri_rh_v2/data/repositories/bajas/bajas_repository_remote.dart';
import 'package:ri_rh_v2/data/repositories/uso_ia/uso_ia_repository.dart';
import 'package:ri_rh_v2/data/repositories/uso_ia/uso_ia_repository_local.dart';
import 'package:ri_rh_v2/data/repositories/uso_ia/uso_ia_repository_remote.dart';
import 'package:ri_rh_v2/data/repositories/dias_festivos/dias_festivos_repository.dart';
import 'package:ri_rh_v2/data/repositories/dias_festivos/dias_festivos_repository_local.dart';
import 'package:ri_rh_v2/data/repositories/dias_festivos/dias_festivos_repository_remote.dart';
import 'package:ri_rh_v2/data/repositories/empleados/empleados_repository.dart';
import 'package:ri_rh_v2/data/repositories/empleados/empleados_repository_local.dart';
import 'package:ri_rh_v2/data/repositories/empleados/empleados_repository_remote.dart';
import 'package:ri_rh_v2/data/repositories/fingerprint/fingerprint_repository.dart';
import 'package:ri_rh_v2/data/repositories/fingerprint/fingerprint_repository_local.dart';
import 'package:ri_rh_v2/data/repositories/fingerprint/fingerprint_repository_remote.dart';
import 'package:ri_rh_v2/data/repositories/horario/horario_repository.dart';
import 'package:ri_rh_v2/data/repositories/horario/horario_repository_local.dart';
import 'package:ri_rh_v2/data/repositories/horario/horario_repository_remote.dart';
import 'package:ri_rh_v2/data/repositories/incidencias/incidencias_repository.dart';
import 'package:ri_rh_v2/data/repositories/incidencias/incidencias_repository_local.dart';
import 'package:ri_rh_v2/data/repositories/incidencias/incidencias_repository_remote.dart';
import 'package:ri_rh_v2/data/repositories/practicantes/practicantes_repository.dart';
import 'package:ri_rh_v2/data/repositories/practicantes/practicantes_repository_local.dart';
import 'package:ri_rh_v2/data/repositories/practicantes/practicantes_repository_remote.dart';
import 'package:ri_rh_v2/data/repositories/reportes/reportes_repository.dart';
import 'package:ri_rh_v2/data/repositories/reportes/reportes_repository_local.dart';
import 'package:ri_rh_v2/data/repositories/reportes/reportes_repository_remote.dart';
import 'package:ri_rh_v2/data/repositories/signature/signature_repository.dart';
import 'package:ri_rh_v2/data/repositories/signature/signature_repository_local.dart';
import 'package:ri_rh_v2/data/repositories/signature/signature_repository_remote.dart';
import 'package:ri_rh_v2/data/repositories/users/users_repository.dart';
import 'package:ri_rh_v2/data/repositories/users/users_repository_local.dart';
import 'package:ri_rh_v2/data/repositories/users/users_repository_remote.dart';
import 'package:ri_rh_v2/data/repositories/vacantes/vacantes_repository.dart';
import 'package:ri_rh_v2/data/repositories/vacantes/vacantes_repository_local.dart';
import 'package:ri_rh_v2/data/repositories/vacantes/vacantes_repository_remote.dart';
import 'package:ri_rh_v2/data/services/api/api_client.dart';
import 'package:ri_rh_v2/data/services/api/auth_api_client.dart';
import 'package:ri_rh_v2/data/services/device_auth_service.dart';
import 'package:ri_rh_v2/data/services/file_download/file_download_service_factory.dart';
import 'package:ri_rh_v2/data/services/local/finger_scan/finger_scan_dev.dart';
import 'package:ri_rh_v2/data/services/local/finger_scan/finger_scan_service_factory.dart';
import 'package:ri_rh_v2/data/services/local/local_data_service.dart';
import 'package:ri_rh_v2/data/services/logger/app_logger.dart';
import 'package:ri_rh_v2/data/services/shared_preferences_service.dart';
import 'package:ri_rh_v2/data/services/ventana/ventana_service.dart';
import 'package:ri_rh_v2/ui/core/themes/app_theme_provider.dart';
import 'package:ri_rh_v2/ui/core/viewmodels/auth_viewmodel.dart';
import 'package:ri_rh_v2/ui/core/viewmodels/download_viewmodel.dart';
import 'package:ri_rh_v2/ui/core/viewmodels/notification_viewmodel.dart';
import 'package:ri_rh_v2/ui/core/viewmodels/pantalla_completa_viewmodel.dart';

Dio _dioClient() {
  const apiUrl = String.fromEnvironment('api_url', defaultValue: 'http://localhost:8000');
  return Dio(
    BaseOptions(
      baseUrl: apiUrl,
      connectTimeout: const Duration(seconds: 15),
      receiveTimeout: const Duration(seconds: 15),
      // Sin esto, subir un archivo (ej. la foto de asistencia, documentos de
      // alta) podía quedarse esperando indefinidamente con red inestable,
      // pese a que connect/receive ya tenían límite.
      sendTimeout: const Duration(seconds: 60),
    ),
  );
}

List<SingleChildWidget> get _sharedProviders {
  return [
    // Tema claro siempre, salvo el modo oscuro de prueba en debug (ver
    // modoOscuroDisponible).
    ChangeNotifierProvider(create: (_) => AppThemeProvider()),
    // App de Windows: F11 / Esc para pantalla completa (en web no hace nada).
    ChangeNotifierProvider(
      lazy: false,
      create: (_) => PantallaCompletaViewmodel(ventana: VentanaServiceWindows())..iniciar(),
    ),
    Provider(create: (_) => DeviceAuthService()),
    Provider(create: (_) => getFileDownloadService(
      dioFactory: _dioClient,
    )),
  ];
}

List<SingleChildWidget> get _sharedViewmodels {
  return [
    ChangeNotifierProvider(create: (context) =>
      NotificationViewmodel(
        log: context.read(),
        authRepository: context.read(),
        incidenciasRepository: context.read(),
        empleadosRepository: context.read(),
        vacantesRepository: context.read(),
        bajasRepository: context.read(),
      )
    ),
    ChangeNotifierProvider(create: (context) =>
      DownloadViewmodel(
        log: context.read(),
        fileDownloadService: context.read(),
      )
    ),
    ChangeNotifierProvider(create: (context) =>
      AuthViewmodel(
        authRepository: context.read(),
      ),
    ),
  ];
}

Future<List<SingleChildWidget>> get providersLocal async {
  await LogManager.init(debug: true);

  return [
    ..._sharedProviders,
    Provider.value(value: LogManager.logger),
    Provider(create: (context) =>
      SharedPreferencesService(
        log: context.read(),
      )
    ),
    Provider.value(value: LocalDataService()),
    Provider(create: (context) =>
      FingerScanDev() as FingerScanService,
    ),
    ChangeNotifierProvider(create:(context) =>
      AuthRepositoryDev(
        log: context.read(),
        localDataService: context.read(),
      ) as AuthRepository
    ),
    Provider(create: (context) =>
      AsistenciaRepositoryLocal() as AsistenciaRepository
    ),
    Provider(create: (context) =>
      IncidenciasRepositoryLocal(
        authRepository: context.read(),
        localDataService: context.read(),
      ) as IncidenciasRepository
    ),
    Provider(create: (context) =>
      AvisosRepositoryLocal(
        localDataService: context.read(),
      ) as AvisosRepository
    ),
    Provider(create: (context) =>
      DiasFestivosRepositoryLocal(
        localDataService: context.read(),
      ) as DiasFestivosRepository
    ),
    Provider(create: (context) =>
      VacantesRepositoryLocal() as VacantesRepository
    ),
    Provider(create: (context) =>
      BajasRepositoryLocal() as BajasRepository
    ),
    Provider(create: (context) =>
      UsoIARepositoryLocal() as UsoIARepository
    ),
    Provider(create: (context) =>
      FingerprintRepositoryLocal(
        log: context.read(),
        localDataService: context.read(),
      ) as FingerprintRepository
    ),
    Provider(create: (context) =>
      EmpleadosRepositoryLocal(
        localDataService: context.read(),
      ) as EmpleadosRepository
    ),
    Provider(create: (context) =>
      PracticantesRepositoryLocal(
        localDataService: context.read(),
      ) as PracticantesRepository
    ),
    Provider(create: (context) =>
      ReportesRepositoryLocal(
        localDataService: context.read(),
      ) as ReportesRepository
    ),
    Provider(create: (context) =>
      SignatureRepositoryLocal() as SignatureRepository
    ),
    Provider(create: (context) =>
      UsersRepositoryLocal(
        localDataService: context.read(),
      ) as UsersRepository
    ),
    Provider(create: (context) =>
      HorarioRepositoryLocal(
        localDataService: context.read(),
      ) as HorarioRepository
    ),
    ..._sharedViewmodels,
  ];
}

Future<List<SingleChildWidget>> get providersRemote async {
  await LogManager.init();
  final fingerScanService = getFingerScanService(LogManager.logger);
  fingerScanService.init();

  return [
    ..._sharedProviders,
    Provider.value(value: LogManager.logger),
    Provider(create: (context) =>
      SharedPreferencesService(
        log: context.read(),
      )
    ),
    Provider.value(value: fingerScanService),
    Provider(create: (context) =>
      AuthApiClient(
        dioFactory: _dioClient,
      ),  
    ),
    Provider(create: (context) =>
      ApiClient(
        dioFactory: _dioClient,
      ),
    ),
    ChangeNotifierProvider(create: (context) =>
      AuthRepositoryRemote(
        log: context.read(),
        apiClient: context.read(),
        authApiClient: context.read(),
        sharedPreferencesService: context.read(),
        deviceAuthService: context.read(),
      ) as AuthRepository
    ),
    Provider(create: (context) =>
      AsistenciaRepositoryRemote(
        apiClient: context.read(),
      ) as AsistenciaRepository
    ),
    Provider(create: (context) =>
      IncidenciasRepositoryRemote(
        apiClient: context.read(),
      ) as IncidenciasRepository
    ),
    Provider(create: (context) =>
      AvisosRepositoryRemote(
        apiClient: context.read(),
      ) as AvisosRepository
    ),
    Provider(create: (context) =>
      DiasFestivosRepositoryRemote(
        apiClient: context.read(),
      ) as DiasFestivosRepository
    ),
    Provider(create: (context) =>
      VacantesRepositoryRemote(
        apiClient: context.read(),
      ) as VacantesRepository
    ),
    Provider(create: (context) =>
      BajasRepositoryRemote(
        apiClient: context.read(),
      ) as BajasRepository
    ),
    Provider(create: (context) =>
      UsoIARepositoryRemote(
        apiClient: context.read(),
      ) as UsoIARepository
    ),
    Provider(create: (context) =>
      FingerprintRepositoryRemote(
        log: context.read(),
        fingerScanService: context.read(),
        apiClient: context.read(),
      ) as FingerprintRepository
    ),
    Provider(create: (context) =>
      EmpleadosRepositoryRemote(
        log: context.read(),
        apiClient: context.read(),
      ) as EmpleadosRepository,
    ),
    Provider(create: (context) =>
      PracticantesRepositoryRemote(
        log: context.read(),
        apiClient: context.read(),
      ) as PracticantesRepository
    ),
    Provider(create: (context) =>
      ReportesRepositoryRemote(
        log: context.read(),
        apiClient: context.read(),
      ) as ReportesRepository
    ),
    Provider(create: (context) =>
      SignatureRepositoryRemote(
        log: context.read(),
        apiClient: context.read(),
      ) as SignatureRepository
    ),
    Provider(create: (context) =>
      UsersRepositoryRemote(
        apiClient: context.read(),
      ) as UsersRepository
    ),
    Provider(create: (context) =>
      HorarioRepositoryRemote(
        apiClient: context.read(),
      ) as HorarioRepository
    ),
    ..._sharedViewmodels,
  ];
}