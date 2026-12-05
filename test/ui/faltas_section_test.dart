// Reclutamiento > Faltas (solo RH): faltas injustificadas en 30 días; con 4
// o más se pide la vacante de reemplazo a nombre del jefe directo.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:ri_rh_v2/data/repositories/vacantes/vacantes_repository.dart';
import 'package:ri_rh_v2/data/services/logger/app_logger.dart';
import 'package:ri_rh_v2/routing/routes.dart';
import 'package:ri_rh_v2/ui/core/ui/field_switcher.dart';
import 'package:ri_rh_v2/ui/vacantes/viewmodels/faltas_viewmodel.dart';
import 'package:ri_rh_v2/ui/vacantes/widgets/faltas_section.dart';
import 'package:ri_rh_v2/utils/result.dart';

class _Log implements AppLogger {
  @override
  dynamic noSuchMethod(Invocation invocation) => null;
}

class _Vacantes implements VacantesRepository {
  _Vacantes(this.personas);

  final List<FaltasPersona> personas;

  @override
  Future<Result<Faltas30Dias>> getFaltas30Dias() async =>
      Result.ok((desde: DateTime(2026, 11, 4), hasta: DateTime(2026, 12, 3), umbral: 4, personas: personas));

  @override
  Future<Result<FaltaDia>> getFaltaDia(int usuarioId, DateTime fecha) async => Result.ok((
    fecha: fecha,
    nombre: 'Ana Cuatro',
    estatus: 'absent',
    estatusNombre: 'Falta',
    checadas: const <({String tipoNombre, String hora})>[],
    incidencias: [
      (
        tipo: 'Falta',
        estado: 'Pendiente',
        inicio: DateTime(2026, 11, 10, 8),
        fin: DateTime(2026, 11, 10, 17),
        motivo: 'Cita médica',
      ),
    ],
    correcciones: const <({String campo, String anterior, String nuevo, String editadoPor, DateTime creada})>[],
  ));

  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError();
}

FaltasPersona _persona(
  String nombre,
  int faltas, {
  int? jefeId = 9,
  ({int id, String estatus})? vacante,
}) => (
  usuarioId: nombre.hashCode,
  nombre: nombre,
  tipo: 'empleado',
  puestoId: 1,
  puestoNombre: 'Soldador',
  rol: 'OPERADOR',
  area: 'Produccion',
  turnoId: 1,
  turnoNombre: 'Matutino',
  jefeId: jefeId,
  jefeNombre: jefeId == null ? '' : 'Pedro Jefe',
  faltas: [for (var i = 0; i < faltas; i++) DateTime(2026, 11, 10 + i)],
  vacante: vacante,
);

void main() {
  late List<FaltasPersona> solicitadas;

  Future<void> abrir(WidgetTester tester, List<FaltasPersona> personas) async {
    solicitadas = [];
    tester.view.physicalSize = const Size(1400, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(
            child: FaltasSection(
              viewmodel: FaltasViewmodel(log: _Log(), vacantesRepository: _Vacantes(personas)),
              onSolicitarVacante: solicitadas.add,
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('muestra el periodo, el conteo y las fechas', (tester) async {
    await abrir(tester, [_persona('Ana Tres', 3), _persona('Luis Una', 1)]);

    expect(find.textContaining('del 04/11/2026 al 03/12/2026'), findsOneWidget);
    expect(find.text('3 faltas'), findsOneWidget);
    expect(find.text('1 falta'), findsOneWidget);
    // Cada falta como etiqueta con el día de la semana y la fecha.
    expect(find.text('mar 10 nov'), findsNWidgets(2)); // los dos faltaron ese día
    expect(find.text('mié 11 nov'), findsOneWidget);
    expect(find.text('jue 12 nov'), findsOneWidget);
    expect(find.text('Jefe: Pedro Jefe'), findsNWidgets(2));
    // Con menos de 4 todavía no se pide la vacante.
    expect(find.text('Solicitar vacante'), findsNothing);
  });

  testWidgets('con 4 o más se puede pedir la vacante', (tester) async {
    await abrir(tester, [_persona('Ana Cuatro', 4)]);

    await tester.tap(find.text('Solicitar vacante'));

    expect(solicitadas.single.nombre, 'Ana Cuatro');
  });

  testWidgets('sin jefe directo el botón sale desactivado', (tester) async {
    await abrir(tester, [_persona('Sin Jefe', 4, jefeId: null)]);

    expect(find.text('Sin jefe directo'), findsOneWidget);
    final boton = tester.widget<ElevatedButton>(find.widgetWithText(ElevatedButton, 'Solicitar vacante'));
    expect(boton.onPressed, isNull);
  });

  testWidgets('ya pedida dice que la vacante está abierta en lugar del botón', (tester) async {
    await abrir(tester, [_persona('Ya Pedida', 5, vacante: (id: 3, estatus: 'aceptada'))]);

    expect(find.text('Vacante abierta: inicia al candidato en Pendientes'), findsOneWidget);
    expect(find.text('Solicitar vacante'), findsNothing);
  });

  testWidgets('sin nadie con faltas', (tester) async {
    await abrir(tester, []);
    expect(find.text('Nadie tiene faltas injustificadas en este periodo.'), findsOneWidget);
  });

  testWidgets('las pestañas muestran su número (0 no se muestra)', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: FieldSwitcher(
            selectedIndex: 0,
            onSelected: (_) {},
            options: const ['Pendientes', 'Historial', 'Faltas'],
            contadores: const [2, 0, 1],
          ),
        ),
      ),
    );
    expect(find.text('2'), findsOneWidget);
    expect(find.text('1'), findsOneWidget);
    expect(find.text('0'), findsNothing);
  });

  testWidgets('al tocar la fecha se ve qué pasó ese día y lleva al reporte', (tester) async {
    tester.view.physicalSize = const Size(1400, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final persona = _persona('Ana Cuatro', 4);
    final router = GoRouter(
      routes: [
        GoRoute(
          path: '/',
          builder: (context, state) => Scaffold(
            body: SingleChildScrollView(
              child: FaltasSection(
                viewmodel: FaltasViewmodel(log: _Log(), vacantesRepository: _Vacantes([persona])),
                onSolicitarVacante: (_) {},
              ),
            ),
          ),
        ),
        GoRoute(path: Routes.reportes, builder: (context, state) => Text('reporte ${state.uri.query}')),
      ],
    );
    await tester.pumpWidget(MaterialApp.router(routerConfig: router));
    await tester.pumpAndSettle();

    await tester.tap(find.text('mar 10 nov'));
    await tester.pumpAndSettle();

    expect(find.text('martes 10 de noviembre de 2026'), findsOneWidget);
    expect(find.text('Falta (pendiente)'), findsOneWidget);
    expect(find.text('Motivo: Cita médica'), findsOneWidget);
    expect(find.text('No checó ese día.'), findsOneWidget);

    await tester.tap(find.text('Ver en el reporte'));
    await tester.pumpAndSettle();

    expect(router.state.uri.path, Routes.reportes);
    expect(router.state.uri.queryParameters, {
      'fecha': '2026-11-10',
      'usuario': '${persona.usuarioId}',
      'nombre': 'Ana Cuatro',
      'volver': Routes.pestanaFaltas,
    });
  });
}
