import 'dart:async';
import 'dart:typed_data';

import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:ri_rh_v2/config/app_error.dart';
import 'package:ri_rh_v2/data/repositories/asistencia/asistencia_repository.dart';
import 'package:ri_rh_v2/data/repositories/auth/auth_repository.dart';
import 'package:ri_rh_v2/data/repositories/avisos/avisos_repository.dart';
import 'package:ri_rh_v2/data/repositories/fingerprint/fingerprint_repository.dart';
import 'package:ri_rh_v2/data/services/api/models/huella/huella_api_model.dart';
import 'package:ri_rh_v2/data/services/api/models/scan/scan.dart';
import 'package:ri_rh_v2/data/services/logger/app_logger.dart';
import 'package:ri_rh_v2/domain/models/asistencia/asistencia.dart';
import 'package:ri_rh_v2/domain/models/avisos/aviso.dart';
import 'package:ri_rh_v2/domain/models/user/user.dart';
import 'package:ri_rh_v2/utils/command.dart';
import 'package:ri_rh_v2/utils/result.dart';

class AsistenciaViewmodel extends ChangeNotifier {
  AsistenciaViewmodel({
    required this._log,
    required this._asistenciaRepository,
    required this._authRepository,
    required this._avisosRepository,
    required this._fingerprintRepository,
  }) {
    load = Command0(_load)..execute();
    scanFingerprint = Command1(_scanFingerprint);
    register = Command1(_register);

    _capturesSub = _fingerprintRepository.capture()
    .listen(
      (scan) {
        // Avisa de cada lectura (aunque se ignore abajo) para que la
        // pantalla cierre ventanas como RegistrosCompletosDialog en cuanto
        // alguien más pone el dedo.
        _lecturas.add(null);

        // Un dedo nuevo borra de inmediato el resultado de la persona
        // anterior (verde o rojo). Sin esto, quien llega en los 2 s que dura
        // el verde de alguien más lo veía mientras se tomaba su foto (o junto
        // a "No se identificó tu huella") y podía irse creyendo que quedó
        // registrado. No se toca un registro en curso: ese ya no tiene
        // resultado que mostrar hasta que termine.
        if (!register.running && register.result != null) {
          register.clearResult();
        }

        // Mientras haya un ciclo de match->foto->registro en curso, se
        // ignoran nuevas lecturas del sensor. Sin este candado, si alguien
        // más pone el dedo mientras se toma la foto de la persona anterior
        // (la cámara sigue tomando la foto en ese momento), el match se
        // sobreescribe y se puede registrar la asistencia de una persona
        // con la foto de otra.
        if (_awaitingRegistration) return;
        _awaitingRegistration = true;
        scanFingerprint.execute(scan.template);
      },
      onError: (e) {
        _log.error('AsistenciaViewmodel | Capture stream error', error: e);
        if (e is NoScannerAvailable) {
          _scannerAvailable = false;
          notifyListeners();
        }
      }
    );
  }

  final AppLogger _log;
  final AsistenciaRepository _asistenciaRepository;
  final AuthRepository _authRepository;
  final AvisosRepository _avisosRepository;
  final FingerprintRepository _fingerprintRepository;

  late final Command0 load;
  late final Command1<void, Uint8List> scanFingerprint;
  late final Command1<Asistencia, XFile?>  register;

  final List<String> _fingerNames = ['índice', 'medio', 'anular', 'meñique', 'pulgar'];
  int _fingerIndex = 0;
  String get fingerName => _fingerNames[_fingerIndex];

  late final StreamSubscription<Scan> _capturesSub;

  final StreamController<void> _lecturas = StreamController<void>.broadcast();
  /// Emite cada vez que alguien pone el dedo en el lector.
  Stream<void> get lecturas => _lecturas.stream;
  bool _scannerAvailable = true;
  bool get scannerAvailable => _scannerAvailable; 

  bool _manualEntryEnabled = false;
  bool get manualEntryEnabled => _manualEntryEnabled;

