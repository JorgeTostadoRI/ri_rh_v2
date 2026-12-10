import 'package:camera/camera.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:ri_rh_v2/data/services/api/api_client.dart';
import 'package:ri_rh_v2/data/services/api/api_error_codes.dart';
import 'package:ri_rh_v2/routing/routes.dart';
import 'package:ri_rh_v2/ui/asistencia/widgets/entrada_temprana_dialog.dart';
import 'package:ri_rh_v2/ui/asistencia/widgets/falta_no_reportada_dialog.dart';
import 'package:ri_rh_v2/ui/asistencia/widgets/registros_completos_dialog.dart';
import 'package:ri_rh_v2/ui/asistencia/widgets/scanner_status.dart';
import 'package:ri_rh_v2/utils/result.dart' as result;
import 'package:ri_rh_v2/ui/asistencia/view_models/asistencia_viewmodel.dart';
import 'package:ri_rh_v2/ui/asistencia/widgets/fingerprint_button.dart';
import 'package:ri_rh_v2/ui/asistencia/widgets/motd_list.dart';
import 'package:ri_rh_v2/ui/core/themes/app_theme_provider.dart';
import 'package:ri_rh_v2/ui/asistencia/widgets/clock.dart';
import 'package:ri_rh_v2/ui/core/ui/snack_bar.dart';
import 'package:ri_rh_v2/utils/command.dart';
import 'package:ri_rh_v2/utils/debouncer.dart';
import 'package:ri_rh_v2/utils/plataforma.dart';

class AsistenciaScreen extends StatefulWidget {
  const AsistenciaScreen({
    super.key,
    required this.viewmodel,  
  });

  final AsistenciaViewmodel viewmodel;

  @override
  State<AsistenciaScreen> createState() => _AsistenciaScreenState();
}

class _AsistenciaScreenState extends State<AsistenciaScreen> {
  CameraController? _controller;
  late Future<List<CameraDescription>> _getAvailableCameras;
  final Debouncer _debouncer = Debouncer(milliseconds: 60000); // 1 minute

  // Capturado una sola vez: AsistenciaViewmodel guarda el candado
  // _awaitingRegistration y el match de huella en curso. Si el router
  // reconstruye esta ruta a medio flujo (ej. refreshListenable de GoRouter
  // al llamar loginViaChallenge a medio registro), widget.viewmodel pasaría
  // a apuntar a una instancia nueva sin ese candado activo — reabriendo la
  // condición de carrera entre huella y foto que ya se había cerrado. Usar
  // siempre esta misma instancia lo evita.
  late final AsistenciaViewmodel _viewmodel;

  void _onRegisterResult() {
    if (_viewmodel.register.completed) {
      final asistencia = (_viewmodel.register.result as result.Ok).value;
      final faltaNoReportada = asistencia.faltaNoReportada;
      if (faltaNoReportada != null) {
        showDialog(
          context: context,
          barrierDismissible: false,
          builder: (context) => FaltaNoReportadaDialog(
            nombre: asistencia.user.nombre,
            fecha: faltaNoReportada,
            horaAviso: asistencia.faltaNoReportadaHoraAviso,
            horaLimite: asistencia.faltaNoReportadaHoraLimite,
          ),
        );
      }
      _limpiarEn2s(_viewmodel.register);
    }

    if (_viewmodel.register.error) {
      final error = (_viewmodel.register.result as result.Error).error;
      _limpiarEn2s(_viewmodel.register);

      if (error is ApiException) {
        if (error.errorCode == ApiErrorCodes.earlyEntry) {
          showDialog(
            context: context,
            builder: (context) => EntradaTempranaDialog(error: error),
          );
          return;
        }

        if (error.errorCode == ApiErrorCodes.lateEntry) {
          showDialog(
            context: context,
            builder: (context) {
              return AlertDialog(
                title: Text('Fuera de Horario'),
                content: Text(
                  'No se ha registrado tu entrada debido a que intentaste registrar fuera de tu hora permitida de entrada. '
                  'Ten en cuenta que tienes 10 minutos de gracia para tu entrada. '
                  'No entré a laborar hoy porque NO se le dará compensación por el trabajo.'
                ),
                actions: [
                  ElevatedButton(
                    onPressed: () => context.pop(),
                    child: Text('Entendido'),
                  ),
                ],
              );
            }
          );
          return;
        }

        if (error.errorCode == ApiErrorCodes.faltaNoReportada) {
          showDialog(
            context: context,
            builder: (context) {
              return AlertDialog(
                title: Text('Falta sin reportar'),
                content: Text(
                  'No reportaste tu incidencia por lo tanto se te considera falta el día de hoy.'
                ),
                actions: [
                  ElevatedButton(
                    onPressed: () => context.pop(),
                    child: Text('Entendido'),
                  ),
                ],
              );
            }
          );
          return;
        }

        if (error.errorCode == ApiErrorCodes.registrosCompletos) {
          showDialog(
            context: context,
            builder: (context) => RegistrosCompletosDialog(
              error: error,
              cerrarCon: _viewmodel.lecturas,
            ),
          );
          return;
        }

        if (error.errorCode == ApiErrorCodes.usuarioInactivo) {
          showDialog(
            context: context,
            builder: (context) {
              return AlertDialog(
                title: Text('Usuario desactivado'),
                content: Text(
                  'Tu usuario está desactivado, por lo que no se registró tu asistencia. '
                  'Si crees que es un error, contacta al departamento de Recursos Humanos.'
                ),
                actions: [
                  ElevatedButton(
                    onPressed: () => context.pop(),
                    child: Text('Entendido'),
                  ),
                ],
              );
            }
          );
          return;
        }

        if (error.errorCode == ApiErrorCodes.noHorario) {
          showDialog(
            context: context,
            builder: (context) {
              return AlertDialog(
                title: Text('Horario no asignado'),
                content: Text(
                  'No cuentas con un horario de entrada asignado. '
                  'Contacta al departamento de Recursos Humanos para que te asignen uno.'
                ),
                actions: [
                  ElevatedButton(
                    onPressed: () => context.pop(),
                    child: Text('Entendido'),
                  ),
                ],
              );
            }
          );
          return;
        }
      }

      ScaffoldMessenger.of(context).showSnackBar(
        errorSnackBar(context, 'Error al registrar asistencia', error: error),
      );
    }
  }

