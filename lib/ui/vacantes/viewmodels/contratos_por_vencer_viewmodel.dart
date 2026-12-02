import 'package:flutter/material.dart';
import 'package:ri_rh_v2/data/repositories/empleados/empleados_repository.dart';
import 'package:ri_rh_v2/data/services/logger/app_logger.dart';
import 'package:ri_rh_v2/utils/command.dart';
import 'package:ri_rh_v2/utils/result.dart';

/// Pestaña "Contratos por vencer" de Reclutamiento (solo RH, solo consulta):
/// empleados de alta manual con contrato que vence, en qué va su evaluación
/// y qué contestó el jefe. Se carga al abrir la pestaña, no al entrar a
/// Reclutamiento.
class ContratosPorVencerViewmodel extends ChangeNotifier {
  ContratosPorVencerViewmodel({
    required this._log,
    required this._empleadosRepository,
  }) {
    load = Command0(_load);
  }

  final AppLogger _log;
  final EmpleadosRepository _empleadosRepository;

  late final Command0<List<ContratoPorVencerItem>> load;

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
}
