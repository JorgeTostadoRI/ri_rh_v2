import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:provider/provider.dart';
import 'package:ri_rh_v2/data/services/api/models/reportes/incidencia_nomina/reporte_incidencia_nomina_response.dart';
import 'package:ri_rh_v2/domain/models/reportes/horas_extra_semana.dart';
import 'package:ri_rh_v2/domain/models/reportes/reporte_incidencia_nomina.dart';
import 'package:ri_rh_v2/ui/core/themes/app_theme_provider.dart';
import 'package:ri_rh_v2/ui/reportes/widgets/incidencia_nomina_table.dart';

Map<String, Object?> _json({bool conDetalle = true}) => {
  'id': 1,
  'username': 'juan',
  'nombre': 'Juan',
  'full_name': 'Juan Pérez',
  'is_practicante': false,
  'departamento': null,
  'dias': <Object?>[],
  'minutes_late': 0,
  // El backend manda enteros cuando no hay medias horas.
  'extra_hours': 13,
  if (conDetalle) ...{
    'extra_hours_reales': 18,
    'horas_extra_semanas': [
      {
        'semana': '2026-12-07',
        'saldo_anterior': 0,
        'reales': [6, 0, 5, 4, 3, 0, 0],
        'reporte': [4, 0, 4, 4, 1, 0, 0],
        'saldo': 5,
      },
    ],
  },
};

ReporteIncidenciaNominaItem _delJson(Map<String, Object?> json) => ReporteIncidenciaNominaItem.fromApiModel(
  ReporteIncidenciaNominaResponseItem.fromJson(json),
  departamentos: [],
);

ReporteIncidenciaNominaItem _item({
  double extra = 0,
  double? reales,
  List<HorasExtraSemana> semanas = const [],
}) => ReporteIncidenciaNominaItem(
  id: 2,
  username: 'ana',
  fullName: 'Ana López',
  isPracticante: false,
  codigosPorDia: {},
  statusPorDia: {},
  minutesLatePorDia: {},
  minutesLate: 0,
  extraHours: extra,
  extraHoursReales: reales,
  horasExtraSemanas: semanas,
);

Future<void> _mostrar(
  WidgetTester tester,
  ReporteIncidenciaNominaItem item, {
  void Function(int, DateTime, double)? onEditHorasExtra,
  Size tamano = const Size(1400, 900),
  DateTimeRange? semanaDeNomina,
}) async {
  tester.view.physicalSize = tamano;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final tema = AppThemeProvider();
  await tester.pumpWidget(ChangeNotifierProvider.value(
    value: tema,
    child: MaterialApp(
      theme: tema.appTheme,
      home: Scaffold(
        body: SingleChildScrollView(
          child: IncidenciaNominaTable(
            dates: [DateTime(2026, 12, 7)],
            items: [item],
            onEditHorasExtra: onEditHorasExtra,
            semanaDeNomina: semanaDeNomina,
          ),
        ),
      ),
    ),
  ));
}

