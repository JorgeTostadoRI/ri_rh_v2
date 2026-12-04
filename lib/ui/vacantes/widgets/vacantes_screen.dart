import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:provider/provider.dart';
import 'package:ri_rh_v2/data/repositories/empleados/empleados_repository.dart';
import 'package:ri_rh_v2/data/repositories/practicantes/practicantes_repository.dart';
import 'package:ri_rh_v2/data/repositories/vacantes/vacantes_repository.dart';
import 'package:ri_rh_v2/domain/models/puestos/puesto.dart';
import 'package:ri_rh_v2/domain/models/vacantes/candidato.dart';
import 'package:ri_rh_v2/domain/models/vacantes/solicitud_vacante.dart';
import 'package:ri_rh_v2/routing/routes.dart';
import 'package:ri_rh_v2/ui/core/themes/app_theme_provider.dart';
import 'package:ri_rh_v2/ui/core/ui/field_switcher.dart';
import 'package:ri_rh_v2/ui/core/ui/page_header.dart';
import 'package:ri_rh_v2/ui/core/ui/snack_bar.dart';
import 'package:ri_rh_v2/ui/core/ui/step_timeline.dart';
import 'package:ri_rh_v2/ui/core/viewmodels/notification_viewmodel.dart';
import 'package:ri_rh_v2/ui/empleados/viewmodels/altas_imss_viewmodel.dart';
import 'package:ri_rh_v2/ui/puestos/widgets/puesto_form_dialog.dart';
import 'package:ri_rh_v2/ui/vacantes/viewmodels/contratos_por_vencer_viewmodel.dart';
import 'package:ri_rh_v2/ui/vacantes/viewmodels/faltas_viewmodel.dart';
import 'package:ri_rh_v2/ui/vacantes/viewmodels/seguimiento_practicantes_viewmodel.dart';
import 'package:ri_rh_v2/ui/vacantes/viewmodels/vacantes_viewmodel.dart';
import 'package:ri_rh_v2/ui/vacantes/widgets/fase2_altas_imss_section.dart';
import 'package:ri_rh_v2/ui/vacantes/widgets/fase2_progress_panel.dart';
import 'package:ri_rh_v2/ui/vacantes/widgets/iniciar_candidato_dialog.dart';
import 'package:ri_rh_v2/ui/vacantes/widgets/iniciar_contratacion_practicante_dialog.dart';
import 'package:ri_rh_v2/ui/vacantes/widgets/contratos_manuales_pendientes.dart';
import 'package:ri_rh_v2/ui/vacantes/widgets/contratos_por_vencer_section.dart';
import 'package:ri_rh_v2/ui/vacantes/widgets/faltas_section.dart';
import 'package:ri_rh_v2/ui/vacantes/widgets/practicantes_seguimiento_section.dart';
import 'package:ri_rh_v2/ui/vacantes/widgets/retroalimentacion_dialog.dart';
import 'package:ri_rh_v2/ui/vacantes/widgets/solicitud_vacante_edit_dialog.dart';
import 'package:ri_rh_v2/ui/vacantes/widgets/solicitud_vacante_form_dialog.dart';
import 'package:ri_rh_v2/utils/result.dart';
import 'package:ri_rh_v2/utils/plataforma.dart';

class VacantesScreen extends StatefulWidget {
  const VacantesScreen({
    super.key,
    required this.viewmodel,
    required this.altasImssViewmodel,
    required this.seguimientoPracticantesViewmodel,
    required this.contratosPorVencerViewmodel,
    required this.faltasViewmodel,
    this.pestanaInicial,
  });

  final VacantesViewmodel viewmodel;
  final AltasImssViewmodel altasImssViewmodel;
  final SeguimientoPracticantesViewmodel seguimientoPracticantesViewmodel;
  final ContratosPorVencerViewmodel contratosPorVencerViewmodel;
  final FaltasViewmodel faltasViewmodel;

  /// `?pestana=contratos` (link del correo a RH cuando un jefe contesta que
  /// un empleado de alta manual continúa): abre en "Contratos por vencer".
  final String? pestanaInicial;

  @override
  State<VacantesScreen> createState() => _VacantesScreenState();
}

class _VacantesScreenState extends State<VacantesScreen> {
  _Tab _tab = _Tab.pendientes;

  /// Tarjetas a las que se llega desde las pestañas "Practicantes" y
  /// "Contratos por vencer" (y se resaltan un momento). Llaves aparte para
  /// la del jefe y la de RH de un empleado: mientras se recargan, un mismo
  /// empleado podría estar un momento en las dos listas.
  final _llavesEvaluar = <int, GlobalKey>{};
  final _llavesRH = <int, GlobalKey>{};
  final _llavesSolicitud = <int, GlobalKey>{};
  final _llavesPracticante = <int, GlobalKey>{};
  GlobalKey _llaveEvaluar(int empleadoId) => _llavesEvaluar.putIfAbsent(empleadoId, GlobalKey.new);
  GlobalKey _llaveRH(int empleadoId) => _llavesRH.putIfAbsent(empleadoId, GlobalKey.new);
  GlobalKey _llaveSolicitud(int solicitudId) => _llavesSolicitud.putIfAbsent(solicitudId, GlobalKey.new);
  GlobalKey _llavePracticante(int practicanteId) => _llavesPracticante.putIfAbsent(practicanteId, GlobalKey.new);
  GlobalKey? _resaltada;
  Timer? _quitarResaltado;
  bool _contratosCargados = false;

  /// RH ve todas las pestañas; Dirección solo Pendientes e Historial.
  List<_Tab> get _tabs => [
    _Tab.pendientes,
    if (widget.viewmodel.esRH) ...[_Tab.altasImss, _Tab.practicantes, _Tab.contratos],
    if (widget.viewmodel.esRH || widget.viewmodel.esDireccion) _Tab.historial,
    // Solo RH: el jefe directo se entera por correo y campanita.
    if (widget.viewmodel.esRH) _Tab.faltas,
  ];

  @override
  void initState() {
    super.initState();
    widget.viewmodel.createBatch.addListener(_onCreateBatch);
    widget.viewmodel.updateSolicitud.addListener(_onUpdateSolicitud);
    widget.viewmodel.cambiarEstatus.addListener(_onCambiarEstatus);
    widget.viewmodel.iniciarCandidatoBatch.addListener(_onIniciarCandidato);
    widget.viewmodel.retroalimentar.addListener(_onRetroalimentar);
    widget.viewmodel.iniciarContratacionPracticante.addListener(_onIniciarContratacionPracticante);
    widget.viewmodel.reenviarInvitacion.addListener(_onReenviarInvitacion);
    widget.viewmodel.cancelarCandidato.addListener(_onCancelarCandidato);
    widget.seguimientoPracticantesViewmodel.loadMisPendientes.execute();
    widget.contratosPorVencerViewmodel.loadMisPendientes.execute();
    // RH: sus pendientes de empleados de alta manual (en cuanto se sabe
    // que es RH).
    widget.viewmodel.addListener(_cargarContratosSiEsRH);
    _cargarContratosSiEsRH(redibujar: false);
    if (widget.pestanaInicial == Routes.pestanaContratos && _tabs.contains(_Tab.contratos)) {
      _tab = _Tab.contratos;
    }
    if (widget.pestanaInicial == Routes.pestanaFaltas && _tabs.contains(_Tab.faltas)) {
      _tab = _Tab.faltas;
    }
  }

