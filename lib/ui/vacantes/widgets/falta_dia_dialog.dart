import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:ri_rh_v2/data/repositories/vacantes/vacantes_repository.dart';
import 'package:ri_rh_v2/routing/routes.dart';
import 'package:ri_rh_v2/ui/core/themes/app_theme_provider.dart';
import 'package:ri_rh_v2/ui/vacantes/widgets/faltas_section.dart';
import 'package:ri_rh_v2/utils/result.dart';

/// Ventana al tocar la fecha de una falta (Reclutamiento > Faltas): qué pasó
/// ese día -- estatus, checadas, incidencias que lo tocan y correcciones --
/// sin salir de la pestaña. Para corregir algo, "Ver en el reporte" lleva al
/// reporte de asistencia ya en ese día y esa persona.
class FaltaDiaDialog extends StatefulWidget {
  const FaltaDiaDialog({
    super.key,
    required this.usuarioId,
    required this.nombre,
    required this.fecha,
    required this.cargar,
  });

  final int usuarioId;
  final String nombre;
  final DateTime fecha;
  final Future<Result<FaltaDia>> Function() cargar;

  @override
  State<FaltaDiaDialog> createState() => _FaltaDiaDialogState();
}

class _FaltaDiaDialogState extends State<FaltaDiaDialog> {
  static final _hora = DateFormat('HH:mm');
  static final _fechaHora = DateFormat('dd/MM/yyyy HH:mm');

  late Future<Result<FaltaDia>> _detalle = widget.cargar();

  String _rango(DateTime inicio, DateTime fin) {
    final mismoDia = inicio.year == fin.year && inicio.month == fin.month && inicio.day == fin.day;
    return mismoDia
        ? '${_hora.format(inicio)} a ${_hora.format(fin)}'
        : '${_fechaHora.format(inicio)} a ${_fechaHora.format(fin)}';
  }

  Widget _seccion(String titulo, List<Widget> renglones, {required String vacio}) {
    return Column(
      crossAxisAlignment: .start,
      spacing: 4,
      children: [
        Text(titulo, style: const TextStyle(fontWeight: FontWeight.w600)),
        if (renglones.isEmpty)
          Text(vacio, style: TextStyle(fontSize: 13, color: context.rh.etiqueta))
        else
          ...renglones,
      ],
    );
  }

  Widget _contenido(FaltaDia dia) {
    final secundario = TextStyle(fontSize: 13, color: context.rh.etiqueta);
    return Column(
      mainAxisSize: .min,
      crossAxisAlignment: .start,
      spacing: 16,
      children: [
        Row(
          spacing: 8,
          children: [
            const Text('Estatus del día:'),
            Text(dia.estatusNombre, style: const TextStyle(fontWeight: FontWeight.w600)),
          ],
        ),
        _seccion(
          'Checadas',
          [for (final checada in dia.checadas) Text('${checada.hora}  ${checada.tipoNombre}')],
          vacio: 'No checó ese día.',
        ),
        _seccion(
          'Incidencias',
          [
            for (final incidencia in dia.incidencias)
              Column(
                crossAxisAlignment: .start,
                children: [
                  Text('${incidencia.tipo} (${incidencia.estado.toLowerCase()})'),
                  Text(_rango(incidencia.inicio, incidencia.fin), style: secundario),
                  if (incidencia.motivo.trim().isNotEmpty) Text('Motivo: ${incidencia.motivo}', style: secundario),
                ],
              ),
          ],
          vacio: 'No reportó ninguna incidencia para ese día.',
        ),
        if (dia.correcciones.isNotEmpty)
          _seccion(
            'Correcciones',
            [
              for (final correccion in dia.correcciones)
                Text(
                  '${correccion.campo}: ${correccion.anterior} → ${correccion.nuevo} '
                  '(${correccion.editadoPor}, ${_fechaHora.format(correccion.creada)})',
                  style: secundario,
                ),
            ],
            vacio: '',
          ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Column(
        crossAxisAlignment: .start,
        spacing: 2,
        children: [
          Text(widget.nombre),
          Text(
            EtiquetaFalta.textoLargo(widget.fecha),
            style: TextStyle(fontSize: 14, color: context.rh.etiqueta, fontWeight: FontWeight.normal),
          ),
        ],
      ),
      content: SizedBox(
        width: 460,
        child: SingleChildScrollView(
          child: FutureBuilder(
            future: _detalle,
            builder: (context, snapshot) {
              final resultado = snapshot.data;
              return switch (resultado) {
                null => const Padding(
                  padding: EdgeInsets.symmetric(vertical: 24),
                  child: Center(child: CircularProgressIndicator()),
                ),
                Ok(:final value) => _contenido(value),
                Error() => Column(
                  mainAxisSize: .min,
                  crossAxisAlignment: .start,
                  spacing: 12,
                  children: [
                    const Text('No se pudo cargar el detalle del día.'),
                    TextButton.icon(
                      onPressed: () => setState(() => _detalle = widget.cargar()),
                      icon: const Icon(Icons.refresh),
                      label: const Text('Reintentar'),
                    ),
                  ],
                ),
              };
            },
          ),
        ),
      ),
      actions: [
        TextButton(onPressed: () => context.pop(), child: const Text('Cerrar')),
        ElevatedButton.icon(
          onPressed: () {
            final ruta = Routes.reporteAsistenciaDeFalta(
              usuarioId: widget.usuarioId,
              nombre: widget.nombre,
              fecha: widget.fecha,
            );
            // El router antes de cerrar: después el contexto de la ventana ya
            // no sirve.
            final router = GoRouter.of(context);
            context.pop();
            router.go(ruta);
          },
          icon: const Icon(Icons.open_in_new, size: 18),
          label: const Text('Ver en el reporte'),
        ),
      ],
    );
  }
}
