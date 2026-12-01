import 'package:flutter_test/flutter_test.dart';
import 'package:ri_rh_v2/data/services/api/models/empleado/empleado_api_model.dart';
import 'package:ri_rh_v2/domain/models/empleados/tipo_contrato.dart';

Map<String, Object?> _empleadoJson([Map<String, Object?> extra = const {}]) => {
  'id': 1,
  'usuario': 0,
  'jefe': 0,
  'nombre_completo': 'Prueba',
  'fecha_nacimiento': '1990-01-01',
  'escolaridad': 'preparatoria',
  'clabe_interbancaria': '0',
  'numero_contacto': '1',
  'contacto_emergencia': '1',
  'rfc': 'X',
  'curp': 'X',
  'numero_seguro_social': '1',
  'direccion_completa': 'x',
  'monto_retencion_infonavit': '0.00',
  'puesto': 1,
  'estatus': 'activo',
  'salario_diario': '300.00',
  'has_signature': false,
  ...extra,
};

void main() {
  test('un servidor viejo no manda el contrato: sin capturar y sin poder editarlo', () {
    final modelo = EmpleadoApiModel.fromJson(_empleadoJson());
    expect(modelo.tipoContratoVigente, isNull);
    expect(modelo.fechaTerminacionVigente, isNull);
    expect(modelo.contratoEditable, isFalse);
  });

  test('lee el contrato vigente', () {
    final modelo = EmpleadoApiModel.fromJson(_empleadoJson({
      'tipo_contrato_vigente': 'determinado',
      'fecha_terminacion_vigente': '2027-01-30',
      'contrato_editable': false,
    }));
    expect(TipoContrato.deValor(modelo.tipoContratoVigente), TipoContrato.determinado);
    expect(modelo.fechaTerminacionVigente, DateTime(2027, 1, 30));
  });

  test('tipos de contrato', () {
    expect(TipoContrato.deValor(null), isNull);
    expect(TipoContrato.deValor(''), isNull);
    expect(TipoContrato.deValor('otro_que_no_existe'), isNull);
    expect(TipoContrato.deValor('indeterminado')!.vence, isFalse);
    for (final tipo in [TipoContrato.prueba, TipoContrato.capacitacion, TipoContrato.determinado]) {
      expect(tipo.vence, isTrue, reason: tipo.name);
    }
  });
}
