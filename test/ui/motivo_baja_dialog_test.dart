// "Motivo de la baja" al pasar a proceso de finiquito (empleado) o de baja
// (practicante): texto libre y obligatorio; prellenado cuando viene de un
// proceso automático (no renovación, terminación de prácticas).
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:provider/provider.dart';
import 'package:ri_rh_v2/data/repositories/auth/auth_repository.dart';
import 'package:ri_rh_v2/domain/models/base_empleado/base_empleado.dart';
import 'package:ri_rh_v2/domain/models/baja_abandono/revision_abandono.dart';
import 'package:ri_rh_v2/domain/models/credenciales_generadas/credenciales_generadas.dart';
import 'package:ri_rh_v2/domain/models/empleados/empleado.dart';
import 'package:ri_rh_v2/domain/models/practicante/practicante.dart';
import 'package:ri_rh_v2/domain/models/puestos/puesto.dart';
import 'package:ri_rh_v2/domain/models/universidad/universidad.dart';
import 'package:ri_rh_v2/ui/core/ui/baja_abandono_dialog.dart';
import 'package:ri_rh_v2/ui/empleados/viewmodels/empleados_viewmodel.dart';
import 'package:ri_rh_v2/ui/empleados/widgets/empleado_actions_menu.dart';
import 'package:ri_rh_v2/ui/practicantes/viewmodels/practicantes_viewmodel.dart';
import 'package:ri_rh_v2/ui/practicantes/widgets/practicante_actions_menu.dart';
import 'package:ri_rh_v2/utils/command.dart';
import 'package:ri_rh_v2/utils/result.dart';

/// Sin sesión: el menú no ofrece "Regenerar contraseña".
class _SinSesion extends AuthRepository {
  @override
  dynamic noSuchMethod(Invocation invocation) => null;
  @override
  Future<bool> get isAuthenticated => Future.value(false);
  @override
  Future<bool> get isRH => Future.value(false);
}

final _base = BaseEmpleado(
  id: 7,
  nombre: 'Juan Pérez López',
  nacidoEn: DateTime(1995, 3, 14),
  clabeInterbancaria: '012345678901234567',
  numeroContacto: '6621234567',
  contactoEmergencia: '6627654321',
  rfc: 'PELJ950314AB1',
  curp: 'PELJ950314HSRMRS09',
  nss: '12345678901',
  direccion: 'Calle Falsa 123',
  puesto: Puesto(id: 1, nombre: 'Técnico', tipo: TipoPuesto.directo),
  salario: 315.04,
  hasSignature: true,
  files: const BaseEmpleadoFiles(),
);

Empleado _empleado({String sugerido = '', DateTime? fecha}) => Empleado(
  base: _base,
  escolaridad: Escolaridad.preparatoria,
  montoRetencionInfonavit: 0,
  estatus: EmpleadoEstatus.activo,
  alta: const AltaEmpleo(),
  baja: const BajaEmpleo(),
  motivoBajaSugerido: sugerido,
  fechaBajaSugerida: fecha,
);

Practicante _practicante({String sugerido = '', DateTime? fecha}) => Practicante(
  base: _base,
  type: TypePracticante.practicante,
  university: const Universidad(nombre: 'Universidad de Sonora', direccion: '', numeroContacto: ''),
  alta: const AltaPracticante(),
  status: StatusPracticante.alta,
  motivoBajaSugerido: sugerido,
  fechaBajaSugerida: fecha,
);

final _motivo = find.widgetWithText(TextFormField, 'Motivo de la baja');
final _fecha = find.widgetWithText(TextFormField, 'Fecha de baja');

Future<void> _mostrar(WidgetTester tester, Widget menu) async {
  await tester.pumpWidget(ChangeNotifierProvider<AuthRepository>.value(
    value: _SinSesion(),
    child: MaterialApp(home: Scaffold(body: Center(child: menu))),
  ));
  await tester.tap(find.byIcon(LucideIcons.ellipsisVertical));
  await tester.pumpAndSettle();
}

