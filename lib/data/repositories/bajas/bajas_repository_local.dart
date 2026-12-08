import 'package:file_picker/file_picker.dart';
import 'package:ri_rh_v2/data/repositories/bajas/bajas_repository.dart';
import 'package:ri_rh_v2/domain/models/bajas/baja.dart';
import 'package:ri_rh_v2/utils/result.dart';

/// Datos de ejemplo para correr la app sin backend.
class BajasRepositoryLocal implements BajasRepository {
  BajasRepositoryLocal() {
    final hoy = DateTime.now();
    final dia = DateTime(hoy.year, hoy.month, hoy.day);
    _enProceso = [
      _empleado(
        id: 1,
        nombre: 'Laura Méndez Ortiz',
        puesto: 'Auxiliar contable',
        causa: 'renuncia',
        motivo: 'Renuncia voluntaria: se cambia de ciudad.',
        fechaBaja: dia.subtract(const Duration(days: 2)),
        formato: EstadoFormatoBaja.pendiente,
        subidos: const {},
      ),
      _empleado(
        id: 2,
        nombre: 'Jorge Ramírez Salas',
        puesto: 'Técnico de mantenimiento',
        causa: 'renuncia',
        motivo: 'Renuncia voluntaria.',
        fechaBaja: dia.subtract(const Duration(days: 9)),
        formato: EstadoFormatoBaja.finiquitoRecibido,
        subidos: const {'carta_renuncia', 'finiquito_firmado', 'baja_imss'},
      ),
      _empleado(
        id: 3,
        nombre: 'Ana Torres Vega',
        puesto: 'Almacenista',
        causa: 'terminacion',
        motivo: 'No renovación de contrato: no cumplió con las metas.',
        fechaBaja: dia.add(const Duration(days: 4)),
        formato: EstadoFormatoBaja.conAbogadas,
        subidos: const {},
        noRenovado: true,
        estatus: 'activo',
      ),
      _empleado(
        id: 4,
        nombre: 'Pedro Castro Ruiz',
        puesto: 'Ayudante general',
        causa: 'terminacion',
        motivo: 'No renovación de contrato: faltas constantes.',
        fechaBaja: dia.subtract(const Duration(days: 3)),
        formato: EstadoFormatoBaja.conContadores,
        subidos: const {},
        noRenovado: true,
      ),
    ];
    _practicantes = [
      Baja(
        tipo: TipoBaja.practicante,
        id: 7,
        nombre: 'Diego Luna Pérez',
        puesto: 'Practicante de ingeniería',
        estatus: 'proceso_baja',
        motivoBaja: 'Terminación de prácticas',
        fechaBaja: dia,
        tipoPracticante: 'practicante',
        universidad: 'Universidad Tecnológica',
        documentos: const [DocumentoBaja(campo: 'carta_liberacion', nombre: 'Carta de liberación')],
        pasos: const [
          PasoBaja(clave: 'iniciada', nombre: 'Baja iniciada', hecho: true),
          PasoBaja(clave: 'baja', nombre: 'Baja', hecho: false),
        ],
        faltantes: const ['Carta de liberación'],
        pendienteRh: true,
      ),
    ];
  }

  late final List<Baja> _enProceso;
  late final List<Baja> _practicantes;

  static const _documentos = [
    ('carta_renuncia', 'Carta de renuncia'),
    ('finiquito_firmado', 'Finiquito firmado'),
    ('baja_imss', 'Baja IMSS'),
    ('comprobante_transferencia_finiquito', 'Comprobante de transferencia'),
    ('convenio_terminacion', 'Convenio de terminación'),
  ];

  static Baja _empleado({
    required int id,
    required String nombre,
    required String puesto,
    required String causa,
    required String motivo,
    required DateTime fechaBaja,
    required EstadoFormatoBaja formato,
    required Set<String> subidos,
    bool noRenovado = false,
    String estatus = 'proceso_finiquito',
  }) {
    final documentos = [
      for (final (campo, nombre) in _documentos)
        DocumentoBaja(
          campo: campo,
          nombre: nombre,
          url: subidos.contains(campo) ? 'https://example.com/$campo.pdf' : null,
        ),
    ];
    final avance = EstadoFormatoBaja.values.indexOf(formato);
    return Baja(
      tipo: TipoBaja.empleado,
      id: id,
      nombre: nombre,
      puesto: puesto,
      departamento: 'Operaciones',
      estatus: estatus,
      motivoBaja: motivo,
      fechaBaja: fechaBaja,
      causa: causa,
      formatoBaja: formato,
      noRenovado: noRenovado,
      fechaVencimiento: noRenovado ? fechaBaja : null,
      documentos: documentos,
      pasos: [
        PasoBaja(clave: 'iniciada', nombre: noRenovado ? 'Evaluación recibida' : 'Baja iniciada', hecho: true),
        PasoBaja(clave: 'formato_enviado', nombre: 'Proporcionales solicitados', hecho: avance >= 1),
        PasoBaja(clave: 'finiquito_solicitado', nombre: 'Finiquito solicitado', hecho: avance >= 2),
        PasoBaja(clave: 'finiquito_recibido', nombre: 'Convenio solicitado', hecho: avance >= 3),
        const PasoBaja(clave: 'finiquitado', nombre: 'Finiquitado', hecho: false),
      ],
      faltantes: [
        if (formato == EstadoFormatoBaja.pendiente) 'Formato de baja',
        for (final documento in documentos)
          if (!documento.subido) documento.nombre,
      ],
      pendienteRh: formato == EstadoFormatoBaja.pendiente || formato == EstadoFormatoBaja.finiquitoRecibido,
    );
  }

  @override
  Future<Result<List<Baja>>> getBajas(VistaBajas vista) async =>
      Result.ok(vista == VistaBajas.enProceso ? [..._enProceso, ..._practicantes] : const []);

  @override
  Future<Result<int>> getPendientesCount() async =>
      Result.ok([..._enProceso, ..._practicantes].where((baja) => baja.pendienteRh).length);

  @override
  Future<Result<Baja>> subirDocumentosSeparacion(int empleadoId, Map<String, PlatformFile> archivos) async {
    final indice = _enProceso.indexWhere((baja) => baja.id == empleadoId);
    if (indice == -1) return Result.error(Exception('Empleado no encontrado'));
    final baja = _enProceso[indice];
    final actualizada = _empleado(
      id: baja.id,
      nombre: baja.nombre,
      puesto: baja.puesto,
      causa: baja.causa ?? '',
      motivo: baja.motivoBaja,
      fechaBaja: baja.fechaBaja!,
      formato: baja.formatoBaja!,
      subidos: {...baja.documentosSubidos, ...archivos.keys},
      noRenovado: baja.noRenovado,
      estatus: baja.estatus,
    );
    _enProceso[indice] = actualizada;
    return Result.ok(actualizada);
  }
}
