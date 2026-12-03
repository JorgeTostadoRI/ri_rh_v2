import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:ri_rh_v2/ui/core/ui/form/date_form_field.dart';

/// Campo "Motivo de la baja" de los diálogos que pasan a alguien a proceso
/// de finiquito (empleados) o de baja (practicantes). Texto libre y
/// obligatorio: sale tal cual en las observaciones del correo semanal de
/// incidencias de nómina. Si el paso viene de un proceso automático (no
/// renovación, terminación de prácticas) llega prellenado y RH lo puede
/// ajustar.
class MotivoBajaField extends StatelessWidget {
  const MotivoBajaField({super.key, required this.controller, this.enabled = true});

  final TextEditingController controller;
  final bool enabled;

  static String? validar(String? valor) =>
      (valor == null || valor.trim().isEmpty) ? 'Escribe el motivo de la baja' : null;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      enabled: enabled,
      autofocus: controller.text.isEmpty,
      minLines: 2,
      maxLines: 4,
      textCapitalization: TextCapitalization.sentences,
      decoration: const InputDecoration(
        labelText: 'Motivo de la baja',
        hintText: 'Ej. Renuncia voluntaria, baja por ausentismo…',
        helperText: 'Se agrega tal cual en el correo de incidencias de nómina.',
        helperMaxLines: 2,
        alignLabelWithHint: true,
      ),
      validator: validar,
    );
  }
}

/// Campo "Fecha de baja" de esos mismos diálogos, obligatorio: desde ese día
/// (ya cuenta como baja; ej. el día en que vence su contrato) se marca "B"
/// en el reporte de incidencias. Llega prellenado si viene de un proceso
/// automático.
class FechaBajaField extends StatelessWidget {
  const FechaBajaField({super.key, required this.sugerida, required this.onSaved, this.enabled = true});

  final DateTime? sugerida;
  final ValueChanged<DateTime?> onSaved;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    return DateFormField(
      initialValue: sugerida == null ? null : DateFormat('dd/MM/yy').format(sugerida!),
      required: true,
      readOnly: !enabled,
      onDateSaved: onSaved,
      decoration: const InputDecoration(
        labelText: 'Fecha de baja',
        helperText: 'Desde este día se marca B en el reporte de incidencias.',
        helperMaxLines: 2,
      ),
    );
  }
}