void main() {
  group('Empleado -> proceso de finiquito', () {
    late List<CambiarEstatusEmpleadoParams> enviados;
    late Command1<String, CambiarEstatusEmpleadoParams> cambiarEstatus;

    setUp(() {
      enviados = [];
      cambiarEstatus = Command1((params) async {
        enviados.add(params);
        return const Result.ok('Estatus actualizado correctamente');
      });
    });

    Widget menu(Empleado empleado) => EmpleadoActionsMenu(
      empleado: empleado,
      cambiarEstatus: cambiarEstatus,
      regenerarPassword: Command1<CredencialesGeneradas, int>((_) async => throw UnimplementedError()),
      revisionAbandono: Command1<RevisionAbandono, int>((_) async => throw UnimplementedError()),
      bajaPorAbandono: Command1<void, BajaAbandonoParams>((_) async => throw UnimplementedError()),
    );

    testWidgets('sin motivo ni fecha no se manda; con ellos se manda tal cual', (tester) async {
      await _mostrar(tester, menu(_empleado()));
      await tester.tap(find.text('Pasar a proceso de finiquito'));
      await tester.pumpAndSettle();

      expect(_motivo, findsOneWidget);
      expect(_fecha, findsOneWidget);
      await tester.tap(find.text('Confirmar'));
      await tester.pumpAndSettle();
      expect(find.text('Escribe el motivo de la baja'), findsOneWidget);
      expect(find.text('Fecha requerida'), findsOneWidget);
      expect(enviados, isEmpty);

      await tester.enterText(_motivo, '  Renuncia voluntaria  ');
      await tester.enterText(_fecha, '02/12/26');
      await tester.tap(find.text('Confirmar'));
      await tester.pumpAndSettle();
      expect(enviados.single.nuevoEstatus, EmpleadoEstatus.procesoFiniquito);
      expect(enviados.single.motivoBaja, 'Renuncia voluntaria');
      expect(enviados.single.fechaBaja, DateTime(2026, 12, 2));
      expect(find.byType(AlertDialog), findsNothing);
    });

    testWidgets('si viene de la no renovación llega prellenado', (tester) async {
      await _mostrar(tester, menu(_empleado(
        sugerido: 'No renovación de contrato: No cumplió', fecha: DateTime(2026, 12, 2),
      )));
      await tester.tap(find.text('Pasar a proceso de finiquito'));
      await tester.pumpAndSettle();

      expect(find.text('No renovación de contrato: No cumplió'), findsOneWidget);
      expect(find.text('02/12/26'), findsOneWidget);
      await tester.tap(find.text('Confirmar'));
      await tester.pumpAndSettle();
      expect(enviados.single.motivoBaja, 'No renovación de contrato: No cumplió');
      expect(enviados.single.fechaBaja, DateTime(2026, 12, 2));
    });
  });

  group('Practicante -> proceso de baja', () {
    late List<CambiarEstadoPracticanteParams> enviados;
    late Command1<String, CambiarEstadoPracticanteParams> cambiarEstado;

    setUp(() {
      enviados = [];
      cambiarEstado = Command1((params) async {
        enviados.add(params);
        return const Result.ok('Pasó a proceso de baja.');
      });
    });

    Widget menu(Practicante practicante) => PracticanteActionsMenu(
      practicante: practicante,
      cambiarEstado: cambiarEstado,
      regenerarPassword: Command1<CredencialesGeneradas, int>((_) async => throw UnimplementedError()),
      revisionAbandono: Command1<RevisionAbandono, int>((_) async => throw UnimplementedError()),
      bajaPorAbandono: Command1<void, BajaAbandonoParams>((_) async => throw UnimplementedError()),
    );

    testWidgets('pide el motivo y lo prellena si su jefe contestó "Terminar"', (tester) async {
      await _mostrar(tester, menu(_practicante()));
      await tester.tap(find.text('Pasar a proceso de baja'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Confirmar'));
      await tester.pumpAndSettle();
      expect(find.text('Escribe el motivo de la baja'), findsOneWidget);
      expect(find.text('Fecha requerida'), findsOneWidget);
      expect(enviados, isEmpty);
      await tester.enterText(_motivo, 'Baja por ausentismo');
      await tester.enterText(_fecha, '01/12/26');
      await tester.tap(find.text('Confirmar'));
      await tester.pumpAndSettle();
      expect(enviados.single.nuevoEstado, StatusPracticante.procesoBaja);
      expect(enviados.single.motivoBaja, 'Baja por ausentismo');
      expect(enviados.single.fechaBaja, DateTime(2026, 12, 1));

      enviados.clear();
      await _mostrar(tester, menu(_practicante(
        sugerido: 'Terminación de prácticas: Concluyó', fecha: DateTime(2026, 12, 4),
      )));
      await tester.tap(find.text('Pasar a proceso de baja'));
      await tester.pumpAndSettle();
      expect(find.text('Terminación de prácticas: Concluyó'), findsOneWidget);
      await tester.tap(find.text('Confirmar'));
      await tester.pumpAndSettle();
      expect(enviados.single.motivoBaja, 'Terminación de prácticas: Concluyó');
      expect(enviados.single.fechaBaja, DateTime(2026, 12, 4));
    });
  });

  group('Forzar baja por abandono', () {
    setUpAll(() => initializeDateFormatting('es_ES'));

    Future<void> abrir(WidgetTester tester, {DateTime? fechaBaja}) async {
      await tester.pumpWidget(MaterialApp(home: Scaffold(body: BajaAbandonoDialog(
        id: 7,
        nombre: 'Juan Pérez López',
        fechaBaja: fechaBaja,
        revisionAbandono: Command1<RevisionAbandono, int>(
          (_) async => Result.ok(RevisionAbandono(procede: true, ultimaChecada: DateTime(2026, 11, 27))),
        ),
        bajaPorAbandono: Command1<void, BajaAbandonoParams>((_) async => const Result.ok(null)),
      ))));
      await tester.pumpAndSettle();
    }

    testWidgets('trae la fecha de baja ya capturada', (tester) async {
      await abrir(tester, fechaBaja: DateTime(2026, 12, 1));
      expect(find.text('01/12/26'), findsOneWidget);
      expect(find.text('27/11/26'), findsNothing);
    });

    testWidgets('sin fecha capturada sigue con su última checada', (tester) async {
      await abrir(tester);
      expect(find.text('27/11/26'), findsOneWidget);
    });
  });
}
