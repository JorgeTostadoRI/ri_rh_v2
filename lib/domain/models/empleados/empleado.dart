import 'package:flutter/foundation.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:ri_rh_v2/data/services/api/models/empleado/empleado_api_model.dart';
import 'package:ri_rh_v2/domain/models/base_empleado/base_empleado.dart';
import 'package:ri_rh_v2/domain/models/credenciales_generadas/credenciales_generadas.dart';
import 'package:ri_rh_v2/domain/models/empleados/tipo_contrato.dart';
import 'package:ri_rh_v2/domain/models/puestos/puesto.dart';
import 'package:ri_rh_v2/domain/models/user/user.dart';
import 'package:ri_rh_v2/utils/model_exception.dart';

part 'empleado.freezed.dart';

enum Escolaridad {
  primaria,
  secundaria,
  preparatoria,
  universidad,
  postgrado;
}

enum EmpleadoEstatus {
  activo,
  @JsonValue('proceso_finiquito')
  procesoFiniquito,
  finiquitado;
}

@freezed
abstract class Empleado with _$Empleado {
  const factory Empleado({
    required BaseEmpleado base,
    required Escolaridad escolaridad,
    required double montoRetencionInfonavit,
    required EmpleadoEstatus estatus,
    int? antiguedad,
    int? diasVacaciones,
    required AltaEmpleo alta,
    required BajaEmpleo baja,
    CredencialesGeneradas? credencialesGeneradas,
    /// Finiquitado con "Forzar baja por abandono" (sin documentos de separación).
    @Default(false) bool bajaPorAbandono,
    /// Por qué se fue: lo escribe RH al pasarlo a proceso de finiquito o se
    /// llena solo en la no renovación. Sale en el correo de incidencias.
    @Default('') String motivoBaja,
    /// Con lo que se prellena el motivo al pasarlo a proceso de finiquito
    /// (ej. "No renovación de contrato: ..."); '' si no hay nada que proponer.
    @Default('') String motivoBajaSugerido,
    /// Con lo que se prellena la fecha de baja (el día en que vence su
    /// contrato, que ya cuenta como baja); null si nada.
    DateTime? fechaBajaSugerida,
    /// null si todavía no se captura (empleados dados de alta antes).
    TipoContrato? tipoContrato,
    /// Solo si el contrato vence; ya renovado (indeterminado) no tiene.
    DateTime? fechaTerminacionContrato,
    /// RH todavía lo puede capturar: se captura una sola vez.
    @Default(false) bool contratoEditable,
  }) = _Empleado;

  factory Empleado.fromApiModel({
    required EmpleadoApiModel model,
    required List<User> users,
    required List<Puesto> puestos,
  }) {
    late final User? user;
    late final User? jefe;
    late final Puesto puesto;

    try {
      final userIndex = model.userRef == 0 ? -1 : users.indexWhere((user) => user.id == model.userRef);
      if (userIndex != -1) {
        user = users[userIndex];
      } else {
        user = null;
      }

      final jefeIndex = model.userRef == 0 ? -1 : users.indexWhere((user) => user.id == model.jefeRef);
      if (jefeIndex != -1) {
        jefe = users[jefeIndex];
      } else {
        jefe = null;
      }
      puesto = puestos.firstWhere((puesto) => puesto.id == model.puestoRef);
    } on StateError {

      throw ModelException(
        'Failed to find element for Empleado',
        context: {
          'model': 'Empleado',
          'id': model.id,
          'userRef': model.userRef,
          'puestoRef': model.puestoRef,
        },
      );
    }

    return Empleado(
      base: BaseEmpleado(
        id: model.id,
        user: user,
        jefe: jefe,
        puesto: puesto,
        nombre: model.nombre,
        nacidoEn: model.fechaNacimiento,
        clabeInterbancaria: model.clabeInterbancaria,
        numeroContacto: model.numeroContacto,
        contactoEmergencia: model.contactoEmergencia,
        rfc: model.rfc,
        curp: model.curp,
        nss: model.nss,
        direccion: model.direccion,
        salario: model.salario,
        hasSignature: model.hasSignature,
        registradoEn: model.registeredAt,
        finalizadoEn: model.terminatedAt,
        files: BaseEmpleadoFiles(
          ineUrl: model.ineUrl,
          actaNacimientoUrl: model.actaNacimientoUrl,
          estadoCuentaUrl: model.estadoCuentaUrl,
          curpUrl: model.curpUrl,
          nssUrl: model.nssUrl,
          domicilioUrl: model.comprobanteDomicilioUrl,
          cvUrl: model.cvUrl,
        ),
      ),
      escolaridad: model.escolaridad,
      montoRetencionInfonavit: model.montoRetencionInfonavit,
      estatus: model.estatus,
      antiguedad: model.antiguedad,
      diasVacaciones: model.diasVacaciones,
      alta: AltaEmpleo(
        constanciaEstudioUrl: model.constanciaEstudioUrl,
        constanciaSituacionFiscalUrl: model.constanciaSituacionFiscalUrl,
        altaImssUrl: model.altaImssUrl,
        avisoInfonavitUrl: model.avisoInfonavitUrl,
        cartaRecomendacion1Url: model.cartaRecomendacion1Url,
        cartaRecomendacion2Url: model.cartaRecomendacion2Url,
        cartaRecomendacion3Url: model.cartaRecomendacion3Url,
        cartaNoAntecedentesPenalesUrl: model.cartaNoAntecedentesPenalesUrl,
        contratoLaboralUrl: model.contratoLaboralUrl,
        cartaOfertaUrl: model.cartaOfertaUrl,
        examenMedicoUrl: model.examenMedicoUrl,
      ),
      baja: BajaEmpleo(
        cartaRenunciaUrl: model.cartaRenunciaUrl,
        finiquitoUrl: model.finiquitoUrl,
        bajaImssUrl: model.bajaImssUrl,
        comprobanteFiniquitoUrl: model.comprobanteFiniquitoUrl,
      ),
      credencialesGeneradas: model.credencialesGeneradas,
      bajaPorAbandono: model.bajaPorAbandono,
      motivoBaja: model.motivoBaja,
      motivoBajaSugerido: model.motivoBajaSugerido,
      fechaBajaSugerida: model.fechaBajaSugerida,
      tipoContrato: TipoContrato.deValor(model.tipoContratoVigente),
      fechaTerminacionContrato: model.fechaTerminacionVigente,
      contratoEditable: model.contratoEditable,
    );
  }
}

@freezed
abstract class AltaEmpleo with _$AltaEmpleo {
  const factory AltaEmpleo({
    String? constanciaEstudioUrl,
    String? constanciaSituacionFiscalUrl,
    String? altaImssUrl,
    String? avisoInfonavitUrl,
    String? cartaRecomendacion1Url,
    String? cartaRecomendacion2Url,
    String? cartaRecomendacion3Url,
    String? cartaNoAntecedentesPenalesUrl,
    String? contratoLaboralUrl,
    String? cartaOfertaUrl,
    String? examenMedicoUrl,
  }) = _AltaEmpleo;
}

@freezed
abstract class BajaEmpleo with _$BajaEmpleo {
  const factory BajaEmpleo({
    String? cartaRenunciaUrl,
    String? finiquitoUrl,
    String? bajaImssUrl,
    String? comprobanteFiniquitoUrl,
  }) = _BajaEmpleo;
}