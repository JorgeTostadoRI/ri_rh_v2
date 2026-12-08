import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:provider/provider.dart';
import 'package:ri_rh_v2/domain/models/bajas/baja.dart';
import 'package:ri_rh_v2/routing/routes.dart';
import 'package:ri_rh_v2/ui/bajas/viewmodels/bajas_viewmodel.dart';
import 'package:ri_rh_v2/ui/bajas/widgets/baja_card.dart';
import 'package:ri_rh_v2/ui/bajas/widgets/iniciar_baja_dialog.dart';
import 'package:ri_rh_v2/ui/bajas/widgets/subir_documentos_dialog.dart';
import 'package:ri_rh_v2/ui/core/themes/app_theme_provider.dart';
import 'package:ri_rh_v2/ui/core/ui/baja_abandono_dialog.dart';
import 'package:ri_rh_v2/ui/core/ui/field_switcher.dart';
import 'package:ri_rh_v2/ui/core/ui/page_header.dart';
import 'package:ri_rh_v2/ui/core/viewmodels/notification_viewmodel.dart';
import 'package:ri_rh_v2/ui/empleados/widgets/empleado_actions_menu.dart';
import 'package:ri_rh_v2/ui/practicantes/widgets/practicante_actions_menu.dart';
import 'package:ri_rh_v2/utils/plataforma.dart';

/// Sección "Bajas" (solo el líder de RH, feat/2207): todos los que se están
/// dando de baja, en qué paso va cada uno y qué le falta, con los botones
/// para llevar el proceso desde aquí.
class BajasScreen extends StatefulWidget {
  const BajasScreen({super.key, required this.viewmodel});

  final BajasViewmodel viewmodel;

  @override
  State<BajasScreen> createState() => _BajasScreenState();
}

class _BajasScreenState extends State<BajasScreen> {
  /// El primero que llega: el router arma otro al entrar o salir del formato
  /// de baja y, si se cambiara, se perderían la pestaña, el filtro y la
  /// búsqueda (y se volvería a cargar todo).
  late final BajasViewmodel _vm = widget.viewmodel;

  @override
  void initState() {
    super.initState();
    _vm.load.execute();
  }

  /// Abre un diálogo y, al cerrarlo, actualiza el número rojo del menú.
  Future<void> _abrir(WidgetBuilder builder) async {
    await showDialog<void>(context: context, builder: builder);
    if (mounted) context.read<NotificationViewmodel>().load.execute();
  }

  Future<void> _iniciarBaja() async {
    final elegido = await showDialog<ElegidoParaBaja>(
      context: context,
      builder: (_) => IniciarBajaDialog(empleados: _vm.empleadosActivos, practicantes: _vm.practicantesEnAlta),
    );
    if (elegido == null || !mounted) return;
    if (elegido.empleado case final empleado?) {
      await _abrir((_) => ProcesoFiniquitoDialog(empleado: empleado, cambiarEstatus: _vm.cambiarEstatusEmpleado));
    } else if (elegido.practicante case final practicante?) {
      await _abrir(
        (_) => ProcesoBajaPracticanteDialog(practicante: practicante, cambiarEstado: _vm.cambiarEstadoPracticante),
      );
    }
  }

  /// El formato de baja (el mismo de Reclutamiento); al volver se actualiza
  /// la lista y el número rojo.
  Future<void> _abrirFormato(Baja baja) async {
    await context.push(Routes.formatoBajaEnBajas(baja.id));
    if (!mounted) return;
    context.read<NotificationViewmodel>().load.execute();
    await _vm.recargar();
  }

