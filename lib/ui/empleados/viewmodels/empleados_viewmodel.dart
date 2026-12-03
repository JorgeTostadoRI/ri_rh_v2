import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:ri_rh_v2/data/repositories/empleados/empleados_repository.dart';
import 'package:ri_rh_v2/data/services/logger/app_logger.dart';
import 'package:ri_rh_v2/domain/models/credenciales_generadas/credenciales_generadas.dart';
import 'package:ri_rh_v2/domain/models/empleados/empleado.dart';
import 'package:ri_rh_v2/utils/command.dart';
import 'package:ri_rh_v2/utils/result.dart';
import 'package:ri_rh_v2/domain/models/baja_abandono/revision_abandono.dart';

class CambiarEstatusEmpleadoParams {
  const CambiarEstatusEmpleadoParams({
    required this.empleadoId,
    required this.nuevoEstatus,
    this.motivoBaja,
    this.fechaBaja,
    this.cartaRenuncia,
    this.finiquitoFirmado,
    this.bajaImss,
    this.comprobanteTransferencia,
    this.convenioTerminacion,
  });

  final int empleadoId;
  final EmpleadoEstatus nuevoEstatus;
  /// Obligatorio al pasar a proceso de finiquito.
  final String? motivoBaja;
  final DateTime? fechaBaja;
  final PlatformFile? cartaRenuncia;
  final PlatformFile? finiquitoFirmado;
  final PlatformFile? bajaImss;
  final PlatformFile? comprobanteTransferencia;
  final PlatformFile? convenioTerminacion;
}

class EmpleadosViewmodel extends ChangeNotifier {
  EmpleadosViewmodel({
    required this._log,
    required this._empleadosRepository,
  }) {
    load = Command0(_load)..execute();
    cambiarEstatus = Command1(_cambiarEstatus);
    regenerarPassword = Command1(_regenerarPassword);
    revisionAbandono = Command1(_revisionAbandono);
    bajaPorAbandono = Command1(_bajaPorAbandono);
  }

  final EmpleadosRepository _empleadosRepository;

  final AppLogger _log;
  late final Command0 load;
  late final Command1<String, CambiarEstatusEmpleadoParams> cambiarEstatus;
  late final Command1<CredencialesGeneradas, int> regenerarPassword;
  late final Command1<RevisionAbandono, int> revisionAbandono;
  late final Command1<void, BajaAbandonoParams> bajaPorAbandono;

  List<Empleado> _empleados = [];
  List<Empleado> get empleados => _empleados;

  String searchText = '';

  Future<Result<void>> _load() async {
    _log.debug('Search empleados: $searchText');
    final result = await _empleadosRepository.getEmpleados();
    switch (result) {
      case Error():
        _log.warning('Failed to load empleados', error: result.error);
        _empleados = [];
      case Ok():
        _empleados = result.value;
        if (searchText.isNotEmpty) {
          _empleados = _empleados.where((emp) => emp.base.nombre.toLowerCase().contains(searchText.toLowerCase())).toList();
        }
    }
    notifyListeners();
    return result;
  }

  Future<Result<String>> _cambiarEstatus(CambiarEstatusEmpleadoParams params) async {
    final result = await _empleadosRepository.cambiarEstatus(
      params.empleadoId,
      params.nuevoEstatus,
      motivoBaja: params.motivoBaja,
      fechaBaja: params.fechaBaja,
      cartaRenuncia: params.cartaRenuncia,
      finiquitoFirmado: params.finiquitoFirmado,
      bajaImss: params.bajaImss,
      comprobanteTransferencia: params.comprobanteTransferencia,
      convenioTerminacion: params.convenioTerminacion,
    );
    switch (result) {
      case Error():
        _log.warning('Failed to cambiar estatus de empleado', error: result.error);
        return result;
      case Ok():
    }

    _empleadosRepository.invalidateCache();
    await load.execute();
    return result;
  }

  Future<Result<CredencialesGeneradas>> _regenerarPassword(int empleadoId) async {
    final result = await _empleadosRepository.regenerarPassword(empleadoId);
    if (result case Error()) {
      _log.warning('Failed to regenerar password de empleado', error: result.error);
    }
    return result;
  }

  Future<Result<RevisionAbandono>> _revisionAbandono(int id) => _empleadosRepository.revisionAbandono(id);

  Future<Result<void>> _bajaPorAbandono(BajaAbandonoParams params) async {
    final result = await _empleadosRepository.bajaPorAbandono(params);
    if (result case Ok()) {
      _empleadosRepository.invalidateCache();
      await load.execute();
    }
    return result;
  }
}
