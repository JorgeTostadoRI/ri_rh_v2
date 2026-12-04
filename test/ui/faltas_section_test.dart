// Reclutamiento > Faltas (solo RH): faltas injustificadas en 30 días; con 4
// o más se pide la vacante de reemplazo a nombre del jefe directo.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ri_rh_v2/data/repositories/vacantes/vacantes_repository.dart';
import 'package:ri_rh_v2/data/services/logger/app_logger.dart';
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

  testWidgets('ya pedida dice en qué va en lugar del botón', (tester) async {
    await abrir(tester, [_persona('Ya Pedida', 5, vacante: (id: 3, estatus: 'pendiente'))]);

    expect(find.text('Vacante solicitada (pendiente de Dirección)'), findsOneWidget);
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
}
