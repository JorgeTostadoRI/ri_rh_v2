import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';
import 'package:ri_rh_v2/data/repositories/uso_ia/uso_ia_repository.dart';
import 'package:ri_rh_v2/data/repositories/uso_ia/uso_ia_repository_local.dart';
import 'package:ri_rh_v2/data/services/api/api_client.dart';
import 'package:ri_rh_v2/data/services/logger/app_logger.dart';
import 'package:ri_rh_v2/domain/models/uso_ia/uso_ia.dart';
import 'package:ri_rh_v2/ui/uso_ia/viewmodels/uso_ia_viewmodel.dart';
import 'package:ri_rh_v2/ui/uso_ia/widgets/uso_ia_screen.dart';
import 'package:ri_rh_v2/utils/result.dart';

/// Lo que manda /api/rh/uso-ia/ (ver ri_rh/uso_ia.py).
const _json = {
  'modelo': 'gpt-6-sol',
  'precio_entrada_millon_usd': 2.0,
  'precio_salida_millon_usd': 10,
  'periodos': [
    {'clave': 'mes_actual', 'etiqueta': 'Este mes', 'validaciones': 3, 'tokens_entrada': 3500, 'tokens_salida': 600, 'costo_usd': 0.013},
    {'clave': 'mes_anterior', 'etiqueta': 'Mes pasado', 'validaciones': 1, 'tokens_entrada': 4000, 'tokens_salida': 800, 'costo_usd': 0.016},
    {'clave': 'total', 'etiqueta': 'Total', 'validaciones': 5, 'tokens_entrada': 7600, 'tokens_salida': 1410, 'costo_usd': 0},
  ],
  'por_dia': [
    {'fecha': '2026-12-01', 'validaciones': 2, 'tokens_entrada': 1500, 'tokens_salida': 300, 'costo_usd': 0.006},
    {'fecha': '2026-12-02', 'validaciones': 0, 'tokens_entrada': 0, 'tokens_salida': 0, 'costo_usd': 0.0},
  ],
  'ultimas': [
    {
      'id': 9, 'fecha': '2026-12-09T12:00:00-08:00', 'candidato': 'Ana López', 'puesto': 'Soldador',
      'modelo': 'gpt-6-sol', 'tokens_entrada': 2000, 'tokens_salida': 300, 'costo_usd': 0.007,
      'estado': 'valido', 'estado_display': 'Válido',
    },
  ],
};

class _Repo implements UsoIARepository {
  _Repo(this.resultado);

  final Result<UsoIA> resultado;

  @override
  Future<Result<UsoIA>> getUsoIA() async => resultado;

  @override
  Future<bool> puedeVer(int usuarioId) async => true;
}

void main() {
  test('lee la respuesta del backend', () {
    final uso = UsoIA.fromJson(_json);
    expect(uso.periodos.map((p) => p.clave), ['mes_actual', 'mes_anterior', 'total']);
    expect(uso.periodos.first.tokensTotales, 4100);
    expect(uso.periodos.first.costoUsd, 0.013);
    expect(uso.periodos.last.costoUsd, 0.0);
    expect(uso.precioSalidaMillonUsd, 10.0);
    expect(uso.porDia.first.fecha, DateTime(2026, 12, 1));
    expect(uso.porDia.last.tokensTotales, 0);
    expect(uso.ultimas.single.candidato, 'Ana López');
    expect(uso.ultimas.single.estadoTexto, 'Válido');
  });

  test('sin permiso (403) se marca como sin acceso', () async {
    final vm = UsoIAViewmodel(
      log: AppLogger(loggers: const []),
      usoIARepository: _Repo(const Result.error(ApiException('No tienes acceso', 403))),
    );
    await Future<void>.delayed(Duration.zero);
    expect(vm.sinAcceso, isTrue);
    expect(vm.uso, isNull);
  });

  test('con permiso carga el uso', () async {
    final vm = UsoIAViewmodel(
      log: AppLogger(loggers: const []),
      usoIARepository: _Repo(Result.ok(UsoIA.fromJson(_json))),
    );
    await Future<void>.delayed(Duration.zero);
    expect(vm.sinAcceso, isFalse);
    expect(vm.uso?.ultimas, hasLength(1));
  });

  testWidgets('la pantalla se arma con los datos de ejemplo sin desbordarse', (tester) async {
    tester.view.physicalSize = const Size(1400, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final vm = UsoIAViewmodel(log: AppLogger(loggers: const []), usoIARepository: UsoIARepositoryLocal());
    await tester.pumpWidget(MaterialApp(home: UsoIAScreen(viewmodel: vm)));
    await tester.pumpAndSettle();

    expect(find.text('Uso de IA'), findsOneWidget);
    expect(find.text('Este mes'), findsOneWidget);
    expect(find.text('Últimas validaciones'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
