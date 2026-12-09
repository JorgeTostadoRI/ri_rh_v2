import 'package:file_picker/file_picker.dart';
import 'package:ri_rh_v2/domain/models/bajas/baja.dart';
import 'package:ri_rh_v2/utils/result.dart';

/// Sección "Bajas" (feat/2207): quién se está dando de baja y en qué va.
/// Pasar a proceso de finiquito/baja, finiquitar, dar de baja a un
/// practicante y la baja por abandono siguen en los repositories de
/// empleados y practicantes.
abstract class BajasRepository {
  Future<Result<List<Baja>>> getBajas(VistaBajas vista);

  /// Número rojo de "Bajas" en el menú: los formatos de baja por llenar,
  /// como el de Reclutamiento.
  Future<Result<int>> getPendientesCount();

  /// Sube uno o varios documentos de separación de un empleado (campo del
  /// backend → archivo); el que ya estaba se reemplaza. Regresa su tarjeta.
  Future<Result<Baja>> subirDocumentosSeparacion(int empleadoId, Map<String, PlatformFile> archivos);
}
