import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:provider/provider.dart';
import 'package:ri_rh_v2/data/repositories/reportes/reportes_repository.dart';
import 'package:ri_rh_v2/data/services/api/api_client.dart';
import 'package:ri_rh_v2/data/services/logger/app_logger.dart';
import 'package:ri_rh_v2/domain/models/reportes/observaciones_nomina.dart';
import 'package:ri_rh_v2/domain/models/reportes/reporte_asistencia.dart';
import 'package:ri_rh_v2/domain/models/reportes/reporte_incidencia_nomina.dart';
import 'package:ri_rh_v2/domain/models/reportes/semana_nomina.dart';
import 'package:ri_rh_v2/ui/core/themes/app_theme_provider.dart';
import 'package:ri_rh_v2/ui/reportes/viewmodels/reporte_incidencia_nomina_viewmodel.dart';
import 'package:ri_rh_v2/ui/reportes/widgets/observaciones_nomina_dialog.dart';
import 'package:ri_rh_v2/utils/result.dart';

final _lunes = DateTime(2026, 12, 7);

/// Semana de nómina del rango como la manda el backend antes del cambio a
/// jueves-miércoles: de lunes a domingo, completa desde el lunes hasta al
/// menos el viernes; null si el rango abarca más de una.
SemanaNomina? _semanaDeLunes(DateTime start, DateTime end) {
  final lunes = DateTime(start.year, start.month, start.day - (start.weekday - DateTime.monday));
  final domingo = lunes.add(const Duration(days: 6));
  if (end.isAfter(domingo)) return null;
  return SemanaNomina(
    inicio: lunes,
    fin: domingo,
    completa: start == lunes && !end.isBefore(lunes.add(const Duration(days: 4))),
  );
}

class _Repo extends ReportesRepository {
  _Repo(this.observaciones);

  ObservacionesNomina observaciones;
  final guardados = <String>[];
  // Como un backend que todavía no deja guardar después del correo.
  bool rechazar = false;
  bool fallarAlCargar = false;
  SemanaNomina? Function(DateTime start, DateTime end) semanaDe = _semanaDeLunes;
  DateTime? semanaActualFin;
  // Si no es null, el reporte no responde hasta que se complete.
  Completer<void>? pausa;

  @override
  Future<Result<ReporteIncidenciaNomina>> getReporteIncidenciaNomina(DateTime start, DateTime end) async {
    await pausa?.future;
    return Result.ok(ReporteIncidenciaNomina(
      dates: [start],
      items: [],
      semana: semanaDe(start, end),
      semanaActualFin: semanaActualFin,
    ));
  }

  @override
  Future<Result<ObservacionesNomina>> getObservacionesNomina(DateTime semana) async {
    if (fallarAlCargar) return Result.error(Exception('sin red'));
    return Result.ok(observaciones);
  }

  @override
  Future<Result<ObservacionesNomina>> guardarObservacionesNomina({
    required DateTime semana,
    required String texto,
  }) async {
    if (rechazar) {
      return Result.error(const ApiException(
        '',
        409,
        data: {'message': 'El correo de nómina de esta semana ya se envió; las observaciones ya no se pueden cambiar.'},
      ));
    }
    guardados.add(texto);
    observaciones = observaciones.copyWith(texto: texto, editadoPor: 'Kenia');
    return Result.ok(observaciones);
  }

  @override
  Future<Result<ReporteAsistencia>> getReporteAsistencia(DateTime start, DateTime end) => throw UnimplementedError();

  @override
  Future<Result<void>> corregirAsistencia({
    required int usuarioId,
    required DateTime fecha,
    required String campo,
    required String valor,
  }) => throw UnimplementedError();

  @override
  Future<Result<String?>> generarReporteIncidenciaNomina({required DateTime date, required bool force}) =>
      throw UnimplementedError();
}

