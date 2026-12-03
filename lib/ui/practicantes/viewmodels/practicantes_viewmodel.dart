import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:ri_rh_v2/data/repositories/practicantes/practicantes_repository.dart';
import 'package:ri_rh_v2/data/services/logger/app_logger.dart';
import 'package:ri_rh_v2/domain/models/credenciales_generadas/credenciales_generadas.dart';
import 'package:ri_rh_v2/domain/models/practicante/practicante.dart';
import 'package:ri_rh_v2/utils/command.dart';
import 'package:ri_rh_v2/utils/result.dart';
import 'package:ri_rh_v2/domain/models/baja_abandono/revision_abandono.dart';

class CambiarEstadoPracticanteParams {
  const CambiarEstadoPracticanteParams({
    required this.practicanteId,
    required this.nuevoEstado,
    this.motivoBaja,
    this.fechaBaja,
    this.cartaLiberacion,
  });

  final int practicanteId;
  final StatusPracticante nuevoEstado;
  /// Obligatorio al pasar a proceso de baja.
  final String? motivoBaja;
  final DateTime? fechaBaja;
  final PlatformFile? cartaLiberacion;
}

class PracticantesViewmodel extends ChangeNotifier {
  PracticantesViewmodel({
    required this._log,
    required this._practicantesRepository,
  }) {
    search = Command0(_search)..execute();
    cambiarEstado = Command1(_cambiarEstado);
    regenerarPassword = Command1(_regenerarPassword);
    revisionAbandono = Command1(_revisionAbandono);
    bajaPorAbandono = Command1(_bajaPorAbandono);
  }

  final AppLogger _log;
  final PracticantesRepository _practicantesRepository;

  late final Command0 search;
  late final Command1<String, CambiarEstadoPracticanteParams> cambiarEstado;
  late final Command1<CredencialesGeneradas, int> regenerarPassword;
  late final Command1<RevisionAbandono, int> revisionAbandono;
  late final Command1<void, BajaAbandonoParams> bajaPorAbandono;

  List<Practicante> _practicantes = [];
  List<Practicante> get practicantes => _practicantes;

  String searchText = '';

  Future<Result<void>> _search() async {
    _log.debug('Search practicantes: $searchText');
    final resultPracticantes = await _practicantesRepository.getPracticantes();
    switch (resultPracticantes) {
      case Error():
        _log.warning('Failed to fetch practicantes', error: resultPracticantes.error);
        return Result.error(resultPracticantes.error);
      case Ok():
    }

    _practicantes = resultPracticantes.value;
    if (searchText.isNotEmpty) {
      _practicantes = _practicantes.where(
        (practicante) => practicante.base.nombre.toLowerCase().contains(searchText.toLowerCase())
      ).toList();
    }
    notifyListeners();
    return const Result.ok(null);
  }

  Future<Result<String>> _cambiarEstado(CambiarEstadoPracticanteParams params) async {
    final result = await _practicantesRepository.cambiarEstado(
      params.practicanteId,
      params.nuevoEstado,
      motivoBaja: params.motivoBaja,
      fechaBaja: params.fechaBaja,
      cartaLiberacion: params.cartaLiberacion,
    );
    switch (result) {
      case Error():
        _log.warning('Failed to cambiar estado de practicante', error: result.error);
        return result;
      case Ok():
    }

    _practicantesRepository.invalidateCache();
    await search.execute();
    return result;
  }

  Future<Result<CredencialesGeneradas>> _regenerarPassword(int practicanteId) async {
    final result = await _practicantesRepository.regenerarPassword(practicanteId);
    if (result case Error()) {
      _log.warning('Failed to regenerar password de practicante', error: result.error);
    }
    return result;
  }

  Future<Result<RevisionAbandono>> _revisionAbandono(int id) => _practicantesRepository.revisionAbandono(id);

  Future<Result<void>> _bajaPorAbandono(BajaAbandonoParams params) async {
    final result = await _practicantesRepository.bajaPorAbandono(params);
    if (result case Ok()) {
      _practicantesRepository.invalidateCache();
      await search.execute();
    }
    return result;
  }
}
