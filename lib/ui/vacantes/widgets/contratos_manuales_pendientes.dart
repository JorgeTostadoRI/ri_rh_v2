import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:ri_rh_v2/data/repositories/empleados/empleados_repository.dart';
import 'package:ri_rh_v2/routing/routes.dart';
import 'package:ri_rh_v2/ui/core/themes/app_theme_provider.dart';
import 'package:ri_rh_v2/ui/core/ui/snack_bar.dart';
import 'package:ri_rh_v2/ui/core/ui/step_timeline.dart';
import 'package:ri_rh_v2/ui/vacantes/viewmodels/contratos_por_vencer_viewmodel.dart';
import 'package:ri_rh_v2/ui/vacantes/widgets/fase2_progress_panel.dart';
import 'package:ri_rh_v2/utils/plataforma.dart';

/// Tarjeta en Pendientes de un empleado de alta manual: se dibuja igual que
/// una solicitud de vacante con su candidato adentro (no tiene ni solicitud
/// ni candidato). Arriba el puesto, su fecha de alta y su turno donde la
/// solicitud lleva los suyos; abajo el empleado como el renglón de un
/// candidato. `resaltada`: se acaba de llegar a ella desde "Contratos por
/// vencer".
class TarjetaEmpleadoManual extends StatelessWidget {
  const TarjetaEmpleadoManual({
    super.key,
    required this.puesto,
    required this.subtitulo,
    required this.estatus,
    required this.nombre,
    this.alLadoDelNombre,
    required this.cuerpo,
    this.resaltada = false,
  });

  final String puesto;
  final String subtitulo;

  /// Texto y color del chip de la derecha (como el estatus de una solicitud).
  final (String, Color) estatus;
  final String nombre;

  /// Junto al nombre (en celular, abajo de todo, como en los candidatos).
  final Widget? alLadoDelNombre;

  /// Pasos, textos y botones, debajo del nombre.
  final List<Widget> cuerpo;
  final bool resaltada;

