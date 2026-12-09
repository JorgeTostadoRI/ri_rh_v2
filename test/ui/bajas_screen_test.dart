// Sección "Bajas" (feat/2207, solo el líder de RH): todos los que se están
// dando de baja, sus pasos y documentos, y los botones para llevar el
// proceso desde ahí (con los mismos diálogos de Empleados y Practicantes).
import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:provider/provider.dart';
import 'package:ri_rh_v2/data/repositories/auth/auth_repository.dart';
import 'package:ri_rh_v2/data/repositories/bajas/bajas_repository.dart';
import 'package:ri_rh_v2/data/repositories/bajas/bajas_repository_local.dart';
import 'package:ri_rh_v2/data/repositories/empleados/empleados_repository.dart';
import 'package:ri_rh_v2/data/repositories/incidencias/incidencias_repository.dart';
import 'package:ri_rh_v2/data/repositories/practicantes/practicantes_repository.dart';
import 'package:ri_rh_v2/data/repositories/vacantes/vacantes_repository.dart';
import 'package:ri_rh_v2/data/services/logger/app_logger.dart';
import 'package:ri_rh_v2/domain/models/bajas/baja.dart';
import 'package:ri_rh_v2/domain/models/base_empleado/base_empleado.dart';
import 'package:ri_rh_v2/domain/models/empleados/empleado.dart';
import 'package:ri_rh_v2/domain/models/practicante/practicante.dart';
import 'package:ri_rh_v2/domain/models/puestos/puesto.dart';
import 'package:ri_rh_v2/domain/models/universidad/universidad.dart';
import 'package:ri_rh_v2/routing/routes.dart';
import 'package:ri_rh_v2/ui/bajas/viewmodels/bajas_viewmodel.dart';
import 'package:ri_rh_v2/ui/bajas/widgets/baja_card.dart';
import 'package:ri_rh_v2/ui/bajas/widgets/bajas_screen.dart';
import 'package:ri_rh_v2/ui/core/viewmodels/notification_viewmodel.dart';
import 'package:ri_rh_v2/utils/result.dart';

class _Log implements AppLogger {
  @override
  dynamic noSuchMethod(Invocation invocation) => null;
}

/// Sin sesión: NotificationViewmodel no consulta nada.
class _SinSesion extends AuthRepository {
  @override
  dynamic noSuchMethod(Invocation invocation) => null;
  @override
  Future<bool> get isAuthenticated => Future.value(false);
  @override
  Future<bool> get isRH => Future.value(false);
}

class _NoUsado implements IncidenciasRepository, VacantesRepository {
  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError();
}

