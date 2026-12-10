import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:provider/provider.dart';
import 'package:ri_rh_v2/config/assets.dart';
import 'package:ri_rh_v2/data/repositories/auth/auth_repository.dart';
import 'package:ri_rh_v2/data/repositories/uso_ia/uso_ia_repository.dart';
import 'package:ri_rh_v2/routing/routes.dart';
import 'package:ri_rh_v2/ui/core/themes/app_theme_provider.dart';
import 'package:ri_rh_v2/ui/core/viewmodels/notification_viewmodel.dart';

class CollapsibleSidebar extends StatefulWidget {
  const CollapsibleSidebar({
    super.key,
    this.enMenuMovil = false,
    this.onNavegar,
  });

  /// `true` cuando va dentro del menú ☰ del navegador de celular (ver
  /// MainScaffold): ahí no se colapsa, así que se oculta el botón de colapsar.
  final bool enMenuMovil;

  /// Se llama después de navegar (en celular, para cerrar el menú ☰).
  final VoidCallback? onNavegar;

  @override
  State<CollapsibleSidebar> createState() => _CollapsibleSidebarState();
}

class _CollapsibleSidebarState extends State<CollapsibleSidebar> {
  bool isCollapsed = false;

  @override
  Widget build(BuildContext context) {
    final c = context.rh;
    final auth = context.watch<AuthRepository>();
    final isAuthenticated = auth.isAuthenticated;
    final isRH = auth.isRH;
    // Fase B de reclutamiento (temporal): solo líderes de Recursos Humanos o
    // Dirección ven "Reclutamiento". Se ampliará a cualquier líder más
    // adelante — ver VacantesViewmodel._departamentosConAcceso.
    final currentUser = auth.getCurrentUser();
    final puedeVerReclutamiento = currentUser?.rol == 'LIDER' &&
        ['Recursos Humanos', 'Direccion'].contains(currentUser?.departamento?.nombre);
    // Sección Bajas (feat/2207): solo el líder de RH, como en el backend.
    final puedeVerBajas = currentUser?.rol == 'LIDER' && currentUser?.departamento?.nombre == 'Recursos Humanos';

    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      width: isCollapsed ? 70 : 240,
      color: c.superficie,
      child: _desplazable(Column(
        children: [
          const SizedBox(height: 20),
          // Toggle Button
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Row(
              mainAxisAlignment: isCollapsed ? .center : .start,
              children: [
                FutureBuilder(
                  future: isAuthenticated,
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.done) {
                      if (snapshot.hasData) {
                        // is authenticated
                        if (snapshot.data!) {
                          return InkWell(
                            mouseCursor: SystemMouseCursors.click,
                            onTap: () {
                              context.go(Routes.home);
                              widget.onNavegar?.call();
                            },
                            child: Container(
                              padding: EdgeInsets.all(4.0),
                              decoration: BoxDecoration(
                                color: primaryColor,
                                shape: BoxShape.rectangle,
                                borderRadius: BorderRadius.all(Radius.circular(15)),
                              ),
                              child: SvgPicture.asset(Assets.layoutGrid, width: 30, height: 30),
                            ),
                          );
                        } else {
                          return InkWell(
                            mouseCursor: SystemMouseCursors.click,
                            onTap: () {
                              context.go(Routes.login);
                              widget.onNavegar?.call();
                            },
                            child: Container(
                              padding: EdgeInsets.all(4.0),
                              decoration: BoxDecoration(
                                color: primaryColor,
                                shape: BoxShape.rectangle,
                                borderRadius: BorderRadius.all(Radius.circular(15)),
                              ),
                              child: SvgPicture.asset(Assets.layoutGrid, width: 30, height: 30),
                            ),
                          );
                        }
                      }
                    }

                    return Container(
                      padding: EdgeInsets.all(4.0),
                      decoration: BoxDecoration(
                        color: primaryColor,
                        shape: BoxShape.rectangle,
                        borderRadius: BorderRadius.all(Radius.circular(15)),
                      ),
                      child: SvgPicture.asset(Assets.layoutGrid, width: 30, height: 30),
                    );
                  }
                ),
                if (!isCollapsed) ...[
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'Recursos Humanos',
                      style: TextTheme.of(context).titleSmall?.copyWith(
                        color: c.etiqueta,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  if (modoOscuroDisponible) const _BotonModoOscuro(),
                ]
              ],
            ),
          ),
          Divider(color: c.borde),
          // Navigation Items
          FutureBuilder(
            future: isRH,
            builder: (context, snapshot) {
              // RH user sidebar
              if (snapshot.hasData) {
                if (snapshot.data == true) {
                  return Column(
                    children: [
                      _NavItem(
                        icon: LucideIcons.home,
                        label: 'Inicio',
                        route: Routes.home,
                        strictMatch: true,
                        isCollapsed: isCollapsed,
                      ),
                      _NavItem(
                        icon: LucideIcons.clock,
                        label: 'Ingreso',
                        route: Routes.ingreso,
                        isCollapsed: isCollapsed,
                      ),
                      _NavItem(
                        icon: LucideIcons.megaphone,
                        label: 'Avisos',
                        route: Routes.avisos,
                        isCollapsed: isCollapsed,
                      ),
                      _NavItem(
                        icon: LucideIcons.users,
                        label: 'Empleados',
                        route: Routes.empleados,
                        isCollapsed: isCollapsed,
                      ),
                      _NavItem(
                        icon: LucideIcons.school,
                        label: 'Practicantes',
                        route: Routes.practicantes,
                        isCollapsed: isCollapsed,
                      ),
                      _NavItem(
                        icon: LucideIcons.alertCircle,
                        label: 'Incidencias',
                        route: Routes.incidencias,
                        isCollapsed: isCollapsed,
                        trailing: _IncidenciaCountBadge(),
                      ),
                      _NavItem(
                        icon: LucideIcons.clipboardList,
                        label: 'Reportes',
                        route: Routes.reportes,
                        isCollapsed: isCollapsed,
                      ),
                      _NavItem(
                        icon: LucideIcons.calendarOff,
                        label: 'Días Festivos',
                        route: Routes.diasFestivos,
                        isCollapsed: isCollapsed,
                      ),
                      if (puedeVerReclutamiento)
                        _NavItem(
                          icon: LucideIcons.userPlus,
                          label: 'Reclutamiento',
                          route: Routes.reclutamiento,
                          isCollapsed: isCollapsed,
                          trailing: _EvaluacionesCountBadge(),
                        ),
                      if (puedeVerBajas)
                        _NavItem(
                          icon: LucideIcons.userMinus,
                          label: 'Bajas',
                          route: Routes.bajas,
                          isCollapsed: isCollapsed,
                          trailing: _BajasCountBadge(),
                        ),
                      if (currentUser != null)
                        _UsoIANavItem(usuarioId: currentUser.id, isCollapsed: isCollapsed),
                    ],
                  );
                }
              }

              return Column(
                children: [
                  _NavItem(
                    icon: LucideIcons.home,
                    label: 'Inicio',
                    route: Routes.home,
                    alternativeRoute: Routes.login,
                    strictMatch: true,
                    isCollapsed: isCollapsed,
                  ),
                  _NavItem(
                    icon: LucideIcons.clock,
                    label: 'Ingreso',
                    route: Routes.ingreso,
                    isCollapsed: isCollapsed,
                  ),
                  _NavItem(
                    icon: LucideIcons.megaphone,
                    label: 'Avisos',
                    route: Routes.avisos,
                    isCollapsed: isCollapsed,
                  ),
                  _NavItem(
                    icon: LucideIcons.alertCircle,
                    label: 'Incidencias',
                    route: Routes.incidencias,
                    isCollapsed: false,
                    trailing: _IncidenciaCountBadge(),
                  ),
                  if (puedeVerReclutamiento)
                    _NavItem(
                      icon: LucideIcons.userPlus,
                      label: 'Reclutamiento',
                      route: Routes.reclutamiento,
                      isCollapsed: isCollapsed,
                      trailing: _EvaluacionesCountBadge(),
                    ),
                  if (puedeVerBajas)
                    _NavItem(
                      icon: LucideIcons.userMinus,
                      label: 'Bajas',
                      route: Routes.bajas,
                      isCollapsed: isCollapsed,
                      trailing: _BajasCountBadge(),
                    ),
                  if (currentUser != null)
                    _UsoIANavItem(usuarioId: currentUser.id, isCollapsed: isCollapsed),
                ],
              );
            },
          ),
          if (!widget.enMenuMovil) Spacer(),
          if (!widget.enMenuMovil)
          IconButton.outlined(
            icon: Icon(
              isCollapsed ? Icons.arrow_forward_ios : Icons.arrow_back_ios,
              color: primaryColor,
              size: 12,
            ),
            alignment: Alignment.center,
            padding: EdgeInsets.zero,
            style: IconButton.styleFrom(
              backgroundColor: c.superficie,
              side: BorderSide(color: c.bordeAcento),
            ),
            onPressed: () => setState(() => isCollapsed = !isCollapsed),
          ),
        ],
      )),
  );
  }

  /// Si las opciones no caben a lo alto (celulares chicos o ventanas bajas),
  /// el menú se desplaza en vez de cortarse.
  Widget _desplazable(Widget menu) {
    // Menú ☰ del celular: sin botón de colapsar abajo.
    if (widget.enMenuMovil) return SingleChildScrollView(child: menu);

    // Computadora y app de Windows: cuando sí cabe ocupa todo el alto, con el
    // botón de colapsar hasta abajo, igual que siempre.
    return LayoutBuilder(
      builder: (context, constraints) => SingleChildScrollView(
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: constraints.maxHeight),
          child: IntrinsicHeight(child: menu),
        ),
      ),
    );
  }
}

