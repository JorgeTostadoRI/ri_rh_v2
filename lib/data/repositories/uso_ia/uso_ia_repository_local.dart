import 'package:ri_rh_v2/data/repositories/uso_ia/uso_ia_repository.dart';
import 'package:ri_rh_v2/domain/models/uso_ia/uso_ia.dart';
import 'package:ri_rh_v2/utils/result.dart';

/// Datos de ejemplo para correr la app sin backend.
class UsoIARepositoryLocal implements UsoIARepository {
  @override
  Future<bool> puedeVer(int usuarioId) async => true;

  @override
  Future<Result<UsoIA>> getUsoIA() async {
    final hoy = DateTime.now();
    final dias = [
      for (var d = 1; d <= hoy.day; d++)
        DiaUsoIA(
          fecha: DateTime(hoy.year, hoy.month, d),
          validaciones: d % 3 == 0 ? 2 : (d % 2),
          tokensEntrada: d % 3 == 0 ? 24000 : (d % 2) * 12000,
          tokensSalida: d % 3 == 0 ? 1800 : (d % 2) * 900,
          costoUsd: d % 3 == 0 ? 0.066 : (d % 2) * 0.033,
        ),
    ];
    final mes = dias.fold(
      (v: 0, e: 0, s: 0, c: 0.0),
      (t, d) => (v: t.v + d.validaciones, e: t.e + d.tokensEntrada, s: t.s + d.tokensSalida, c: t.c + d.costoUsd),
    );
    return Result.ok(UsoIA(
      modelo: 'gpt-6-sol',
      precioEntradaMillonUsd: 2,
      precioSalidaMillonUsd: 10,
      periodos: [
        PeriodoUsoIA(
          clave: 'mes_actual', etiqueta: 'Este mes', validaciones: mes.v,
          tokensEntrada: mes.e, tokensSalida: mes.s, costoUsd: mes.c,
        ),
        const PeriodoUsoIA(
          clave: 'mes_anterior', etiqueta: 'Mes pasado', validaciones: 14,
          tokensEntrada: 168000, tokensSalida: 12600, costoUsd: 0.462,
        ),
        PeriodoUsoIA(
          clave: 'total', etiqueta: 'Total', validaciones: mes.v + 40,
          tokensEntrada: mes.e + 480000, tokensSalida: mes.s + 36000, costoUsd: mes.c + 1.32,
        ),
      ],
      porDia: dias,
      ultimas: [
        for (var i = 0; i < 6; i++)
          ValidacionUsoIA(
            id: 100 - i,
            fecha: hoy.subtract(Duration(hours: 5 * i)),
            candidato: ['Laura Méndez Ortiz', 'Jorge Ramírez Salas', 'Ana Torres Vega'][i % 3],
            puesto: ['Auxiliar contable', 'Soldador', 'Almacenista'][i % 3],
            modelo: 'gpt-6-sol',
            tokensEntrada: 12000 + i * 350,
            tokensSalida: 900 + i * 20,
            costoUsd: 0.033 + i * 0.001,
            estado: ['valido', 'invalido', 'no_validado'][i % 3],
            estadoTexto: ['Válido', 'Inválido', 'No se pudo validar'][i % 3],
          ),
      ],
    ));
  }
}