  UserInfo? _userinfo;
  bool _awaitingRegistration = false;

  List<Aviso> _motds = [];
  List<Aviso> get motds => _motds;

  bool _disposed = false;

  User? get currentUser => _authRepository.getCurrentUser();

  @override
  void dispose() {
    _disposed = true;
    _capturesSub.cancel();
    _lecturas.close();
    super.dispose();
  }

  Future<Result<void>> _scanFingerprint(Uint8List template) async {
    final userinfo = _fingerprintRepository.matchFingerprintToUser(template);
    if (userinfo == null) {
      // No va a haber registro para esta lectura: se libera el candado de
      // inmediato para permitir reintentar con el siguiente dedo.
      _awaitingRegistration = false;
      _setNextFingerRetry();
      return Result.error(Exception('Failed to match fingerprint'));
    }

    _userinfo = userinfo;
    return const Result.ok(null);
  }

  Future<Result<Asistencia>> _register(XFile? photo) async {
    try {
      final loggedIn = await _authRepository.loginViaChallenge(_userinfo!.username);
      switch(loggedIn) {
        case Ok():
          break;
        case Error():
          // Se propaga tal cual: si es ApiException con `usuario_inactivo`,
          // la pantalla muestra el diálogo de usuario desactivado.
          _log.warning('AsistenciaViewmodel | Failed to log in', error: loggedIn.error);
          return Result.error(loggedIn.error);
      }

      final currentUser = _authRepository.getCurrentUser();

      final result = await _asistenciaRepository.createAsistencia(
        Asistencia(
          user: currentUser!,
          photoFile: photo,
        )
      );

      switch(result) {
        case Ok():
          _fingerIndex = 0;
          _manualEntryEnabled = false;
          if (!_disposed) notifyListeners();
          _log.info('AsistenciaViewmodel | Attendance registered for ${_userinfo!.username}');
        case Error():
          _log.warning('AsistenciaViewmodel | Failed to register attendance', error: result.error);
      }

      await _authRepository.logout();
      return result;
    } finally {
      // Se libera el candado hasta que el ciclo completo (match->foto->
      // registro) haya terminado, sin importar si tuvo éxito o falló.
      _awaitingRegistration = false;
    }
  }

  Future<Result<void>> registerManualEntry(String username, String password, XFile photo) async {
    final user = await _authRepository.login(username: username, password: password);
    switch (user) {
      case Ok():
        break;
      case Error():
        return Result.error(user.error);
    }

    final asistencia = Asistencia(
      user: user.value,
      photoFile: photo,
    );

    final result = await _asistenciaRepository.createAsistencia(asistencia);

    switch(result) {
      case Ok():
        _fingerIndex = 0;
        _manualEntryEnabled = false;
        if (!_disposed) notifyListeners();
        _log.info('AsistenciaViewmodel | Attendance registered for $username');
      case Error():
        _log.warning('AsistenciaViewmodel | Failed to register attendance');
    }

    await _authRepository.logout();
    return result;
  }

  Future<void> _setNextFingerRetry() async {
    // indicar el siguiente dedo a leer y habilitar registro manual
    int next = (_fingerIndex + 1) % _fingerNames.length;
    _fingerIndex = next;
    if (next == 0) {
      _enableManualRegistration();
    }

    notifyListeners();
  }

  Future<void> _enableManualRegistration() async {
    _manualEntryEnabled = true;
    notifyListeners();
    await Future.delayed(const Duration(seconds: 10));
    _manualEntryEnabled = false;
    notifyListeners();
  }

  Future<Result<void>> _load() async {
    _fingerprintRepository.loadFingerprints();
    final result = await _avisosRepository.getAvisos(query: DateTime.now());
    switch (result) {
      case Ok():
        _motds = result.value;
      case Error():
        _log.warning('AsistenciaViewmodel | Failed to get messages of the day', error: result.error);
    }

    if (!_disposed) {
      notifyListeners();
    }
    return result;
  }
}