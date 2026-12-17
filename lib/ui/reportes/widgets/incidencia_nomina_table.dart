import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:ri_rh_v2/domain/models/asistencia_daily/asistencia_daily.dart';
import 'package:ri_rh_v2/domain/models/reportes/reporte_incidencia_nomina.dart';
import 'package:ri_rh_v2/ui/core/themes/app_theme_provider.dart';
import 'package:ri_rh_v2/ui/core/ui/frozen_column_table_wrapper.dart';
import 'package:ri_rh_v2/ui/reportes/widgets/horas_extra_celda.dart';
import 'package:ri_rh_v2/utils/datetime_extensions.dart';
import 'package:ri_rh_v2/utils/plataforma.dart';

/// Navegador de celular: la columna EMPLEADO (fija) más angosta, con el
/// nombre en hasta 3 renglones, para que quede ancho para lo que se desliza.
/// Ambas mitades de la tabla usan la misma altura de renglón para que no se
/// desalineen.
const double _anchoNombreMovil = 120;
double? get _altoRenglonMovil => esNavegadorMovil ? 64 : null;
double? get _margenMovil => esNavegadorMovil ? 12 : null;

Widget _nombreMovil(Widget nombre) =>
    esNavegadorMovil ? SizedBox(width: _anchoNombreMovil, child: nombre) : nombre;

/// Nota bajo el nombre de quien pasó de practicante a empleado, en sus dos
/// filas de la semana del cambio.
String textoCambioAEmpleado(DateTime fecha) =>
    'Pasó a empleado el ${DateFormat("EEEE d 'de' MMMM", 'es_ES').format(fecha)}';

/// Nota bajo el nombre del practicante con "B" porque se inició su
/// contratación como empleado.
String textoInicioContratacion(DateTime fecha) =>
    'Inició contratación el ${DateFormat("EEEE d 'de' MMMM", 'es_ES').format(fecha)}';

/// La nota bajo el nombre: en la fila de practicante con la B, por qué la
/// lleva; si no, desde cuándo es empleado.
String? notaBajoElNombre(ReporteIncidenciaNominaItem item) {
  if (item.inicioContratacion != null) return textoInicioContratacion(item.inicioContratacion!);
  if (item.cambioAEmpleado != null) return textoCambioAEmpleado(item.cambioAEmpleado!);
  return null;
}

class IncidenciaNominaTable extends StatelessWidget {
  final List<DateTime> dates;
  final List<ReporteIncidenciaNominaItem> items;
  final void Function(int usuarioId, DateTime fecha, AsistenciaStatus statusActual, int minutosActual)? onEditCodigo;
  final void Function(int usuarioId, DateTime fecha, int minutosActual)? onEditMinutosRetardo;
  final void Function(int usuarioId, DateTime fecha, double horasActual)? onEditHorasExtra;

  const IncidenciaNominaTable({
    super.key,
    required this.dates,
    required this.items,
    this.onEditCodigo,
    this.onEditMinutosRetardo,
    this.onEditHorasExtra,
  });

  // Minutos de retardo y horas extra son un total agregado del rango
  // seleccionado -- solo tienen sentido para editarse cuando ese rango es
  // exactamente un dia (si no, no queda claro a que dia correguir).
  bool get _puedeEditarAgregados => dates.length == 1;

