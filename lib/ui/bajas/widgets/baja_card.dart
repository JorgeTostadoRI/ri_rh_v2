import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:ri_rh_v2/domain/models/bajas/baja.dart';
import 'package:ri_rh_v2/domain/models/empleados/empleado.dart';
import 'package:ri_rh_v2/domain/models/practicante/practicante.dart';
import 'package:ri_rh_v2/ui/core/themes/app_theme_provider.dart';
import 'package:ri_rh_v2/ui/core/ui/step_timeline.dart';
import 'package:ri_rh_v2/ui/empleados/widgets/empleado_status_chip.dart';
import 'package:ri_rh_v2/ui/practicantes/widgets/practicante_status_chip.dart';
import 'package:ri_rh_v2/utils/plataforma.dart';
import 'package:url_launcher/url_launcher.dart';

/// Una persona en la sección Bajas: estatus, motivo, pasos del proceso,
/// documentos (subidos en verde, faltantes en rojo) y los botones de lo que
/// sigue. Los botones los arma la pantalla ([acciones]).
class BajaCard extends StatelessWidget {
  const BajaCard({super.key, required this.baja, this.acciones = const []});

  final Baja baja;
  final List<Widget> acciones;

  static final _fecha = DateFormat('dd/MM/yyyy');

  static Future<void> _abrir(String url) => launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);

  String get _tipo => switch (baja.tipo) {
    TipoBaja.empleado => 'Empleado',
    TipoBaja.practicante => baja.tipoPracticante == 'residente' ? 'Residente' : 'Practicante',
  };

  /// El mismo estatus (texto y color) que en Empleados y Practicantes.
  Widget get _estatus => baja.esEmpleado
      ? EmpleadoStatusChip(
          status: switch (baja.estatus) {
            'proceso_finiquito' => EmpleadoEstatus.procesoFiniquito,
            'finiquitado' => EmpleadoEstatus.finiquitado,
            _ => EmpleadoEstatus.activo,
          },
          porAbandono: baja.bajaPorAbandono,
        )
      : PracticanteStatusChip(
          status: switch (baja.estatus) {
            'proceso_baja' => StatusPracticante.procesoBaja,
            'baja' => StatusPracticante.baja,
            _ => StatusPracticante.alta,
          },
          porAbandono: baja.bajaPorAbandono,
        );

  @override
  Widget build(BuildContext context) {
    final c = context.rh;
    final secundario = TextStyle(fontSize: 12, color: c.etiqueta);
    final etiquetaDato = TextStyle(fontSize: 12, color: c.etiqueta, fontWeight: FontWeight.w600);

    final encabezado = Wrap(
      spacing: 8,
      runSpacing: 6,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Text(baja.nombre, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
        _estatus,
        // No renovado que todavía no vence: sigue activo hasta esa fecha.
        if (baja.estatus == 'activo' && baja.noRenovado)
          _Etiqueta(
            texto: baja.fechaVencimiento == null
                ? 'No renovado'
                : 'No renovado · vence ${_fecha.format(baja.fechaVencimiento!)}',
            color: c.avisoTexto,
            fondo: c.avisoFondo,
          ),
      ],
    );

    // (etiqueta, valor, si el valor es solo una indicación, en gris).
    final datos = <(String, String, bool)>[
      if (baja.fechaBaja != null) ('Fecha de baja', _fecha.format(baja.fechaBaja!), false),
      if (baja.causaTexto != null)
        ('Causa', baja.causaTexto!, false)
      // La causa (el tipo de baja) la elige RH en el punto 2 del formato.
      else if (baja.formatoBaja != null)
        ('Causa', 'se elige en el formato de baja', true),
      if (baja.motivoBaja.isNotEmpty) ('Motivo', baja.motivoBaja, false)
      else if (baja.motivoNoRenovacion.isNotEmpty) ('Motivo del jefe', baja.motivoNoRenovacion, false),
      if (!baja.esEmpleado && baja.fechaTerminacion != null)
        ('Terminación de prácticas', _fecha.format(baja.fechaTerminacion!), false),
    ];

    final hechos = baja.pasosHechos;
    final siguiente = baja.pasos.where((paso) => !paso.hecho).firstOrNull;
    final pasos = Column(
      crossAxisAlignment: .start,
      spacing: 6,
      children: [
        StepTimeline(
          length: baja.pasos.length,
          currentStep: hechos - 1,
          stepLabels: [for (final paso in baja.pasos) paso.nombre],
          color: c.exito,
        ),
        Text(
          siguiente == null
              ? 'Proceso terminado'
              : 'Paso $hechos de ${baja.pasos.length}: ${baja.pasos[hechos - 1].nombre}. Sigue: ${siguiente.nombre}',
          style: secundario,
        ),
        if (baja.formatoBaja != null)
          Wrap(
            spacing: 4,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(baja.formatoBaja!.texto, style: secundario),
              if (baja.formatoUrl != null)
                TextButton(onPressed: () => _abrir(baja.formatoUrl!), child: const Text('Ver formato')),
              if (baja.formatoLlenoUrl != null)
                TextButton(onPressed: () => _abrir(baja.formatoLlenoUrl!), child: const Text('Formato con punto 3')),
              if (baja.finiquitoUrl != null)
                TextButton(onPressed: () => _abrir(baja.finiquitoUrl!), child: const Text('Ver finiquito')),
            ],
          ),
      ],
    );

    final documentos = Wrap(
      spacing: 6,
      runSpacing: 6,
      children: [
        for (final documento in baja.documentos) _DocumentoChip(documento: documento, onAbrir: _abrir),
      ],
    );

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: EdgeInsets.all(esNavegadorMovil ? 16 : 20),
      decoration: BoxDecoration(
        color: c.superficie,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: c.borde, width: 0.8),
      ),
      child: Column(
        crossAxisAlignment: .stretch,
        spacing: 12,
        children: [
          encabezado,
          Text(
            [_tipo, baja.puesto, if (baja.departamento.isNotEmpty) baja.departamento,
              if (baja.universidad.isNotEmpty) baja.universidad]
                .where((texto) => texto.isNotEmpty)
                .join(' · '),
            style: secundario,
          ),
          if (datos.isNotEmpty)
            Wrap(
              spacing: 24,
              runSpacing: 6,
              children: [
                for (final (etiqueta, valor, indicacion) in datos)
                  ConstrainedBox(
                    constraints: BoxConstraints(maxWidth: etiqueta.startsWith('Motivo') ? 520 : 260),
                    child: Text.rich(TextSpan(children: [
                      TextSpan(text: '$etiqueta: ', style: etiquetaDato),
                      TextSpan(
                        text: valor,
                        style: indicacion
                            ? TextStyle(fontSize: 13, color: c.etiqueta, fontStyle: FontStyle.italic)
                            : const TextStyle(fontSize: 13),
                      ),
                    ])),
                  ),
              ],
            ),
          pasos,
          Column(
            crossAxisAlignment: .start,
            spacing: 6,
            children: [
              Text(baja.esEmpleado ? 'Documentos de separación' : 'Documentos', style: etiquetaDato),
              documentos,
            ],
          ),
          if (acciones.isNotEmpty) Wrap(spacing: 8, runSpacing: 8, alignment: WrapAlignment.end, children: acciones),
        ],
      ),
    );
  }
}

