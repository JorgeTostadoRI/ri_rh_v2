/// Uso de la IA de Recursos Humanos (lectura de documentos de candidatos con
/// la llave exclusiva de RH). Ver ri_rh/uso_ia.py en el backend.
///
/// Cada "validación" es la lectura de todos los documentos de un candidato.
/// El costo es una estimación con los precios configurados en el servidor;
/// lo cobrado de verdad está en el panel de OpenAI de esa llave.
library;

int _entero(Object? valor) => (valor as num?)?.toInt() ?? 0;
double _decimal(Object? valor) => (valor as num?)?.toDouble() ?? 0;

/// Totales de un periodo (este mes, mes pasado o total).
class PeriodoUsoIA {
  const PeriodoUsoIA({
    required this.clave,
    required this.etiqueta,
    required this.validaciones,
    required this.tokensEntrada,
    required this.tokensSalida,
    required this.costoUsd,
  });

  factory PeriodoUsoIA.fromJson(Map<String, dynamic> json) => PeriodoUsoIA(
    clave: json['clave'] as String,
    etiqueta: json['etiqueta'] as String,
    validaciones: _entero(json['validaciones']),
    tokensEntrada: _entero(json['tokens_entrada']),
    tokensSalida: _entero(json['tokens_salida']),
    costoUsd: _decimal(json['costo_usd']),
  );

  final String clave;
  final String etiqueta;
  final int validaciones;
  final int tokensEntrada;
  final int tokensSalida;
  final double costoUsd;

  int get tokensTotales => tokensEntrada + tokensSalida;
}

/// Un día del mes actual (también los días sin uso).
class DiaUsoIA {
  const DiaUsoIA({
    required this.fecha,
    required this.validaciones,
    required this.tokensEntrada,
    required this.tokensSalida,
    required this.costoUsd,
  });

  factory DiaUsoIA.fromJson(Map<String, dynamic> json) => DiaUsoIA(
    fecha: DateTime.parse(json['fecha'] as String),
    validaciones: _entero(json['validaciones']),
    tokensEntrada: _entero(json['tokens_entrada']),
    tokensSalida: _entero(json['tokens_salida']),
    costoUsd: _decimal(json['costo_usd']),
  );

  final DateTime fecha;
  final int validaciones;
  final int tokensEntrada;
  final int tokensSalida;
  final double costoUsd;

  int get tokensTotales => tokensEntrada + tokensSalida;
}

/// Una validación de un candidato.
class ValidacionUsoIA {
  const ValidacionUsoIA({
    required this.id,
    required this.fecha,
    required this.candidato,
    required this.puesto,
    required this.modelo,
    required this.tokensEntrada,
    required this.tokensSalida,
    required this.costoUsd,
    required this.estado,
    required this.estadoTexto,
  });

  factory ValidacionUsoIA.fromJson(Map<String, dynamic> json) => ValidacionUsoIA(
    id: _entero(json['id']),
    fecha: DateTime.parse(json['fecha'] as String).toLocal(),
    candidato: json['candidato'] as String? ?? '',
    puesto: json['puesto'] as String? ?? '',
    modelo: json['modelo'] as String? ?? '',
    tokensEntrada: _entero(json['tokens_entrada']),
    tokensSalida: _entero(json['tokens_salida']),
    costoUsd: _decimal(json['costo_usd']),
    estado: json['estado'] as String? ?? '',
    estadoTexto: json['estado_display'] as String? ?? '',
  );

  final int id;
  final DateTime fecha;
  final String candidato;
  final String puesto;
  final String modelo;
  final int tokensEntrada;
  final int tokensSalida;
  final double costoUsd;

  /// `valido`, `invalido` o `no_validado`.
  final String estado;
  final String estadoTexto;
}

class UsoIA {
  const UsoIA({
    required this.modelo,
    required this.precioEntradaMillonUsd,
    required this.precioSalidaMillonUsd,
    required this.periodos,
    required this.porDia,
    required this.ultimas,
  });

  factory UsoIA.fromJson(Map<String, dynamic> json) => UsoIA(
    modelo: json['modelo'] as String? ?? '',
    precioEntradaMillonUsd: _decimal(json['precio_entrada_millon_usd']),
    precioSalidaMillonUsd: _decimal(json['precio_salida_millon_usd']),
    periodos: [
      for (final p in (json['periodos'] as List).cast<Map<String, dynamic>>()) PeriodoUsoIA.fromJson(p),
    ],
    porDia: [
      for (final d in (json['por_dia'] as List).cast<Map<String, dynamic>>()) DiaUsoIA.fromJson(d),
    ],
    ultimas: [
      for (final v in (json['ultimas'] as List).cast<Map<String, dynamic>>()) ValidacionUsoIA.fromJson(v),
    ],
  );

  /// Modelo configurado ahora en el servidor para leer documentos.
  final String modelo;
  final double precioEntradaMillonUsd;
  final double precioSalidaMillonUsd;

  /// Este mes, mes pasado y total, en ese orden.
  final List<PeriodoUsoIA> periodos;
  final List<DiaUsoIA> porDia;

  /// Las validaciones más recientes (hasta 50).
  final List<ValidacionUsoIA> ultimas;
}
