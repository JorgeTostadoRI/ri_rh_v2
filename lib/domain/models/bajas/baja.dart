/// Una tarjeta de la sección "Bajas" (ver ri_rh/bajas.py en el backend):
/// un empleado en proceso de finiquito (o no renovado) o un practicante en
/// proceso de baja, con los pasos de su proceso y lo que le falta.
library;

enum TipoBaja { empleado, practicante }

/// Pestañas de la sección.
enum VistaBajas {
  enProceso('en_proceso'),
  terminadas('terminadas');

  const VistaBajas(this.valor);
  final String valor;
}

class PasoBaja {
  const PasoBaja({required this.clave, required this.nombre, required this.hecho, this.fecha});

  factory PasoBaja.fromJson(Map<String, dynamic> json) => PasoBaja(
    clave: json['clave'] as String,
    nombre: json['nombre'] as String,
    hecho: json['hecho'] as bool? ?? false,
    fecha: _fecha(json['fecha']),
  );

  final String clave;
  final String nombre;
  final bool hecho;
  final DateTime? fecha;
}

class DocumentoBaja {
  const DocumentoBaja({required this.campo, required this.nombre, this.url});

  factory DocumentoBaja.fromJson(Map<String, dynamic> json) => DocumentoBaja(
    campo: json['campo'] as String,
    nombre: json['nombre'] as String,
    url: json['url'] as String?,
  );

  /// Nombre del campo en el backend (ej. `carta_renuncia`): es el que se
  /// manda al subirlo.
  final String campo;
  final String nombre;
  final String? url;

  bool get subido => url != null;
}

/// Estado del formato de baja (mismos valores que en Reclutamiento).
enum EstadoFormatoBaja {
  pendiente('pendiente', 'Falta llenar el formato de baja para solicitar los proporcionales'),
  conAbogadas('con_abogadas', 'Esperando que las abogadas suban el formato lleno'),
  conContadores('con_contadores', 'Esperando que los contadores suban el finiquito'),
  finiquitoRecibido('finiquito_recibido', 'El finiquito ya se envió a las abogadas para el convenio');

  const EstadoFormatoBaja(this.valor, this.texto);
  final String valor;
  final String texto;

  static EstadoFormatoBaja? fromValor(String? valor) =>
      EstadoFormatoBaja.values.where((estado) => estado.valor == valor).firstOrNull;
}

/// Causas del punto 2 del formato (ver causasTerminacion).
const _causas = {
  'renuncia': 'Renuncia voluntaria',
  'rescision': 'Rescisión imputable al trabajador',
  'mutuo': 'Mutuo consentimiento / convenio',
  'terminacion': 'Terminación de contrato',
  'patron': 'Separación imputable al patrón',
  'otro': 'Otra causa',
};

class Baja {
  const Baja({
    required this.tipo,
    required this.id,
    required this.nombre,
    required this.puesto,
    required this.estatus,
    required this.motivoBaja,
    required this.documentos,
    required this.pasos,
    required this.faltantes,
    required this.pendienteRh,
    this.departamento = '',
    this.fechaBaja,
    this.noRenovado = false,
    this.motivoNoRenovacion = '',
    this.fechaVencimiento,
    this.bajaPorAbandono = false,
    this.causa,
    this.formatoBaja,
    this.formatoUrl,
    this.formatoLlenoUrl,
    this.finiquitoUrl,
    this.tipoPracticante = '',
    this.universidad = '',
    this.fechaTerminacion,
  });

  factory Baja.fromJson(Map<String, dynamic> json) => Baja(
    tipo: json['tipo'] == 'practicante' ? TipoBaja.practicante : TipoBaja.empleado,
    id: json['id'] as int,
    nombre: json['nombre'] as String? ?? '',
    puesto: json['puesto'] as String? ?? '',
    departamento: json['departamento'] as String? ?? '',
    estatus: json['estatus'] as String? ?? '',
    motivoBaja: json['motivo_baja'] as String? ?? '',
    fechaBaja: _fecha(json['fecha_baja']),
    noRenovado: json['no_renovado'] as bool? ?? false,
    motivoNoRenovacion: json['motivo_no_renovacion'] as String? ?? '',
    fechaVencimiento: _fecha(json['fecha_vencimiento']),
    bajaPorAbandono: json['baja_por_abandono'] as bool? ?? false,
    causa: json['causa'] as String?,
    formatoBaja: EstadoFormatoBaja.fromValor(json['formato_baja'] as String?),
    formatoUrl: json['formato_url'] as String?,
    formatoLlenoUrl: json['formato_lleno_url'] as String?,
    finiquitoUrl: json['finiquito_url'] as String?,
    tipoPracticante: json['tipo_practicante'] as String? ?? '',
    universidad: json['universidad'] as String? ?? '',
    fechaTerminacion: _fecha(json['fecha_terminacion']),
    documentos: [
      for (final documento in (json['documentos'] as List? ?? const []).cast<Map<String, dynamic>>())
        DocumentoBaja.fromJson(documento),
    ],
    pasos: [
      for (final paso in (json['pasos'] as List? ?? const []).cast<Map<String, dynamic>>()) PasoBaja.fromJson(paso),
    ],
    faltantes: [for (final faltante in json['faltantes'] as List? ?? const []) faltante as String],
    pendienteRh: json['pendiente_rh'] as bool? ?? false,
  );

  final TipoBaja tipo;
  final int id;
  final String nombre;
  final String puesto;
  final String departamento;

  /// `proceso_finiquito` / `finiquitado` / `activo` (no renovado que todavía
  /// no vence) o, en practicantes, `proceso_baja` / `baja`.
  final String estatus;
  final String motivoBaja;
  final DateTime? fechaBaja;
  final bool noRenovado;
  final String motivoNoRenovacion;

  /// Cuándo vence el contrato de un no renovado.
  final DateTime? fechaVencimiento;
  final bool bajaPorAbandono;
  final String? causa;
  final EstadoFormatoBaja? formatoBaja;
  final String? formatoUrl;
  final String? formatoLlenoUrl;
  final String? finiquitoUrl;
  final String tipoPracticante;
  final String universidad;
  final DateTime? fechaTerminacion;
  final List<DocumentoBaja> documentos;
  final List<PasoBaja> pasos;
  final List<String> faltantes;

  /// Le toca algo a RH (etiqueta "Pendiente"; cuenta en el número rojo del
  /// menú).
  final bool pendienteRh;

  bool get esEmpleado => tipo == TipoBaja.empleado;

  /// Ya terminó: finiquitado o, en practicantes, dado de baja.
  bool get terminada => estatus == 'finiquitado' || estatus == 'baja';

  /// Empleado en proceso de finiquito (un no renovado que todavía no vence
  /// sigue activo).
  bool get enProcesoFiniquito => estatus == 'proceso_finiquito';

  String? get causaTexto => _causas[causa];

  int get pasosHechos => pasos.where((paso) => paso.hecho).length;

  /// Documentos de separación que ya se subieron (por campo del backend).
  Set<String> get documentosSubidos => {
    for (final documento in documentos)
      if (documento.subido) documento.campo,
  };
}

DateTime? _fecha(Object? valor) {
  if (valor is! String || valor.isEmpty) return null;
  final fecha = DateTime.parse(valor);
  // Las que traen hora vienen en UTC; las de puro día, tal cual.
  return valor.length > 10 ? fecha.toLocal() : fecha;
}