  @override
  Widget build(BuildContext context) {
    final (etiqueta, color) = estatus;
    final chip = Chip(
      label: Text(etiqueta),
      backgroundColor: color.withValues(alpha: 0.15),
      labelStyle: TextStyle(color: color),
    );
    final titulo = puesto.isEmpty ? 'Puesto' : puesto;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(color: context.rh.superficie, borderRadius: BorderRadius.circular(20)),
      foregroundDecoration: resaltada ? bordeResaltado : null,
      child: Column(
        crossAxisAlignment: .start,
        spacing: 4,
        children: [
          // Mismo encabezado que el de una solicitud de vacante.
          if (esNavegadorMovil)
            Row(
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
                      Text(titulo, style: TextTheme.of(context).titleLarge),
                      if (subtitulo.isNotEmpty) Text(subtitulo),
                      chip,
                    ],
                  ),
                ),
              ],
            )
          else
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: Icon(LucideIcons.userPlus, color: primaryColor),
              title: Text(titulo, style: TextTheme.of(context).headlineSmall),
              subtitle: subtitulo.isEmpty ? null : Text(subtitulo),
              trailing: chip,
            ),
          // Y el empleado como el renglón de un candidato.
          Container(
            margin: const EdgeInsets.only(top: 4),
            decoration: BoxDecoration(
              color: context.rh.fondo.withValues(alpha: 0.4),
              borderRadius: BorderRadius.circular(16),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            child: Column(
              crossAxisAlignment: .start,
              spacing: 6,
              children: [
                Row(
                  children: [
                    CircleAvatar(
                      radius: 14,
                      backgroundColor: Colors.blue.withValues(alpha: 0.2),
                      child: const Icon(Icons.person, size: 14, color: Colors.blue),
                    ),
                    const SizedBox(width: 12),
                    Expanded(child: Text(nombre, overflow: esNavegadorMovil ? null : .ellipsis)),
                    if (!esNavegadorMovil) ?alLadoDelNombre,
                  ],
                ),
                Padding(
                  padding: const EdgeInsets.only(left: 40),
                  child: Column(crossAxisAlignment: .start, spacing: 4, children: cuerpo),
                ),
                if (esNavegadorMovil && alLadoDelNombre != null)
                  Align(alignment: Alignment.centerRight, child: alLadoDelNombre),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Borde de una tarjeta de Reclutamiento a la que se acaba de llegar desde
/// otra pestaña (encima, para no mover nada de lugar).
final bordeResaltado = BoxDecoration(
  border: Border.all(color: primaryColor, width: 2),
  borderRadius: BorderRadius.circular(20),
);

/// Encabezado de la tarjeta: fecha de alta y turno, con el mismo formato
/// que la fecha y el turno de una solicitud.
String subtituloEmpleadoManual(DateTime? fechaAlta, String? turno, DateFormat formato) => [
  if (fechaAlta != null) formato.format(fechaAlta),
  if (turno != null) 'Turno: $turno',
].join(' · ');

/// Pendientes de RH: los empleados de alta manual cuyo jefe ya contestó la
/// evaluación y en los que a RH le toca algo -- si continúa, capturar sus
/// datos del contrato y subir el contrato firmado (sale al subirlo); si no
/// se renueva, el formato de baja hasta el finiquito (sale al quedar
/// finiquitado). Mientras se espera al jefe solo se ven en "Contratos por
/// vencer".
class ContratosManualesPendientes extends StatefulWidget {
  const ContratosManualesPendientes({
    super.key,
    required this.viewmodel,
    required this.turnoNombre,
    required this.fechaAlta,
    required this.llave,
    this.resaltada,
  });

  final ContratosPorVencerViewmodel viewmodel;

  /// Mismo nombre de turno que en las solicitudes.
  final String? Function(int?) turnoNombre;

  /// Mismo formato de fecha que en las solicitudes.
  final DateFormat fechaAlta;

  /// La llave de la tarjeta de cada empleado, para llegar a ella desde
  /// "Contratos por vencer".
  final GlobalKey Function(int empleadoId) llave;

  /// La tarjeta a la que se acaba de llegar desde "Contratos por vencer".
  final GlobalKey? resaltada;

  /// Si el empleado tiene tarjeta de RH en Pendientes.
  static bool tieneTarjeta(ContratoPorVencerItem item) =>
      item.etapa == EtapaContratoPorVencer.renovar || item.etapa == EtapaContratoPorVencer.noRenovar;

  @override
  State<ContratosManualesPendientes> createState() => _ContratosManualesPendientesState();
}

class _ContratosManualesPendientesState extends State<ContratosManualesPendientes> {
  static final _fecha = DateFormat('dd/MM/yyyy');

  @override
  void initState() {
    super.initState();
    widget.viewmodel.subirContratoFirmado.addListener(_onSubirContratoFirmado);
  }

  @override
  void dispose() {
    widget.viewmodel.subirContratoFirmado.removeListener(_onSubirContratoFirmado);
    super.dispose();
  }

  void _onSubirContratoFirmado() {
    final subir = widget.viewmodel.subirContratoFirmado;
    if (subir.completed) {
      subir.clearResult();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Contrato firmado archivado en el expediente')),
      );
    } else if (subir.error) {
      final error = subir.result;
      subir.clearResult();
      ScaffoldMessenger.of(context).showSnackBar(errorSnackBar(context, 'No se pudo subir el contrato', error: error));
    }
  }

  Future<void> _abrirDatosContrato(ContratoPorVencerItem item) async {
    await context.push(Routes.datosContratoOfEmpleado(item.id));
    // Al regresar puede haber cambiado (por ejemplo, ya se envió la solicitud).
    if (mounted) widget.viewmodel.load.execute();
  }

  Future<void> _abrirFormatoBaja(ContratoPorVencerItem item) async {
    await context.push(Routes.formatoBajaOfEmpleado(item.id));
    if (mounted) widget.viewmodel.load.execute();
  }

  Future<void> _subirContratoFirmado(ContratoPorVencerItem item) async {
    final result = await FilePicker.pickFiles(type: FileType.custom, withData: true, allowedExtensions: ['pdf']);
    if (result == null || result.files.isEmpty) return;
    final archivo = result.files.first;
    if (!mounted) return;

    final confirmado = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        insetPadding: esNavegadorMovil ? const EdgeInsets.symmetric(horizontal: 16, vertical: 24) : null,
        title: const Text('Subir contrato firmado'),
        content: Text(
          '¿Archivar "${archivo.name}" como el contrato nuevo firmado de ${item.nombreCompleto}? '
          'Con esto queda como indeterminado y sale de Pendientes.',
        ),
        actions: [
          TextButton(onPressed: () => Navigator.of(context).pop(false), child: const Text('Cancelar')),
          ElevatedButton(onPressed: () => Navigator.of(context).pop(true), child: const Text('Subir')),
        ],
      ),
    );
    if (confirmado == true) {
      widget.viewmodel.subirContratoFirmado.execute((empleadoId: item.id, archivo: archivo));
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge([widget.viewmodel, widget.viewmodel.subirContratoFirmado]),
      builder: (context, _) {
        final items = (widget.viewmodel.items ?? const <ContratoPorVencerItem>[])
            .where(ContratosManualesPendientes.tieneTarjeta)
            .toList();
        if (items.isEmpty) return const SizedBox.shrink();
        return Column(
          crossAxisAlignment: .stretch,
          spacing: 12,
          children: [
            for (final item in items)
              TarjetaEmpleadoManual(
                key: widget.llave(item.id),
                puesto: item.puesto,
                subtitulo: subtituloEmpleadoManual(item.fechaAlta, widget.turnoNombre(item.turno), widget.fechaAlta),
                estatus: item.etapa == EtapaContratoPorVencer.renovar
                    ? ('Renovar contrato', Colors.green)
                    : ('No renovar', errorColor),
                nombre: item.nombreCompleto,
                cuerpo: item.etapa == EtapaContratoPorVencer.renovar ? _renovar(item) : _noRenovar(item),
                resaltada: widget.llave(item.id) == widget.resaltada,
              ),
          ],
        );
      },
    );
  }

  TextStyle get _chico => TextStyle(fontSize: 11, color: context.rh.etiqueta);

  String _respondida(ContratoPorVencerItem item) =>
      item.evaluacionRespondidaEn == null ? '' : ' el ${_fecha.format(item.evaluacionRespondidaEn!)}';

  /// Continúa: capturar sus datos del contrato (se piden a las abogadas) y
  /// subir el contrato nuevo ya firmado.
  List<Widget> _renovar(ContratoPorVencerItem item) {
    final solicitado = item.contratoSolicitadoEn;
    return [
      StepTimeline(
        length: 4,
        currentStep: solicitado == null ? 1 : 2,
        stepLabels: const ['Contrato', 'Evaluación', 'Contrato solicitado', 'Contrato firmado'],
        color: Colors.blue,
      ),
      Text(
        solicitado == null
            ? 'El jefe contestó${_respondida(item)} que continúa laborando · '
                  'faltan sus datos del contrato para pedirlo a las abogadas'
            : 'Contrato solicitado a las abogadas el ${_fecha.format(solicitado)} · '
                  'súbelo cuando regrese firmado',
        style: _chico,
      ),
      Wrap(
        spacing: 4,
        children: solicitado == null
            ? [
                TextButton.icon(
                  onPressed: () => _abrirDatosContrato(item),
                  icon: const Icon(Icons.edit_note_outlined, size: 16),
                  label: const Text('Datos del contrato'),
                ),
              ]
            : [
                TextButton.icon(
                  onPressed: () => _abrirDatosContrato(item),
                  icon: const Icon(Icons.visibility_outlined, size: 16),
                  label: const Text('Ver datos'),
                ),
                TextButton.icon(
                  onPressed: widget.viewmodel.subirContratoFirmado.running ? null : () => _subirContratoFirmado(item),
                  icon: const Icon(Icons.upload_file, size: 16),
                  label: const Text('Subir contrato firmado'),
                ),
              ],
      ),
    ];
  }

  /// No se renueva: el formato de baja a las abogadas, el finiquito de los
  /// contadores -- los mismos pasos que un candidato contratado.
  List<Widget> _noRenovar(ContratoPorVencerItem item) {
    final formato = item.formatoBaja ?? FormatoBajaEstado.pendiente;
    final paso = switch (formato) {
      FormatoBajaEstado.pendiente => 1,
      FormatoBajaEstado.conAbogadas => 2,
      FormatoBajaEstado.conContadores => 3,
      FormatoBajaEstado.finiquitoRecibido => 4,
    };
    final textoFormato = switch (formato) {
      FormatoBajaEstado.pendiente => 'Falta llenar el formato de baja para avisar a las abogadas',
      FormatoBajaEstado.conAbogadas => 'Esperando que las abogadas suban el formato lleno',
      FormatoBajaEstado.conContadores => 'Esperando que los contadores suban el finiquito',
      FormatoBajaEstado.finiquitoRecibido => 'Finiquito recibido y enviado a las abogadas',
    };
    final accion = switch (formato) {
      FormatoBajaEstado.finiquitoRecibido when item.finiquitoUrl != null => VerFiniquitoBoton(url: item.finiquitoUrl!),
      FormatoBajaEstado.conContadores when item.formatoBajaLlenoUrl != null =>
        VerFormatoLlenoBoton(url: item.formatoBajaLlenoUrl!),
      _ => FormatoBajaBoton(estado: formato, onPressed: () => _abrirFormatoBaja(item)),
    };
    final aviso = item.enProcesoFiniquito
        ? 'No se renovó · Proceso de finiquito'
        : 'No se renueva · vence el ${_fecha.format(item.fechaTerminacion)}';
    final motivo = item.evaluacionMotivo.isEmpty
        ? null
        : Text('El jefe decidió no renovar${_respondida(item)}: ${item.evaluacionMotivo}', style: _chico);
    final pasos = StepTimeline(
      length: 5,
      currentStep: paso,
      stepLabels: const ['Contrato', 'Evaluación', 'Formato de baja enviado', 'Finiquito solicitado', 'Finiquito recibido'],
      color: Colors.blue,
    );

    if (esNavegadorMovil) {
      // En celular el aviso completo no cabe junto a los pasos.
      final [chip, estatus] = aviso.split(' · ');
      return [
        pasos,
        ChipSinLaborar(chip),
        Text(estatus, style: _chico),
        Text(textoFormato, style: _chico),
        ?motivo,
        accion,
      ];
    }
    return [
      Wrap(
        spacing: 8,
        runSpacing: 4,
        crossAxisAlignment: .center,
        children: [pasos, ChipSinLaborar(aviso), Text(textoFormato, style: _chico), ?motivo, accion],
      ),
    ];
  }
}
