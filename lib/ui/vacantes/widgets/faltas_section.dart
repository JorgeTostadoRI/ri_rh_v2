import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:ri_rh_v2/data/repositories/vacantes/vacantes_repository.dart';
import 'package:ri_rh_v2/ui/core/themes/app_theme_provider.dart';
import 'package:ri_rh_v2/ui/vacantes/viewmodels/faltas_viewmodel.dart';
import 'package:ri_rh_v2/ui/vacantes/widgets/falta_dia_dialog.dart';
import 'package:ri_rh_v2/utils/plataforma.dart';

/// Pestaña "Faltas" de Reclutamiento (solo RH): faltas injustificadas ("F")
/// de cada persona en los últimos 30 días, de más a menos, cada una como
/// etiqueta con su fecha. Con una menos que
/// el umbral (3) sale en amarillo para ir preparando lo necesario; con el
/// umbral (4) o más, en rojo y con el botón para pedir la vacante de
/// reemplazo, que queda a nombre de su jefe directo.
class FaltasSection extends StatefulWidget {
  const FaltasSection({super.key, required this.viewmodel, required this.onSolicitarVacante});

  final FaltasViewmodel viewmodel;

  /// Abre el formulario de vacante ya prellenado (lo arma la pantalla, que
  /// tiene los puestos y turnos).
  final ValueChanged<FaltasPersona> onSolicitarVacante;

  @override
  State<FaltasSection> createState() => _FaltasSectionState();
}

class _FaltasSectionState extends State<FaltasSection> {
  static final _fecha = DateFormat('dd/MM/yyyy');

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
        final datos = widget.viewmodel.datos;
        if (widget.viewmodel.load.running && datos == null) {
          return const Center(child: CircularProgressIndicator());
        }
        if (widget.viewmodel.load.error && datos == null) {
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
        if (datos == null) return const SizedBox.shrink();

        final periodo = Text(
          'Faltas injustificadas del ${_fecha.format(datos.desde)} al ${_fecha.format(datos.hasta)} '
          '(30 días). Con ${datos.umbral} se avisa a RH y a su jefe directo.',
          style: TextStyle(fontSize: 12, color: context.rh.etiqueta),
        );
        if (datos.personas.isEmpty) {
          return Column(
            crossAxisAlignment: .start,
            spacing: 24,
            children: [periodo, const Text('Nadie tiene faltas injustificadas en este periodo.')],
          );
        }

        return Column(
          crossAxisAlignment: .stretch,
          children: [
            Padding(padding: const EdgeInsets.only(bottom: 8), child: periodo),
            for (final persona in datos.personas)
              _FaltasRow(
                persona: persona,
                umbral: datos.umbral,
                onSolicitarVacante: () => widget.onSolicitarVacante(persona),
                onVerDia: (dia) => showDialog<void>(
                  context: context,
                  builder: (_) => FaltaDiaDialog(
                    usuarioId: persona.usuarioId,
                    nombre: persona.nombre,
                    fecha: dia,
                    cargar: () => widget.viewmodel.cargarDia(persona.usuarioId, dia),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}

class _FaltasRow extends StatelessWidget {
  const _FaltasRow({
    required this.persona,
    required this.umbral,
    required this.onSolicitarVacante,
    required this.onVerDia,
  });

  final FaltasPersona persona;
  final int umbral;
  final VoidCallback onSolicitarVacante;

  /// Abre la ventana con el detalle de ese día.
  final ValueChanged<DateTime> onVerDia;

  /// La de reemplazo se abre ya aceptada (no pasa por Dirección): se le
  /// inicia el candidato en Pendientes, como a cualquier vacante abierta.
  static String _textoVacante(String estatus) => switch (estatus) {
    'aceptada' => 'Vacante abierta: inicia al candidato en Pendientes',
    'pendiente' => 'Vacante solicitada (pendiente de Dirección)',
    _ => 'Vacante solicitada ($estatus)',
  };

  @override
  Widget build(BuildContext context) {
    final total = persona.faltas.length;
    final (color, fondo) = total >= umbral
        ? (context.rh.falloTexto, context.rh.falloFondo)
        : total == umbral - 1
        ? (context.rh.avisoTexto, context.rh.avisoFondo)
        : (context.rh.etiqueta, context.rh.relleno);
    final secundario = TextStyle(fontSize: 12, color: context.rh.etiqueta);

    final Widget? accion = total < umbral
        ? null
        : persona.vacante != null
        ? Text(
            _textoVacante(persona.vacante!.estatus),
            style: TextStyle(fontSize: 12, color: context.rh.exitoTexto, fontWeight: FontWeight.w600),
          )
        : persona.jefeId == null
        ? const Tooltip(
            message: 'Sin jefe directo asignado: asígnale uno, la vacante va a su nombre',
            child: ElevatedButton(onPressed: null, child: Text('Solicitar vacante')),
          )
        : ElevatedButton(onPressed: onSolicitarVacante, child: const Text('Solicitar vacante'));

    final columnas = <Expanded>[
      Expanded(
        flex: 3,
        child: Column(
          crossAxisAlignment: .start,
          spacing: 2,
          children: [
            Text(persona.nombre, overflow: esNavegadorMovil ? null : .ellipsis),
            Text(
              [persona.tipo == 'practicante' ? 'Practicante' : 'Empleado', persona.puestoNombre]
                  .where((t) => t.isNotEmpty)
                  .join(' · '),
              style: secundario,
              overflow: esNavegadorMovil ? null : .ellipsis,
            ),
            Text(persona.jefeNombre.isEmpty ? 'Sin jefe directo' : 'Jefe: ${persona.jefeNombre}', style: secundario),
          ],
        ),
      ),
      Expanded(
        flex: 4,
        child: Column(
          crossAxisAlignment: .start,
          spacing: 6,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
              decoration: BoxDecoration(color: fondo, borderRadius: BorderRadius.circular(12)),
              child: Text(
                total == 1 ? '1 falta' : '$total faltas',
                style: TextStyle(fontSize: 12, color: color, fontWeight: FontWeight.w600),
              ),
            ),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                for (final dia in persona.faltas)
                  EtiquetaFalta(dia: dia, color: color, fondo: fondo, onTap: () => onVerDia(dia)),
              ],
            ),
          ],
        ),
      ),
      Expanded(
        flex: 2,
        child: Align(alignment: esNavegadorMovil ? Alignment.centerLeft : Alignment.topRight, child: accion),
      ),
    ];

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12),
      decoration: BoxDecoration(border: Border(bottom: BorderSide(color: context.rh.superficie, width: 1))),
      // Navegador de celular: los bloques uno debajo de otro, igual que en
      // las demás pestañas.
      child: esNavegadorMovil
          ? Column(
              crossAxisAlignment: .stretch,
              spacing: 8,
              children: [
                for (final Expanded(:child) in columnas)
                  if (child is! Align || accion != null) child,
              ],
            )
          : Row(spacing: 16, crossAxisAlignment: .start, children: columnas),
    );
  }
}

