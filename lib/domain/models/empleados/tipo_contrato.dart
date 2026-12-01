/// Tipo de contrato de un empleado -- mismas opciones que en Reclutamiento
/// (Candidato.TIPO_CONTRATO_CHOICES en el backend).
enum TipoContrato {
  indeterminado('indeterminado', 'Indeterminado'),
  prueba('prueba', 'Periodo a prueba (hasta 30 días)'),
  capacitacion('capacitacion', 'Capacitación (hasta 90 días)'),
  determinado('determinado', 'Determinado');

  const TipoContrato(this.valor, this.etiqueta);

  /// Como lo guarda el servidor.
  final String valor;
  final String etiqueta;

  /// Si tiene fecha de terminación (todos menos indeterminado).
  bool get vence => this != indeterminado;

  /// null si viene vacío o con un valor que esta versión no conoce.
  static TipoContrato? deValor(String? valor) {
    for (final tipo in values) {
      if (tipo.valor == valor) return tipo;
    }
    return null;
  }
}
