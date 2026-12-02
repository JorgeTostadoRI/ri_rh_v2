import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:ri_rh_v2/data/repositories/empleados/empleados_repository.dart';
import 'package:ri_rh_v2/ui/core/themes/app_theme_provider.dart';
import 'package:ri_rh_v2/ui/vacantes/viewmodels/contratos_por_vencer_viewmodel.dart';
import 'package:ri_rh_v2/utils/plataforma.dart';

/// Pestaña "Contratos por vencer" de Reclutamiento: solo de consulta -- los
/// empleados dados de alta con "Nuevo empleado" que tienen capturado un
/// contrato que vence, si su jefe ya contestó la evaluación y qué contestó.
/// Mismo diseño que la pestaña "Practicantes". Los que vienen de una
/// vacante se siguen viendo en "Altas IMSS".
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
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge([widget.viewmodel, widget.viewmodel.load]),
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
          children: [for (final item in items) _ContratoRow(item: item)],
        );
      },
    );
  }
}

class _ContratoRow extends StatelessWidget {
  const _ContratoRow({required this.item});

  static final _fecha = DateFormat('dd/MM/yyyy');

  final ContratoPorVencerItem item;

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
      EtapaContratoPorVencer.renovar => 'El jefe contestó$respondida que continúa laborando',
      EtapaContratoPorVencer.noRenovar =>
        'El jefe contestó$respondida -- pasa a proceso de finiquito el día que vence su contrato. '
            'Motivo: ${item.evaluacionMotivo}',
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
            if (detalle != null) Text(detalle, style: secundario),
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
