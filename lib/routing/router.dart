import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:ri_rh_v2/data/repositories/auth/auth_repository.dart';
import 'package:ri_rh_v2/domain/models/incidencias/incidencia.dart';
import 'package:ri_rh_v2/routing/routes.dart';
import 'package:ri_rh_v2/ui/asistencia/view_models/asistencia_viewmodel.dart';
import 'package:ri_rh_v2/ui/asistencia/view_models/ingreso_manual_viewmodel.dart';
import 'package:ri_rh_v2/ui/asistencia/widgets/asistencia_screen.dart';
import 'package:ri_rh_v2/ui/asistencia/widgets/ingreso_manual_screen.dart';
import 'package:ri_rh_v2/ui/auth/login/viewmodels/login_viewmodel.dart';
import 'package:ri_rh_v2/ui/auth/login/widgets/login_screen.dart';
import 'package:ri_rh_v2/ui/avisos/viewmodels/avisos_viewmodel.dart';
import 'package:ri_rh_v2/ui/avisos/widgets/avisos_screen.dart';
import 'package:ri_rh_v2/ui/bajas/viewmodels/bajas_viewmodel.dart';
import 'package:ri_rh_v2/ui/bajas/widgets/bajas_screen.dart';
import 'package:ri_rh_v2/ui/core/ui/main_scaffold.dart';
import 'package:ri_rh_v2/ui/uso_ia/viewmodels/uso_ia_viewmodel.dart';
import 'package:ri_rh_v2/ui/uso_ia/widgets/uso_ia_screen.dart';
import 'package:ri_rh_v2/ui/empleados/viewmodels/altas_imss_viewmodel.dart';
import 'package:ri_rh_v2/ui/empleados/viewmodels/empleados_viewmodel.dart';
import 'package:ri_rh_v2/ui/empleados/viewmodels/empleado_expediente_viewmodel.dart';
import 'package:ri_rh_v2/ui/empleados/viewmodels/empleado_huellas_viewmodel.dart';
import 'package:ri_rh_v2/ui/empleados/viewmodels/nuevo_empleado_viewmodel.dart';
import 'package:ri_rh_v2/ui/empleados/widgets/empleados_screen.dart';
import 'package:ri_rh_v2/ui/empleados/widgets/empleado_expediente_screen.dart';
import 'package:ri_rh_v2/ui/empleados/widgets/empleado_huellas_screen.dart';
import 'package:ri_rh_v2/ui/empleados/widgets/nuevo_empleado_screen.dart';
import 'package:ri_rh_v2/ui/home/viewmodels/home_viewmodel.dart';
import 'package:ri_rh_v2/ui/home/widgets/home_screen.dart';
import 'package:ri_rh_v2/ui/incidencias/view_models/incidencias_viewmodel.dart';
import 'package:ri_rh_v2/ui/incidencias/view_models/mis_incidencias_viewmodel.dart';
import 'package:ri_rh_v2/ui/incidencias/view_models/new_incidencia_viewmodel.dart';
import 'package:ri_rh_v2/ui/incidencias/view_models/pending_incidencias_viewmodel.dart';
import 'package:ri_rh_v2/ui/incidencias/widgets/incidencias_screen.dart';
import 'package:ri_rh_v2/ui/incidencias/widgets/mis_incidencias_screen.dart';
import 'package:ri_rh_v2/ui/incidencias/widgets/new_incidencia_screen.dart';
import 'package:ri_rh_v2/ui/core/ui/not_found_screen.dart';
import 'package:ri_rh_v2/ui/incidencias/widgets/pending_incidencias_screen.dart';
import 'package:ri_rh_v2/ui/practicantes/viewmodels/practicante_expediente_viewmodel.dart';
import 'package:ri_rh_v2/ui/practicantes/viewmodels/practicante_huellas_viewmodel.dart';
import 'package:ri_rh_v2/ui/practicantes/viewmodels/practicantes_viewmodel.dart';
import 'package:ri_rh_v2/ui/practicantes/viewmodels/nuevo_practicante_viewmodel.dart';
import 'package:ri_rh_v2/ui/practicantes/widgets/practicante_expediente_screen.dart';
import 'package:ri_rh_v2/ui/practicantes/widgets/practicante_huellas_screen.dart';
import 'package:ri_rh_v2/ui/practicantes/widgets/practicantes_screen.dart';
import 'package:ri_rh_v2/ui/practicantes/widgets/nuevo_practicante_screen.dart';
import 'package:ri_rh_v2/ui/reportes/viewmodels/reporte_asistencia_viewmodel.dart';
import 'package:ri_rh_v2/ui/reportes/viewmodels/reporte_incidencia_nomina_viewmodel.dart';
import 'package:ri_rh_v2/ui/reportes/widgets/reporte_asistencia_screen.dart';
import 'package:ri_rh_v2/ui/dias_festivos/viewmodels/dias_festivos_viewmodel.dart';
import 'package:ri_rh_v2/ui/dias_festivos/widgets/dias_festivos_screen.dart';
import 'package:ri_rh_v2/ui/vacantes/viewmodels/candidato_revision_viewmodel.dart';
import 'package:ri_rh_v2/ui/vacantes/viewmodels/evaluacion_jefe_viewmodel.dart';
import 'package:ri_rh_v2/ui/vacantes/viewmodels/contratos_por_vencer_viewmodel.dart';
import 'package:ri_rh_v2/ui/vacantes/viewmodels/faltas_viewmodel.dart';
import 'package:ri_rh_v2/ui/vacantes/viewmodels/datos_contrato_viewmodel.dart';
import 'package:ri_rh_v2/ui/vacantes/widgets/datos_contrato_screen.dart';
import 'package:ri_rh_v2/ui/vacantes/viewmodels/formato_baja_empleado_viewmodel.dart';
import 'package:ri_rh_v2/ui/vacantes/widgets/formato_baja_empleado_screen.dart';
import 'package:ri_rh_v2/ui/vacantes/viewmodels/seguimiento_practicantes_viewmodel.dart';
import 'package:ri_rh_v2/ui/practicantes/viewmodels/evaluacion_practicante_viewmodel.dart';
import 'package:ri_rh_v2/ui/practicantes/widgets/evaluacion_practicante_screen.dart';
import 'package:ri_rh_v2/ui/vacantes/viewmodels/vacantes_viewmodel.dart';
import 'package:ri_rh_v2/ui/vacantes/widgets/candidato_revision_screen.dart';
import 'package:ri_rh_v2/ui/vacantes/widgets/evaluacion_jefe_screen.dart';
import 'package:ri_rh_v2/ui/vacantes/widgets/vacantes_screen.dart';

