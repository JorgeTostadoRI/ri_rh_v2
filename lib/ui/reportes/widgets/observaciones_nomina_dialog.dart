import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:ri_rh_v2/domain/models/reportes/observaciones_nomina.dart';
import 'package:ri_rh_v2/ui/core/themes/app_theme_provider.dart';
import 'package:ri_rh_v2/ui/core/ui/snack_bar.dart';
import 'package:ri_rh_v2/ui/reportes/viewmodels/reporte_incidencia_nomina_viewmodel.dart';
import 'package:ri_rh_v2/utils/plataforma.dart';
import 'package:ri_rh_v2/utils/result.dart';

/// Máximo que acepta el backend (ri_rh/observaciones_nomina.py).
const maxCaracteresObservaciones = 5000;

/// "Semana del 7 al 13 de diciembre" (o "del 31 de diciembre al 6 de
/// enero" si cambia de mes). [inicio] es el primer dia de la semana de
/// nomina: lunes, o jueves desde el cambio. [fin] es su ultimo dia, como lo
/// manda el backend: la semana corta de la transicion acaba el miercoles
/// ("del 28 al 30 de diciembre"). Si no llega, la semana es de siete dias.
String tituloSemana(DateTime inicio, {DateTime? fin}) {
  final ultimo = fin ?? inicio.add(const Duration(days: 6));
  final diaMes = DateFormat("d 'de' MMMM", 'es_ES');
  final desde = inicio.month == ultimo.month ? '${inicio.day}' : diaMes.format(inicio);
  return 'Semana del $desde al ${diaMes.format(ultimo)}';
}

/// "viernes a las 7:20": cuándo sale el correo de nómina de esa semana, como
/// lo manda el backend (la semana corta de la transición a jueves-miércoles
/// sale el miércoles 30 de diciembre). Si no lo manda, el de siempre.
String cuandoSeEnvian(ObservacionesNomina? observaciones) => _envio(observaciones, "EEEE 'a las' H:mm", 'viernes a las 7:20');

/// Solo el día: "viernes" (ver [cuandoSeEnvian]).
String diaDeEnvio(ObservacionesNomina? observaciones) => _envio(observaciones, 'EEEE', 'viernes');

String _envio(ObservacionesNomina? observaciones, String formato, String deSiempre) {
  final seEnvia = observaciones?.seEnvia?.toLocal();
  return seEnvia == null ? deSiempre : DateFormat(formato, 'es_ES').format(seEnvia);
}

/// Botón "Observaciones" de la barra de Incidencias para nómina: abre la
/// ventana con el texto de RH para el correo del viernes. Punto naranja si
/// ya hay texto; candado si el correo ya salió.
class ObservacionesNominaBoton extends StatelessWidget {
  const ObservacionesNominaBoton({super.key, required this.viewmodel});

  final ReporteIncidenciaNominaViewmodel viewmodel;

  Future<void> _abrir(BuildContext context) async {
    if (viewmodel.observaciones == null) {
      await viewmodel.cargarObservaciones.execute();
      if (!context.mounted) return;
      if (viewmodel.observaciones == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          errorSnackBar(context, 'No se pudieron cargar las observaciones'),
        );
        return;
      }
    }
    final guardadas = await showDialog<bool>(
      context: context,
      builder: (context) => ObservacionesNominaDialog(viewmodel: viewmodel),
    );
    if (guardadas == true && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Observaciones guardadas'), persist: false),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge([viewmodel, viewmodel.cargarObservaciones]),
      builder: (context, _) {
        final observaciones = viewmodel.observaciones;
        final enviado = observaciones?.enviado ?? false;
        final tieneTexto = observaciones?.texto.isNotEmpty ?? false;
        final cargando = viewmodel.cargarObservaciones.running;

        return Tooltip(
          message: enviado
              ? 'Ya se enviaron en el correo de nómina'
              : 'Texto para el correo de nómina del ${diaDeEnvio(observaciones)}',
          child: OutlinedButton.icon(
            style: OutlinedButton.styleFrom(
              backgroundColor: context.rh.superficie,
              foregroundColor: context.rh.titulo,
              iconColor: primaryColor,
            ),
            onPressed: cargando ? null : () => _abrir(context),
            icon: Badge(
              isLabelVisible: tieneTexto,
              smallSize: 8,
              backgroundColor: primaryColor,
              child: Icon(enviado ? LucideIcons.lock : LucideIcons.messageSquareText),
            ),
            label: const Text('Observaciones'),
          ),
        );
      },
    );
  }
}

/// Ventana de las observaciones de la semana: el texto de RH (editable
/// hasta que sale el correo del viernes), las bajas que agrega el sistema y
/// cuándo se envían. Guarda ella misma; si falla se queda abierta con el
/// texto. Regresa true al guardar.
class ObservacionesNominaDialog extends StatefulWidget {
  const ObservacionesNominaDialog({super.key, required this.viewmodel});

