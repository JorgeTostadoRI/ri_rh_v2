import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ri_rh_v2/data/repositories/vacantes/vacantes_repository.dart';
import 'package:ri_rh_v2/domain/models/vacantes/formato_baja.dart';
import 'package:ri_rh_v2/ui/vacantes/widgets/formato_baja_card.dart';
import 'package:ri_rh_v2/utils/command.dart';
import 'package:ri_rh_v2/utils/result.dart';

final _datos = FormatoBajaDatos(
  nombre: 'JULISSA LINETH RIVERA DIAZ',
  puesto: 'Auxiliar de RH',
  empresa: 'RNTV COMERCIALIZADORA DE COMPONENTES INDUSTRIALES',
  fechaIngreso: DateTime(2026, 10, 28),
  ultimoDia: DateTime(2026, 11, 26),
  fechaBaja: DateTime(2026, 11, 26),
  causa: 'terminacion',
  descripcion: 'No cumplió con las metas.',
  responsable: 'Kenia López',
  fechaAutorizacion: DateTime(2026, 11, 30),
);

void main() {
  late List<FormatoBajaDatos> guardados;
  late List<FormatoBajaDatos> enviados;

  Future<void> abrir(
    WidgetTester tester,
    FormatoBaja formato, {
    Command1<FormatoBaja, PlatformFile>? subirCartaRenuncia,
  }) async {
    guardados = [];
    enviados = [];
    tester.view.physicalSize = const Size(1400, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(
            child: FormatoBajaCard(
              formato: formato,
              guardar: Command1((FormatoBajaDatos d) async {
                guardados.add(d);
                return Result.ok(formato.copyWith(datos: d));
              }),
              vistaPrevia: Command1(
                (FormatoBajaDatos d) async => const Result<VistaPreviaDocumentos>.ok((url: 'x', nombreArchivo: 'x')),
              ),
              enviar: Command1((FormatoBajaDatos d) async {
                enviados.add(d);
                return Result.ok(formato.copyWith(datos: d, estado: 'con_abogadas'));
              }),
              subirCartaRenuncia: subirCartaRenuncia,
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('sale lleno con lo que tiene el sistema y el punto 3 es de las abogadas', (tester) async {
    await abrir(tester, FormatoBaja(estado: 'pendiente', datos: _datos, motivoJefe: 'No cumplió con las metas.'));

    expect(find.text('El jefe decidió no renovar el contrato. Motivo: No cumplió con las metas.'), findsOneWidget);
    expect(find.text('JULISSA LINETH RIVERA DIAZ'), findsOneWidget);
    expect(find.text('2026-11-26'), findsNWidgets(2));
    expect(tester.widget<ChoiceChip>(find.widgetWithText(ChoiceChip, 'Terminación de contrato')).selected, isTrue);
    expect(find.text('Lo llenan las abogadas: en el formato se deja en blanco.'), findsOneWidget);
    expect(find.text('Enviar a abogadas'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('RH marca lo que falta, confirma y lo envía', (tester) async {
    await abrir(tester, FormatoBaja(estado: 'pendiente', datos: _datos));

    await tester.tap(find.widgetWithText(FilterChip, 'Convenio / acuerdo'));
    await tester.enterText(find.widgetWithText(TextFormField, 'Especificar'), 'Acta administrativa');
    await tester.tap(find.byType(CheckboxListTile));
    await tester.pump();

    await tester.tap(find.text('Guardar'));
    await tester.pumpAndSettle();
    expect(guardados.single.documentos, ['convenio']);
    expect(find.text('Formato de baja guardado'), findsOneWidget);

    await tester.tap(find.text('Enviar a abogadas'));
    await tester.pumpAndSettle();
    expect(find.textContaining('para que llenen el punto 3'), findsOneWidget);
    await tester.tap(find.widgetWithText(ElevatedButton, 'Enviar'));
    await tester.pumpAndSettle();

    final enviado = enviados.single;
    expect(enviado.documentos, ['convenio']);
    expect(enviado.especificar, 'Acta administrativa');
    expect(enviado.confirmacion, isTrue);
    expect(enviado.causa, 'terminacion');
    expect(enviado.fechaBaja, DateTime(2026, 11, 26));
    // El aviso sale cuando se va el de "guardado".
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
    expect(find.text('Formato de baja enviado a las abogadas'), findsOneWidget);
  });

  testWidgets('ya enviado a las abogadas se puede corregir y reenviar', (tester) async {
    await abrir(
      tester,
      FormatoBaja(estado: 'con_abogadas', datos: _datos, enviadoEn: DateTime(2026, 11, 30, 10)),
    );
    expect(find.textContaining('Enviado a las abogadas el 2026-11-30'), findsOneWidget);
    await tester.tap(find.text('Reenviar a abogadas'));
    await tester.pumpAndSettle();
    expect(
      find.descendant(
        of: find.byType(AlertDialog),
        matching: find.textContaining('el botón del correo anterior dejará de servir'),
      ),
      findsOneWidget,
    );
  });

  testWidgets('con el punto 3 ya lleno queda de solo lectura con "Ver formato lleno"', (tester) async {
    await abrir(
      tester,
      FormatoBaja(estado: 'con_contadores', datos: _datos, formatoLlenoUrl: 'http://x/formato_lleno.pdf'),
    );
    expect(find.textContaining('se les pidió el finiquito a los contadores'), findsOneWidget);
    expect(find.text('Ver formato lleno'), findsOneWidget);
    expect(find.text('Guardar'), findsNothing);
    expect(find.text('Enviar a abogadas'), findsNothing);
    expect(find.text('Reenviar a abogadas'), findsNothing);
  });

  testWidgets('con el finiquito recibido muestra "Ver finiquito"', (tester) async {
    await abrir(
      tester,
      FormatoBaja(
        estado: 'finiquito_recibido',
        datos: _datos,
        formatoLlenoUrl: 'http://x/formato_lleno.pdf',
        finiquitoUrl: 'http://x/finiquito.xlsx',
        finiquitoEnviadoEn: DateTime(2026, 12, 2, 10),
      ),
    );
    expect(find.text('Los contadores subieron el finiquito el 2026-12-02 y se envió a las abogadas.'), findsOneWidget);
    expect(find.text('Ver formato lleno'), findsOneWidget);
    expect(find.text('Ver finiquito'), findsOneWidget);
    expect(find.text('Guardar'), findsNothing);
  });

  group('desde la sección Bajas (renuncia)', () {
    final renuncia = _datos.copyWith(causa: 'renuncia', descripcion: 'Renuncia voluntaria: se cambia de ciudad.');
    final subirCarta = Command1<FormatoBaja, PlatformFile>((_) async => throw UnimplementedError());
    final enviar = find.widgetWithText(ElevatedButton, 'Enviar a abogadas');

    testWidgets('sin la carta de renuncia sí deja enviar (se adjunta si la hay)', (tester) async {
      await abrir(
        tester,
        FormatoBaja(
          estado: 'pendiente',
          datos: renuncia,
          noRenovado: false,
          motivoBaja: 'Renuncia voluntaria: se cambia de ciudad.',
        ),
        subirCartaRenuncia: subirCarta,
      );

      expect(find.text('En proceso de finiquito. Motivo: Renuncia voluntaria: se cambia de ciudad.'), findsOneWidget);
      expect(find.textContaining('decidió no renovar'), findsNothing);
      expect(find.text('Carta de renuncia (si la hay, va adjunta en el aviso a las abogadas).'), findsOneWidget);
      expect(find.text('Subir carta'), findsOneWidget);
      expect(tester.widget<ElevatedButton>(enviar).onPressed, isNotNull);
      // Aquí es donde RH elige el tipo de baja.
      expect(
        find.text('La causa define el aviso a las abogadas (ej. "Aviso de baja por renuncia voluntaria").'),
        findsOneWidget,
      );

      // Con otra causa la carta no aplica.
      await tester.tap(find.widgetWithText(ChoiceChip, 'Mutuo consentimiento / convenio'));
      await tester.pump();
      expect(find.text('Subir carta'), findsNothing);
    });

    testWidgets('con la carta subida se envía y lo dice', (tester) async {
      await abrir(
        tester,
        FormatoBaja(
          estado: 'pendiente',
          datos: renuncia,
          noRenovado: false,
          cartaRenunciaUrl: 'https://example.com/carta.pdf',
        ),
        subirCartaRenuncia: subirCarta,
      );

      expect(find.text('Carta de renuncia subida: va adjunta en el aviso a las abogadas.'), findsOneWidget);
      expect(find.text('Cambiar'), findsOneWidget);
      await tester.tap(enviar);
      await tester.pumpAndSettle();
      expect(find.textContaining('aviso de baja con el motivo y este formato y la carta de renuncia adjuntos'), findsOneWidget);
      await tester.tap(find.widgetWithText(ElevatedButton, 'Enviar'));
      await tester.pumpAndSettle();
      expect(enviados.single.causa, 'renuncia');
    });

    testWidgets('en Reclutamiento no aparece la carta', (tester) async {
      await abrir(tester, FormatoBaja(estado: 'pendiente', datos: renuncia));
      expect(find.textContaining('Carta de renuncia'), findsNothing);
      expect(tester.widget<ElevatedButton>(enviar).onPressed, isNotNull);
    });
  });
}
