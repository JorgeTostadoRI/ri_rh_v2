import 'package:ri_rh_v2/data/repositories/uso_ia/uso_ia_repository.dart';
import 'package:ri_rh_v2/data/services/api/api_client.dart';
import 'package:ri_rh_v2/domain/models/uso_ia/uso_ia.dart';
import 'package:ri_rh_v2/utils/result.dart';

class UsoIARepositoryRemote implements UsoIARepository {
  UsoIARepositoryRemote({required this._apiClient});

  final ApiClient _apiClient;

  // El menú se vuelve a armar en cada pantalla: el permiso se pregunta una
  // sola vez por usuario (si entra otro, se vuelve a preguntar).
  int? _usuarioConsultado;
  Future<bool>? _acceso;

  @override
  Future<Result<UsoIA>> getUsoIA() => _apiClient.getUsoIA();

  @override
  Future<bool> puedeVer(int usuarioId) {
    if (_usuarioConsultado != usuarioId || _acceso == null) {
      _usuarioConsultado = usuarioId;
      _acceso = _apiClient.getUsoIAAcceso().then((resultado) {
        if (resultado case Ok(:final value)) return value;
        // Si falló (ej. sin red), se vuelve a preguntar la próxima vez.
        _acceso = null;
        return false;
      });
    }
    return _acceso!;
  }
}