/// Una falta como etiqueta redondeada con el día de la semana y la fecha
/// (ej. "lun 10 nov"), en el color del conteo de la persona. Al tocarla se
/// abre el detalle de ese día.
class EtiquetaFalta extends StatelessWidget {
  const EtiquetaFalta({super.key, required this.dia, required this.color, required this.fondo, this.onTap});

  final DateTime dia;
  final Color color;
  final Color fondo;
  final VoidCallback? onTap;

  static const _diasLargos = ['lunes', 'martes', 'miércoles', 'jueves', 'viernes', 'sábado', 'domingo'];
  static const _mesesLargos = [
    'enero', 'febrero', 'marzo', 'abril', 'mayo', 'junio',
    'julio', 'agosto', 'septiembre', 'octubre', 'noviembre', 'diciembre',
  ];

  /// Ej. "martes 10 de noviembre de 2026".
  static String textoLargo(DateTime dia) =>
      '${_diasLargos[dia.weekday - 1]} ${dia.day} de ${_mesesLargos[dia.month - 1]} de ${dia.year}';

  static const _dias = ['lun', 'mar', 'mié', 'jue', 'vie', 'sáb', 'dom'];
  static const _meses = ['ene', 'feb', 'mar', 'abr', 'may', 'jun', 'jul', 'ago', 'sep', 'oct', 'nov', 'dic'];

  /// Ej. "lun 10 nov".
  static String texto(DateTime dia) => '${_dias[dia.weekday - 1]} ${dia.day} ${_meses[dia.month - 1]}';

  @override
  Widget build(BuildContext context) {
    final etiqueta = Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: fondo,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.35)),
      ),
      child: Text(texto(dia), style: TextStyle(fontSize: 12, color: color, fontWeight: FontWeight.w500)),
    );
    if (onTap == null) return etiqueta;
    return Tooltip(
      message: 'Ver qué pasó ese día',
      child: InkWell(onTap: onTap, borderRadius: BorderRadius.circular(12), child: etiqueta),
    );
  }
}