/// Prende y apaga el modo oscuro. Solo existe corriendo en debug (ver
/// modoOscuroDisponible); en web y Windows compiladas no aparece.
class _BotonModoOscuro extends StatelessWidget {
  const _BotonModoOscuro();

  @override
  Widget build(BuildContext context) {
    final oscuro = Theme.of(context).brightness == Brightness.dark;

    return IconButton(
      tooltip: oscuro ? 'Tema claro (solo debug)' : 'Modo oscuro (solo debug)',
      icon: Icon(oscuro ? LucideIcons.sun : LucideIcons.moon, size: 18, color: primaryColor),
      visualDensity: VisualDensity.compact,
      onPressed: () => context.read<AppThemeProvider>().toggleBrightness(!oscuro),
    );
  }
}

class _NavItem extends StatelessWidget {
  const _NavItem({
    required this.icon,
    required this.label,
    required this.route,
    required this.isCollapsed,
    this.strictMatch = false,
    this.alternativeRoute,
    this.trailing,
  });

  final IconData icon;
  final String label;
  final String route;
  final bool isCollapsed;
  final bool strictMatch;
  final String? alternativeRoute;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final state = GoRouterState.of(context);
    final fullPath = state.fullPath ?? '';
    final c = context.rh;
    final Color textColor = c.etiqueta;
    // needed this so I can display the Routes.home as selected if you are either at home or login screen
    final selected = strictMatch
      ? (fullPath == route || fullPath == alternativeRoute)
      : fullPath.startsWith(route);