GoRouter router(AuthRepository authRepository) => GoRouter(
  initialLocation: Routes.home,
  debugLogDiagnostics: true,
  refreshListenable: authRepository,
  redirect: _redirect,
  routes: [
    ShellRoute(
      builder: (context, state, child) {
        return MainScaffold(child: child);
      },
      routes: [
        GoRoute(
          path: Routes.home,
          builder: (context, state) {
            return HomeScreen(
              viewmodel: HomeViewmodel(
                log: context.read(),
                authRepository: context.read(),
              ),
            );
          }
        ),
        GoRoute(
          path: Routes.login,
          builder: (context, state) {
            return LoginScreen(
              viewmodel: LoginViewmodel(
                log: context.read(),
                authRepository: context.read(),
              ),
              destino: _destinoTrasLogin(state.uri.queryParameters['from']),
            );
          }
        ),
        GoRoute(
          path: Routes.ingreso,
          builder: (context, state) {
            return AsistenciaScreen(
              viewmodel: AsistenciaViewmodel(
                log: context.read(),
                authRepository: context.read(),
                asistenciaRepository: context.read(),
                avisosRepository: context.read(),
                fingerprintRepository: context.read(),
              ),
            );
          },
          routes: [
            GoRoute(
              path: '/manual',
              builder: (context, state) {
                return IngresoManualScreen(
                  viewmodel: IngresoManualViewmodel(
                    log: context.read(),
                    authRepository: context.read(),
                    asistenciaRepository: context.read(),
                  ),
                );
              }
            ),
          ],
        ),
        GoRoute(
          path: Routes.incidencias,
          builder: (context, state) {
            return IncidenciasScreen(
              viewmodel: IncidenciasViewmodel(
                log: context.read(),
                authRepository: context.read(),
                incidenciasRepository: context.read(),
              ),
            );
          },
          routes: [
            GoRoute(
              path: Routes.newIncidencia,
              builder: (context, state) {
                final categoryIndex = IncidenciaCategory.values.indexWhere(
                  (category) => category.url == state.pathParameters['categoriaId']!
                );

                if (categoryIndex == -1) {
                  return const NotFoundScreen(message: 'Categoría no encontrada');
                }

                return NewIncidenciaScreen(
                  category: IncidenciaCategory.values[categoryIndex],
                  viewmodel: NewIncidenciaViewmodel(
                    log: context.read(),
                    authRepository: context.read(),
                    incidenciasRepository: context.read(),
                    fingerprintRepository: context.read(),
                  ),
                );
              }
            ),
          ],
        ),
        GoRoute(
          path: Routes.pendingIncidencias,
          builder: (context, state) {
            return PendingIncidenciasScreen(
              viewmodel: PendingIncidenciasViewmodel(
                log: context.read(),
                authRepository: context.read(),
                incidenciasRepository: context.read(),
                usersRepository: context.read(),
              ),
              openIncidenciaId: int.tryParse(
                state.uri.queryParameters['incidencia'] ?? '',
              ),
              openCategoria: state.uri.queryParameters['categoria'],
            );
          },
        ),
        GoRoute(
          path: Routes.misIncidencias,
          builder: (context, state) {
            return MisIncidenciasScreen(
              viewmodel: MisIncidenciasViewmodel(
                log: context.read(),
                authRepository: context.read(),
                incidenciasRepository: context.read(),
                fingerprintRepository: context.read(),
              ),
            );
          },
        ),
        GoRoute(
          path: Routes.avisos,
          builder: (context, state) {
            return AvisosScreen(
              viewmodel: AvisosViewmodel(
                log: context.read(),
                avisosRepository: context.read(),
                authRepository: context.read(),
              ),
            );
          },
        ),
        GoRoute(
          path: Routes.empleados,
          builder: (context, state) {
            return EmpleadosScreen(
              viewmodel: EmpleadosViewmodel(
                log: context.read(),
                empleadosRepository: context.read(),
              ),
            );
          },
          routes: [
            GoRoute(
              path: Routes.newEmpleado,
              builder: (context, state) {
                return NuevoEmpleadoScreen(
                  viewmodel: NuevoEmpleadoViewmodel(
                    log: context.read(),
                    empleadosRepository: context.read(),
                  ),
                );
              },
            ),
            GoRoute(
              path: Routes.expedienteEmpleado,
              builder: (context, state) {
                final empleadoId = int.tryParse(state.pathParameters['empleadoId']!);
                if (empleadoId == null) {
                  return const NotFoundScreen(message: 'Empleado no encontrado');
                }

                return EmpleadoExpedienteScreen(
                  viewmodel: EmpleadoExpedienteViewmodel(
                    empleadoId: empleadoId,
                    log: context.read(),
                    empleadosRepository: context.read(),
                    usersRepository: context.read(),
                    horarioRepository: context.read(),
                  ),
                );
              },
              routes: [
                GoRoute(
                  path: Routes.huellas,
                  builder: (context, state) {
                    final empleadoId = int.tryParse(state.pathParameters['empleadoId']!);
                    if (empleadoId == null) {
                      return const NotFoundScreen(message: 'Empleado no encontrado');
                    }

                    return EmpleadoHuellasScreen(
                      viewmodel: EmpleadoHuellasViewmodel(
                        empleadoId: empleadoId,
                        log: context.read(),
                        empleadosRepository: context.read(),
                        fingerprintRepository: context.read(),
                        signatureRepository: context.read(),
                      ),
                    );
                  }
                ),
              ],
            ),
          ],
        ),
        GoRoute(
          path: Routes.practicantes,
          builder: (context, state) {
            return PracticantesScreen(
              viewmodel: PracticantesViewmodel(
                log: context.read(),
                practicantesRepository: context.read(),
              ),
            );
          },
          routes: [
            GoRoute(
              path: Routes.newPracticante,
              builder: (context, state) {
                return NuevoPracticanteScreen(
                  viewmodel: NuevoPracticanteViewmodel(
                    log: context.read(),
                    practicantesRepository: context.read(),
                  ),
                );
              },
            ),
            GoRoute(
              path: Routes.expedientePracticante,
              builder: (context, state) {
                final practicanteId = int.tryParse(state.pathParameters['practicanteId']!);
                if (practicanteId == null) {
                  return const NotFoundScreen(message: 'Practicante no encontrado');
                }

                return PracticanteExpedienteScreen(
                  viewmodel: PracticanteExpedienteViewmodel(
                    practicanteId: practicanteId,
                    log: context.read(),
                    practicantesRepository: context.read(),
                    usersRepository: context.read(),
                    horarioRepository: context.read(),
                    authRepository: context.read(),
                  ),
                );
              },
              routes: [
                GoRoute(
                  path: Routes.huellas,
                  builder: (context, state) {
                    final practicanteId = int.tryParse(state.pathParameters['practicanteId']!);
                    if (practicanteId == null) {
                      return const NotFoundScreen(message: 'Practicante no encontrado');
                    }

                    return PracticanteHuellasScreen(
                      viewmodel: PracticanteHuellasViewmodel(
                        practicanteId: practicanteId,
                        log: context.read(),
                        practicantesRepository: context.read(),
                        fingerprintRepository: context.read(),
                        signatureRepository: context.read(),
                      ),
                    );
                  },
                ),
              ],
            ),
          ],
        ),
        GoRoute(
          path: Routes.reportes,
          builder: (context, state) {
            // Desde Reclutamiento > Faltas: ya en ese día y esa persona.
            final parametros = state.uri.queryParameters;
            return ReporteAsistenciaScreen(
              usuarioIdInicial: int.tryParse(parametros['usuario'] ?? ''),
              nombreInicial: parametros['nombre'],
              volverAFaltas: parametros['volver'] == Routes.pestanaFaltas,
              viewmodel: ReporteAsistenciaViewmodel(
                log: context.read(),
                reportesRepository: context.read(),
                fechaInicial: DateTime.tryParse(parametros['fecha'] ?? ''),
              ),
              incidenciaNominaViewmodel: ReporteIncidenciaNominaViewmodel(
                log: context.read(),
                reportesRepository: context.read(),
              ),
            );
          }
        ),
        GoRoute(
          path: Routes.diasFestivos,
          builder: (context, state) {
            return DiasFestivosScreen(
              viewmodel: DiasFestivosViewmodel(
                log: context.read(),
                diasFestivosRepository: context.read(),
                authRepository: context.read(),
              ),
            );
          }
        ),
        GoRoute(
          path: Routes.reclutamiento,
          builder: (context, state) {
            return VacantesScreen(
              pestanaInicial: state.uri.queryParameters['pestana'],
              viewmodel: VacantesViewmodel(
                log: context.read(),
                vacantesRepository: context.read(),
                empleadosRepository: context.read(),
                authRepository: context.read(),
                horarioRepository: context.read(),
              ),
              altasImssViewmodel: AltasImssViewmodel(
                log: context.read(),
                empleadosRepository: context.read(),
              ),
              seguimientoPracticantesViewmodel: SeguimientoPracticantesViewmodel(
                log: context.read(),
                practicantesRepository: context.read(),
              ),
              contratosPorVencerViewmodel: ContratosPorVencerViewmodel(
                log: context.read(),
                empleadosRepository: context.read(),
              ),
              faltasViewmodel: FaltasViewmodel(
                log: context.read(),
                vacantesRepository: context.read(),
              ),
            );
          },
          routes: [
            GoRoute(
              path: Routes.datosContrato,
              builder: (context, state) {
                final empleadoId = int.tryParse(state.pathParameters['empleadoId']!);
                if (empleadoId == null) {
                  return const NotFoundScreen(message: 'Empleado no encontrado');
                }
                return DatosContratoScreen(
                  viewmodel: DatosContratoViewmodel(
                    empleadoId: empleadoId,
                    log: context.read(),
                    empleadosRepository: context.read(),
                  ),
                );
              },
            ),
            GoRoute(
              path: Routes.formatoBajaEmpleado,
              builder: (context, state) {
                final empleadoId = int.tryParse(state.pathParameters['empleadoId']!);
                if (empleadoId == null) {
                  return const NotFoundScreen(message: 'Empleado no encontrado');
                }
                return FormatoBajaEmpleadoScreen(
                  viewmodel: FormatoBajaEmpleadoViewmodel(
                    empleadoId: empleadoId,
                    log: context.read(),
                    empleadosRepository: context.read(),
                  ),
                );
              },
            ),
            GoRoute(
              path: Routes.revisionCandidato,
              builder: (context, state) {
                final candidatoId = int.tryParse(state.pathParameters['candidatoId']!);
                if (candidatoId == null) {
                  return const NotFoundScreen(message: 'Candidato no encontrado');
                }

                return CandidatoRevisionScreen(
                  irAFormatoBaja: state.uri.queryParameters['seccion'] == 'formato-baja',
                  viewmodel: CandidatoRevisionViewmodel(
                    candidatoId: candidatoId,
                    log: context.read(),
                    vacantesRepository: context.read(),
                    empleadosRepository: context.read(),
                  ),
                );
              },
            ),
          ],
        ),
        GoRoute(
          path: Routes.bajas,
          builder: (context, state) {
            return BajasScreen(
              viewmodel: BajasViewmodel(
                log: context.read(),
                bajasRepository: context.read(),
                empleadosRepository: context.read(),
                practicantesRepository: context.read(),
              ),
            );
          },
          routes: [
            GoRoute(
              path: Routes.formatoBajaDeBaja,
              builder: (context, state) {
                final empleadoId = int.tryParse(state.pathParameters['empleadoId']!);
                if (empleadoId == null) {
                  return const NotFoundScreen(message: 'Empleado no encontrado');
                }
                return FormatoBajaEmpleadoScreen(
                  viewmodel: FormatoBajaEmpleadoViewmodel(
                    empleadoId: empleadoId,
                    log: context.read(),
                    empleadosRepository: context.read(),
                    bajasRepository: context.read(),
                  ),
                );
              },
            ),
          ],
        ),
        GoRoute(
          path: Routes.usoIA,
          builder: (context, state) => UsoIAScreen(
            viewmodel: UsoIAViewmodel(log: context.read(), usoIARepository: context.read()),
          ),
        ),
        // Actividad 16: no se anida bajo Routes.reclutamiento a propósito --
        // cualquier usuario logueado puede entrar aquí (el jefe directo no
        // necesariamente tiene acceso a Reclutamiento), el backend es quien
        // de verdad controla el acceso (403 si no es su jefe).
        // Evaluación de un practicante por terminar sus prácticas -- mismo
        // criterio que la de empleados: cualquier usuario logueado entra, el
        // backend responde 403 si no es su jefe directo.
        GoRoute(
          path: '${Routes.evaluacionPracticante}/${Routes.evaluacionToken}',
          builder: (context, state) {
            final token = state.pathParameters['token']!;
            return EvaluacionPracticanteScreen(
              viewmodel: EvaluacionPracticanteViewmodel(
                token: token,
                log: context.read(),
                practicantesRepository: context.read(),
                empleadosRepository: context.read(),
              ),
            );
          },
        ),
        // Las mismas evaluaciones, sin sesión -- solo para la jefa que las
        // contesta desde el link del correo (el backend rechaza a cualquier
        // otro jefe). No piden login (ver _requiresLogin).
        GoRoute(
          path: '${Routes.evaluacionPublica}/${Routes.evaluacionToken}',
          builder: (context, state) {
            return EvaluacionJefeScreen(
              viewmodel: EvaluacionJefeViewmodel(
                token: state.pathParameters['token']!,
                publica: true,
                log: context.read(),
                empleadosRepository: context.read(),
              ),
            );
          },
        ),
        GoRoute(
          path: '${Routes.evaluacionPracticantePublica}/${Routes.evaluacionToken}',
          builder: (context, state) {
            return EvaluacionPracticanteScreen(
              viewmodel: EvaluacionPracticanteViewmodel(
                token: state.pathParameters['token']!,
                publica: true,
                log: context.read(),
                practicantesRepository: context.read(),
              ),
            );
          },
        ),
        GoRoute(
          path: '${Routes.evaluacion}/${Routes.evaluacionToken}',
          builder: (context, state) {
            final token = state.pathParameters['token']!;
            return EvaluacionJefeScreen(
              viewmodel: EvaluacionJefeViewmodel(
                token: token,
                log: context.read(),
                empleadosRepository: context.read(),
              ),
            );
          },
        ),
      ],
    ),
  ],
);

