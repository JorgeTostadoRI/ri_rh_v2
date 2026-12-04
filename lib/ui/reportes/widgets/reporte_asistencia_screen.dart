import 'package:flutter/material.dart';
import 'package:ri_rh_v2/routing/routes.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:ri_rh_v2/ui/core/themes/app_theme_provider.dart';
import 'package:ri_rh_v2/ui/core/ui/color_icon.dart';
import 'package:ri_rh_v2/ui/core/ui/field_switcher.dart';
import 'package:ri_rh_v2/ui/core/ui/metric_card.dart';
import 'package:ri_rh_v2/ui/core/ui/page_header.dart';
import 'package:ri_rh_v2/ui/core/ui/table_wrapper.dart';
import 'package:ri_rh_v2/ui/reportes/viewmodels/reporte_asistencia_viewmodel.dart';
import 'package:ri_rh_v2/ui/reportes/viewmodels/reporte_incidencia_nomina_viewmodel.dart';
import 'package:ri_rh_v2/ui/reportes/widgets/general_attendance_table.dart';
import 'package:ri_rh_v2/ui/reportes/widgets/incidencia_nomina_report_view.dart';
import 'package:ri_rh_v2/ui/reportes/widgets/individual_attendance_table.dart';
import 'package:ri_rh_v2/utils/datetime_extensions.dart';
import 'package:ri_rh_v2/utils/debouncer.dart';
import 'package:ri_rh_v2/utils/plataforma.dart';

class ReporteAsistenciaScreen extends StatefulWidget {
  final ReporteAsistenciaViewmodel viewmodel;
  final ReporteIncidenciaNominaViewmodel incidenciaNominaViewmodel;

  const ReporteAsistenciaScreen({
    super.key,
    required this.viewmodel,
    required this.incidenciaNominaViewmodel,
    this.usuarioIdInicial,
    this.nombreInicial,
    this.volverAFaltas = false,
  });

  /// Abre en la vista "Empleados" con solo esa persona (ej. desde
  /// Reclutamiento > Faltas); al escribir en el buscador se quita.
  final int? usuarioIdInicial;
  final String? nombreInicial;

  /// Muestra "Volver a Faltas" (llegó desde Reclutamiento > Faltas).
  final bool volverAFaltas;

  @override
  State<ReporteAsistenciaScreen> createState() => _ReporteAsistenciaScreenState();
}

class _ReporteAsistenciaScreenState extends State<ReporteAsistenciaScreen> {
  int reportTypeIndex = 0;
  static const reportTypeLabels = ['Asistencia', 'Incidencias de Nómina'];

  int viewSelectIndex = 0;
  final List<String> viewSelectionLabels = ['Empresa', 'Empleados'];

  final TextEditingController _employeeSearchController = TextEditingController();
  final Debouncer _employeeSearchDebouncer = Debouncer(milliseconds: 300);
  String _employeeSearchQuery = '';

  /// Solo esta persona (por id: el nombre del buscador es el de su
  /// usuario, que puede no coincidir con el del expediente).
  int? _soloUsuarioId;

  @override
  void initState() {
    super.initState();
    if (widget.usuarioIdInicial != null) {
      viewSelectIndex = 1;
      _soloUsuarioId = widget.usuarioIdInicial;
      _employeeSearchController.text = widget.nombreInicial ?? '';
    }
  }

  @override
  void dispose() {
    _employeeSearchController.dispose();
    _employeeSearchDebouncer.dispose();
    super.dispose();
  }

  String _formatSearchRange() {
    final dateFormat = DateFormat.yMMMMd();
    final start = widget.viewmodel.searchRange.start;
    final end = widget.viewmodel.searchRange.end;

    if (start.isSameDay(end)) {
      return dateFormat.format(start);
    }
    return '${dateFormat.format(start)} - ${dateFormat.format(end)}';
  }