    return Material(
      color: c.superficie,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 2.0),
        child: ListTile(
          leading: Icon(
            icon,
            color: selected ? Colors.white : primaryColor,
            size: 20,
          ),
          title: isCollapsed 
              ? null 
              : Text(
                  label,
                  style: TextTheme.of(context).labelLarge?.copyWith(
                    color: selected ? Colors.white : textColor,
                  ),
                ),
          trailing: isCollapsed ? null : trailing,
          selected: selected,
          tileColor: c.superficie,
          selectedTileColor: primaryColor,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadiusGeometry.all(Radius.circular(10)),
          ),
          onTap: () {
            context.go(route);
            context.findAncestorWidgetOfExactType<CollapsibleSidebar>()?.onNavegar?.call();
          },
        ),
      ),
    );
  }
}

class _IncidenciaCountBadge extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final viewmodel = context.watch<NotificationViewmodel>();

    return ListenableBuilder(
      listenable: viewmodel.load,
      builder: (context, _) {
        if (viewmodel.load.running) {
          return SizedBox.shrink();
        }

        if (viewmodel.load.error) {
          return Tooltip(message: 'No se pudieron cargar las notificaciones de incidencias');
        }

        if (viewmodel.pendingIncidenciasToReview == 0) {
          return SizedBox.shrink();
        }

        return Badge.count(
          count: viewmodel.pendingIncidenciasToReview,
          maxCount: 99,
          backgroundColor: primaryColor,
        );
      }
    );
  }
}

