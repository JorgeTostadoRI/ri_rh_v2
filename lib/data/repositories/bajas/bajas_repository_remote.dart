import 'package:file_picker/file_picker.dart';
import 'package:ri_rh_v2/data/repositories/bajas/bajas_repository.dart';
import 'package:ri_rh_v2/data/services/api/api_client.dart';
import 'package:ri_rh_v2/domain/models/bajas/baja.dart';
import 'package:ri_rh_v2/utils/result.dart';

class BajasRepositoryRemote implements BajasRepository {
  BajasRepositoryRemote({required this._apiClient});

  final ApiClient _apiClient;

  @override
  Future<Result<List<Baja>>> getBajas(VistaBajas vista) => _apiClient.getBajas(vista);

  @override
  Future<Result<int>> getPendientesCount() => _apiClient.getBajasPendientesCount();

  @override
  Future<Result<Baja>> subirDocumentosSeparacion(int empleadoId, Map<String, PlatformFile> archivos) =>
      _apiClient.subirDocumentosSeparacion(empleadoId, archivos);
}