Future<String?> _redirect(BuildContext context, GoRouterState state) async {
  final loggedIn = await context.read<AuthRepository>().isAuthenticated;
  final isRH = await context.read<AuthRepository>().isRH;
  final loggingIn = state.matchedLocation == Routes.login;
  
  // redirect if the user is not logged in and trying to access a protected route
  if (!loggedIn) {
    if (_requiresLogin(state.uri.toString())) {
      return _loginRegresandoA(state.uri);
    }
    return null;
  }

  // if the user is logged in but still on the login page, send them to
  // the home page -- or back to the link they opened without a session
  if (loggingIn) {
    return _destinoTrasLogin(state.uri.queryParameters['from']) ?? Routes.home;
  }

  if (_requiresRole(state.uri.toString()) && !isRH) {
    return Routes.home;
  }

  // no need to redirect at all
  return null;
}

/// El login, recordando a donde iba si abrio sin sesion el enlace de una
/// incidencia por revisar (ej. desde la campanita de Proyectos), para
/// regresarlo ahi al iniciar sesion. Cualquier otra ruta, al login como
/// siempre (y de ahi a Inicio). Mis incidencias no pasa por aqui: no pide
/// sesion en el router (el checador entra con huella); su pantalla manda al
/// login cuando se abre sin sesion en el navegador.
String _loginRegresandoA(Uri uri) {
  if (_destinoTrasLogin(uri.toString()) == null) return Routes.login;
  return Routes.loginRegresandoA(uri.toString());
}

