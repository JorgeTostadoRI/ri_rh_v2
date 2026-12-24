import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:ri_rh_v2/domain/models/reportes/horas_extra_semana.dart';
import 'package:ri_rh_v2/domain/models/reportes/reporte_incidencia_nomina.dart';
import 'package:ri_rh_v2/ui/core/themes/app_theme_provider.dart';
import 'package:ri_rh_v2/utils/plataforma.dart';

String formatoHoras(double horas) {
  if (horas == 0) return '-';
  final entero = horas == horas.roundToDouble();
  return '${entero ? horas.toStringAsFixed(0) : horas.toStringAsFixed(1)} h';
}

/// Horas extra de una persona en la tabla de incidencias de nómina: las que
/// salen en el reporte (con los topes) y, si no son las mismas que hizo,
/// cuántas hizo, cuántas vienen de la semana anterior y cuántas pasan a la
/// siguiente. Al dar clic, el detalle por día.
class HorasExtraCelda extends StatelessWidget {
  const HorasExtraCelda({super.key, required this.item, this.semanaDeNomina});

  final ReporteIncidenciaNominaItem item;
  // Ver HorasExtraDetalleDialog.semanaDeNomina.
  final DateTimeRange? semanaDeNomina;

  String? get _nota {
    final reales = item.extraHoursReales ?? item.extraHours;
    // Lo que traía de la semana anterior y lo que se pasa a la siguiente.
    final anteriores = item.horasExtraSemanas.firstOrNull?.saldoAnterior ?? 0;
    final siguiente = item.horasExtraSemanas.lastOrNull?.saldo ?? 0;
    final partes = [
      if (reales != item.extraHours && (reales > 0 || anteriores == 0))
        'Hizo ${reales == 0 ? '0 h' : formatoHoras(reales)}',
      if (anteriores > 0) '${formatoHoras(anteriores)} de la semana anterior',
      if (siguiente > 0) '${formatoHoras(siguiente)} pasan a la siguiente semana',
    ];
    return partes.isEmpty ? null : partes.join(' · ');
  }

  @override
  Widget build(BuildContext context) {
    final nota = _nota;
    final contenido = Column(
      mainAxisSize: .min,
      mainAxisAlignment: .center,
      crossAxisAlignment: .start,
      children: [
        Text(formatoHoras(item.extraHours), style: TextTheme.of(context).labelLarge),
        if (nota != null)
          Text(nota, style: TextStyle(fontSize: 11, color: context.rh.etiquetaSuave)),
      ],
    );
    if (item.horasExtraSemanas.isEmpty) return contenido;
    return Tooltip(
      message: 'Ver el detalle por día',
      child: InkWell(
        borderRadius: BorderRadius.circular(6),
        onTap: () => showDialog<void>(
          context: context,
          builder: (context) => HorasExtraDetalleDialog(item: item, semanaDeNomina: semanaDeNomina),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 2),
          child: contenido,
        ),
      ),
    );
  }
}

/// Qué hizo cada día, qué sale en el reporte de nómina y qué queda guardado.
class HorasExtraDetalleDialog extends StatelessWidget {
  const HorasExtraDetalleDialog({super.key, required this.item, this.semanaDeNomina});

  final ReporteIncidenciaNominaItem item;
  // La semana de nómina completa que se está viendo, si es el caso. Las
  // semanas de horas extra se muestran completas, y en la transición a
  // jueves-miércoles la del 31 de diciembre sigue después de la semana del
  // 28 (que acaba el 3 de enero): esos días salen en gris, porque la tabla
  // no los suma.
  final DateTimeRange? semanaDeNomina;

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      // En celular la ventana usa casi todo el ancho de la pantalla.
      insetPadding: esNavegadorMovil
          ? const EdgeInsets.symmetric(horizontal: 16, vertical: 24)
          : null,
      title: Text('Horas extra de ${item.fullName}'),
      content: SizedBox(
        width: 560,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: .min,
            crossAxisAlignment: .start,
            spacing: 24,
            children: [
              for (final semana in item.horasExtraSemanas) _Semana(semana: semana, semanaDeNomina: semanaDeNomina),
              Text('Estas horas se pagan en el PDF de la semana siguiente.'),
            ],
          ),
        ),
      ),
      actions: [
        OutlinedButton(
          onPressed: () => context.pop(),
          child: Text('Cerrar'),
        ),
      ],
    );
  }
}

class _Semana extends StatelessWidget {
  const _Semana({required this.semana, this.semanaDeNomina});

  final HorasExtraSemana semana;
  final DateTimeRange? semanaDeNomina;

  // Letra de cada día por su DateTime.weekday (1 = lunes ... 7 = domingo).
  static const _letras = ['L', 'M', 'M', 'J', 'V', 'S', 'D'];
  // Para que la tabla quepa en celular se desliza de lado.
  static const double _ancho = 560;