  Future<void> _onScanResult() async {
    if (_viewmodel.scanFingerprint.completed) {
      _viewmodel.scanFingerprint.clearResult();

      XFile? imageFile;
      var cameraFailed = false;
      try {
        await _initializeCamera();
        if (_controller != null) {
          imageFile = await _controller!.takePicture();
          // Dispose the camera after a while if it isn't used
          _debouncer.run(_disposeCamera);
        }
      } catch (e) {
        // Cubre tanto fallas al inicializar la cámara (sin cámaras
        // detectadas, ocupada, sin driver) como fallas al tomar la foto.
        // Antes solo la segunda tenía manejo de error — una falla al
        // inicializar quedaba sin capturar y el registro nunca se
        // completaba, sin ningún aviso para quien estaba escaneando.
        cameraFailed = true;
      }

      if (mounted) {
        if (cameraFailed) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('No se pudo capturar imagen, se registrará asistencia sin imagen'),
            ),
          );
        }
        _viewmodel.register.execute(imageFile);
      }
    }

    if (_viewmodel.scanFingerprint.error) {
      _limpiarEn2s(_viewmodel.scanFingerprint);
    }
  }

  /// Quita el resultado (verde o rojo) a los 2 s, pero solo si sigue siendo
  /// el mismo que se mostró: si para entonces ya es el de otra persona, ese
  /// no se toca (antes el reloj de la persona anterior podía borrar el verde
  /// de la siguiente antes de tiempo).
  void _limpiarEn2s(Command command) {
    final mostrado = command.result;
    Future.delayed(const Duration(seconds: 2), () {
      if (identical(command.result, mostrado)) command.clearResult();
    });
  }

  Future<void> _initializeCamera() async {
    if (kIsWeb) return;
    if (_controller != null) return;

    final cameras = await _getAvailableCameras;
    if (cameras.isEmpty) {
      throw CameraException('noCamerasAvailable', 'No se detectaron cámaras disponibles');
    }

    final controller = CameraController(cameras[0], ResolutionPreset.medium);
    try {
      await controller.initialize();
    } catch (_) {
      // Se descarta el controlador a medio inicializar para que el
      // siguiente intento vuelva a intentar desde cero, en vez de quedar
      // atascado permanentemente con una cámara rota hasta reiniciar la app.
      await controller.dispose();
      rethrow;
    }
    _controller = controller;
  }

  void _disposeCamera() {
    if (_controller == null) {
      return;
    }

    _controller!.dispose();
    _controller = null;
  }

  @override
  void initState() {
    super.initState();
    _viewmodel = widget.viewmodel;
    _viewmodel.register.addListener(_onRegisterResult);
    _viewmodel.scanFingerprint.addListener(_onScanResult);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!kIsWeb) {
        _getAvailableCameras = availableCameras();
      }
    });
  }

  @override
  void didUpdateWidget(covariant AsistenciaScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.viewmodel != _viewmodel) {
      // Instancia huérfana creada por la reconstrucción de la ruta: se
      // descarta de inmediato para que no se quede escuchando el sensor de
      // huella para siempre.
      widget.viewmodel.dispose();
    }
  }

  @override
  void dispose() {
    _viewmodel.register.removeListener(_onRegisterResult);
    _viewmodel.scanFingerprint.removeListener(_onScanResult);
    _viewmodel.dispose();
    _debouncer.dispose();
    _controller?.dispose();
    super.dispose();
  }

  /// "Registra tu asistencia aquí" (posición remota): lleva al Ingreso Manual.
  void _irAIngresoRemoto() {
    final currentUser = _viewmodel.currentUser;
    if (currentUser != null && !currentUser.isRemote) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Lo sentimos pero no estás permitido para registrar tu asistencia remotamente.'),
        ),
      );
      return;
    }

    context.go(Routes.ingresoManual);
  }

  @override
  Widget build(BuildContext context) {
    if (esNavegadorMovil) return _buildMovil(context);

    return Stack(
      children: [
        SingleChildScrollView(
          child: Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 48.0),
              child: Flex(
                direction: .horizontal,
                children: [
                  // FECHA-HORA Y AVISOS
                  Flexible(
                    flex: 70,
                    fit: .tight,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 64.0),
                      child: Column(
                        mainAxisAlignment: .start,
                        mainAxisSize: .max,
                        crossAxisAlignment: .start,
                        children: [
                          Text(
                            'SISTEMA DE REGISTRO',
                            style: TextTheme.of(context).titleSmall?.copyWith(
                              color: primaryColor,
                              letterSpacing: 0.35,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            '¡Bienvenido!',
                            style: TextTheme.of(context).displayLarge?.copyWith(
                              color: context.rh.titulo,
                              fontSize: 72,
                              fontWeight: .w900,
                            ),
                          ),
                          const SizedBox(height: 32),
                          Clock(),
                          MotdList(viewmodel: _viewmodel),
                        ],
                      ),
                    ),
                  ),
                  // DIVIDER
                  Center(
                    child: Container(
                      width: 1,
                      height: 600,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: .topCenter,
                          end: .bottomCenter,
                          colors: [
                            context.rh.bordeAcento.withAlpha(0),
                            context.rh.bordeAcento,
                            context.rh.bordeAcento,
                            context.rh.bordeAcento.withAlpha(0),
                          ],
                          stops: [0, 0.3, 0.7, 1],
                        ),
                      ),
                    ),
                  ),
                  // LECTOR DE HUELLA
                  Flexible(
                    flex: 30,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 40.0),
                      child: Center(
                        child: Column(
                          mainAxisSize: .max,
                          crossAxisAlignment: .center,
                          spacing: 32,
                          children: [
                            Column(
                              spacing: 8,
                              children: [
                                Text(
                                  'Registra tu entrada',
                                  style: TextTheme.of(context).bodyMedium?.copyWith(
                                    color: context.rh.titulo,
                                    fontSize: 24,
                                    fontWeight: .w700,
                                  ),
                                  textAlign: .center,
                                ),
                                Text(
                                  'con tu huella y foto',
                                  style: TextTheme.of(context).bodyMedium?.copyWith(
                                    color: context.rh.etiqueta,
                                    fontWeight: .w500,
                                  ),
                                  textAlign: .center,
                                ),
                              ],
                            ),
                            FingerprintButton(
                              viewmodel: _viewmodel,
                            ),
                            Text(
                              'Si tienes problemas con el registro, contacta a Recursos Humanos.',
                              style: TextTheme.of(context).bodySmall?.copyWith(color: context.rh.etiquetaSuave),
                              textAlign: .center,
                            ),
                            if (kIsWeb)
                              Text.rich(
                                TextSpan(
                                  style: TextTheme.of(context).bodySmall?.copyWith(
                                    color: context.rh.etiquetaSuave,
                                  ),
                                  children: [
                                    const TextSpan(
                                      text: '¿Eres posición remota?\n',
                                    ),
                                    TextSpan(
                                      text: 'Registra tu asistencia aquí',
                                      style: TextTheme.of(context).bodySmall?.copyWith(color: primaryColor),
                                      recognizer: TapGestureRecognizer()
                                        ..onTap = _irAIngresoRemoto,
                                    ),
                                  ],
                                ),
                                textAlign: .center,
                              ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.only(bottom: 40.0),
          child: Align(
            alignment: .bottomCenter,
            child: ScannerStatus(viewmodel: _viewmodel),
          ),
        ),
      ],
    );
  }

  /// Navegador de celular: una sola columna. Un teléfono no tiene lector de
  /// huella, así que no se muestra esa sección ni el aviso del escáner; en su
  /// lugar va el botón al registro remoto (Ingreso Manual con foto).
  Widget _buildMovil(BuildContext context) {
    final textTheme = TextTheme.of(context);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: .start,
        children: [
          Text(
            'SISTEMA DE REGISTRO',
            style: textTheme.titleSmall?.copyWith(
              color: primaryColor,
              letterSpacing: 0.35,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            '¡Bienvenido!',
            style: textTheme.displayLarge?.copyWith(
              color: context.rh.titulo,
              fontSize: 40,
              fontWeight: .w900,
            ),
          ),
          const SizedBox(height: 16),
          // El reloj mide 700 px de ancho en computadora; aquí se escala
          // para que quepa en la pantalla.
          FittedBox(fit: BoxFit.scaleDown, child: Clock()),
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: _irAIngresoRemoto,
              icon: const Icon(LucideIcons.camera),
              label: const Text('Registrar mi asistencia'),
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Solo para posiciones remotas. Si tienes problemas con el registro, contacta a Recursos Humanos.',
            style: textTheme.bodySmall?.copyWith(color: context.rh.etiquetaSuave),
          ),
          MotdList(viewmodel: _viewmodel),
        ],
      ),
    );
  }
}
