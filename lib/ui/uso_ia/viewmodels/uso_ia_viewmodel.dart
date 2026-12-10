import 'package:flutter/foundation.dart';
import 'package:ri_rh_v2/data/repositories/uso_ia/uso_ia_repository.dart';
import 'package:ri_rh_v2/data/services/api/api_client.dart';
import 'package:ri_rh_v2/data/services/logger/app_logger.dart';
import 'package:ri_rh_v2/domain/models/uso_ia/uso_ia.dart';
import 'package:ri_rh_v2/utils/command.dart';
import 'package:ri_rh_v2/utils/result.dart';

/// Visor del uso de la IA de RH.
class UsoIAViewmodel extends ChangeNotifier {
  UsoIAViewmodel({
    required this._log,
    required this._usoIARepository,
  }) {
    load = Command0(_load)..execute();
  }

  final AppLogger _log;
  final UsoIARepository _usoIARepository;

  late final Command0<void> load;

  UsoIA? _uso;
  UsoIA? get uso => _uso;

  /// El servidor contestó 403: el usuario no está en RH_USO_IA_USUARIOS.
  bool _sinAcceso = false;
  bool get sinAcceso => _sinAcceso;

  Future<Result<void>> _load() async {
    final resultado = await _usoIARepository.getUsoIA();
    switch (resultado) {
      case Ok(:final value):
        _uso = value;
        _sinAcceso = false;
      case Error(:final error):
        _log.warning('UsoIAViewmodel | No se pudo cargar el uso de IA', error: error);
        _sinAcceso = error is ApiException && error.statusCode == 403;
    }
    notifyListeners();
    return switch (resultado) {
      Ok() => const Result.ok(null),
      Error(:final error) => Result.error(error),
    };
  }
}
