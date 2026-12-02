import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:ri_rh_v2/data/repositories/empleados/empleados_repository.dart';
import 'package:ri_rh_v2/data/services/logger/app_logger.dart';
import 'package:ri_rh_v2/utils/command.dart';
import 'package:ri_rh_v2/utils/result.dart';

/// Pestaña "Contratos por vencer" de Reclutamiento (solo RH): empleados de
/// alta manual con contrato que vence, en qué va su evaluación y qué
/// contestó el jefe. Si continúa, desde aquí RH entra a capturar sus datos
/// del contrato y sube el contrato firmado. Se carga al abrir la pestaña,
/// no al entrar a Reclutamiento.
class ContratosPorVencerViewmodel extends ChangeNotifier {
  ContratosPorVencerViewmodel({
    required this._log,
    required this._empleadosRepository,
  }) {
    load = Command0(_load);
    loadMisPendientes = Command0(_loadMisPendientes);
    subirContratoFirmado = Command1(_subirContratoFirmado);
  }

  final AppLogger _log;
  final EmpleadosRepository _empleadosRepository;

  late final Command0<List<ContratoPorVencerItem>> load;

  /// Pendientes (cualquier jefe): sus empleados de alta manual por evaluar.
  late final Command0<List<EmpleadoPorEvaluarItem>> loadMisPendientes;

  List<EmpleadoPorEvaluarItem> _misPendientes = const [];
  List<EmpleadoPorEvaluarItem> get misPendientes => _misPendientes;

  /// Archiva el contrato nuevo ya firmado en el expediente; el empleado sale
  /// de la lista (ya es indeterminado).
  late final Command1<void, ({int empleadoId, PlatformFile archivo})> subirContratoFirmado;

  List<ContratoPorVencerItem>? _items;
  List<ContratoPorVencerItem>? get items => _items;

  Future<Result<List<ContratoPorVencerItem>>> _load() async {
    final result = await _empleadosRepository.getContratosPorVencer();
    switch (result) {
      case Error():
        _log.warning('Failed to load contratos por vencer', error: result.error);
      case Ok():
        _items = result.value;
    }
    notifyListeners();
    return result;
  }

  Future<Result<List<EmpleadoPorEvaluarItem>>> _loadMisPendientes() async {
    final result = await _empleadosRepository.getMisEvaluacionesPendientes();
    if (result case Ok(:final value)) {
      _misPendientes = value;
      notifyListeners();
    }
    return result;
  }

  Future<Result<void>> _subirContratoFirmado(({int empleadoId, PlatformFile archivo}) params) async {
    final result = await _empleadosRepository.subirContratoDefinitivo(params.empleadoId, params.archivo);
    if (result case Ok()) await load.execute();
    return result;
  }
}