  /// Rango de fechas y selector Empresa/Empleados: en computadora en una
  /// fila (uno a cada lado); en navegador de celular uno debajo del otro, a
  /// todo el ancho.
  Widget _filaRangoYVista(Widget rango, Widget vista) {
    if (esNavegadorMovil) {
      return Column(
        crossAxisAlignment: .stretch,
        spacing: 12,
        children: [rango, vista],
      );
    }
    return Row(
      children: [
        rango,
        Spacer(),
        vista,
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Container(
        padding: EdgeInsets.all(esNavegadorMovil ? 16 : 40),
        child: Column(
          spacing: esNavegadorMovil ? 16 : 32,
          crossAxisAlignment: .start,
          children: [
            if (widget.volverAFaltas)
              TextButton.icon(
                onPressed: () => context.go(Uri(
                  path: Routes.reclutamiento,
                  queryParameters: {'pestana': Routes.pestanaFaltas},
                ).toString()),
                icon: const Icon(Icons.arrow_back),
                label: const Text('Volver a Faltas'),
              ),
            PageHeader(
              title: 'Reporte de Asistencia',
              subtitle: 'Registros de ingreso por período',
            ),
            FieldSwitcher(
              selectedIndex: reportTypeIndex,
              options: reportTypeLabels,
              onSelected: (value) => setState(() => reportTypeIndex = value),
              // En celular a todo el ancho: si no, se sale por la derecha.
              expandir: esNavegadorMovil,
            ),
            if (reportTypeIndex == 1)
              IncidenciaNominaReportView(viewmodel: widget.incidenciaNominaViewmodel)
            else ...[
            _filaRangoYVista(
              ListenableBuilder(
                listenable: widget.viewmodel,
                builder: (context, _) {
                  return OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      backgroundColor: context.rh.superficie,
                      foregroundColor: context.rh.titulo,
                      iconColor: primaryColor,
                    ),
                    onPressed: () async {
                      final today = DateTime.now();
                      final selection = await showDateRangePicker(
                        context: context,
                        firstDate: DateTime(2026, 01, 01),
                        lastDate: today,
                      );
                      if (selection == null) {
                        return;
                      }
                      widget.viewmodel.searchRange = selection;
                      widget.viewmodel.load.execute();
                    },
                    icon: Icon(LucideIcons.calendar),
                    label: Text(_formatSearchRange()),
                  );
                }
              ),
              FieldSwitcher(
                selectedIndex: viewSelectIndex,
                options: viewSelectionLabels,
                onSelected: (value) => setState(() => viewSelectIndex = value),
                expandir: esNavegadorMovil,
              ),
            ),
            ListenableBuilder(
              listenable: widget.viewmodel,
              builder: (context, _) {
                final tarjetas = [
                    MetricCard(
                      label: 'EMPLEADOS',
                      value: widget.viewmodel.employeeCount.toString(),
                      subtitle: 'en el reporte',
                      icon: ColorIcon(
                        backgroundColor: context.rh.avisoFondo,
                        iconColor: primaryColor,
                        icon: LucideIcons.usersRound,
                      ),
                    ),
                    MetricCard(
                      label: 'CON REGISTRO',
                      value: widget.viewmodel.entriesCount.toString(),
                      subtitle: 'entradas totales',
                      icon: ColorIcon(
                        backgroundColor: context.rh.exitoFondo,
                        iconColor: context.rh.exitoTexto,
                        icon: LucideIcons.circleCheckBig,
                      ),
                    ),
                    MetricCard(
                      label: 'FALTAS',
                      value: widget.viewmodel.absenceCount.toString(),
                      subtitle: 'acumuladas',
                      icon: ColorIcon(
                        backgroundColor: context.rh.falloFondo,
                        iconColor: context.rh.falloTexto,
                        icon: LucideIcons.userRoundX,
                      ),
                    ),
                    MetricCard(
                      label: 'MINS RETARDO',
                      value: widget.viewmodel.minutesLateSum.toString(),
                      subtitle: 'acumulados',
                      icon: ColorIcon(
                        backgroundColor: context.rh.falloFondo,
                        iconColor: context.rh.falloTexto,
                        icon: LucideIcons.trendingDown,
                      ),
                    ),
                ];
                // Navegador de celular: las 4 en una fila no caben; van 2 por fila.
                if (esNavegadorMovil) {
                  return Column(
                    spacing: 8,
                    children: [
                      for (var i = 0; i < tarjetas.length; i += 2)
                        IntrinsicHeight(
                          child: Row(
                            crossAxisAlignment: .stretch,
                            children: [
                              Expanded(child: tarjetas[i]),
                              Expanded(child: tarjetas[i + 1]),
                            ],
                          ),
                        ),
                    ],
                  );
                }
                return Row(
                  mainAxisAlignment: .spaceBetween,
                  children: tarjetas,
                );
              }
            ),
            ListenableBuilder(
              listenable: widget.viewmodel.load,
              builder: (context, _) {
                if (widget.viewmodel.load.running) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (widget.viewmodel.load.error) {
                  return ElevatedButton.icon(
                    onPressed: () => widget.viewmodel.load.execute(),
                    icon: Icon(LucideIcons.rotateCcw),
                    label: Text('Reintentar'),
                  );
                }

                final reporte = widget.viewmodel.reporte;
                if (viewSelectIndex == 0) {
                  // Misma separacion que ya usa el reporte de Incidencias de
                  // Nomina -- empleados vs practicantes, mismos titulos.
                  final empleados = reporte.items.where((item) => !item.isPracticante).toList();
                  final practicantes = reporte.items.where((item) => item.isPracticante).toList();

                  // GeneralAttendanceTable ya maneja su propio deslizamiento
                  // horizontal con la primera columna (EMPLEADO) congelada,
                  // ver FrozenColumnTableWrapper -- envolverla aqui en
                  // TableWrapper volveria a deslizar TODA la tabla,
                  // incluyendo la columna que se supone debe quedarse fija.
                  return Column(
                    crossAxisAlignment: .start,
                    spacing: 24,
                    children: [
                      Text('EMPLEADOS', style: TextTheme.of(context).titleMedium),
                      GeneralAttendanceTable(reporte: reporte.copyWith(items: empleados)),
                      Text('PRACTICANTES/RESIDENTES', style: TextTheme.of(context).titleMedium),
                      GeneralAttendanceTable(reporte: reporte.copyWith(items: practicantes)),
                    ],
                  );
                }

                if (viewSelectIndex == 1) {
                  final query = _employeeSearchQuery.trim().toLowerCase();
                  final queryWords = query.split(RegExp(r'\s+')).where((w) => w.isNotEmpty).toList();
                  final items = _soloUsuarioId != null
                      ? reporte.items.where((item) => item.user.id == _soloUsuarioId).toList()
                      : queryWords.isEmpty
                      ? reporte.items
                      : reporte.items.where((item) {
                          final nameWords = item.user.nombre.toLowerCase().split(RegExp(r'\s+'));
                          return queryWords.every((qw) => nameWords.any((nw) => nw.startsWith(qw)));
                        }).toList();

                  return Column(
                    crossAxisAlignment: .start,
                    children: [
                      TextField(
                        controller: _employeeSearchController,
                        decoration: InputDecoration(
                          hintText: 'Buscar empleado por nombre',
                          prefixIcon: Icon(LucideIcons.search),
                          prefixIconColor: context.rh.etiquetaSuave,
                        ),
                        onChanged: (value) => _employeeSearchDebouncer.run(
                          () => setState(() {
                            _employeeSearchQuery = value;
                            // Ya busca por su cuenta: deja de fijar a una persona.
                            _soloUsuarioId = null;
                          }),
                        ),
                      ),
                      const SizedBox(height: 32),
                      if (items.isEmpty)
                        Center(
                          child: Padding(
                            padding: const EdgeInsets.symmetric(vertical: 40),
                            child: Text('No se encontraron empleados que coincidan con "$query"'),
                          ),
                        )
                      else
                        ListView.separated(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: items.length,
                          itemBuilder: (context, index) {
                            final item = items[index];
                            return TableWrapper(
                              key: ValueKey(item.user.id),
                              table: IndividualAttendanceTable(
                                item: item,
                                dates: reporte.dates,
                              ),
                            );
                          },
                          separatorBuilder: (context, _) {
                            return SizedBox(height: 32);
                          },
                        ),
                    ],
                  );
                }

                return SizedBox.shrink();
              },
            ),
            ],
          ],
        ),
      ),
    );
  }
}