BaseEmpleado _base(int id, String nombre) => BaseEmpleado(
  id: id,
  nombre: nombre,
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

Empleado _empleado(int id, String nombre, EmpleadoEstatus estatus) => Empleado(
  base: _base(id, nombre),
  escolaridad: Escolaridad.preparatoria,
  montoRetencionInfonavit: 0,
  estatus: estatus,
  alta: const AltaEmpleo(),
  baja: const BajaEmpleo(),
);

class _Empleados implements EmpleadosRepository {
  final cambios = <(int, EmpleadoEstatus, List<PlatformFile?>)>[];

  @override
  Future<Result<List<Empleado>>> getEmpleados() async => Result.ok([
    _empleado(2, 'Jorge Ramírez Salas', EmpleadoEstatus.procesoFiniquito),
    _empleado(4, 'Pedro Castro Ruiz', EmpleadoEstatus.procesoFiniquito),
    _empleado(20, 'Juan Pérez López', EmpleadoEstatus.activo),
  ]);

  @override
  void invalidateCache() {}

  @override
  Future<Result<String>> cambiarEstatus(
    int empleadoId,
    EmpleadoEstatus nuevoEstatus, {
    String? motivoBaja,
    DateTime? fechaBaja,
    PlatformFile? cartaRenuncia,
    PlatformFile? finiquitoFirmado,
    PlatformFile? bajaImss,
    PlatformFile? comprobanteTransferencia,
    PlatformFile? convenioTerminacion,
  }) async {
    cambios.add((
      empleadoId,
      nuevoEstatus,
      [cartaRenuncia, finiquitoFirmado, bajaImss, comprobanteTransferencia, convenioTerminacion],
    ));
    return const Result.ok('Estatus actualizado correctamente');
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError();
}

class _Practicantes implements PracticantesRepository {
  @override
  Future<Result<List<Practicante>>> getPracticantes() async => Result.ok([
    Practicante(
      base: _base(7, 'Diego Luna Pérez'),
      type: TypePracticante.practicante,
      university: const Universidad(nombre: 'Universidad Tecnológica', direccion: '', numeroContacto: ''),
      alta: const AltaPracticante(),
      status: StatusPracticante.procesoBaja,
    ),
  ]);

  @override
  void invalidateCache() {}

  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError();
}

/// Tarda en contestar, como el servidor: para cambiar de pestaña a media carga.
class _BajasLentas implements BajasRepository {
  Baja _baja(int id, String nombre, String estatus) => Baja(
    tipo: TipoBaja.empleado, id: id, nombre: nombre, puesto: 'Técnico', estatus: estatus, motivoBaja: 'Renuncia',
    documentos: const [], pasos: const [], faltantes: const [],
  );

  @override
  Future<Result<List<Baja>>> getBajas(VistaBajas vista) async {
    await Future<void>.delayed(const Duration(milliseconds: 20));
    return Result.ok([
      vista == VistaBajas.enProceso ? _baja(1, 'En proceso', 'proceso_finiquito') : _baja(2, 'Terminada', 'finiquitado'),
    ]);
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError();
}

/// Cuenta cuántas veces se pide la lista al servidor.
class _BajasContadas extends BajasRepositoryLocal {
  int pedidas = 0;

  @override
  Future<Result<List<Baja>>> getBajas(VistaBajas vista) {
    pedidas++;
    return super.getBajas(vista);
  }
}

PlatformFile _pdf(String nombre) => PlatformFile(name: '$nombre.pdf', size: 4, bytes: Uint8List.fromList([1, 2, 3, 4]));

Finder _tarjeta(String nombre) => find.ancestor(of: find.text(nombre), matching: find.byType(BajaCard));

void main() {
  setUpAll(() => initializeDateFormatting('es_ES'));

  test('cambiar de pestaña mientras carga muestra la pestaña correcta', () async {
    final vm = BajasViewmodel(
      log: _Log(),
      bajasRepository: _BajasLentas(),
      empleadosRepository: _Empleados(),
      practicantesRepository: _Practicantes(),
    );
    vm.load.execute();
    // Todavía cargando "En proceso".
    vm.cambiarVista(VistaBajas.terminadas);
    await Future<void>.delayed(const Duration(milliseconds: 100));
    expect(vm.bajas.map((baja) => baja.nombre), ['Terminada']);

    vm.cambiarVista(VistaBajas.enProceso);
    await Future<void>.delayed(const Duration(milliseconds: 100));
    expect(vm.bajas.map((baja) => baja.nombre), ['En proceso']);
  });

  late BajasViewmodel viewmodel;
  late _Empleados empleados;

  Future<void> abrir(WidgetTester tester) async {
    tester.view.physicalSize = const Size(1400, 3000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    empleados = _Empleados();
    viewmodel = BajasViewmodel(
      log: _Log(),
      bajasRepository: BajasRepositoryLocal(),
      empleadosRepository: empleados,
      practicantesRepository: _Practicantes(),
    );
    await tester.pumpWidget(MultiProvider(
      providers: [
        ChangeNotifierProvider<AuthRepository>.value(value: _SinSesion()),
        ChangeNotifierProvider(
          create: (_) => NotificationViewmodel(
            log: _Log(),
            authRepository: _SinSesion(),
            incidenciasRepository: _NoUsado(),
            empleadosRepository: empleados,
            vacantesRepository: _NoUsado(),
            bajasRepository: BajasRepositoryLocal(),
          ),
        ),
      ],
      child: MaterialApp(home: BajasScreen(viewmodel: viewmodel)),
    ));
    await tester.pumpAndSettle();
  }

  testWidgets('muestra a todos los que están en proceso, con sus pasos y documentos', (tester) async {
    await abrir(tester);

    expect(find.byType(BajaCard), findsNWidgets(5));
    // El mismo estatus que en Empleados y Practicantes.
    expect(find.text('EN PROCESO DE FINIQUITO'), findsNWidgets(3));
    expect(find.textContaining('No renovado · vence'), findsOneWidget);
    expect(find.text('EN PROCESO DE BAJA'), findsOneWidget);
    // Sin etiqueta "Pendiente": el número del menú cuenta los formatos por llenar.
    expect(find.text('Pendiente'), findsNothing);

    // Los documentos que faltan, en rojo.
    final laura = _tarjeta('Laura Méndez Ortiz');
    expect(find.descendant(of: laura, matching: find.byTooltip('Falta subirlo')), findsNWidgets(5));
    expect(find.descendant(of: laura, matching: find.textContaining('Causa: se elige en el formato de baja', findRichText: true)), findsOneWidget);
  });

  testWidgets('filtra por tipo y busca por nombre', (tester) async {
    await abrir(tester);

    await tester.tap(find.text('Practicantes'));
    await tester.pumpAndSettle();
    expect(find.byType(BajaCard), findsOneWidget);
    expect(find.text('Diego Luna Pérez'), findsOneWidget);
    expect(find.text('Dar de baja'), findsOneWidget);

    await tester.tap(find.text('Todos'));
    await tester.enterText(find.widgetWithText(TextField, 'Buscar por nombre'), 'jorge');
    await tester.pumpAndSettle();
    expect(find.byType(BajaCard), findsOneWidget);
    expect(find.text('Jorge Ramírez Salas'), findsOneWidget);
  });

  testWidgets('con los documentos ya subidos se finiquita sin volver a pedirlos', (tester) async {
    await abrir(tester);

    // Jorge ya tenía 3; se suben los 2 que faltan desde la sección.
    await viewmodel.subirDocumentos.execute((
      empleadoId: 2,
      archivos: {'comprobante_transferencia_finiquito': _pdf('comprobante'), 'convenio_terminacion': _pdf('convenio')},
    ));
    await tester.pumpAndSettle();
    final jorge = _tarjeta('Jorge Ramírez Salas');
    expect(find.descendant(of: jorge, matching: find.byTooltip('Falta subirlo')), findsNothing);

    await tester.tap(find.descendant(of: jorge, matching: find.text('Marcar como finiquitado')));
    await tester.pumpAndSettle();
    expect(find.text('Carta de renuncia (ya subido)'), findsOneWidget);
    expect(find.text('Convenio de terminación (ya subido)'), findsOneWidget);
    await tester.tap(find.text('Confirmar'));
    await tester.pumpAndSettle();

    final (id, estatus, archivos) = empleados.cambios.single;
    expect(id, 2);
    expect(estatus, EmpleadoEstatus.finiquitado);
    expect(archivos.every((archivo) => archivo == null), isTrue);
  });

  testWidgets('los botones no dependen del paso: finiquitar y abandono a quien está en proceso de finiquito', (tester) async {
    await abrir(tester);

    Finder boton(String nombre, String texto) =>
        find.descendant(of: _tarjeta(nombre), matching: find.text(texto));

    // Pedro (no renovado) espera el finiquito y aun así tiene los de Empleados.
    for (final nombre in ['Pedro Castro Ruiz', 'Jorge Ramírez Salas']) {
      expect(boton(nombre, 'Subir documentos'), findsOneWidget);
      expect(boton(nombre, 'Marcar como finiquitado'), findsOneWidget);
      expect(boton(nombre, 'Forzar baja por abandono'), findsOneWidget);
    }
    // Ana todavía no vence (sigue activa): solo el formato y sus documentos.
    expect(boton('Ana Torres Vega', 'Ver formato de baja'), findsOneWidget);
    expect(find.descendant(of: _tarjeta('Jorge Ramírez Salas'), matching: find.textContaining('Causa: Renuncia voluntaria', findRichText: true)), findsOneWidget);
    expect(boton('Ana Torres Vega', 'Subir documentos'), findsOneWidget);
    expect(boton('Ana Torres Vega', 'Marcar como finiquitado'), findsNothing);
    expect(boton('Ana Torres Vega', 'Forzar baja por abandono'), findsNothing);
  });

  testWidgets('entrar y salir de diálogos y del formato no deja la lista cargando ni la recarga de más', (tester) async {
    tester.view.physicalSize = const Size(1400, 3000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final repo = _BajasContadas();
    var viewmodels = 0;
    final router = GoRouter(
      initialLocation: Routes.bajas,
      routes: [
        GoRoute(
          path: Routes.bajas,
          // Como en router.dart: el viewmodel se arma en el builder.
          builder: (context, state) {
            viewmodels++;
            return BajasScreen(
              viewmodel: BajasViewmodel(
                log: _Log(),
                bajasRepository: repo,
                empleadosRepository: _Empleados(),
                practicantesRepository: _Practicantes(),
              ),
            );
          },
          routes: [
            GoRoute(
              path: Routes.formatoBajaDeBaja,
              builder: (context, state) =>
                  Scaffold(body: TextButton(onPressed: () => context.pop(), child: const Text('Regresar'))),
            ),
          ],
        ),
      ],
    );
    await tester.pumpWidget(MultiProvider(
      providers: [
        ChangeNotifierProvider<AuthRepository>.value(value: _SinSesion()),
        ChangeNotifierProvider(
          create: (_) => NotificationViewmodel(
            log: _Log(),
            authRepository: _SinSesion(),
            incidenciasRepository: _NoUsado(),
            empleadosRepository: _Empleados(),
            vacantesRepository: _NoUsado(),
            bajasRepository: repo,
          ),
        ),
      ],
      child: MaterialApp.router(routerConfig: router),
    ));
    await tester.pumpAndSettle();
    expect(repo.pedidas, 1);
    expect(find.byType(BajaCard), findsNWidgets(5));

    // Solo empleados, y se busca a Laura.
    await tester.tap(find.text('Empleados'));
    await tester.enterText(find.widgetWithText(TextField, 'Buscar por nombre'), 'laura');
    await tester.pumpAndSettle();
    expect(find.byType(BajaCard), findsOneWidget);

    // Iniciar baja y cancelar: no se vuelve a pedir nada.
    await tester.tap(find.text('Iniciar baja'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cancelar'));
    await tester.pumpAndSettle();
    expect(repo.pedidas, 1);

    // Elegir a alguien y cancelar el diálogo de proceso de finiquito: tampoco.
    await tester.tap(find.text('Iniciar baja'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Juan Pérez López'));
    await tester.pumpAndSettle();
    expect(find.text('Pasar a proceso de finiquito'), findsOneWidget);
    await tester.tap(find.text('Cancelar'));
    await tester.pumpAndSettle();
    expect(repo.pedidas, 1);
    expect(find.byType(BajaCard), findsOneWidget);

    // Subir documentos y cancelar: tampoco.
    await tester.tap(find.text('Subir documentos'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cancelar'));
    await tester.pumpAndSettle();
    expect(repo.pedidas, 1);

    // Al formato y de regreso: una sola recarga, y se queda el filtro y la búsqueda.
    await tester.tap(find.text('Llenar formato de baja'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Regresar'));
    await tester.pumpAndSettle();
    expect(repo.pedidas, 2);
    expect(find.byType(CircularProgressIndicator), findsNothing);
    expect(find.byType(BajaCard), findsOneWidget);
    expect(find.text('Laura Méndez Ortiz'), findsOneWidget);

    // Otra vez, para ver que no se acumulan.
    await tester.tap(find.text('Llenar formato de baja'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Regresar'));
    await tester.pumpAndSettle();
    expect(repo.pedidas, 3);
    expect(find.byType(BajaCard), findsOneWidget);

    // Terminadas y de regreso a En proceso: ya estaban cargadas.
    await tester.enterText(find.widgetWithText(TextField, 'Buscar por nombre'), '');
    await tester.tap(find.text('Terminadas'));
    await tester.pumpAndSettle();
    expect(find.text('No hay bajas terminadas.'), findsOneWidget);
    await tester.tap(find.text('En proceso'));
    await tester.pumpAndSettle();
    expect(repo.pedidas, 4);
    expect(find.byType(BajaCard), findsNWidgets(4));
    expect(viewmodels, greaterThan(1), reason: 'el router sí arma otros; la pantalla se queda con el primero');
  });

  testWidgets('iniciar baja: se busca a la persona y se piden motivo y fecha', (tester) async {
    await abrir(tester);

    await tester.tap(find.text('Iniciar baja'));
    await tester.pumpAndSettle();
    // Solo los activos: Jorge ya está en proceso.
    expect(find.text('Juan Pérez López'), findsOneWidget);
    expect(find.descendant(of: find.byType(AlertDialog), matching: find.text('Jorge Ramírez Salas')), findsNothing);

    await tester.tap(find.text('Juan Pérez López'));
    await tester.pumpAndSettle();
    expect(find.text('Pasar a proceso de finiquito'), findsOneWidget);
    expect(find.widgetWithText(TextFormField, 'Motivo de la baja'), findsOneWidget);
  });
}