/// Notificación de "Reclutamiento": lo que le toca hacer a cada quien (ver
/// NotificationViewmodel.pendingReclutamiento) -- mismo patrón que
/// _IncidenciaCountBadge.
class _EvaluacionesCountBadge extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final viewmodel = context.watch<NotificationViewmodel>();

    return ListenableBuilder(
      listenable: viewmodel.load,
      builder: (context, _) {
        if (viewmodel.load.running) {
          return SizedBox.shrink();
        }

        if (viewmodel.load.error) {
          return Tooltip(message: 'No se pudieron cargar los pendientes de Reclutamiento');
        }

        if (viewmodel.pendingReclutamiento == 0) {
          return SizedBox.shrink();
        }

        return Badge.count(
          count: viewmodel.pendingReclutamiento,
          maxCount: 99,
          backgroundColor: Colors.orange,
        );
      }
    );
  }
}

/// Número rojo de "Bajas": lo que le toca a RH (ver
/// NotificationViewmodel.pendingBajas).
class _BajasCountBadge extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final viewmodel = context.watch<NotificationViewmodel>();
    return ListenableBuilder(
      listenable: viewmodel.load,
      builder: (context, _) {
        if (viewmodel.load.running || viewmodel.pendingBajas == 0) {
          return SizedBox.shrink();
        }
        return Badge.count(
          count: viewmodel.pendingBajas,
          maxCount: 99,
          backgroundColor: Colors.orange,
        );
      },
    );
  }
}

/// "Uso de IA": solo aparece si el servidor dice que este usuario puede verlo
/// (RH_USO_IA_USUARIOS). Se pregunta una vez por usuario (ver
/// UsoIARepositoryRemote.puedeVer).
class _UsoIANavItem extends StatelessWidget {
  const _UsoIANavItem({required this.usuarioId, required this.isCollapsed});

  final int usuarioId;
  final bool isCollapsed;

  @override
  Widget build(BuildContext context) {
    // Nullable: donde no esté registrado (ej. pruebas de otras pantallas que
    // arman el menú) simplemente no aparece, en vez de tronar.
    final repositorio = context.read<UsoIARepository?>();
    if (repositorio == null) return const SizedBox.shrink();
    return FutureBuilder<bool>(
      future: repositorio.puedeVer(usuarioId),
      builder: (context, snapshot) {
        if (snapshot.data != true) return const SizedBox.shrink();
        return _NavItem(
          icon: LucideIcons.cpu,
          label: 'Uso de IA',
          route: Routes.usoIA,
          isCollapsed: isCollapsed,
        );
      },
    );
  }
}
