import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:ri_rh_v2/data/repositories/empleados/empleados_repository.dart';
import 'package:ri_rh_v2/routing/routes.dart';
import 'package:ri_rh_v2/ui/core/themes/app_theme_provider.dart';
import 'package:ri_rh_v2/ui/core/ui/snack_bar.dart';
import 'package:ri_rh_v2/ui/vacantes/viewmodels/contratos_por_vencer_viewmodel.dart';
import 'package:ri_rh_v2/ui/vacantes/widgets/fase2_progress_panel.dart';
import 'package:ri_rh_v2/utils/plataforma.dart';

/// Pestaña "Contratos por vencer" de Reclutamiento: los empleados dados de
/// alta con "Nuevo empleado" que tienen capturado un contrato que vence, si
/// su jefe ya contestó la evaluación y qué contestó. Si continúa, aquí RH
/// captura sus datos del contrato (para pedirlo a las abogadas) y sube el
/// contrato firmado. Mismo diseño que la pestaña "Practicantes". Los que
/// vienen de una vacante se siguen viendo en "Altas IMSS".
class ContratosPorVencerSection extends StatefulWidget {
  const ContratosPorVencerSection({super.key, required this.viewmodel});

  final ContratosPorVencerViewmodel viewmodel;

  @override
  State<ContratosPorVencerSection> createState() => _ContratosPorVencerSectionState();
}

class _ContratosPorVencerSectionState extends State<ContratosPorVencerSection> {
  @override
  void initState() {
    super.initState();
    // Datos frescos cada vez que se abre la pestaña.
    widget.viewmodel.load.execute();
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
          'Con esto queda como indeterminado y sale de esta lista.',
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
      listenable: Listenable.merge([
        widget.viewmodel,
        widget.viewmodel.load,
        widget.viewmodel.subirContratoFirmado,
      ]),
      builder: (context, _) {
        if (widget.viewmodel.load.running && widget.viewmodel.items == null) {
          return const Center(child: CircularProgressIndicator());
        }
        if (widget.viewmodel.load.error && widget.viewmodel.items == null) {
          return Column(
            crossAxisAlignment: .start,
            spacing: 16,
            children: [
              const Text('No se pudo cargar la lista'),
              ElevatedButton.icon(
                onPressed: () => widget.viewmodel.load.execute(),
                icon: const Icon(Icons.refresh),
                label: const Text('Reintentar'),
              ),
            ],
          );
        }

        final items = widget.viewmodel.items ?? const <ContratoPorVencerItem>[];
        if (items.isEmpty) {
          return const Padding(
            padding: EdgeInsets.symmetric(vertical: 40),
            child: Text(
              'No hay empleados de alta manual con contrato por vencer. '
              'Aparecen cuando se captura su tipo de contrato y fecha de terminación en el expediente.',
            ),
          );
        }

        return Column(
          children: [
            for (final item in items)
              _ContratoRow(
                item: item,
                onDatosContrato: () => _abrirDatosContrato(item),
                onFormatoBaja: () => _abrirFormatoBaja(item),
                onSubirContratoFirmado: () => _subirContratoFirmado(item),
                subiendo: widget.viewmodel.subirContratoFirmado.running,
              ),
          ],
        );
      },
    );
  }
}

class _ContratoRow extends StatelessWidget {
  const _ContratoRow({
    required this.item,
    required this.onDatosContrato,
    required this.onFormatoBaja,
    required this.onSubirContratoFirmado,
    required this.subiendo,
  });

  static final _fecha = DateFormat('dd/MM/yyyy');

  final ContratoPorVencerItem item;
  final VoidCallback onDatosContrato;
  final VoidCallback onFormatoBaja;
  final VoidCallback onSubirContratoFirmado;
  final bool subiendo;

