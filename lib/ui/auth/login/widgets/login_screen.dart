import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:provider/provider.dart';
import 'package:ri_rh_v2/config/assets.dart';
import 'package:ri_rh_v2/data/services/api/api_client.dart';
import 'package:ri_rh_v2/routing/routes.dart';
import 'package:ri_rh_v2/ui/auth/login/viewmodels/login_viewmodel.dart';
import 'package:ri_rh_v2/ui/core/themes/app_theme_provider.dart';
import 'package:ri_rh_v2/ui/core/ui/command_button.dart';
import 'package:ri_rh_v2/ui/core/ui/elevated_container.dart';
import 'package:ri_rh_v2/ui/core/ui/version_label.dart';
import 'package:ri_rh_v2/ui/core/viewmodels/notification_viewmodel.dart';
import 'package:ri_rh_v2/utils/result.dart' as result;
import 'package:ri_rh_v2/utils/plataforma.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({
    super.key,
    required this.viewmodel,
    this.destino,
  });

  final LoginViewmodel viewmodel;

  /// A donde regresa al iniciar sesion, en vez de Inicio: Incidencias por
  /// revisar o Mis incidencias que se abrieron sin sesion (ej. desde la
  /// campanita de Proyectos); el router ya lo valido.
  final String? destino;

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _username = TextEditingController();
  final _password = TextEditingController();
  bool showPassword = false;

  void _onResult() {
    if (widget.viewmodel.login.completed) {
      widget.viewmodel.login.clearResult();
      context.read<NotificationViewmodel>().load.execute(); // refresh notification count
      context.go(widget.destino ?? Routes.home);
    }

    if (widget.viewmodel.login.error) {
      final error = (widget.viewmodel.login.result as result.Error).error;
      widget.viewmodel.login.clearResult();
      // /api/login/ responde 403 solo cuando el usuario está desactivado
      // (ej. empleado en proceso de finiquito o finiquitado).
      final inactivo = error is ApiException && error.statusCode == 403;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(inactivo
              ? 'Tu usuario está desactivado. Si crees que es un error, contacta a Recursos Humanos.'
              : 'No se ha podido iniciar sesión'),
        ),
      );
    }
  }

  @override
  void initState() {
    super.initState();
    widget.viewmodel.login.addListener(_onResult);
  }

  @override
  void didUpdateWidget(covariant LoginScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    widget.viewmodel.login.removeListener(_onResult);
    widget.viewmodel.login.addListener(_onResult);
  }

  @override
  void dispose() {
    _username.dispose();
    _password.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = TextTheme.of(context);
    final movil = esNavegadorMovil;

    return Center(
      child: SingleChildScrollView(
        child: Padding(
          padding: EdgeInsets.all(movil ? 16 : 40),
          child: Column(
            spacing: 24,
            children: [
              ElevatedContainer(
                child: Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(bottom: 16),
                      child: Container(
                        width: 64,
                        height: 64,
                        decoration: const BoxDecoration(
                          color: primaryColor,
                          borderRadius: BorderRadius.all(Radius.circular(20)),
                          boxShadow: [
                            BoxShadow(
                              offset: Offset(0, 8),
                              blurRadius: 24,
                              color: Color.fromARGB(82, 232, 123, 30),
                            ),
                          ],
                        ),
                        alignment: .center, // prevents the container from resizing the svg
                        child: SvgPicture.asset(Assets.layoutGrid, width: 30, height: 30),
                      ),
                    ),
                    Text(
                      'Recursos Humanos',
                      style: movil ? textTheme.headlineSmall : textTheme.headlineMedium,
                    ),
                    Text(
                      'R&I AUTOMATION',
                      style: textTheme.labelLarge,
                    ),
                    const SizedBox(height: 36),
                    if (widget.destino != null) ...[
                      SizedBox(
                        width: movil ? double.infinity : 400,
                        child: _AvisoIncidenciaSinSesion(
                          misIncidencias: Uri.parse(widget.destino!).path == Routes.misIncidencias,
                        ),
                      ),
                      const SizedBox(height: 20),
                    ],
                    SizedBox(
                      // En celular ocupa el ancho disponible (400 no cabe).
                      width: movil ? double.infinity : 400,
                      child: Form(
                        key: _formKey,
                        child: Column(
                          spacing: 20,
                          children: [
                            TextFormField(
                              controller: _username,
                              validator: (value) {
                                if (value == null || value.isEmpty) {
                                  return 'Este campo es requerido';
                                }
                                    
                                return null;
                              },
                              decoration: InputDecoration(
                                labelText: 'USUARIO',
                                hintText: 'Ingresa tu usuario',
                              ),
                              textInputAction: .next,
                            ),
                            TextFormField(
                              controller: _password,
                              obscureText: !showPassword,
                              validator: (value) {
                                if (value == null || value.isEmpty) {
                                  return 'Este campo es requerido';
                                }
                                    
                                return null;
                              },
                              textInputAction: .done,
                              onFieldSubmitted: (_) => _login(),
                              decoration: InputDecoration(
                                labelText: 'CONTRASEÑA',
                                hintText: 'Ingresa tu contraseña',
                                suffixIcon: IconButton(
                                  onPressed: () => setState(() => showPassword = !showPassword),
                                  icon: Icon(
                                    showPassword ? LucideIcons.eyeOff : LucideIcons.eye,
                                  ),
                                ),
                              ),
                            ),
                            Row(
                              children: [
                                Expanded(
                                  child: CommandButton.icon(
                                    command: widget.viewmodel.login,
                                    onPressed: _login,
                                    icon: Icon(LucideIcons.logIn),
                                    label: Text('Ingresar'),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const VersionLabel(),
            ],
          ),
        ),
      ),
    );
  }

  void _login() {
    if (_formKey.currentState!.validate()) {
      widget.viewmodel.login.execute((
        _username.text,
        _password.text,
      ));
    }
  }
}

/// Por que se le pide iniciar sesion a quien abrio el enlace de una
/// incidencia por revisar o de Mis incidencias: la sesion de Recursos
/// Humanos es aparte de la de los otros sistemas.
class _AvisoIncidenciaSinSesion extends StatelessWidget {
  const _AvisoIncidenciaSinSesion({required this.misIncidencias});

  final bool misIncidencias;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: context.rh.segun(claro: const Color.fromARGB(255, 250, 231, 207), oscuro: const Color(0xFF2E2116)),
        border: Border.fromBorderSide(BorderSide(
          color: context.rh.segun(claro: const Color(0xFFF5CFA0), oscuro: const Color(0xFF5A3F22)),
          width: 0.8,
        )),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        spacing: 12,
        children: [
          const Icon(LucideIcons.info, color: primaryColor),
          Expanded(
            child: Text(
              misIncidencias
                  ? 'Para ver tus incidencias necesitas iniciar sesión en Recursos Humanos.'
                  : 'Para revisar la incidencia que abriste necesitas iniciar sesión en Recursos Humanos.',
              style: TextTheme.of(context).bodyMedium,
            ),
          ),
        ],
      ),
    );
  }
}