Future<ReporteIncidenciaNominaViewmodel> _mostrar(WidgetTester tester, _Repo repo, {DateTimeRange? rango}) async {
  tester.view.physicalSize = const Size(1200, 900);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final viewmodel = ReporteIncidenciaNominaViewmodel(
    log: AppLogger(loggers: const []),
    reportesRepository: repo,
  );
  await tester.pump();
  viewmodel.searchRange = rango ?? DateTimeRange(start: _lunes, end: _lunes.add(const Duration(days: 6)));
  await viewmodel.load.execute();
  final tema = AppThemeProvider();
  await tester.pumpWidget(ChangeNotifierProvider.value(
    value: tema,
    child: MaterialApp(
      theme: tema.appTheme,
      home: Scaffold(body: Center(child: ObservacionesNominaBoton(viewmodel: viewmodel))),
    ),
  ));
  await tester.pumpAndSettle();
  return viewmodel;
}

void main() {
  setUpAll(() => initializeDateFormatting('es_ES'));

  test('lee la respuesta del backend', () {
    final o = ObservacionesNomina.fromJson({
      'semana': '2026-12-07',
      'fin': '2026-12-13',
      'texto': 'Juan: permiso especial.',
      'bajas': [
        {'nombre': 'Ana López', 'motivo': 'Renuncia voluntaria'},
      ],
      'enviado': true,
      'enviado_en': '2026-12-11T07:21:00-06:00',
      'editado_por': 'Kenia',
      'actualizado_en': '2026-12-10T10:00:00-06:00',
      'se_envia': '2026-12-11T07:20:00-08:00',
    });
    expect(o.seEnvia, DateTime.parse('2026-12-11T07:20:00-08:00'));
    expect(o.semana, DateTime(2026, 12, 7));
    expect(o.fin, DateTime(2026, 12, 13));
    expect(o.bajas.single.motivo, 'Renuncia voluntaria');
    expect(o.enviado, isTrue);
    expect(o.enviadoEn, isNotNull);
    expect(o.editadoPor, 'Kenia');
  });

  test('título de la semana', () async {
    await initializeDateFormatting('es_ES');
    expect(tituloSemana(DateTime(2026, 12, 7)), 'Semana del 7 al 13 de diciembre');
    // Sin el último día del backend, la semana es de siete días.
    expect(tituloSemana(DateTime(2026, 12, 28)), 'Semana del 28 de diciembre al 3 de enero');
    // La semana corta de la transición acaba el miércoles 30.
    expect(tituloSemana(DateTime(2026, 12, 28), fin: DateTime(2026, 12, 30)), 'Semana del 28 al 30 de diciembre');
    expect(tituloSemana(DateTime(2026, 12, 31), fin: DateTime(2027, 1, 6)), 'Semana del 31 de diciembre al 6 de enero');
  });

  Future<void> terminarDeCargar(ReporteIncidenciaNominaViewmodel viewmodel) async {
    while (viewmodel.load.running) {
      await Future<void>.delayed(Duration.zero);
    }
  }

  Future<ReporteIncidenciaNominaViewmodel> viewmodelCargado(_Repo repo) async {
    final viewmodel = ReporteIncidenciaNominaViewmodel(
      log: AppLogger(loggers: const []),
      reportesRepository: repo,
    );
    await terminarDeCargar(viewmodel);
    return viewmodel;
  }

  Future<void> elegir(ReporteIncidenciaNominaViewmodel viewmodel, DateTime start, DateTime end) async {
    viewmodel.searchRange = DateTimeRange(start: start, end: end);
    await viewmodel.load.execute();
  }

  test('solo hay semana de observaciones si el rango cae en una misma semana', () async {
    final viewmodel = await viewmodelCargado(_Repo(ObservacionesNomina(semana: _lunes)));
    await elegir(viewmodel, DateTime(2026, 12, 9), DateTime(2026, 12, 9));
    expect(viewmodel.semanaDeObservaciones, _lunes);
    expect(viewmodel.isFullWeekSelected, isFalse);
    await elegir(viewmodel, _lunes, DateTime(2026, 12, 13));
    expect(viewmodel.semanaDeObservaciones, _lunes);
    expect(viewmodel.isFullWeekSelected, isTrue);
    await elegir(viewmodel, _lunes, DateTime(2026, 12, 14));
    expect(viewmodel.semanaDeObservaciones, isNull);
    expect(viewmodel.isFullWeekSelected, isFalse);
  });

  test('la semana de jueves a miércoles la decide el backend', () async {
    final jueves = DateTime(2026, 12, 31);
    final repo = _Repo(ObservacionesNomina(semana: jueves))
      ..semanaDe = ((start, end) => SemanaNomina(inicio: jueves, fin: DateTime(2027, 1, 6), completa: true))
      ..semanaActualFin = DateTime(2027, 1, 13);
    final viewmodel = await viewmodelCargado(repo);
    await elegir(viewmodel, jueves, DateTime(2027, 1, 6));

    expect(viewmodel.semanaDeObservaciones, jueves);
    expect(viewmodel.isFullWeekSelected, isTrue);
    expect(viewmodel.ultimoDiaElegible, DateTime(2027, 1, 13));
    expect(tituloSemana(jueves), 'Semana del 31 de diciembre al 6 de enero');

    // Al cambiar el rango se olvida hasta que llegue la del nuevo.
    viewmodel.searchRange = DateTimeRange(start: jueves, end: DateTime(2027, 1, 7));
    expect(viewmodel.semanaDeObservaciones, isNull);
    expect(viewmodel.isFullWeekSelected, isFalse);
    expect(viewmodel.ultimoDiaElegible, DateTime(2027, 1, 13));
  });

  test('si cambia el rango mientras carga, se queda con la semana del rango nuevo', () async {
    final repo = _Repo(ObservacionesNomina(semana: _lunes))..pausa = Completer<void>();
    final viewmodel = ReporteIncidenciaNominaViewmodel(
      log: AppLogger(loggers: const []),
      reportesRepository: repo,
    );
    // La carga inicial (hoy) sigue esperando; el load de este cambio se
    // descarta.
    await elegir(viewmodel, _lunes, DateTime(2026, 12, 13));
    final pausa = repo.pausa!;
    repo.pausa = null;
    pausa.complete();
    await terminarDeCargar(viewmodel);

    expect(viewmodel.reporte.dates, [_lunes]);
    expect(viewmodel.semanaDeObservaciones, _lunes);
    expect(viewmodel.isFullWeekSelected, isTrue);
  });

  bool punto(WidgetTester tester) => tester.widget<Badge>(find.byType(Badge)).isLabelVisible;

  Future<void> abrir(WidgetTester tester) async {
    await tester.tap(find.text('Observaciones'));
    await tester.pumpAndSettle();
  }

  testWidgets('sin observaciones: se agregan desde la ventana, que muestra las bajas', (tester) async {
    final repo = _Repo(ObservacionesNomina(
      semana: _lunes,
      bajas: const [BajaDeLaSemana(nombre: 'Ana López', motivo: 'Renuncia voluntaria')],
    ));
    await _mostrar(tester, repo);
    expect(punto(tester), isFalse);

    await abrir(tester);
    expect(find.text('Observaciones · Semana del 7 al 13 de diciembre'), findsOneWidget);
    expect(find.text('El sistema agrega las bajas de la semana:'), findsOneWidget);
    expect(find.textContaining('Ana López', findRichText: true), findsOneWidget);
    expect(find.textContaining('viernes a las 7:20'), findsOneWidget);

    await tester.enterText(find.byType(TextField), '  Juan Pérez: permiso especial.\nLuis: cambio de turno.  ');
    await tester.tap(find.text('Guardar'));
    await tester.pumpAndSettle();

    expect(repo.guardados, ['Juan Pérez: permiso especial.\nLuis: cambio de turno.']);
    expect(find.byType(AlertDialog), findsNothing);
    expect(find.text('Observaciones guardadas'), findsOneWidget);
    expect(punto(tester), isTrue);

    // Al volver a abrir trae lo guardado y quién lo editó.
    await abrir(tester);
    expect(find.widgetWithText(TextField, 'Juan Pérez: permiso especial.\nLuis: cambio de turno.'), findsOneWidget);
    expect(find.textContaining('Última edición: Kenia.'), findsOneWidget);
  });

  testWidgets('la semana corta va del 28 al 30 y dice que sale el miércoles', (tester) async {
    final lunes28 = DateTime(2026, 12, 28);
    final miercoles30 = DateTime(2026, 12, 30);
    final repo = _Repo(ObservacionesNomina(semana: lunes28, fin: miercoles30, seEnvia: DateTime(2026, 12, 30, 7, 20)))
      ..semanaDe = ((start, end) => SemanaNomina(inicio: lunes28, fin: miercoles30, completa: true));
    final viewmodel = await _mostrar(tester, repo, rango: DateTimeRange(start: lunes28, end: miercoles30));
    expect(viewmodel.isFullWeekSelected, isTrue);
    expect(find.byTooltip('Texto para el correo de nómina del miércoles'), findsOneWidget);

    await abrir(tester);
    expect(find.text('Observaciones · Semana del 28 al 30 de diciembre'), findsOneWidget);
    expect(find.textContaining('Se envían en el correo de nómina del miércoles a las 7:20.'), findsOneWidget);
  });

  testWidgets('cancelar no guarda', (tester) async {
    final repo = _Repo(ObservacionesNomina(semana: _lunes, texto: 'Texto anterior.'));
    await _mostrar(tester, repo);
    expect(punto(tester), isTrue);

    await abrir(tester);
    expect(find.widgetWithText(TextField, 'Texto anterior.'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'Otro.');
    await tester.tap(find.text('Cancelar'));
    await tester.pumpAndSettle();
    expect(repo.guardados, isEmpty);
    expect(find.byType(AlertDialog), findsNothing);
  });

  testWidgets('ya enviado: se pueden seguir editando y avisa que el correo no se vuelve a mandar', (tester) async {
    final repo = _Repo(ObservacionesNomina(
      semana: _lunes,
      texto: 'Juan: permiso especial.',
      enviado: true,
      enviadoEn: DateTime(2026, 12, 11, 7, 21),
    ));
    await _mostrar(tester, repo);
    expect(find.byIcon(LucideIcons.lock), findsNothing);
    expect(find.byTooltip('Ya salieron en el correo de nómina; se pueden seguir editando'), findsOneWidget);

    await abrir(tester);
    expect(find.widgetWithText(TextField, 'Juan: permiso especial.'), findsOneWidget);
    expect(
      find.textContaining(
        'Ya salieron en el correo de nómina del viernes 11 de diciembre a las 7:21. '
        'Si las cambias, el correo no se vuelve a mandar solo.',
      ),
      findsOneWidget,
    );

    await tester.enterText(find.byType(TextField), 'Juan: permiso especial.\nAgregado después del correo.');
    await tester.tap(find.text('Guardar'));
    await tester.pumpAndSettle();

    expect(repo.guardados, ['Juan: permiso especial.\nAgregado después del correo.']);
    expect(find.byType(AlertDialog), findsNothing);
    expect(find.text('Observaciones guardadas'), findsOneWidget);
  });

  testWidgets('si el backend no deja guardar, muestra su mensaje y se queda abierta', (tester) async {
    final repo = _Repo(ObservacionesNomina(semana: _lunes))..rechazar = true;
    await _mostrar(tester, repo);

    await abrir(tester);
    await tester.enterText(find.byType(TextField), 'Tarde.');
    await tester.tap(find.text('Guardar'));
    await tester.pumpAndSettle();

    expect(find.byType(AlertDialog), findsOneWidget);
    expect(find.textContaining('ya se envió; las observaciones ya no se pueden cambiar'), findsOneWidget);
    expect(find.widgetWithText(TextField, 'Tarde.'), findsOneWidget);
    expect(repo.guardados, isEmpty);
  });

  testWidgets('si no habían cargado, las vuelve a pedir al abrir', (tester) async {
    final repo = _Repo(ObservacionesNomina(semana: _lunes, texto: 'Ya cargó.'))..fallarAlCargar = true;
    await _mostrar(tester, repo);

    await abrir(tester);
    expect(find.byType(AlertDialog), findsNothing);
    expect(find.text('No se pudieron cargar las observaciones'), findsOneWidget);

    repo.fallarAlCargar = false;
    await abrir(tester);
    expect(find.widgetWithText(TextField, 'Ya cargó.'), findsOneWidget);
  });
}