class _Etiqueta extends StatelessWidget {
  const _Etiqueta({required this.texto, required this.color, required this.fondo});

  final String texto;
  final Color color;
  final Color fondo;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
      decoration: BoxDecoration(color: fondo, borderRadius: BorderRadius.circular(12)),
      child: Text(texto, style: TextStyle(fontSize: 12, color: color, fontWeight: FontWeight.w600)),
    );
  }
}

class _DocumentoChip extends StatelessWidget {
  const _DocumentoChip({required this.documento, required this.onAbrir});

  final DocumentoBaja documento;
  final Future<void> Function(String url) onAbrir;

  @override
  Widget build(BuildContext context) {
    final c = context.rh;
    final (color, fondo, icono) = documento.subido
        ? (c.exitoTexto, c.exitoFondo, LucideIcons.check)
        : (c.falloTexto, c.falloFondo, LucideIcons.x);
    final chip = Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: fondo,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.35)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: 4,
        children: [
          Icon(icono, size: 12, color: color),
          Text(documento.nombre, style: TextStyle(fontSize: 12, color: color, fontWeight: FontWeight.w500)),
        ],
      ),
    );
    if (!documento.subido) return Tooltip(message: 'Falta subirlo', child: chip);
    return Tooltip(
      message: 'Ver documento',
      child: InkWell(onTap: () => onAbrir(documento.url!), borderRadius: BorderRadius.circular(12), child: chip),
    );
  }
}