void main() {
  setUpAll(() => initializeDateFormatting('es_ES'));

  test('lee el detalle de horas extra que manda el backend', () {
    final item = _delJson(_json());
    expect((item.extraHours, item.extraHoursReales), (13, 18));
    final semana = item.horasExtraSemanas.single;
    expect(semana.semana, DateTime(2026, 12, 7));
    expect(semana.reales, [6, 0, 5, 4, 3, 0, 0]);
    expect(semana.reporte, [4, 0, 4, 4, 1, 0, 0]);
    expect((semana.saldoAnterior, semana.saldo), (0, 5));
  });

  test('lee hasta qué día va la semana de horas extra', () {
    expect(_delJson(_json()).horasExtraSemanas.single.hasta, isNull);
    final json = _json();
    ((json['horas_extra_semanas']! as List).single as Map)['hasta'] = '2026-12-30';
    expect(_delJson(json).horasExtraSemanas.single.hasta, DateTime(2026, 12, 30));
  });

  test('sigue funcionando si el backend todavía no manda el detalle', () {
    final item = _delJson(_json(conDetalle: false));
    expect((item.extraHours, item.extraHoursReales), (13, null));
    expect(item.horasExtraSemanas, isEmpty);
  });

  testWidgets('muestra las del reporte, lo que hizo y lo que pasa a la siguiente', (tester) async {
    await _mostrar(tester, _delJson(_json()));
    expect(find.text('13 h'), findsOneWidget);
    expect(find.text('Hizo 18 h · 5 h pasan a la siguiente semana'), findsOneWidget);
  });

  HorasExtraSemana semana({double anterior = 0, List<double> reales = const [0, 0, 0, 0, 0, 0, 0], double saldo = 0}) =>
      HorasExtraSemana(
        semana: DateTime(2026, 12, 14),
        saldoAnterior: anterior,
        reales: reales,
        reporte: const [4, 1, 0, 0, 0, 0, 0],
        saldo: saldo,
      );

  testWidgets('la semana siguiente dice de dónde vienen, no "Hizo 0 h"', (tester) async {
    await _mostrar(tester, _item(extra: 5, reales: 0, semanas: [semana(anterior: 5)]));
    expect(find.text('5 h de la semana anterior'), findsOneWidget);
    expect(find.textContaining('Hizo'), findsNothing);
  });

  testWidgets('si además hizo horas esa semana, salen las dos cosas', (tester) async {
    await _mostrar(tester, _item(extra: 13, reales: 3, semanas: [semana(anterior: 13, saldo: 3)]));
    expect(
      find.text('Hizo 3 h · 13 h de la semana anterior · 3 h pasan a la siguiente semana'),
      findsOneWidget,
    );
  });

  testWidgets('sin nada movido ni guardado se ve como siempre', (tester) async {
    await _mostrar(tester, _item(extra: 2.5, reales: 2.5));
    expect(find.text('2.5 h'), findsOneWidget);
    expect(find.textContaining('Hizo'), findsNothing);
    expect(find.textContaining('semana'), findsNothing);
  });

  testWidgets('horas acomodadas en un día en que no hizo', (tester) async {
    await _mostrar(tester, _item(extra: 2, reales: 0));
    expect(find.text('Hizo 0 h'), findsOneWidget);
  });

  for (final tamano in const [Size(1400, 900), Size(380, 700)]) {
    testWidgets('el clic abre el detalle por día (${tamano.width.toInt()})', (tester) async {
      await _mostrar(tester, _delJson(_json()), tamano: tamano);
      await tester.ensureVisible(find.text('13 h'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('13 h'));
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      final ventana = find.byType(AlertDialog);
      Finder en(String texto) => find.descendant(of: ventana, matching: find.text(texto));
      expect(en('Horas extra de Juan Pérez'), findsOneWidget);
      expect(en('Semana del 07/12/2026 al 13/12/2026'), findsOneWidget);
      expect(en('18 h'), findsOneWidget);
      expect(en('13 h'), findsOneWidget);
      expect(en('Traía guardadas: 0 h'), findsOneWidget);
      expect(en('Quedan para la siguiente semana: 5 h'), findsOneWidget);
      expect(en('Estas horas se pagan en el PDF de la semana siguiente.'), findsOneWidget);
    });
  }

  // Lo que hizo alguien en la transición a jueves-miércoles: 3 h el martes
  // 29, 2 h el jueves 31 y 2 h el lunes 4. Viendo del 28 de diciembre al 3
  // de enero, la tabla suma 5 h (el lunes 4 queda fuera).
  ReporteIncidenciaNominaItem transicion() => _item(extra: 5, reales: 5, semanas: [
    HorasExtraSemana(
      semana: DateTime(2026, 12, 28),
      hasta: DateTime(2026, 12, 30),
      saldoAnterior: 0,
      reales: const [0, 3, 0, 0, 0, 0, 0],
      reporte: const [0, 3, 0, 0, 0, 0, 0],
      saldo: 0,
    ),
    HorasExtraSemana(
      semana: DateTime(2026, 12, 31),
      hasta: DateTime(2027, 1, 6),
      saldoAnterior: 0,
      // Por día de la semana (0 = lunes): jueves 31 y lunes 4 de enero.
      reales: const [2, 0, 0, 2, 0, 0, 0],
      reporte: const [2, 0, 0, 2, 0, 0, 0],
      saldo: 0,
    ),
  ]);

  Future<List<List<Text>> Function(int)> abrirDetalle(WidgetTester tester) async {
    await tester.tap(find.text('5 h'));
    await tester.pumpAndSettle();
    final tablas = find.descendant(of: find.byType(AlertDialog), matching: find.byType(Table));
    return (int tabla) => [
      for (final renglon in tester.widget<Table>(tablas.at(tabla)).children)
        [for (final celda in renglon.children) (celda as Padding).child! as Text],
    ];
  }

  List<String> textos(List<Text> fila) => [for (final texto in fila) texto.data!];

  testWidgets('semana de jueves a miércoles: los días en su orden; la del 28 solo hasta el miércoles 30', (tester) async {
    await _mostrar(tester, transicion());
    final tabla = await abrirDetalle(tester);

    expect(find.text('Semana del 28/12/2026 al 30/12/2026'), findsOneWidget);
    expect(textos(tabla(0)[0]), ['', 'L', 'M', 'M', 'Total']);
    expect(textos(tabla(0)[1]), ['Hizo', '', '3', '', '3 h']);

    expect(find.text('Semana del 31/12/2026 al 06/01/2027'), findsOneWidget);
    expect(textos(tabla(1)[0]), ['', 'J', 'V', 'S', 'D', 'L', 'M', 'M', 'Total']);
    expect(textos(tabla(1)[1]), ['Hizo', '2', '', '', '', '2', '', '', '4 h']);
    // Sin una semana de nómina completa elegida (un día, un rango suelto)
    // no hay nada en gris.
    expect(find.textContaining('En gris'), findsNothing);
  });

  testWidgets('viendo la semana del 28 completa, del 4 al 6 de enero salen en gris y se explica', (tester) async {
    await _mostrar(
      tester,
      transicion(),
      semanaDeNomina: DateTimeRange(start: DateTime(2026, 12, 28), end: DateTime(2027, 1, 3)),
    );
    final tabla = await abrirDetalle(tester);

    expect(find.text('En gris, del 4 al 6 de enero: fuera de esta semana de nómina; sus 2 h no se suman en la tabla.'),
        findsOneWidget);
    // La del 28 cae completa en la semana: nada en gris.
    final normal = tabla(0)[0][1].style!.color;
    expect({for (final texto in tabla(0)[0]) texto.style!.color}, {normal});
    // La del 31: J V S D normales; L M M (4, 5 y 6 de enero) en gris.
    final encabezado = tabla(1)[0];
    expect({for (final texto in encabezado.sublist(1, 5)) texto.style!.color}, {normal});
    final gris = encabezado[5].style!.color;
    expect(gris, isNot(normal));
    expect({for (final texto in encabezado.sublist(5, 8)) texto.style!.color}, {gris});
    expect(tabla(1)[1][5].data, '2');
    expect(tabla(1)[1][5].style!.color, gris);
  });

  testWidgets('el lápiz edita las horas que hizo, no las del reporte', (tester) async {
    double? editar;
    await _mostrar(tester, _delJson(_json()), onEditHorasExtra: (_, _, horas) => editar = horas);
    // La tabla se desliza de lado: el lápiz va al final.
    await tester.ensureVisible(find.byType(IconButton));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(IconButton));
    expect(editar, 18);
  });
}