  final ReporteIncidenciaNominaViewmodel viewmodel;

  @override
  State<ObservacionesNominaDialog> createState() => _ObservacionesNominaDialogState();
}

class _ObservacionesNominaDialogState extends State<ObservacionesNominaDialog> {
  static final _fechaHora = DateFormat("EEEE d 'de' MMMM 'a las' H:mm", 'es_ES');

  late final TextEditingController _controller = TextEditingController(
    text: widget.viewmodel.observaciones?.texto ?? '',
  );
  String? _error;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _guardar() async {
    setState(() => _error = null);
    final guardar = widget.viewmodel.guardarObservaciones;
    await guardar.execute(_controller.text.trim());
    final result = guardar.result;
    guardar.clearResult();
    if (!mounted) return;
    if (result case Error(:final error)) {
      setState(() => _error = ReporteIncidenciaNominaViewmodel.mensajeAlGuardarObservaciones(error));
      return;
    }
    Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge([widget.viewmodel, widget.viewmodel.guardarObservaciones]),
      builder: (context, _) {
        final observaciones = widget.viewmodel.observaciones;
        if (observaciones == null) return const SizedBox.shrink();
        final enviado = observaciones.enviado;
        final guardando = widget.viewmodel.guardarObservaciones.running;
        final suave = TextStyle(color: context.rh.etiquetaSuave, fontSize: 13);
        final enviadoEn = observaciones.enviadoEn?.toLocal();

        return AlertDialog(
          insetPadding: esNavegadorMovil ? const EdgeInsets.symmetric(horizontal: 16, vertical: 24) : null,
          title: Text('Observaciones · ${tituloSemana(observaciones.semana, fin: observaciones.fin)}'),
          content: SizedBox(
            width: 560,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: .min,
                crossAxisAlignment: .start,
                spacing: 16,
                children: [
                  // El correo salio mientras escribia: aviso arriba.
                  if (enviado && _error != null)
                    Text(_error!, style: TextStyle(color: context.rh.error)),
                  if (enviado)
                    observaciones.texto.isEmpty
                        ? Text('Sin observaciones.', style: suave.copyWith(fontStyle: FontStyle.italic, fontSize: 14))
                        : SelectableText(observaciones.texto, style: TextStyle(color: context.rh.titulo))
                  else
                    TextField(
                      controller: _controller,
                      autofocus: true,
                      enabled: !guardando,
                      minLines: 6,
                      maxLines: 14,
                      maxLength: maxCaracteresObservaciones,
                      keyboardType: TextInputType.multiline,
                      decoration: InputDecoration(
                        hintText: 'Ej. Juan Pérez: permiso especial autorizado por Dirección el martes.',
                        helperText: 'Situaciones poco comunes que el contador deba saber.',
                        helperMaxLines: 2,
                        errorText: _error,
                        errorMaxLines: 3,
                        border: const OutlineInputBorder(),
                      ),
                    ),
                  if (observaciones.bajas.isNotEmpty)
                    Column(
                      crossAxisAlignment: .start,
                      spacing: 4,
                      children: [
                        Text('El sistema agrega las bajas de la semana:', style: suave),
                        for (final baja in observaciones.bajas)
                          Text.rich(
                            TextSpan(children: [
                              const TextSpan(text: '•  '),
                              TextSpan(text: baja.nombre, style: const TextStyle(fontWeight: FontWeight.w600)),
                              TextSpan(text: ': ${baja.motivo}'),
                            ]),
                            style: TextStyle(color: context.rh.etiqueta, fontSize: 13),
                          ),
                      ],
                    ),
                  Row(
                    spacing: 8,
                    crossAxisAlignment: .start,
                    children: [
                      Icon(
                        enviado ? LucideIcons.mailCheck : LucideIcons.info,
                        size: 16,
                        color: enviado ? context.rh.exito : context.rh.etiquetaSuave,
                      ),
                      Expanded(
                        child: Text(
                          [
                            if (enviado)
                              enviadoEn == null
                                  ? 'Ya se enviaron en el correo de nómina; ya no se pueden cambiar.'
                                  : 'Ya se enviaron en el correo de nómina del ${_fechaHora.format(enviadoEn)}; ya no se pueden cambiar.'
                            else
                              'Se envían en el correo de nómina del ${cuandoSeEnvian(observaciones)}.',
                            if (observaciones.editadoPor != null) 'Última edición: ${observaciones.editadoPor}.',
                          ].join(' '),
                          style: suave,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          actions: enviado
              ? [
                  ElevatedButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: const Text('Cerrar'),
                  ),
                ]
              : [
                  OutlinedButton(
                    onPressed: guardando ? null : () => Navigator.of(context).pop(),
                    child: const Text('Cancelar'),
                  ),
                  ElevatedButton(
                    onPressed: guardando ? null : _guardar,
                    child: guardando
                        ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2))
                        : const Text('Guardar'),
                  ),
                ],
        );
      },
    );
  }
}
