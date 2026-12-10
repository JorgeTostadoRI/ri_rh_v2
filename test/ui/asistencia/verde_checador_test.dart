import 'dart:async';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:ri_rh_v2/data/repositories/asistencia/asistencia_repository.dart';
import 'package:ri_rh_v2/data/repositories/auth/auth_repository.dart';
import 'package:ri_rh_v2/data/repositories/avisos/avisos_repository.dart';
import 'package:ri_rh_v2/data/repositories/fingerprint/fingerprint_repository.dart';
import 'package:ri_rh_v2/data/services/api/models/huella/huella_api_model.dart';
import 'package:ri_rh_v2/data/services/api/models/scan/scan.dart';
import 'package:ri_rh_v2/data/services/logger/app_logger.dart';
import 'package:ri_rh_v2/domain/models/asistencia/asistencia.dart';
import 'package:ri_rh_v2/domain/models/avisos/aviso.dart';
import 'package:ri_rh_v2/domain/models/departamento/departamento.dart';
import 'package:ri_rh_v2/domain/models/user/user.dart';
import 'package:ri_rh_v2/ui/asistencia/view_models/asistencia_viewmodel.dart';
import 'package:ri_rh_v2/utils/result.dart';

/// Dedo 1 es de Ana; cualquier otro no se reconoce.
class _Huellas implements FingerprintRepository {
  final lecturas = StreamController<Scan>.broadcast();

  @override
  Stream<Scan> capture() => lecturas.stream;

  @override
  UserInfo? matchFingerprintToUser(Uint8List template) =>
      template.first == 1 ? const UserInfo(id: 1, username: 'ana') : null;

  @override
  Future<void> loadFingerprints() async {}

  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError();
}

class _Auth extends AuthRepository {
  User? _usuario;

  @override
  Future<Result<User>> loginViaChallenge(String username) async {
    _usuario = User(
      id: 1,
      username: username,
      nombre: 'Ana López',
      telefono: '',
      correo: '',
      departamentosPermitidos: const [],
      liderPermitido: false,
    );
    return Result.ok(_usuario!);
  }

  @override
  User? getCurrentUser() => _usuario;

  @override
  Future<Result<void>> logout() async {
    _usuario = null;
    return const Result.ok(null);
  }

  @override
  Future<bool> get isAuthenticated async => _usuario != null;

  @override
  Future<bool> get isRH async => false;

  @override
  Future<Result<User>> login({required String username, required String password}) =>
      throw UnimplementedError();

  @override
  Future<Result<void>> updateRole(String role) => throw UnimplementedError();

  @override
  Future<Result<void>> updateDepartment(Departamento department) => throw UnimplementedError();
}

/// El servidor contesta cuando se completa [respuesta].
class _Asistencias implements AsistenciaRepository {
  Completer<Result<Asistencia>> respuesta = Completer();

  @override
  Future<Result<Asistencia>> createAsistencia(Asistencia asistencia) => respuesta.future;
}

class _Avisos implements AvisosRepository {
  @override
  Future<Result<List<Aviso>>> getAvisos({DateTime? query}) async => const Result.ok([]);

  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError();
}

Scan _dedo(int n) => Scan(
      template: Uint8List.fromList([n]),
      image: Uint8List(0),
      width: 0,
      height: 0,
    );

Future<void> _esperar() => Future<void>.delayed(Duration.zero);

void main() {
  late _Huellas huellas;
  late _Asistencias asistencias;
  late _Auth auth;
  late AsistenciaViewmodel viewmodel;

  setUp(() {
    huellas = _Huellas();
    asistencias = _Asistencias();
    auth = _Auth();
    viewmodel = AsistenciaViewmodel(
      log: AppLogger(loggers: const []),
      asistenciaRepository: asistencias,
      authRepository: auth,
      avisosRepository: _Avisos(),
      fingerprintRepository: huellas,
    );
  });

  /// Ana pone el dedo y el servidor confirma su entrada: verde.
  Future<void> anaRegistrada() async {
    huellas.lecturas.add(_dedo(1));
    await _esperar();
    final registro = viewmodel.register.execute(null);
    asistencias.respuesta.complete(Result.ok(Asistencia(
      user: auth.getCurrentUser()!,
      type: AsistenciaType.entry,
    )));
    await registro;
    expect(viewmodel.register.completed, isTrue);
  }

  test('una huella no reconocida borra el verde de la persona anterior', () async {
    await anaRegistrada();

    huellas.lecturas.add(_dedo(9));
    await _esperar();

    expect(viewmodel.register.result, isNull);
    expect(viewmodel.scanFingerprint.error, isTrue);
  });

  test('la siguiente persona no ve el verde anterior mientras se toma su foto', () async {
    await anaRegistrada();

    // Otra lectura reconocida: entre la huella y el registro (la foto) ya no
    // debe quedar ningún verde en pantalla.
    huellas.lecturas.add(_dedo(1));
    await _esperar();

    expect(viewmodel.scanFingerprint.completed, isTrue);
    expect(viewmodel.register.result, isNull);
    expect(viewmodel.register.completed, isFalse);
  });

  test('si el servidor rechaza, no hay verde', () async {
    huellas.lecturas.add(_dedo(1));
    await _esperar();
    final registro = viewmodel.register.execute(null);
    asistencias.respuesta.complete(Result.error(Exception('Entrada fuera de horario')));
    await registro;

    expect(viewmodel.register.completed, isFalse);
    expect(viewmodel.register.error, isTrue);
  });

  test('una lectura durante un registro en curso no lo interrumpe', () async {
    huellas.lecturas.add(_dedo(1));
    await _esperar();
    final registro = viewmodel.register.execute(null);
    await _esperar();
    expect(viewmodel.register.running, isTrue);

    huellas.lecturas.add(_dedo(9));
    await _esperar();
    expect(viewmodel.register.running, isTrue);

    asistencias.respuesta.complete(Result.ok(Asistencia(
      user: auth.getCurrentUser()!,
      type: AsistenciaType.entry,
    )));
    await registro;
    expect(viewmodel.register.completed, isTrue);
  });
}
