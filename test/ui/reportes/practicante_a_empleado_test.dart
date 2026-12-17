import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:provider/provider.dart';
import 'package:ri_rh_v2/data/services/api/models/reportes/incidencia_nomina/reporte_incidencia_nomina_response.dart';
import 'package:ri_rh_v2/domain/models/asistencia_daily/asistencia_daily.dart';
import 'package:ri_rh_v2/domain/models/reportes/reporte_incidencia_nomina.dart';
import 'package:ri_rh_v2/ui/core/themes/app_theme_provider.dart';
import 'package:ri_rh_v2/ui/reportes/widgets/incidencia_nomina_table.dart';

// Practicante con contratación iniciada el martes 15 de diciembre que pasó a
// empleado el miércoles 16: esa semana el backend lo manda en dos filas, cada
// una con sus días, y la de practicante con "B" el día en que se inició.
final _lunes = DateTime(2026, 12, 14);
final _semana = [for (var dia = 0; dia < 5; dia++) _lunes.add(Duration(days: dia))];

Map<String, Object?> _dia(String fecha, String codigo, String status) =>
    {'date': fecha, 'codigo': codigo, 'status': status, 'minutes_late': 0};

ReporteIncidenciaNominaItem _fila(Map<String, Object?> json) => ReporteIncidenciaNominaItem.fromApiModel(
  ReporteIncidenciaNominaResponseItem.fromJson({
    'id': 7,
    'username': 'luis',
    'nombre': 'Luis',
    'full_name': 'Luis Pérez',
    'departamento': null,
    'minutes_late': 0,
    'extra_hours': 0,
    ...json,
  }),
  departamentos: [],
);

final _practicante = _fila({
  'is_practicante': true,
  'dias': [
    _dia('2026-12-14', 'A', 'present'),
    _dia('2026-12-15', 'B', 'termination'),
  ],
  'desde': null,
  'hasta': '2026-12-15',
  'cambio_a_empleado': '2026-12-16',
  'inicio_contratacion': '2026-12-15',
});

// Practicante con la contratación iniciada el miércoles 16, sin alta todavía:
// una sola fila.
final _enProceso = _fila({
  'is_practicante': true,
  'dias': [
    _dia('2026-12-14', 'A', 'present'),
    _dia('2026-12-15', 'A', 'present'),
    _dia('2026-12-16', 'B', 'termination'),
    _dia('2026-12-17', 'A', 'present'),
    _dia('2026-12-18', 'A', 'present'),
  ],
  'inicio_contratacion': '2026-12-16',
});

final _empleado = _fila({
  'is_practicante': false,
  'dias': [
    _dia('2026-12-16', 'A', 'present'),
    _dia('2026-12-17', 'A', 'present'),
    _dia('2026-12-18', 'A', 'present'),
  ],
  'desde': '2026-12-16',
  'hasta': null,
  'cambio_a_empleado': '2026-12-16',
});

Future<List<DateTime>> _mostrar(WidgetTester tester, ReporteIncidenciaNominaItem item) async {
  tester.view.physicalSize = const Size(1800, 900);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final tocados = <DateTime>[];
  final tema = AppThemeProvider();
  await tester.pumpWidget(ChangeNotifierProvider.value(
    value: tema,
    child: MaterialApp(
      theme: tema.appTheme,
      home: Scaffold(
        body: SingleChildScrollView(
          child: IncidenciaNominaTable(
            dates: _semana,
            items: [item],
            onEditCodigo: (usuarioId, fecha, AsistenciaStatus status, int minutos) => tocados.add(fecha),
          ),
        ),
      ),
    ),
  ));
  return tocados;
}

Future<void> _tocarDia(WidgetTester tester, int dia) async {
  // Las celdas de los días: el InkWell de cada código, de lunes a viernes.
  final celdas = find.byWidgetPredicate(
    (widget) => widget is InkWell && widget.child.runtimeType.toString() == '_CodigoChip',
  );
  expect(celdas, findsNWidgets(5));
  await tester.tap(celdas.at(dia), warnIfMissed: false);
  await tester.pump();
}

void main() {
  setUpAll(() => initializeDateFormatting('es_ES'));

  test('lee de qué días es cada fila', () {
    expect(_practicante.isPracticante, isTrue);
    expect(_practicante.cambioAEmpleado, DateTime(2026, 12, 16));
    expect(_practicante.inicioContratacion, DateTime(2026, 12, 15));
    expect(_practicante.codigosPorDia['2026-12-15'], 'B');
    expect(_practicante.esDeEstaFila(DateTime(2026, 12, 15)), isTrue);
    expect(_practicante.esDeEstaFila(DateTime(2026, 12, 16)), isFalse);

    expect(_empleado.esDeEstaFila(DateTime(2026, 12, 15)), isFalse);
    expect(_empleado.esDeEstaFila(DateTime(2026, 12, 16)), isTrue);
    expect(_empleado.esDeEstaFila(DateTime(2026, 12, 18, 13)), isTrue);
  });

  test('las filas de siempre no traen límites', () {
    final normal = _fila({'is_practicante': false, 'dias': <Object?>[]});
    expect((normal.desde, normal.hasta, normal.cambioAEmpleado, normal.inicioContratacion), (null, null, null, null));
    expect(normal.esDeEstaFila(DateTime(2020)), isTrue);
  });

  testWidgets('la fila de practicante solo deja corregir sus días, no la B', (tester) async {
    final tocados = await _mostrar(tester, _practicante);
    expect(find.text('Inició contratación el martes 15 de diciembre'), findsOneWidget);

    await _tocarDia(tester, 0); // lunes: suyo
    await _tocarDia(tester, 1); // martes: la B
    await _tocarDia(tester, 4); // viernes: de la fila de empleado
    expect(tocados, [DateTime(2026, 12, 14)]);
  });

  testWidgets('en proceso sin alta: la B no se corrige y los demás días sí', (tester) async {
    final tocados = await _mostrar(tester, _enProceso);
    expect(find.text('Inició contratación el miércoles 16 de diciembre'), findsOneWidget);

    await _tocarDia(tester, 2); // miércoles: la B
    await _tocarDia(tester, 3);
    expect(tocados, [DateTime(2026, 12, 17)]);
  });

  testWidgets('la fila de empleado solo deja corregir desde su ingreso', (tester) async {
    final tocados = await _mostrar(tester, _empleado);
    expect(find.text('Pasó a empleado el miércoles 16 de diciembre'), findsOneWidget);

    await _tocarDia(tester, 0);
    await _tocarDia(tester, 2);
    expect(tocados, [DateTime(2026, 12, 16)]);
  });
}
