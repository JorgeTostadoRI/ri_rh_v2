import 'package:flutter/material.dart';
import 'package:ri_rh_v2/data/repositories/empleados/empleados_repository.dart';
import 'package:ri_rh_v2/data/services/logger/app_logger.dart';
import 'package:ri_rh_v2/domain/models/empleados/datos_contrato.dart';
import 'package:ri_rh_v2/utils/command.dart';
import 'package:ri_rh_v2/utils/result.dart';

/// Pantalla "Datos del contrato" de un empleado de alta manual al que su
/// jefe le contestó que continúa (Reclutamiento → Contratos por vencer): RH
/// completa lo que el expediente no tiene y manda a las abogadas la
/// solicitud del contrato nuevo.
class DatosContratoViewmodel extends ChangeNotifier {
  DatosContratoViewmodel({
    required this.empleadoId,
    required this._log,
    required this._empleadosRepository,
  }) {
    load = Command0(_load)..execute();
    guardar = Command1(_guardar);
    vistaPrevia = Command1(_vistaPrevia);
    solicitar = Command1(_solicitar);
  }

  final int empleadoId;
  final AppLogger _log;
  final EmpleadosRepository _empleadosRepository;

  late final Command0<DatosContratoEmpleado> load;
  late final Command1<DatosContratoEmpleado, DatosContratoCaptura> guardar;

  /// Guarda lo capturado y genera el Word para revisarlo.
  late final Command1<VistaPreviaAltaImss, DatosContratoCaptura> vistaPrevia;

  /// Guarda lo capturado y lo manda a las abogadas.
  late final Command1<DatosContratoEmpleado, DatosContratoCaptura> solicitar;

  DatosContratoEmpleado? _datos;
  DatosContratoEmpleado? get datos => _datos;

  Future<Result<DatosContratoEmpleado>> _load() async {
    final result = await _empleadosRepository.getDatosContrato(empleadoId);
    switch (result) {
      case Error():
        _log.warning('Failed to load datos del contrato', error: result.error);
      case Ok():
        _datos = result.value;
    }
    notifyListeners();
    return result;
  }

  Future<Result<DatosContratoEmpleado>> _guardar(DatosContratoCaptura captura) async {
    final result = await _empleadosRepository.guardarDatosContrato(empleadoId, captura);
    if (result case Ok(:final value)) {
      _datos = value;
      notifyListeners();
    }
    return result;
  }

  Future<Result<VistaPreviaAltaImss>> _vistaPrevia(DatosContratoCaptura captura) async {
    final guardado = await _guardar(captura);
    if (guardado case Error(:final error)) return Result.error(error);
    return _empleadosRepository.vistaPreviaDatosContrato(empleadoId);
  }

  Future<Result<DatosContratoEmpleado>> _solicitar(DatosContratoCaptura captura) async {
    final guardado = await _guardar(captura);
    if (guardado case Error()) return guardado;
    final result = await _empleadosRepository.solicitarContratoManual(empleadoId);
    if (result case Ok(:final value)) {
      _datos = value;
      notifyListeners();
    }
    return result;
  }
}
