import 'package:flutter_test/flutter_test.dart';
import 'package:ri_rh_v2/domain/models/vacantes/candidato.dart';

Candidato _candidato({String? estatus, bool noRenovado = false}) => Candidato(
  nombre: 'Prueba',
  correo: 'a@b.c',
  estado: CandidatoEstado.contratado,
  empleado: 1,
  empleadoEstatus: estatus,
  noRenovado: noRenovado,
);

void main() {
  test('no se renovó', () {
    expect(_candidato(estatus: 'proceso_finiquito', noRenovado: true).avisoBaja, 'No se renovó · Proceso de finiquito');
    expect(_candidato(estatus: 'finiquitado', noRenovado: true).avisoBaja, 'No se renovó · Finiquitado');
  });

  test('salió por otra razón', () {
    expect(_candidato(estatus: 'proceso_finiquito').avisoBaja, 'Ya no labora · Proceso de finiquito');
    expect(_candidato(estatus: 'finiquitado').avisoBaja, 'Ya no labora · Finiquitado');
  });

  test('activo o sin contratar: sin aviso', () {
    expect(_candidato(estatus: 'activo', noRenovado: true).avisoBaja, isNull);
    expect(_candidato().avisoBaja, isNull);
  });

  test('lee los campos que manda el servidor', () {
    final candidato = Candidato.fromJson({
      'nombre': 'Prueba',
      'correo': 'a@b.c',
      'estado': 'contratado',
      'empleado': 1,
      'empleado_estatus': 'finiquitado',
      'no_renovado': true,
    });
    expect(candidato.avisoBaja, 'No se renovó · Finiquitado');
    // Un servidor viejo no los manda: sin aviso, como antes.
    expect(Candidato.fromJson({'nombre': 'Prueba', 'correo': 'a@b.c'}).avisoBaja, isNull);
  });

  test('el no renovado suelta su lugar; los demás contratados no', () {
    expect(_candidato(estatus: 'activo', noRenovado: true).ocupaLugar, isFalse);
    expect(_candidato(estatus: 'proceso_finiquito', noRenovado: true).ocupaLugar, isFalse);
    // Renuncia o abandono: no reabre la vacante.
    expect(_candidato(estatus: 'finiquitado').ocupaLugar, isTrue);
    expect(_candidato(estatus: 'activo').ocupaLugar, isTrue);
    expect(const Candidato(nombre: 'x', correo: 'x').ocupaLugar, isTrue);
    expect(const Candidato(nombre: 'x', correo: 'x', estado: CandidatoEstado.expirado).ocupaLugar, isFalse);
  });
}