  @override
  void dispose() {
    widget.viewmodel.createBatch.removeListener(_onCreateBatch);
    widget.viewmodel.updateSolicitud.removeListener(_onUpdateSolicitud);
    widget.viewmodel.cambiarEstatus.removeListener(_onCambiarEstatus);
    widget.viewmodel.iniciarCandidatoBatch.removeListener(_onIniciarCandidato);
    widget.viewmodel.retroalimentar.removeListener(_onRetroalimentar);
    widget.viewmodel.iniciarContratacionPracticante.removeListener(_onIniciarContratacionPracticante);
    widget.viewmodel.reenviarInvitacion.removeListener(_onReenviarInvitacion);
    widget.viewmodel.cancelarCandidato.removeListener(_onCancelarCandidato);
    widget.viewmodel.removeListener(_cargarContratosSiEsRH);
    _quitarResaltado?.cancel();
    super.dispose();
  }

  void _cargarContratosSiEsRH({bool redibujar = true}) {
    if (_contratosCargados || !widget.viewmodel.esRH) return;
    _contratosCargados = true;
    widget.contratosPorVencerViewmodel.load.execute();
    // Que aparezcan sus tarjetas aunque se haya sabido después de dibujar.
    if (redibujar && mounted) setState(() {});
  }

  /// Cambia a `tab`, baja hasta la tarjeta y la resalta un momento.
  void _irATarjeta(_Tab tab, GlobalKey llave) {
    setState(() {
      _tab = tab;
      _resaltada = llave;
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final tarjeta = llave.currentContext;
      if (tarjeta != null && tarjeta.mounted) {
        Scrollable.ensureVisible(tarjeta, duration: const Duration(milliseconds: 400), alignment: 0.1);
      }
    });
    _quitarResaltado?.cancel();
    _quitarResaltado = Timer(const Duration(seconds: 3), () {
      if (mounted) setState(() => _resaltada = null);
    });
  }

  /// "Contratos por vencer" → su tarjeta en Pendientes: la de RH si el jefe
  /// ya contestó, si no la de su evaluación pendiente (el usuario es su jefe).
  void _irATarjetaEmpleado(int empleadoId) {
    final item = widget.contratosPorVencerViewmodel.items?.where((i) => i.id == empleadoId).firstOrNull;
    final deRH = item != null && ContratosManualesPendientes.tieneTarjeta(item);
    _irATarjeta(_Tab.pendientes, deRH ? _llaveRH(empleadoId) : _llaveEvaluar(empleadoId));
  }

  /// Pendientes para RH: hasta que termina todo el proceso de la solicitud;
  /// para Dirección, solo mientras no la aprueba o rechaza.
  bool _estaEnHistorial(SolicitudVacante s) =>
      widget.viewmodel.esDireccion ? s.estatus != EstatusVacante.pendiente : s.enHistorial;

  /// Pestaña "Practicantes" → lo suyo en Reclutamiento: la solicitud de su
  /// contratación (en Pendientes, o en Historial si ya terminó), o si el
  /// usuario es su jefe, su evaluación pendiente. null si no tiene nada.
  ({String pestana, VoidCallback ir})? _destinoPracticante(int practicanteId) {
    final suyas = widget.viewmodel.solicitudes.where((s) => s.practicante == practicanteId).toList();
    final solicitud = suyas.where((s) => !_estaEnHistorial(s)).firstOrNull ?? suyas.lastOrNull;
    if (solicitud != null && solicitud.id != null) {
      final tab = _estaEnHistorial(solicitud) ? _Tab.historial : _Tab.pendientes;
      if (!_tabs.contains(tab)) return null;
      return (pestana: tab.label, ir: () => _irATarjeta(tab, _llaveSolicitud(solicitud.id!)));
    }
    if (widget.seguimientoPracticantesViewmodel.misPendientes.any((p) => p.id == practicanteId)) {
      return (pestana: _Tab.pendientes.label, ir: () => _irATarjeta(_Tab.pendientes, _llavePracticante(practicanteId)));
    }
    return null;
  }

