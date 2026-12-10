import 'package:ri_rh_v2/domain/models/uso_ia/uso_ia.dart';
import 'package:ri_rh_v2/utils/result.dart';

/// Visor del uso de la IA de RH. Exclusivo de los usuarios que el servidor
/// tiene en RH_USO_IA_USUARIOS.
abstract class UsoIARepository {
  Future<Result<UsoIA>> getUsoIA();

  /// Si el usuario [usuarioId] puede ver el visor (para mostrar o no la
  /// opción del menú). Se pregunta una vez por usuario; si falla, `false`.
  Future<bool> puedeVer(int usuarioId);
}