  @override
  Widget build(BuildContext context) {
    final textTheme = TextTheme.of(context);
    final yMd = DateFormat.yMd('en_US');

    Color? rowColor(int index) => index.isOdd ? context.rh.superficieAlterna : context.rh.superficie;

    // Columna EMPLEADO congelada -- se queda fija mientras el resto de la
    // tabla se desliza horizontalmente, ver FrozenColumnTableWrapper.
    final frozenColumn = DataTable(
      horizontalMargin: _margenMovil,
      dataRowMinHeight: _altoRenglonMovil,
      dataRowMaxHeight: _altoRenglonMovil,
      columns: [
        DataColumn(label: Text('EMPLEADO')),
      ],
      rows: List<DataRow>.generate(items.length, (int index) {
        final item = items[index];
        return DataRow.byIndex(
          index: index,
          color: WidgetStateProperty.resolveWith<Color?>((states) => rowColor(index)),
          cells: [
            DataCell(
              _nombreMovil(Column(
                mainAxisSize: .min,
                mainAxisAlignment: .center,
                crossAxisAlignment: .start,
                children: [
                  Text(
                    item.fullName,
                    style: textTheme.headlineSmall?.copyWith(fontSize: 14),
                    maxLines: esNavegadorMovil ? (notaBajoElNombre(item) != null ? 2 : 3) : null,
                    overflow: esNavegadorMovil ? TextOverflow.ellipsis : null,
                  ),
                  if (notaBajoElNombre(item) != null)
                    Text(
                      notaBajoElNombre(item)!,
                      style: TextStyle(fontSize: 11, color: context.rh.etiquetaSuave),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                ],
              )),
            ),
          ],
        );
      }),
    );

    final scrollableColumns = DataTable(
      dataRowMinHeight: _altoRenglonMovil,
      dataRowMaxHeight: _altoRenglonMovil,
      columns: [
        DataColumn(label: Text('TIPO')),
        DataColumn(label: Text('DEPARTAMENTO')),
        ...List<DataColumn>.generate(
          dates.length,
          (int index) => DataColumn(label: Text(yMd.format(dates[index]))),
        ),
        DataColumn(label: Text('MIN. RETARDO')),
        DataColumn(label: Text('HORAS EXTRA')),
      ],
      rows: List<DataRow>.generate(items.length, (int index) {
        final item = items[index];

        return DataRow.byIndex(
          index: index,
          color: WidgetStateProperty.resolveWith<Color?>((states) => rowColor(index)),
          cells: [
            DataCell(
              Text(
                item.isPracticante ? 'Practicante' : 'Empleado',
                style: textTheme.labelLarge,
              ),
            ),
            DataCell(
              Text(
                item.departamento?.nombre ?? 'SIN DEPARTAMENTO',
                style: textTheme.labelLarge,
              ),
            ),
            ...List<DataCell>.generate(dates.length, (int dayIdx) {
              final fecha = dates[dayIdx];
              final dayKey = fecha.toShortIsoString();
              final codigo = item.codigosPorDia[dayKey] ?? '';
              final minutosActual = item.minutesLatePorDia[dayKey] ?? 0;
              // Un dia sin AsistenciaDaily todavia (ej. un dia futuro de la
              // semana en curso que RH quiere ir adelantando, ver
              // _IncidenciaNominaReportViewState) no tiene status real que
              // mostrar -- se sigue dejando editar con Falta como default
              // (mismo default que usa el backend al crear la fila por
              // primera vez via correccion, ver
              // views/reportes.py::patch CAMPO_MINUTOS_RETARDO) en vez de
              // deshabilitar la celda.
              final statusActual = _parseStatus(item.statusPorDia[dayKey]) ?? AsistenciaStatus.absent;

              // Practicante que pasó a empleado: cada fila solo corrige sus
              // días (los de la otra fila no). La "B" por iniciar su
              // contratación tampoco se corrige.
              final esBDeContratacion = item.inicioContratacion != null && codigo == 'B';
              return DataCell(
                InkWell(
                  onTap: onEditCodigo == null || !item.esDeEstaFila(fecha) || esBDeContratacion
                      ? null
                      : () => onEditCodigo!(item.id, fecha, statusActual, minutosActual),
                  child: _CodigoChip(codigo: codigo),
                ),
              );
            }),
            DataCell(
              Row(
                mainAxisSize: .min,
                children: [
                  Text(
                    '${item.minutesLate} min',
                    style: TextStyle(color: context.rh.error, fontWeight: .w700),
                  ),
                  if (_puedeEditarAgregados && onEditMinutosRetardo != null && item.esDeEstaFila(dates.first))
                    IconButton(
                      icon: Icon(LucideIcons.pencil, size: 14),
                      onPressed: () => onEditMinutosRetardo!(item.id, dates.first, item.minutesLate),
                    ),
                ],
              ),
            ),
            DataCell(
              Row(
                mainAxisSize: .min,
                children: [
                  HorasExtraCelda(item: item),
                  if (_puedeEditarAgregados && onEditHorasExtra != null && item.esDeEstaFila(dates.first))
                    IconButton(
                      icon: Icon(LucideIcons.pencil, size: 14),
                      onPressed: () => onEditHorasExtra!(
                        item.id,
                        dates.first,
                        item.extraHoursReales ?? item.extraHours,
                      ),
                    ),
                ],
              ),
            ),
          ],
        );
      }),
    );

    return FrozenColumnTableWrapper(
      frozenColumn: frozenColumn,
      scrollableColumns: scrollableColumns,
    );
  }

  AsistenciaStatus? _parseStatus(String? raw) {
    if (raw == null) return null;
    for (final status in AsistenciaStatus.values) {
      if (status.jsonValue == raw) return status;
    }
    return null;
  }
}

class _CodigoChip extends StatelessWidget {
  const _CodigoChip({required this.codigo});

  final String codigo;

  // Mismos colores que la tabla "CLAVES DE INCIDENCIA" del PDF semanal
  // (ri_rh/templates/reportes/incidencias_nomina_report.html, clases
  // cell-ok/cell-red/cell-blue/cell-lightblue/cell-violet/cell-yellow/
  // cell-green/cell-orange) -- mapeo puramente presentacional, no es la
  // fuente de verdad del codigo, esa vive en STATUS_CODE_MAP del backend.
  static const _colors = <String, (Color background, Color foreground)>{
    'A': (Colors.white, Colors.black),
    'F': (Colors.red, Colors.white),
    'FJ': (Colors.red, Colors.white),
    'B': (Colors.red, Colors.white),
    'INC': (Color(0xFF87CEFA), Colors.black), // lightskyblue
    'VAC': (Color(0xFF90EE90), Colors.black), // lightgreen
    'D': (Colors.yellow, Colors.black),
    'R': (Color(0xFF4682B4), Colors.white), // steelblue
    'PSG': (Color(0xFFEE82EE), Colors.white), // violet
    'PCG': (Colors.orange, Colors.black),
    'FT': (Color(0xFFEE82EE), Colors.white), // violet
    'FNL': (Colors.red, Colors.white),
  };

  @override
  Widget build(BuildContext context) {
    if (codigo.isEmpty) {
      return Text('—', style: TextTheme.of(context).labelLarge);
    }

    final (background, foreground) = _colors[codigo] ?? (Colors.grey.shade300, Colors.black);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: context.rh.borde, width: 0.8),
      ),
      child: Text(
        codigo,
        style: TextStyle(
          fontSize: 10,
          fontWeight: .w900,
          height: 1.5,
          color: foreground,
        ),
      ),
    );
  }
}