  String _total(double horas) => horas == 0 ? '0 h' : formatoHoras(horas);

  double _suma(List<double> horas) => horas.fold(0, (total, h) => total + h);

  // "el 4 de enero" o "del 4 al 6 de enero".
  static String _dias(DateTime desde, DateTime hasta) {
    final diaMes = DateFormat("d 'de' MMMM", 'es_ES');
    if (desde == hasta) return 'el ${diaMes.format(desde)}';
    return 'del ${desde.month == hasta.month ? '${desde.day}' : diaMes.format(desde)} al ${diaMes.format(hasta)}';
  }

  @override
  Widget build(BuildContext context) {
    final dia = DateFormat('dd/MM/yyyy');
    // Por calendario y no sumando 24 h, por si un cambio de horario cae en
    // la semana. La semana puede empezar en lunes o en jueves, y la última de
    // lunes a domingo acaba antes (ver HorasExtraSemana.hasta): se muestran
    // sus días en su orden.
    final inicio = DateTime(semana.semana.year, semana.semana.month, semana.semana.day);
    final hasta = semana.hasta ?? DateTime(inicio.year, inicio.month, inicio.day + 6);
    final fin = DateTime(hasta.year, hasta.month, hasta.day);
    final fechas = [
      for (var d = inicio; !d.isAfter(fin); d = DateTime(d.year, d.month, d.day + 1)) d,
    ];
    // Posición de cada día en las listas de horas (0 = lunes ... 6 = domingo).
    int indice(DateTime fecha) => fecha.weekday - DateTime.monday;
    // Días fuera de la semana de nómina que se está viendo (ver
    // HorasExtraDetalleDialog.semanaDeNomina).
    final rango = semanaDeNomina;
    bool fuera(DateTime fecha) => rango != null && (fecha.isBefore(rango.start) || fecha.isAfter(rango.end));
    final diasFuera = fechas.where(fuera).toList();
    final horasFuera = _suma([for (final fecha in diasFuera) semana.reales[indice(fecha)]]);

    Widget celda(String texto, {bool fuerte = false, bool cambio = false, bool izquierda = false, bool gris = false}) =>
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
          child: Text(
            texto,
            textAlign: izquierda ? TextAlign.start : TextAlign.center,
            style: TextStyle(
              fontWeight: fuerte || cambio ? FontWeight.w700 : null,
              color: gris ? context.rh.etiquetaSuave : cambio ? primaryColor : context.rh.titulo,
            ),
          ),
        );

    // Sin "h" en cada día para que no se amontone.
    String sinUnidad(double horas) => horas == 0 ? '' : formatoHoras(horas).replaceAll(' h', '');

    TableRow renglon(String titulo, List<double> horas, {bool marcarCambios = false}) => TableRow(
      children: [
        celda(titulo, izquierda: true),
        for (final fecha in fechas)
          celda(
            sinUnidad(horas[indice(fecha)]),
            cambio: marcarCambios && horas[indice(fecha)] != semana.reales[indice(fecha)],
            gris: fuera(fecha),
          ),
        celda(_total(_suma(horas)), fuerte: true),
      ],
    );

    return Column(
      crossAxisAlignment: .start,
      spacing: 8,
      children: [
        Text(
          'Semana del ${dia.format(inicio)} al ${dia.format(fin)}',
          style: TextTheme.of(context).titleSmall,
        ),
        SingleChildScrollView(
          scrollDirection: .horizontal,
          child: SizedBox(
            width: _ancho,
            child: Table(
              border: TableBorder.all(color: context.rh.etiquetaSuave.withValues(alpha: 0.5)),
              defaultVerticalAlignment: TableCellVerticalAlignment.middle,
              columnWidths: {0: const FlexColumnWidth(3), fechas.length + 1: const FlexColumnWidth(1.6)},
              children: [
                TableRow(
                  children: [
                    celda(''),
                    for (final fecha in fechas) celda(_letras[indice(fecha)], fuerte: true, gris: fuera(fecha)),
                    celda('Total', fuerte: true),
                  ],
                ),
                renglon('Hizo', semana.reales),
                renglon('Sale en el reporte', semana.reporte, marcarCambios: true),
              ],
            ),
          ),
        ),
        if (diasFuera.isNotEmpty)
          Text(
            'En gris, ${_dias(diasFuera.first, diasFuera.last)}: fuera de esta semana de nómina'
            '${horasFuera > 0 ? '; sus ${formatoHoras(horasFuera)} no se suman en la tabla' : ''}.',
            style: TextStyle(color: context.rh.etiquetaSuave),
          ),
        Text('Traía guardadas: ${_total(semana.saldoAnterior)}'),
        Text('Quedan para la siguiente semana: ${_total(semana.saldo)}'),
      ],
    );
  }
}
