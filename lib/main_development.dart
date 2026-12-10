import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:provider/provider.dart';
import 'config/dependencies.dart';
import 'main.dart';

/// Development config entry point.
/// Launch with `flutter run --target lib/main_development.dart`.
/// Uses local data.
void main() async {
  // Con datos de prueba el checador dice "registrado" sin mandar nada al
  // servidor. Una app compilada (release) que arranque así se compiló sin
  // `--target lib/main_staging.dart`: se detiene con un aviso en vez de
  // fingir registros.
  if (kReleaseMode) {
    runApp(const VersionDePruebaBloqueada());
    return;
  }

  final providers = await providersLocal;

  initializeDateFormatting('es_ES', null).then((_) {
    runApp(MultiProvider(providers: providers, child: const MainApp()));
  });
}

/// Pantalla roja que se muestra si una app compilada arranca con datos de
/// prueba. No registra nada.
class VersionDePruebaBloqueada extends StatelessWidget {
  const VersionDePruebaBloqueada({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: Scaffold(
        backgroundColor: Color(0xFFB00020),
        body: Center(
          child: Padding(
            padding: EdgeInsets.all(32),
            child: Text(
              'Esta versión de la aplicación se compiló con datos de prueba y '
              'NO registra asistencias.\n\n'
              'Avisa al Departamento de Software para que la vuelvan a compilar '
              'con --target lib/main_staging.dart.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.w700),
            ),
          ),
        ),
      ),
    );
  }
}