  List<Widget> _acciones(Baja baja) {
    if (baja.terminada) return const [];
    if (baja.esEmpleado) {
      final empleado = _vm.empleadoDe(baja);
      // Un no renovado sigue los pasos del formato: los documentos y el
      // finiquitado hasta que los contadores mandan el finiquito, y nunca
      // baja por abandono (su contrato terminó).
      final documentosYFiniquitado = !baja.noRenovado || baja.formatoBaja == EstadoFormatoBaja.finiquitoRecibido;
      return [
        if (baja.formatoBaja == EstadoFormatoBaja.pendiente)
          ElevatedButton.icon(
            onPressed: () => _abrirFormato(baja),
            icon: const Icon(LucideIcons.fileText, size: 16),
            label: const Text('Llenar formato de baja'),
          )
        else if (baja.formatoBaja != null)
          OutlinedButton.icon(
            onPressed: () => _abrirFormato(baja),
            icon: const Icon(LucideIcons.fileText, size: 16),
            label: const Text('Formato de baja'),
          ),
        if (documentosYFiniquitado)
          OutlinedButton.icon(
            onPressed: () => _abrir((_) => SubirDocumentosDialog(baja: baja, subirDocumentos: _vm.subirDocumentos)),
            icon: const Icon(LucideIcons.upload, size: 16),
            label: const Text('Subir documentos'),
          ),
        if (baja.enProcesoFiniquito && empleado != null && !baja.noRenovado)
          OutlinedButton(
            onPressed: () => _abrir(
              (_) => BajaAbandonoDialog(
                fechaBaja: baja.fechaBaja,
                id: baja.id,
                nombre: baja.nombre,
                revisionAbandono: _vm.revisionAbandonoEmpleado,
                bajaPorAbandono: _vm.bajaPorAbandonoEmpleado,
              ),
            ),
            child: const Text('Forzar baja por abandono'),
          ),
        if (baja.enProcesoFiniquito && empleado != null && documentosYFiniquitado)
          ElevatedButton(
            onPressed: () => _abrir(
              (_) => FiniquitadoDialog(
                empleado: empleado,
                cambiarEstatus: _vm.cambiarEstatusEmpleado,
                documentosSubidos: baja.documentosSubidos,
              ),
            ),
            child: const Text('Marcar como finiquitado'),
          ),
      ];
    }
    final practicante = _vm.practicanteDe(baja);
    if (practicante == null) return const [];
    return [
      OutlinedButton(
        onPressed: () => _abrir(
          (_) => BajaAbandonoDialog(
            fechaBaja: baja.fechaBaja,
            id: baja.id,
            nombre: baja.nombre,
            revisionAbandono: _vm.revisionAbandonoPracticante,
            bajaPorAbandono: _vm.bajaPorAbandonoPracticante,
          ),
        ),
        child: const Text('Forzar baja por abandono'),
      ),
      ElevatedButton(
        onPressed: () =>
            _abrir((_) => BajaPracticanteDialog(practicante: practicante, cambiarEstado: _vm.cambiarEstadoPracticante)),
        child: const Text('Dar de baja'),
      ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final pendientes = context.watch<NotificationViewmodel>().pendingBajas;
    return Scaffold(
      backgroundColor: context.rh.fondo,
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _iniciarBaja,
        icon: const Icon(LucideIcons.userMinus),
        label: const Text('Iniciar baja'),
      ),
      body: SingleChildScrollView(
        child: Container(
          padding: esNavegadorMovil
              ? const EdgeInsets.fromLTRB(16, 16, 16, 88)
              : const EdgeInsets.fromLTRB(40, 40, 40, 96),
          child: ListenableBuilder(
            listenable: Listenable.merge([_vm, _vm.load]),
            builder: (context, _) {
              return Column(
                spacing: esNavegadorMovil ? 16 : 24,
                crossAxisAlignment: .start,
                children: [
                  const PageHeader(
                    title: 'Bajas',
                    subtitle: 'Sigue el proceso de baja de cada persona: formato, finiquito y documentos.',
                  ),
                  FieldSwitcher(
                    selectedIndex: VistaBajas.values.indexOf(_vm.vista),
                    options: const ['En proceso', 'Terminadas'],
                    contadores: [pendientes, 0],
                    onSelected: (indice) => _vm.cambiarVista(VistaBajas.values[indice]),
                    expandir: esNavegadorMovil,
                  ),
                  Wrap(
                    spacing: 12,
                    runSpacing: 12,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      SegmentedButton<FiltroBajas>(
                        segments: const [
                          ButtonSegment(value: FiltroBajas.todos, label: Text('Todos')),
                          ButtonSegment(value: FiltroBajas.empleados, label: Text('Empleados')),
                          ButtonSegment(value: FiltroBajas.practicantes, label: Text('Practicantes')),
                        ],
                        selected: {_vm.filtro},
                        showSelectedIcon: false,
                        onSelectionChanged: (seleccion) => _vm.cambiarFiltro(seleccion.first),
                      ),
                      SizedBox(
                        width: esNavegadorMovil ? double.infinity : 280,
                        child: TextField(
                          decoration: const InputDecoration(
                            labelText: 'Buscar por nombre',
                            prefixIcon: Icon(Icons.search),
                            isDense: true,
                          ),
                          onChanged: _vm.buscar,
                        ),
                      ),
                    ],
                  ),
                  _lista(context),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _lista(BuildContext context) {
    final bajas = _vm.bajas;
    if (_vm.load.running && bajas.isEmpty) {
      return const Center(
        child: Padding(padding: EdgeInsets.all(24), child: CircularProgressIndicator()),
      );
    }
    if (_vm.load.error && bajas.isEmpty) {
      return Column(
        crossAxisAlignment: .start,
        spacing: 16,
        children: [
          const Text('No se pudo cargar la lista de bajas'),
          ElevatedButton.icon(
            onPressed: () => _vm.load.execute(),
            icon: const Icon(LucideIcons.rotateCcw),
            label: const Text('Reintentar'),
          ),
        ],
      );
    }
    if (bajas.isEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 24),
        child: Text(
          _vm.vista == VistaBajas.enProceso ? 'Nadie está en proceso de baja.' : 'No hay bajas terminadas.',
          style: TextStyle(color: context.rh.etiqueta),
        ),
      );
    }
    return Column(
      crossAxisAlignment: .stretch,
      children: [
        for (final baja in bajas)
          BajaCard(key: ValueKey('${baja.tipo.name}-${baja.id}'), baja: baja, acciones: _acciones(baja)),
      ],
    );
  }
}
