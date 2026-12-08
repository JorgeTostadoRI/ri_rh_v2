import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:ri_rh_v2/data/repositories/bajas/bajas_repository.dart';
import 'package:ri_rh_v2/data/repositories/empleados/empleados_repository.dart';
import 'package:ri_rh_v2/data/services/logger/app_logger.dart';
import 'package:ri_rh_v2/domain/models/vacantes/formato_baja.dart';
import 'package:ri_rh_v2/utils/command.dart';
import 'package:ri_rh_v2/utils/result.dart';

/// Formato de baja de un empleado: el de alta manual al que su jefe no le
/// renovó el contrato (Reclutamiento → Contratos por vencer) o el de
/// cualquier baja desde la sección Bajas (feat/2207). Mismo flujo y misma
/// tarjeta que el de un candidato contratado.
class FormatoBajaEmpleadoViewmodel extends ChangeNotifier {
  FormatoBajaEmpleadoViewmodel({
    required this.empleadoId,
    required this._log,
    required this._empleadosRepository,
    BajasRepository? bajasRepository,
  }) : _bajasRepository = bajasRepository {
    load = Command0(_load)..execute();
    guardar = Command1(_guardar);
    vistaPrevia = Command1(_vistaPrevia);
    enviar = Command1(_enviar);
    subirCartaRenuncia = bajasRepository == null ? null : Command1(_subirCartaRenuncia);
  }

  final int empleadoId;
  final AppLogger _log;
  final EmpleadosRepository _empleadosRepository;

  /// Solo desde la sección Bajas: para subir la carta de renuncia.
  final BajasRepository? _bajasRepository;

  late final Command0<FormatoBaja> load;
  late final Command1<FormatoBaja, FormatoBajaDatos> guardar;
  late final Command1<VistaPreviaAltaImss, FormatoBajaDatos> vistaPrevia;
  late final Command1<FormatoBaja, FormatoBajaDatos> enviar;

  /// null fuera de la sección Bajas (ver FormatoBajaCard.subirCartaRenuncia).
  late final Command1<FormatoBaja, PlatformFile>? subirCartaRenuncia;

  FormatoBaja? _formato;
  FormatoBaja? get formato => _formato;

  Future<Result<FormatoBaja>> _load() => _actualizar(_empleadosRepository.getFormatoBaja(empleadoId), 'load');

  Future<Result<FormatoBaja>> _guardar(FormatoBajaDatos datos) =>
      _actualizar(_empleadosRepository.guardarFormatoBaja(empleadoId, datos), 'guardar');

  Future<Result<VistaPreviaAltaImss>> _vistaPrevia(FormatoBajaDatos datos) =>
      _empleadosRepository.vistaPreviaFormatoBaja(empleadoId, datos);

  Future<Result<FormatoBaja>> _enviar(FormatoBajaDatos datos) =>
      _actualizar(_empleadosRepository.enviarFormatoBaja(empleadoId, datos), 'enviar');

  /// Sube la carta (es uno de los documentos de separación) y vuelve a pedir
  /// el formato para que traiga su liga.
  Future<Result<FormatoBaja>> _subirCartaRenuncia(PlatformFile carta) async {
    final subida = await _bajasRepository!.subirDocumentosSeparacion(empleadoId, {'carta_renuncia': carta});
    if (subida case Error(:final error)) {
      _log.warning('Failed to subir carta de renuncia', error: error);
      return Result.error(error);
    }
    return _actualizar(_empleadosRepository.getFormatoBaja(empleadoId), 'load');
  }

  Future<Result<FormatoBaja>> _actualizar(Future<Result<FormatoBaja>> peticion, String accion) async {
    final result = await peticion;
    switch (result) {
      case Error():
        _log.warning('Failed to $accion formato de baja', error: result.error);
      case Ok():
        _formato = result.value;
        notifyListeners();
    }
    return result;
  }
}