/// `from` solo si es el enlace de Incidencias por revisar o de Mis
/// incidencias de esta misma app -- nunca otra direccion, para que el login
/// no sirva para mandar a nadie a un sitio ajeno.
String? _destinoTrasLogin(String? from) {
  if (from == null || !from.startsWith('/') || from.startsWith('//')) return null;
  final uri = Uri.tryParse(from);
  if (uri == null || uri.hasScheme || uri.hasAuthority) return null;
  if (uri.path != Routes.pendingIncidencias && uri.path != Routes.misIncidencias) return null;
  return from;
}

bool _requiresLogin(String location) {
  final uri = Uri.parse(location);
  final path = uri.path;

  // Antes que la regla de Routes.evaluacion: también empiezan con
  // '/evaluacion', pero son las que se contestan sin sesión.
  if (path.startsWith(Routes.evaluacionPublica)) return false;
  if (path.startsWith(Routes.evaluacionPracticantePublica)) return false;

  if (path == Routes.home) return true;
  // Incidencias por revisar: sin sesion no hay nada que mostrar (la abre la
  // campanita de Proyectos en otra pestaña, sin la sesion de RH). El resto
  // de incidencias sigue sin pedirla: el checador entra con huella.
  if (path.startsWith(Routes.pendingIncidencias)) return true;
  if (path.startsWith(Routes.empleados)) return true;
  if (path.startsWith(Routes.practicantes)) return true;
  if (path.startsWith(Routes.reportes)) return true;
  if (path.startsWith(Routes.reclutamiento)) return true;
  if (path.startsWith(Routes.bajas)) return true;
  if (path.startsWith(Routes.usoIA)) return true;
  if (path.startsWith(Routes.evaluacion)) return true;
  if (path.startsWith(Routes.evaluacionPracticante)) return true;

  return false;
}

bool _requiresRole(String location) {
  final uri = Uri.parse(location);
  final path = uri.path;

  if (path.startsWith(Routes.empleados)) return true;
  if (path.startsWith(Routes.practicantes)) return true;
  if (path.startsWith(Routes.bajas)) return true;

  return false;
}