  @override
  Widget build(BuildContext context) {
    final (etiqueta, color, fondo) = switch (item.etapa) {
      EtapaContratoPorVencer.enCurso => ('En curso', context.rh.etiqueta, context.rh.relleno),
      EtapaContratoPorVencer.evaluacionPendiente => (
        'Evaluación pendiente',
        context.rh.avisoTexto,
        context.rh.avisoFondo,
      ),
      EtapaContratoPorVencer.renovar => ('Renovar contrato', context.rh.exitoTexto, context.rh.exitoFondo),
      EtapaContratoPorVencer.noRenovar => ('No renovar', context.rh.falloTexto, context.rh.falloFondo),
    };

    final respondida = item.evaluacionRespondidaEn == null ? '' : ' el ${_fecha.format(item.evaluacionRespondidaEn!)}';
    final detalle = switch (item.etapa) {
      EtapaContratoPorVencer.enCurso => null,
      EtapaContratoPorVencer.evaluacionPendiente => item.jefe.isEmpty
          ? 'Sin jefe directo: asígnale uno para que le llegue la evaluación'
          : item.evaluacionNotificadaEn != null
          ? 'Se le avisó a su jefe el ${_fecha.format(item.evaluacionNotificadaEn!)}'
          : 'El aviso a su jefe sale en el siguiente envío diario',
      EtapaContratoPorVencer.renovar => item.contratoSolicitadoEn == null
          ? 'El jefe contestó$respondida que continúa laborando. Faltan sus datos del contrato para pedirlo a las abogadas.'
          : 'Solicitud de contrato enviada a las abogadas el ${_fecha.format(item.contratoSolicitadoEn!)}. '
                'Cuando regrese firmado, súbelo aquí.',
      EtapaContratoPorVencer.noRenovar => [
        'El jefe contestó$respondida que no se renueva. Motivo: ${item.evaluacionMotivo}',
        switch (item.formatoBaja) {
          FormatoBajaEstado.pendiente || null => 'Falta llenar el formato de baja para avisar a las abogadas',
          FormatoBajaEstado.conAbogadas => 'Esperando que las abogadas suban el formato lleno',
          FormatoBajaEstado.conContadores => 'Esperando que los contadores suban el finiquito',
          FormatoBajaEstado.finiquitoRecibido => 'Finiquito recibido y enviado a las abogadas',
        },
        if (!item.enProcesoFiniquito) 'Pasa a proceso de finiquito el día que vence su contrato',
      ].join('. '),
    };

    final secundario = TextStyle(fontSize: 12, color: context.rh.etiqueta);

    final columnas = <Expanded>[
      Expanded(
        flex: 3,
        child: Column(
          crossAxisAlignment: .start,
          spacing: 2,
          children: [
            Text(item.nombreCompleto, overflow: esNavegadorMovil ? null : .ellipsis),
            Text(
              [item.tipoContrato?.etiqueta, item.puesto].where((t) => t != null && t.isNotEmpty).join(' · '),
              style: secundario,
              overflow: esNavegadorMovil ? null : .ellipsis,
            ),
          ],
        ),
      ),
      Expanded(
        flex: 2,
        child: Column(
          crossAxisAlignment: .start,
          spacing: 2,
          children: [
            Text('Vence el ${_fecha.format(item.fechaTerminacion)}'),
            Text(item.jefe.isEmpty ? 'Sin jefe directo' : 'Jefe: ${item.jefe}', style: secundario),
          ],
        ),
      ),
      Expanded(
        flex: 4,
        child: Column(
          crossAxisAlignment: .start,
          spacing: 4,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
              decoration: BoxDecoration(color: fondo, borderRadius: BorderRadius.circular(12)),
              child: Text(etiqueta, style: TextStyle(fontSize: 12, color: color, fontWeight: FontWeight.w600)),
            ),
            if (item.etapa == EtapaContratoPorVencer.noRenovar && item.enProcesoFiniquito)
              const ChipSinLaborar('Proceso de finiquito'),
            if (detalle != null) Text(detalle, style: secundario),
            if (item.etapa == EtapaContratoPorVencer.noRenovar)
              switch (item.formatoBaja) {
                FormatoBajaEstado.finiquitoRecibido when item.finiquitoUrl != null =>
                  VerFiniquitoBoton(url: item.finiquitoUrl!),
                FormatoBajaEstado.conContadores when item.formatoBajaLlenoUrl != null =>
                  VerFormatoLlenoBoton(url: item.formatoBajaLlenoUrl!),
                final estado => FormatoBajaBoton(estado: estado ?? FormatoBajaEstado.pendiente, onPressed: onFormatoBaja),
              },
            if (item.etapa == EtapaContratoPorVencer.renovar)
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: item.contratoSolicitadoEn == null
                    ? [
                        ElevatedButton.icon(
                          onPressed: onDatosContrato,
                          icon: const Icon(Icons.edit_note, size: 18),
                          label: const Text('Datos del contrato'),
                        ),
                      ]
                    : [
                        OutlinedButton.icon(
                          onPressed: onDatosContrato,
                          icon: const Icon(Icons.visibility_outlined, size: 18),
                          label: const Text('Ver datos'),
                        ),
                        ElevatedButton.icon(
                          onPressed: subiendo ? null : onSubirContratoFirmado,
                          icon: const Icon(Icons.upload_file, size: 18),
                          label: const Text('Subir contrato firmado'),
                        ),
                      ],
              ),
          ],
        ),
      ),
    ];

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12),
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: context.rh.superficie, width: 1)),
      ),
      // Navegador de celular: los 3 bloques uno debajo de otro, igual que en
      // la pestaña "Practicantes".
      child: esNavegadorMovil
          ? Column(
              crossAxisAlignment: .stretch,
              spacing: 8,
              children: [for (final Expanded(:child) in columnas) child],
            )
          : Row(
              spacing: 16,
              crossAxisAlignment: .start,
              children: columnas,
            ),
    );
  }
}
