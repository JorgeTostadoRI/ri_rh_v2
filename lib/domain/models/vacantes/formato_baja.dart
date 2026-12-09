import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:ri_rh_v2/utils/datetime_extensions.dart';

part 'formato_baja.freezed.dart';
part 'formato_baja.g.dart';

/// Fecha sin hora ('2026-11-26'), como la guarda el backend.
class FechaSinHoraConverter implements JsonConverter<DateTime?, String?> {
  const FechaSinHoraConverter();

  @override
  DateTime? fromJson(String? json) => json == null || json.isEmpty ? null : DateTime.tryParse(json);

  @override
  String? toJson(DateTime? fecha) => fecha?.toShortIsoString();
}

/// Causa de terminación (punto 2 del formato) -- valor que guarda el backend
/// y su etiqueta, igual que en el PDF.
const causasTerminacion = <(String, String)>[
  ('renuncia', 'Renuncia voluntaria'),
  ('rescision', 'Rescisión imputable al trabajador'),
  ('mutuo', 'Mutuo consentimiento / convenio'),
  ('terminacion', 'Terminación de contrato'),
  ('patron', 'Separación imputable al patrón'),
  ('otro', 'Otra causa'),
];

/// Documentación soporte (punto 4 del formato).
const documentosSoporte = <(String, String)>[
  ('renuncia', 'Renuncia firmada'),
  ('faltas', 'Relación/evidencia de faltas'),
  ('aviso', 'Aviso de rescisión'),
  ('convenio', 'Convenio / acuerdo'),
  ('otro', 'Otro soporte'),
];

/// Lo que RH llena del formato de BAJAS ("Solicitud de baja y determinación
/// para finiquito"). El punto 3 no está aquí: lo llenan las abogadas.
@freezed
abstract class FormatoBajaDatos with _$FormatoBajaDatos {
  const factory FormatoBajaDatos({
    @Default('') String nombre,
    @Default('') String puesto,
    @Default('') String empresa,
    @JsonKey(name: 'fecha_ingreso') @FechaSinHoraConverter() DateTime? fechaIngreso,
    @JsonKey(name: 'ultimo_dia') @FechaSinHoraConverter() DateTime? ultimoDia,
    @JsonKey(name: 'fecha_baja') @FechaSinHoraConverter() DateTime? fechaBaja,
    /// Ver [causasTerminacion]; vacío si no se eligió.
    @Default('') String causa,
    @Default('') String descripcion,
    /// Ver [documentosSoporte].
    @Default(<String>[]) List<String> documentos,
    @Default('') String especificar,
    @Default('') String responsable,
    @JsonKey(name: 'fecha_autorizacion') @FechaSinHoraConverter() DateTime? fechaAutorizacion,
    /// "Confirmo que la causa, conceptos y días anteriores son los
    /// definitivos autorizados para cálculo."
    @Default(false) bool confirmacion,
  }) = _FormatoBajaDatos;

  factory FormatoBajaDatos.fromJson(Map<String, Object?> json) => _$FormatoBajaDatosFromJson(json);
}

/// El formato de baja de un empleado, como está en el servidor: el de un
/// contratado al que su jefe no renovó o el de cualquier otra baja (sección
/// Bajas, feat/2207).
@freezed
abstract class FormatoBaja with _$FormatoBaja {
  const factory FormatoBaja({
    /// 'pendiente' (RH no lo envía), 'con_abogadas' (falta que suban el punto
    /// 3), 'con_contadores' (ya lo subieron y se pidió el finiquito) o
    /// 'finiquito_recibido' (los contadores lo subieron y se mandó a las
    /// abogadas).
    required String estado,
    required FormatoBajaDatos datos,
    /// Campos obligatorios que faltan para poder enviarlo.
    @Default(<String>[]) List<String> faltantes,
    @JsonKey(name: 'motivo_jefe') @Default('') String motivoJefe,
    @JsonKey(name: 'enviado_en') DateTime? enviadoEn,
    /// El que se mandó a las abogadas (punto 3 en blanco).
    @JsonKey(name: 'formato_url') String? formatoUrl,
    /// El que subieron las abogadas con el punto 3 lleno.
    @JsonKey(name: 'formato_lleno_url') String? formatoLlenoUrl,
    /// El finiquito que subieron los contadores (PDF o Excel).
    @JsonKey(name: 'finiquito_url') String? finiquitoUrl,
    @JsonKey(name: 'finiquito_enviado_en') DateTime? finiquitoEnviadoEn,
    /// Es una no renovación (el jefe no renovó). Si no (renuncia, mutuo
    /// acuerdo... desde la sección Bajas), se muestra [motivoBaja]. Un
    /// backend viejo no lo manda: antes solo existía la no renovación.
    @JsonKey(name: 'no_renovado') @Default(true) bool noRenovado,
    /// El que capturó RH al pasarlo a proceso de finiquito.
    @JsonKey(name: 'motivo_baja') @Default('') String motivoBaja,
    /// La carta de renuncia ya subida (va adjunta en el aviso a las abogadas).
    @JsonKey(name: 'carta_renuncia_url') String? cartaRenunciaUrl,
  }) = _FormatoBaja;

  factory FormatoBaja.fromJson(Map<String, Object?> json) => _$FormatoBajaFromJson(json);
}