  void _onCreateBatch() {
    if (widget.viewmodel.createBatch.completed) {
      final creadas = (widget.viewmodel.createBatch.result as Ok<List<SolicitudVacante>>).value;
      widget.viewmodel.createBatch.clearResult();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('${creadas.length} solicitud(es) de vacante enviada(s)')),
      );
      return;
    }

    if (widget.viewmodel.createBatch.error) {
      final error = (widget.viewmodel.createBatch.result as Error).error;
      widget.viewmodel.createBatch.clearResult();
      ScaffoldMessenger.of(context).showSnackBar(
        errorSnackBar(context, 'No se pudieron enviar todas las solicitudes', error: error),
      );
    }
  }

  void _onUpdateSolicitud() {
    if (widget.viewmodel.updateSolicitud.completed) {
      widget.viewmodel.updateSolicitud.clearResult();
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Solicitud actualizada')));
      return;
    }
    if (widget.viewmodel.updateSolicitud.error) {
      final error = (widget.viewmodel.updateSolicitud.result as Error).error;
      widget.viewmodel.updateSolicitud.clearResult();
      ScaffoldMessenger.of(context).showSnackBar(
        errorSnackBar(context, 'No se pudo editar la solicitud', error: error),
      );
    }
  }

  void _onCambiarEstatus() {
    if (widget.viewmodel.cambiarEstatus.completed) {
      widget.viewmodel.cambiarEstatus.clearResult();
      return;
    }
    if (widget.viewmodel.cambiarEstatus.error) {
      final error = (widget.viewmodel.cambiarEstatus.result as Error).error;
      widget.viewmodel.cambiarEstatus.clearResult();
      ScaffoldMessenger.of(context).showSnackBar(
        errorSnackBar(context, 'No se pudo actualizar el estatus', error: error),
      );
    }
  }

  void _onIniciarCandidato() {
    if (widget.viewmodel.iniciarCandidatoBatch.completed) {
      widget.viewmodel.iniciarCandidatoBatch.clearResult();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Candidato(s) iniciado(s), se les envió el correo con sus siguientes pasos')),
      );
      return;
    }
    if (widget.viewmodel.iniciarCandidatoBatch.error) {
      final error = (widget.viewmodel.iniciarCandidatoBatch.result as Error).error;
      widget.viewmodel.iniciarCandidatoBatch.clearResult();
      ScaffoldMessenger.of(context).showSnackBar(
        errorSnackBar(context, 'No se pudo iniciar a uno o más candidatos', error: error),
      );
    }
  }

  void _onRetroalimentar() {
    final command = widget.viewmodel.retroalimentar;
    if (command.completed) {
      command.clearResult();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Se le regresó la evaluación al jefe con tu comentario')),
      );
    } else if (command.error) {
      final error = (command.result as Error).error;
      command.clearResult();
      ScaffoldMessenger.of(context).showSnackBar(
        errorSnackBar(context, 'No se pudo regresar al jefe', error: error),
      );
    }
  }

  void _onIniciarContratacionPracticante() {
    final command = widget.viewmodel.iniciarContratacionPracticante;
    if (command.completed) {
      command.clearResult();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Contratación iniciada: se le mandó el link por correo')),
      );
    } else if (command.error) {
      final error = (command.result as Error).error;
      command.clearResult();
      ScaffoldMessenger.of(context).showSnackBar(
        errorSnackBar(context, 'No se pudo iniciar la contratación', error: error),
      );
    }
  }

  void _onReenviarInvitacion() {
    final command = widget.viewmodel.reenviarInvitacion;
    if (command.completed) {
      command.clearResult();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Se le reenvió el link por correo (válido 3 días)')),
      );
    } else if (command.error) {
      final error = (command.result as Error).error;
      command.clearResult();
      ScaffoldMessenger.of(context).showSnackBar(
        errorSnackBar(context, 'No se pudo reenviar el link', error: error),
      );
    }
  }

  void _onCancelarCandidato() {
    final command = widget.viewmodel.cancelarCandidato;
    if (command.completed) {
      command.clearResult();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Candidato cancelado, su lugar quedó libre')),
      );
    } else if (command.error) {
      final error = (command.result as Error).error;
      command.clearResult();
      ScaffoldMessenger.of(context).showSnackBar(
        errorSnackBar(context, 'No se pudo cancelar al candidato', error: error),
      );
    }
  }

  Future<void> _handleCancelarCandidato(Candidato candidato) async {
    final confirmado = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        // En celular la ventana usa casi todo el ancho de la pantalla.
        insetPadding: esNavegadorMovil
            ? const EdgeInsets.symmetric(horizontal: 16, vertical: 24)
            : null,
        title: const Text('Cancelar candidato'),
        content: Text(
          '${candidato.nombre} ya no seguirá en el proceso: su link dejará de '
          'funcionar y su lugar en la vacante quedará libre. ¿Continuar?',
        ),
        actions: [
          OutlinedButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Regresar'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: ElevatedButton.styleFrom(backgroundColor: errorColor),
            child: const Text('Cancelar candidato'),
          ),
        ],
      ),
    );
    if (confirmado == true) {
      widget.viewmodel.cancelarCandidato.execute(candidato.id!);
    }
  }

  Future<void> _handleRetroalimentacion(SolicitudVacante solicitud) async {
    final comentario = await showDialog<String>(
      context: context,
      builder: (context) => RetroalimentacionDialog(nombre: solicitud.practicanteNombre ?? ''),
    );
    if (comentario == null) return;
    widget.viewmodel.retroalimentar.execute((id: solicitud.id!, comentario: comentario));
  }

  Future<void> _handleIniciarContratacionPracticante(SolicitudVacante solicitud) async {
    final fila = await showDialog<IniciarContratacionPracticanteRow>(
      context: context,
      builder: (context) => IniciarContratacionPracticanteDialog(
        nombre: solicitud.practicanteNombre ?? '',
        correoInicial: solicitud.practicanteCorreo ?? '',
      ),
    );
    if (fila == null) return;
    widget.viewmodel.iniciarContratacionPracticante.execute((
      id: solicitud.id!,
      correo: fila.correo,
      cartaOferta: fila.cartaOferta,
    ));
  }

  int _vacantesDisponibles(SolicitudVacante solicitud) {
    final candidatosActivos = solicitud.candidatos.where((c) => c.ocupaLugar).length;
    return solicitud.cantidad - candidatosActivos;
  }

  Future<void> _handleIniciarCandidato(SolicitudVacante solicitud) async {
    final vacantesDisponibles = _vacantesDisponibles(solicitud);
    if (vacantesDisponibles <= 0) return;

    final filas = await showDialog<List<IniciarCandidatoRow>>(
      context: context,
      builder: (context) => IniciarCandidatoDialog(vacantesDisponibles: vacantesDisponibles),
    );
    if (filas != null && filas.isNotEmpty) {
      widget.viewmodel.iniciarCandidatoBatch.execute((id: solicitud.id!, filas: filas));
    }
  }

  /// Reclutamiento > Faltas: la vacante para reemplazar a alguien con 4 o
  /// más faltas, con el formulario ya lleno; queda a nombre de su jefe.
  Future<void> _solicitarVacanteReemplazo(FaltasPersona persona) async {
    final fechas = persona.faltas.map(DateFormat('dd/MM/yyyy').format).join(', ');
    final filas = await showDialog<List<VacanteRowParams>>(
      context: context,
      builder: (context) => SolicitudVacanteFormDialog(
        puestos: widget.viewmodel.puestos,
        horarios: widget.viewmodel.horarios,
        departamentos: widget.viewmodel.departamentos,
        createPuesto: widget.viewmodel.createPuesto,
        editPuesto: widget.viewmodel.editPuesto,
        prellenado: (
          nombre: persona.nombre,
          puestoId: persona.puestoId,
          rol: persona.rol,
          area: persona.area,
          turnoId: persona.turnoId,
          justificacion:
              'Reemplazo de ${persona.nombre} por ${persona.faltas.length} faltas injustificadas '
              'en 30 días ($fechas).',
        ),
      ),
    );
    if (filas == null || filas.isEmpty || !mounted) return;

    final comando = widget.faltasViewmodel.solicitarVacante;
    await comando.execute((usuarioId: persona.usuarioId, vacante: filas.first));
    if (!mounted) return;
    final result = comando.result;
    comando.clearResult();
    switch (result) {
      case Ok():
        widget.viewmodel.load.execute();
        // Ya no cuenta en el número de "Faltas" ni en el del menú.
        context.read<NotificationViewmodel>().load.execute();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Vacante solicitada a nombre de ${persona.jefeNombre}')),
        );
      case Error(:final error):
        ScaffoldMessenger.of(context).showSnackBar(
          errorSnackBar(context, 'No se pudo solicitar la vacante', error: error),
        );
      case null:
        break;
    }
  }

  Future<void> _handleAdd() async {
    final filas = await showDialog<List<VacanteRowParams>>(
      context: context,
      builder: (context) => SolicitudVacanteFormDialog(
        puestos: widget.viewmodel.puestos,
        horarios: widget.viewmodel.horarios,
        departamentos: widget.viewmodel.departamentos,
        createPuesto: widget.viewmodel.createPuesto,
        editPuesto: widget.viewmodel.editPuesto,
      ),
    );
    if (filas != null && filas.isNotEmpty) {
      widget.viewmodel.createBatch.execute(filas);
    }
  }

  Future<void> _handleEditSolicitud(SolicitudVacante solicitud) async {
    final params = await showDialog<SolicitudEditParams>(
      context: context,
      builder: (context) => SolicitudVacanteEditDialog(
        solicitud: solicitud,
        puestos: widget.viewmodel.puestos,
        horarios: widget.viewmodel.horarios,
      ),
    );
    if (params != null) {
      widget.viewmodel.updateSolicitud.execute(params);
    }
  }

  Future<void> _handleEditPuesto(SolicitudVacante solicitud) async {
    final puesto = widget.viewmodel.puestos.where((p) => p.id == solicitud.puesto).firstOrNull;
    if (puesto == null) return;
    await showDialog<Puesto>(
      context: context,
      builder: (context) => PuestoFormDialog(
        createPuesto: widget.viewmodel.createPuesto,
        editPuesto: widget.viewmodel.editPuesto,
        departamentos: widget.viewmodel.departamentos,
        initialPuesto: puesto,
      ),
    );
    // Vuelve a cargar para reflejar el nombre del puesto si cambió.
    widget.viewmodel.load.execute();
  }

  Color _estatusColor(EstatusVacante estatus) {
    return switch (estatus) {
      EstatusVacante.pendiente => Colors.amber,
      EstatusVacante.aceptada => Colors.green,
      EstatusVacante.rechazada => errorColor,
      EstatusVacante.retroalimentacion => Colors.orange,
    };
  }

  String _estatusLabel(EstatusVacante estatus) {
    return switch (estatus) {
      EstatusVacante.pendiente => 'Pendiente',
      EstatusVacante.aceptada => 'Aceptada',
      EstatusVacante.rechazada => 'Rechazada',
      EstatusVacante.retroalimentacion => 'Regresada al jefe',
    };
  }

  /// Navegador de celular: título más chico y el estatus abajo (a un lado
  /// el título quedaba de ~120 px, en muchos renglones).
  Widget _encabezadoMovil(BuildContext context, SolicitudVacante solicitud, List<String> subtitleParts) {
    return Row(
      spacing: 12,
      crossAxisAlignment: .start,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 4),
          child: Icon(LucideIcons.userPlus, color: primaryColor),
        ),
        Expanded(
          child: Column(
            crossAxisAlignment: .start,
            spacing: 4,
            children: [
              Text(
                '${solicitud.puestoNombre ?? 'Puesto'} (${solicitud.rol}) × ${solicitud.cantidad}',
                style: TextTheme.of(context).titleLarge,
              ),
              if (subtitleParts.isNotEmpty) Text(subtitleParts.join(' · ')),
              Chip(
                label: Text(_estatusLabel(solicitud.estatus)),
                backgroundColor: _estatusColor(solicitud.estatus).withValues(alpha: 0.15),
                labelStyle: TextStyle(color: _estatusColor(solicitud.estatus)),
              ),
            ],
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final dateFormat = DateFormat.yMMMMd();

    return Scaffold(
      backgroundColor: context.rh.fondo,
      floatingActionButton: ListenableBuilder(
        listenable: widget.viewmodel,
        builder: (context, _) {
          if (!widget.viewmodel.hasPermissions) return SizedBox.shrink();
          return FloatingActionButton(
            onPressed: _handleAdd,
            tooltip: 'Solicitar vacante',
            child: Icon(LucideIcons.userPlus),
          );
        },
      ),
      body: SingleChildScrollView(
        child: Container(
          // En celular: márgenes de 16 y espacio abajo para que la última
          // solicitud suba por encima del botón (+).
          padding: esNavegadorMovil
              ? const EdgeInsets.fromLTRB(16, 16, 16, 88)
              : EdgeInsets.all(40),
          child: Column(
            spacing: esNavegadorMovil ? 16 : 32,
            crossAxisAlignment: .start,
            children: [
              PageHeader(
                title: 'Reclutamiento',
                subtitle: widget.viewmodel.esDireccion
                    ? 'Revisa las solicitudes de vacante de todos los líderes.'
                    : 'Solicita vacantes para tu equipo. Dirección revisará cada solicitud.',
              ),
              if (_tabs.length > 1)
                FieldSwitcher(
                  selectedIndex: _tabs.indexOf(_tab),
                  options: [for (final tab in _tabs) tab.label],
                  // Mismos números que el de "Reclutamiento" en el menú,
                  // repartidos entre las pestañas que los atienden.
                  contadores: [
                    for (final tab in _tabs)
                      switch (tab) {
                        _Tab.pendientes => context.watch<NotificationViewmodel>().pendingReclutamientoPendientes,
                        _Tab.faltas => context.watch<NotificationViewmodel>().pendingReclutamientoFaltas,
                        _ => 0,
                      },
                  ],
                  onSelected: (value) => setState(() => _tab = _tabs[value]),
                  // En celular las pestañas de RH no caben en una fila: van
                  // de dos en dos renglones (Dirección tiene 2, en una fila).
                  expandir: esNavegadorMovil,
                  porRenglon: esNavegadorMovil && _tabs.length > 2 ? 2 : null,
                ),
              if (_tab == _Tab.altasImss)
                Fase2AltasImssSection(viewmodel: widget.altasImssViewmodel)
              else if (_tab == _Tab.practicantes)
                PracticantesSeguimientoSection(
                  viewmodel: widget.seguimientoPracticantesViewmodel,
                  destino: _destinoPracticante,
                )
              else if (_tab == _Tab.contratos)
                ContratosPorVencerSection(
                  viewmodel: widget.contratosPorVencerViewmodel,
                  onVerEnPendientes: _irATarjetaEmpleado,
                )
              else if (_tab == _Tab.faltas)
                FaltasSection(
                  viewmodel: widget.faltasViewmodel,
                  onSolicitarVacante: _solicitarVacanteReemplazo,
                )
              else ...[
              if (_tab == _Tab.pendientes)
                _PracticantesPorEvaluar(
                  viewmodel: widget.seguimientoPracticantesViewmodel,
                  llave: _llavePracticante,
                  resaltada: _resaltada,
                ),
              if (_tab == _Tab.pendientes)
                _EmpleadosPorEvaluar(
                  viewmodel: widget.contratosPorVencerViewmodel,
                  turnoNombre: widget.viewmodel.horarioDisplayNombre,
                  fechaAlta: dateFormat,
                  llave: _llaveEvaluar,
                  resaltada: _resaltada,
                ),
              if (_tab == _Tab.pendientes && widget.viewmodel.esRH)
                ContratosManualesPendientes(
                  viewmodel: widget.contratosPorVencerViewmodel,
                  turnoNombre: widget.viewmodel.horarioDisplayNombre,
                  fechaAlta: dateFormat,
                  llave: _llaveRH,
                  resaltada: _resaltada,
                ),
              ListenableBuilder(
                listenable: Listenable.merge([widget.viewmodel, widget.viewmodel.load]),
                builder: (context, _) {
                  if (widget.viewmodel.load.running) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  if (widget.viewmodel.load.error) {
                    return Center(
                      child: Column(
                        spacing: 16,
                        mainAxisSize: .min,
                        children: [
                          Text('No se pudieron cargar las solicitudes de vacante'),
                          ElevatedButton.icon(
                            onPressed: () => widget.viewmodel.load.execute(),
                            icon: Icon(LucideIcons.rotateCcw),
                            label: Text('Reintentar'),
                          ),
                        ],
                      ),
                    );
                  }

                  // Pendientes e Historial son la misma lista, partida por
                  // si a la solicitud todavía le queda algo en proceso. A
                  // Dirección solo le toca aprobar o rechazar: en cuanto lo
                  // hace, ya va en su Historial (para RH sigue en Pendientes
                  // hasta que termina todo el proceso).
                  final enHistorial = _tab == _Tab.historial;
                  final solicitudes =
                      widget.viewmodel.solicitudes.where((s) => _estaEnHistorial(s) == enHistorial).toList();
                  if (solicitudes.isEmpty) {
                    return Center(
                      child: Column(
                        spacing: 24,
                        children: [
                          Icon(enHistorial ? LucideIcons.history : LucideIcons.userPlus, size: 60, color: primaryColor),
                          Text(
                            enHistorial
                                ? 'Todavía no hay solicitudes terminadas'
                                : widget.viewmodel.esDireccion
                                ? 'No hay solicitudes de vacante pendientes'
                                : 'No tienes solicitudes de vacante pendientes',
                            style: TextTheme.of(context).headlineSmall,
                          ),
                        ],
                      ),
                    );
                  }

                  return ListView.separated(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: solicitudes.length,
                    separatorBuilder: (context, _) => const SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      final solicitud = solicitudes[index];
                      final esDireccion = widget.viewmodel.esDireccion;
                      final esRH = widget.viewmodel.esRH;
                      final pendiente = solicitud.estatus == EstatusVacante.pendiente;
                      final rechazada = solicitud.estatus == EstatusVacante.rechazada;
                      final aceptada = solicitud.estatus == EstatusVacante.aceptada;
                      // Contratación de un practicante: la creó sola su evaluación;
                      // la corrige el jefe (vía retroalimentación), no Dirección.
                      final dePracticante = solicitud.practicante != null;
                      final turnoDisplay = widget.viewmodel.horarioDisplayNombre(solicitud.turno);
                      final subtitleParts = [
                        if (solicitud.createdAt != null) dateFormat.format(solicitud.createdAt!),
                        if (esDireccion && solicitud.solicitanteNombre != null)
                          'Solicitó: ${solicitud.solicitanteNombre}',
                        if (solicitud.area.isNotEmpty) 'Área: ${solicitud.area}',
                        if (turnoDisplay != null) 'Turno: $turnoDisplay',
                      ];
                      final llave = solicitud.id == null ? null : _llaveSolicitud(solicitud.id!);
                      return Container(
                        key: llave,
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                        decoration: BoxDecoration(
                          color: context.rh.superficie,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        // Se llegó a ella desde la pestaña "Practicantes".
                        foregroundDecoration: llave != null && llave == _resaltada ? bordeResaltado : null,
                        child: Column(
                          crossAxisAlignment: .start,
                          spacing: 4,
                          children: [
                            if (esNavegadorMovil)
                              _encabezadoMovil(context, solicitud, subtitleParts)
                            else
                            ListTile(
                              contentPadding: EdgeInsets.zero,
                              leading: Icon(LucideIcons.userPlus, color: primaryColor),
                              title: Text(
                                '${solicitud.puestoNombre ?? 'Puesto'} (${solicitud.rol}) × ${solicitud.cantidad}',
                                style: TextTheme.of(context).headlineSmall,
                              ),
                              subtitle: subtitleParts.isEmpty ? null : Text(subtitleParts.join(' · ')),
                              trailing: Chip(
                                label: Text(_estatusLabel(solicitud.estatus)),
                                backgroundColor: _estatusColor(solicitud.estatus).withValues(alpha: 0.15),
                                labelStyle: TextStyle(color: _estatusColor(solicitud.estatus)),
                              ),
                            ),
                            // En celular un chip no baja de renglón y el nombre
                            // largo se sale; va como texto.
                            if (dePracticante && esNavegadorMovil)
                              Row(
                                spacing: 8,
                                crossAxisAlignment: .start,
                                children: [
                                  Icon(LucideIcons.graduationCap, size: 16, color: primaryColor),
                                  Expanded(
                                    child: Text('Contratación de practicante: ${solicitud.practicanteNombre ?? ''}'),
                                  ),
                                ],
                              )
                            else if (dePracticante)
                              Align(
                                alignment: Alignment.centerLeft,
                                child: Chip(
                                  avatar: Icon(LucideIcons.graduationCap, size: 16, color: primaryColor),
                                  label: Text('Contratación de practicante: ${solicitud.practicanteNombre ?? ''}'),
                                ),
                              ),
                            if (solicitud.justificacion.isNotEmpty)
                              Text('Justificación: ${solicitud.justificacion}'),
                            if (solicitud.comentarioDireccion.isNotEmpty)
                              Text(
                                'Retroalimentación de Dirección: ${solicitud.comentarioDireccion}',
                                style: TextStyle(color: Colors.orange[800]),
                              ),
                            // Una vez que hay candidatos, cada uno trae su propia barra de
                            // progreso (ver _CandidatoRow) -- la de la solicitud ya no
                            // aporta nada nuevo (solo cubría pendiente/aceptada).
                            if (!rechazada && solicitud.candidatos.isEmpty)
                              StepTimeline(
                                length: SolicitudVacanteStage.values.length,
                                currentStep: solicitud.stage.index,
                                stepLabels: const ['Pendiente', 'Aprobada', 'Candidato iniciado'],
                              ),
                            if (solicitud.candidatos.isNotEmpty)
                              Container(
                                margin: const EdgeInsets.only(top: 4),
                                decoration: BoxDecoration(
                                  color: context.rh.fondo.withValues(alpha: 0.4),
                                  borderRadius: BorderRadius.circular(16),
                                ),
                                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                                child: Column(
                                  children: [
                                    for (final candidato in solicitud.candidatos)
                                      _CandidatoRow(
                                        candidato: candidato,
                                        onRevisar: () => context.go(Routes.revisionOfCandidato(candidato.id!)),
                                        onReenviar: () => widget.viewmodel.reenviarInvitacion.execute(candidato.id!),
                                        onCancelar: () => _handleCancelarCandidato(candidato),
                                        altasImssViewmodel: widget.altasImssViewmodel,
                                        mostrarAccionesRH: widget.viewmodel.esRH,
                                        onFormatoBaja: () => context.go(
                                          Routes.revisionOfCandidato(candidato.id!, formatoBaja: true),
                                        ),
                                      ),
                                  ],
                                ),
                              ),
                            // Ya aprobada o rechazada no se edita ni la solicitud ni el
                            // puesto (el backend también rechaza editar la solicitud
                            // o cambiarle el estatus).
                            if (esDireccion && pendiente)
                              Wrap(
                                spacing: 4,
                                children: [
                                  TextButton.icon(
                                    onPressed: () => widget.viewmodel.cambiarEstatus.execute((
                                      id: solicitud.id!,
                                      estatus: 'aceptada',
                                    )),
                                    icon: Icon(Icons.check, color: Colors.green),
                                    label: Text('Aceptar'),
                                  ),
                                  if (dePracticante)
                                    TextButton.icon(
                                      onPressed: () => _handleRetroalimentacion(solicitud),
                                      icon: Icon(Icons.reply, color: Colors.orange),
                                      label: Text('Retroalimentación'),
                                    ),
                                  TextButton.icon(
                                    onPressed: () => widget.viewmodel.cambiarEstatus.execute((
                                      id: solicitud.id!,
                                      estatus: 'rechazada',
                                    )),
                                    icon: Icon(Icons.close, color: errorColor),
                                    label: Text('Rechazar'),
                                  ),
                                  if (!dePracticante) ...[
                                    TextButton.icon(
                                      onPressed: () => _handleEditSolicitud(solicitud),
                                      icon: Icon(Icons.edit_note),
                                      label: Text('Editar solicitud'),
                                    ),
                                    TextButton.icon(
                                      onPressed: () => _handleEditPuesto(solicitud),
                                      icon: Icon(Icons.work_outline),
                                      label: Text('Editar puesto'),
                                    ),
                                  ],
                                ],
                              ),
                            if (esRH && aceptada && _vacantesDisponibles(solicitud) > 0)
                              Wrap(
                                spacing: 4,
                                children: [
                                  dePracticante
                                      ? TextButton.icon(
                                          onPressed: () => _handleIniciarContratacionPracticante(solicitud),
                                          icon: Icon(Icons.send_outlined),
                                          label: Text('Iniciar contratación'),
                                        )
                                      : TextButton.icon(
                                          onPressed: () => _handleIniciarCandidato(solicitud),
                                          icon: Icon(Icons.person_add_alt),
                                          label: Text('Iniciar candidato'),
                                        ),
                                ],
                              ),
                          ],
                        ),
                      );
                    },
                  );
                },
              ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _EvaluacionPendienteChip extends StatelessWidget {
  const _EvaluacionPendienteChip({required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return ActionChip(
      avatar: const Icon(Icons.warning_amber_rounded, size: 16, color: Colors.orange),
      label: const Text('Evaluación pendiente'),
      backgroundColor: context.rh.acentoSuave,
      onPressed: onPressed,
    );
  }
}

/// Practicantes de los que el usuario en sesión es jefe directo y que
/// esperan su evaluación -- arriba de sus solicitudes en Pendientes. No
/// se muestra si no tiene ninguno.
class _PracticantesPorEvaluar extends StatelessWidget {
  const _PracticantesPorEvaluar({required this.viewmodel, required this.llave, this.resaltada});

  static final _fecha = DateFormat('dd/MM/yyyy');

  final SeguimientoPracticantesViewmodel viewmodel;

  /// Para llegar a uno desde la pestaña "Practicantes" (y resaltarlo).
  final GlobalKey Function(int practicanteId) llave;
  final GlobalKey? resaltada;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: viewmodel,
      builder: (context, _) {
        final items = viewmodel.misPendientes;
        if (items.isEmpty) return const SizedBox.shrink();
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(color: context.rh.superficie, borderRadius: BorderRadius.circular(20)),
          child: Column(
            crossAxisAlignment: .start,
            spacing: 4,
            children: [
              Text('Practicantes por evaluar', style: TextTheme.of(context).headlineSmall),
              for (final item in items)
                Container(
                  key: llave(item.id),
                  foregroundDecoration: llave(item.id) == resaltada ? bordeResaltado : null,
                  child: esNavegadorMovil
                      ? _itemMovil(context, item)
                      : Padding(
                  padding: const EdgeInsets.symmetric(vertical: 6),
                  child: Row(
                    spacing: 12,
                    children: [
                      CircleAvatar(
                        radius: 14,
                        backgroundColor: Colors.orange.withValues(alpha: 0.2),
                        child: const Icon(Icons.school_outlined, size: 14, color: Colors.orange),
                      ),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: .start,
                          children: [
                            Text(item.nombreCompleto, overflow: .ellipsis),
                            Text(
                              '${item.tipo} · ${item.puesto} · termina el ${_fecha.format(item.fechaTerminacion)}',
                              style: TextStyle(fontSize: 11, color: context.rh.etiqueta),
                              overflow: .ellipsis,
                            ),
                          ],
                        ),
                      ),
                      _EvaluacionPendienteChip(
                        onPressed: () => context.go(Routes.evaluacionPracticanteOfToken(item.evaluacionToken)),
                      ),
                    ],
                  ),
                ),
                ),
            ],
          ),
        );
      },
    );
  }
}

/// Empleados de alta manual de los que el usuario en sesión es jefe directo
/// y que esperan su evaluación -- arriba de sus solicitudes en Pendientes,
/// cada uno como la tarjeta de una solicitud con su candidato adentro (ver
/// [TarjetaEmpleadoManual]). No se muestra si no tiene ninguno.
class _EmpleadosPorEvaluar extends StatelessWidget {
  const _EmpleadosPorEvaluar({
    required this.viewmodel,
    required this.turnoNombre,
    required this.fechaAlta,
    required this.llave,
    this.resaltada,
  });

  static final _fecha = DateFormat('dd/MM/yyyy');

  final ContratosPorVencerViewmodel viewmodel;

  /// Mismo nombre de turno que en las solicitudes.
  final String? Function(int?) turnoNombre;

  /// Mismo formato de fecha que en las solicitudes.
  final DateFormat fechaAlta;

  /// Para llegar a la tarjeta desde "Contratos por vencer".
  final GlobalKey Function(int empleadoId) llave;
  final GlobalKey? resaltada;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: viewmodel,
      builder: (context, _) {
        final items = viewmodel.misPendientes;
        if (items.isEmpty) return const SizedBox.shrink();
        return Column(
          crossAxisAlignment: .stretch,
          spacing: 12,
          children: [
            for (final item in items)
              TarjetaEmpleadoManual(
                key: llave(item.id),
                puesto: item.puesto,
                subtitulo: subtituloEmpleadoManual(item.fechaAlta, turnoNombre(item.turno), fechaAlta),
                estatus: ('Evaluación pendiente', Colors.orange),
                nombre: item.nombreCompleto,
                alLadoDelNombre: _EvaluacionPendienteChip(
                  onPressed: () => context.go(Routes.evaluacionOfToken(item.evaluacionToken)),
                ),
                resaltada: llave(item.id) == resaltada,
                cuerpo: [
                  const StepTimeline(
                    length: 3,
                    currentStep: 1,
                    stepLabels: ['Contrato', 'Evaluación', 'Respuesta'],
                  ),
                  Text(
                    [
                      'Contesta si se renueva su contrato',
                      if (item.fechaTerminacion != null) 'vence el ${_fecha.format(item.fechaTerminacion!)}',
                    ].join(' · '),
                    style: TextStyle(fontSize: 11, color: context.rh.etiqueta),
                  ),
                ],
              ),
          ],
        );
      },
    );
  }
}

/// Navegador de celular: el chip "Evaluación pendiente" va abajo del
/// nombre (a un lado le dejaba ~60 px al nombre).
Widget _itemMovil(BuildContext context, PracticantePorEvaluarItem item) {
  return Padding(
    padding: const EdgeInsets.symmetric(vertical: 6),
    child: Column(
      crossAxisAlignment: .start,
      spacing: 6,
      children: [
        Row(
          spacing: 12,
          crossAxisAlignment: .start,
          children: [
            CircleAvatar(
              radius: 14,
              backgroundColor: Colors.orange.withValues(alpha: 0.2),
              child: const Icon(Icons.school_outlined, size: 14, color: Colors.orange),
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: .start,
                children: [
                  Text(item.nombreCompleto),
                  Text(
                    '${item.tipo} · ${item.puesto} · termina el ${_PracticantesPorEvaluar._fecha.format(item.fechaTerminacion)}',
                    style: TextStyle(fontSize: 11, color: context.rh.etiqueta),
                  ),
                ],
              ),
            ),
          ],
        ),
        Align(
          alignment: Alignment.centerRight,
          child: _EvaluacionPendienteChip(
            onPressed: () => context.go(Routes.evaluacionPracticanteOfToken(item.evaluacionToken)),
          ),
        ),
      ],
    ),
  );
}

enum _Tab {
  pendientes('Pendientes'),
  altasImss('Altas IMSS'),
  practicantes('Practicantes'),
  // Empleados de alta manual con contrato que vence (los de una vacante
  // ya se ven en "Altas IMSS").
  contratos('Contratos por vencer'),
  // Solicitudes que ya no tienen nada en proceso (ver SolicitudVacante.enHistorial).
  historial('Historial'),
  // Faltas injustificadas en 30 días (solo RH).
  faltas('Faltas');

  const _Tab(this.label);

  final String label;
}

class _CandidatoRow extends StatelessWidget {
  const _CandidatoRow({
    required this.candidato,
    required this.onRevisar,
    required this.onReenviar,
    required this.onCancelar,
    required this.altasImssViewmodel,
    required this.mostrarAccionesRH,
    required this.onFormatoBaja,
  });

  final Candidato candidato;
  final VoidCallback onRevisar;
  final VoidCallback onReenviar;
  final VoidCallback onCancelar;
  final AltasImssViewmodel altasImssViewmodel;

  /// "Revisar" y las acciones de Fase 2 son trabajo de RH -- Dirección solo
  /// ve el progreso.
  final bool mostrarAccionesRH;

  /// Abre Revisar en la tarjeta del formato de baja.
  final VoidCallback onFormatoBaja;

  bool get _fueraDeFlujo =>
      candidato.estado == CandidatoEstado.expirado || candidato.estado == CandidatoEstado.cancelado;

  Color _color() {
    return switch (candidato.estado) {
      CandidatoEstado.iniciado => Colors.amber,
      CandidatoEstado.completado => Colors.green,
      CandidatoEstado.expirado => Colors.grey,
      CandidatoEstado.cancelado => errorColor,
      CandidatoEstado.contratado => Colors.blue,
    };
  }

  String _label() {
    if (!_fueraDeFlujo) {
      return switch (candidato.stage) {
        CandidatoStage.pendiente => 'Pendiente',
        CandidatoStage.aceptada => 'Aprobado',
        CandidatoStage.iniciado => 'Invitación enviada',
        CandidatoStage.completado => 'Formulario completado',
        CandidatoStage.contratoSolicitado => 'Contrato solicitado',
        CandidatoStage.contratado => 'Contratado',
      };
    }
    return switch (candidato.estado) {
      CandidatoEstado.expirado => 'Expirado',
      CandidatoEstado.cancelado => 'Cancelado',
      CandidatoEstado.iniciado || CandidatoEstado.completado || CandidatoEstado.contratado => '',
    };
  }

  /// Fase 2 (alta IMSS, contrato definitivo) del candidato ya contratado.
  Widget _fase2Panel() {
    // Ya no labora: su seguimiento ya no viene en la lista de Altas IMSS
    // (solo trae activos), así que se avisa aquí en lugar de dejarlo vacío.
    final avisoBaja = candidato.avisoBaja;
    if (avisoBaja != null) {
      // Un servidor sin las abogadas en el flujo solo manda si está pendiente.
      final formatoBaja = FormatoBajaEstado.deValor(candidato.formatoBajaEstado) ??
          (candidato.formatoBajaPendiente ? FormatoBajaEstado.pendiente : null);
      return Fase2PasosSinLaborar(
        aviso: avisoBaja,
        fase2Stage: candidato.fase2Stage,
        fase2TotalSteps: candidato.fase2TotalSteps,
        noRenovado: candidato.noRenovado,
        formatoBaja: formatoBaja,
        motivo: candidato.motivoNoRenovacion,
        accion: switch (formatoBaja) {
          FormatoBajaEstado.finiquitoRecibido when candidato.finiquitoUrl != null =>
            VerFiniquitoBoton(url: candidato.finiquitoUrl!),
          FormatoBajaEstado.conContadores when candidato.formatoBajaLlenoUrl != null =>
            VerFormatoLlenoBoton(url: candidato.formatoBajaLlenoUrl!),
          final estado? when mostrarAccionesRH => FormatoBajaBoton(estado: estado, onPressed: onFormatoBaja),
          _ => null,
        },
      );
    }
    return ListenableBuilder(
      listenable: Listenable.merge([altasImssViewmodel, altasImssViewmodel.load]),
      builder: (context, _) {
        AltaImssItem? item;
        for (final i in altasImssViewmodel.items ?? const <AltaImssItem>[]) {
          if (i.id == candidato.empleado) {
            item = i;
            break;
          }
        }
        if (item == null) return const SizedBox.shrink();
        return Fase2ProgressPanel(
          item: item,
          viewmodel: altasImssViewmodel,
          mostrarAcciones: mostrarAccionesRH,
          onFormatoBaja: onFormatoBaja,
        );
      },
    );
  }

  /// Navegador de celular: en una fila el nombre (con su etiqueta si
  /// salió del flujo); abajo la barra de pasos con su etiqueta, y los
  /// botones abajo a la derecha (en una sola fila no cabían).
  Widget _buildMovil(BuildContext context) {
    final color = _color();
    final puedeRevisar = mostrarAccionesRH &&
        (candidato.estado == CandidatoEstado.completado || candidato.estado == CandidatoEstado.contratado);
    final sinCompletar = mostrarAccionesRH &&
        (candidato.estado == CandidatoEstado.iniciado || candidato.estado == CandidatoEstado.expirado);
    final acciones = [
      if (candidato.evaluacionTokenJefe != null)
        _EvaluacionPendienteChip(
          onPressed: () => context.go(Routes.evaluacionOfToken(candidato.evaluacionTokenJefe!)),
        ),
      if (sinCompletar) ...[
        TextButton.icon(
          onPressed: onReenviar,
          icon: const Icon(Icons.forward_to_inbox_outlined, size: 16),
          label: const Text('Reenviar link'),
        ),
        TextButton.icon(
          onPressed: onCancelar,
          style: TextButton.styleFrom(foregroundColor: errorColor),
          icon: const Icon(Icons.person_off_outlined, size: 16),
          label: const Text('Cancelar'),
        ),
      ] else if (puedeRevisar)
        TextButton.icon(
          onPressed: onRevisar,
          icon: const Icon(Icons.visibility_outlined, size: 16),
          label: const Text('Revisar'),
        ),
    ];
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10),
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: context.rh.superficie, width: 1)),
      ),
      child: Column(
        crossAxisAlignment: .start,
        spacing: 4,
        children: [
          Row(
            spacing: 12,
            children: [
              CircleAvatar(
                radius: 14,
                backgroundColor: color.withValues(alpha: 0.2),
                child: Icon(Icons.person, size: 14, color: color),
              ),
              Expanded(child: Text(candidato.nombre)),
              if (_fueraDeFlujo)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(_label(), style: TextStyle(color: color, fontSize: 12, fontWeight: .w600)),
                ),
            ],
          ),
          if (!_fueraDeFlujo)
            Padding(
              padding: const EdgeInsets.only(left: 40),
              child: Column(
                crossAxisAlignment: .start,
                spacing: 4,
                children: [
                  StepTimeline(
                    length: CandidatoStage.values.length,
                    currentStep: candidato.stage.index,
                    stepLabels: const [
                      'Pendiente',
                      'Aprobado',
                      'Invitación enviada',
                      'Formulario completado',
                      'Contrato solicitado',
                      'Contratado',
                    ],
                  ),
                  Text(_label(), style: TextStyle(fontSize: 11, color: context.rh.etiqueta)),
                ],
              ),
            ),
          if (candidato.estado == CandidatoEstado.contratado && candidato.empleado != null)
            Padding(
              padding: const EdgeInsets.only(left: 40),
              child: _fase2Panel(),
            ),
          if (acciones.isNotEmpty)
            Align(
              alignment: Alignment.centerRight,
              child: Wrap(
                alignment: .end,
                crossAxisAlignment: .center,
                spacing: 4,
                runSpacing: 4,
                children: acciones,
              ),
            ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (esNavegadorMovil) return _buildMovil(context);
    final color = _color();
    final puedeRevisar = mostrarAccionesRH &&
        (candidato.estado == CandidatoEstado.completado || candidato.estado == CandidatoEstado.contratado);
    // Todavía no completa su formulario (link vigente o ya vencido).
    final sinCompletar = mostrarAccionesRH &&
        (candidato.estado == CandidatoEstado.iniciado || candidato.estado == CandidatoEstado.expirado);
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10),
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: context.rh.superficie, width: 1)),
      ),
      child: Column(
        crossAxisAlignment: .start,
        spacing: 4,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 14,
                backgroundColor: color.withValues(alpha: 0.2),
                child: Icon(Icons.person, size: 14, color: color),
              ),
              const SizedBox(width: 12),
              Expanded(child: Text(candidato.nombre, overflow: .ellipsis)),
              // Solo viene para el jefe directo del empleado (el backend no
              // lo manda a nadie más) -- es quien contesta la evaluación.
              if (candidato.evaluacionTokenJefe != null) _EvaluacionPendienteChip(
                onPressed: () => context.go(Routes.evaluacionOfToken(candidato.evaluacionTokenJefe!)),
              ),
              if (_fueraDeFlujo)
                Container(
                  margin: const EdgeInsets.symmetric(horizontal: 8),
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(_label(), style: TextStyle(color: color, fontSize: 12, fontWeight: .w600)),
                ),
              if (sinCompletar) ...[
                TextButton.icon(
                  onPressed: onReenviar,
                  icon: const Icon(Icons.forward_to_inbox_outlined, size: 16),
                  label: const Text('Reenviar link'),
                ),
                TextButton.icon(
                  onPressed: onCancelar,
                  style: TextButton.styleFrom(foregroundColor: errorColor),
                  icon: const Icon(Icons.person_off_outlined, size: 16),
                  label: const Text('Cancelar'),
                ),
              ] else if (puedeRevisar)
                TextButton.icon(
                  onPressed: onRevisar,
                  icon: const Icon(Icons.visibility_outlined, size: 16),
                  label: const Text('Revisar'),
                )
              else
                const SizedBox(width: 8),
            ],
          ),
          // Candidatos expirados/cancelados salieron del flujo normal --
          // solo se muestra su etiqueta arriba, sin barra de pasos.
          if (!_fueraDeFlujo)
            Padding(
              padding: const EdgeInsets.only(left: 40),
              child: Row(
                spacing: 8,
                children: [
                  StepTimeline(
                    length: CandidatoStage.values.length,
                    currentStep: candidato.stage.index,
                    stepLabels: const [
                      'Pendiente',
                      'Aprobado',
                      'Invitación enviada',
                      'Formulario completado',
                      'Contrato solicitado',
                      'Contratado',
                    ],
                  ),
                  Text(_label(), style: TextStyle(fontSize: 11, color: context.rh.etiqueta)),
                ],
              ),
            ),
          // Fase 2: seguimiento posterior a la contratación (alta IMSS,
          // contrato definitivo) -- continúa el mismo progreso, para el
          // candidato ya convertido en Empleado.
          if (candidato.estado == CandidatoEstado.contratado && candidato.empleado != null)
            Padding(
              padding: const EdgeInsets.only(left: 40),
              child: _fase2Panel(),
            ),
        ],
      ),
    );
  }
}
