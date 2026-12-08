import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:ri_rh_v2/ui/core/themes/rh_colores.dart';
import 'package:ri_rh_v2/ui/core/viewmodels/download_viewmodel.dart';
import 'package:ri_rh_v2/ui/core/viewmodels/file_preview_viewmodel.dart';
import 'package:ri_rh_v2/ui/expediente/widgets/document_viewer_dialog.dart';
import 'package:ri_rh_v2/data/repositories/empleados/empleados_repository.dart';
import 'package:ri_rh_v2/ui/core/ui/step_timeline.dart';
import 'package:ri_rh_v2/ui/empleados/viewmodels/altas_imss_viewmodel.dart';
import 'package:ri_rh_v2/utils/datetime_extensions.dart';
import 'package:ri_rh_v2/utils/plataforma.dart';

const _fase2StepLabelsIndeterminado = ['Solicitud enviada', 'Alta archivada'];

/// Estatus de la baja de un no renovado con las palabras de RH (actividad 6):
/// es la etiqueta del punto verde en el que va y el texto junto a los pasos.
extension FormatoBajaEstatus on FormatoBajaEstado {
  String get estatus => switch (this) {
    FormatoBajaEstado.pendiente => 'Evaluación recibida',
    FormatoBajaEstado.conAbogadas => 'Proporcionales solicitados',
    FormatoBajaEstado.conContadores => 'Finiquito solicitado',
    FormatoBajaEstado.finiquitoRecibido => 'Convenio solicitado',
  };

  /// Qué falta o a quién se espera.
  String get detalle => switch (this) {
    FormatoBajaEstado.pendiente => 'falta llenar el formato de baja para solicitar los proporcionales',
    FormatoBajaEstado.conAbogadas => 'esperando que las abogadas suban el formato lleno',
    FormatoBajaEstado.conContadores => 'esperando que los contadores suban el finiquito',
    FormatoBajaEstado.finiquitoRecibido => 'el finiquito ya se envió a las abogadas',
  };

  /// Ej. "Finiquito solicitado: esperando que los contadores suban el finiquito".
  String get texto => '$estatus: $detalle';

  /// Las etiquetas de los puntos, una por estado, en orden.
  static final pasos = [for (final estado in FormatoBajaEstado.values) estado.estatus];
}

List<String> _fase2StepLabels(int totalSteps, EvaluacionRespuesta? respuesta, {FormatoBajaEstado? formatoBaja}) {
  if (totalSteps != 4) return _fase2StepLabelsIndeterminado;
  final resultado = switch (respuesta) {
    // Igual que al renovar, el paso que sigue es el documento que sube RH.
    // Los avisados antes de que existiera el formato (sin estado) se quedan
    // con el nombre de antes.
    EvaluacionRespuesta.noRenovar when formatoBaja == null => 'Formato de baja enviado',
    EvaluacionRespuesta.noRenovar => FormatoBajaEstado.conAbogadas.estatus,
    EvaluacionRespuesta.renovar => 'Contrato definitivo firmado',
    null => 'Resultado',
  };
  return [
    'Solicitud enviada', 'Alta archivada',
    if (respuesta == EvaluacionRespuesta.noRenovar && formatoBaja != null)
      FormatoBajaEstado.pendiente.estatus
    else
      'Evaluación',
    resultado,
    // Las abogadas llenan el punto 3, se les pide el finiquito a los
    // contadores y lo suben. Los avisados antes de que existiera el formato
    // (sin estado) se quedan en 4 pasos.
    if (respuesta == EvaluacionRespuesta.noRenovar && formatoBaja != null) ...[
      FormatoBajaEstado.conContadores.estatus,
      FormatoBajaEstado.finiquitoRecibido.estatus,
    ],
  ];
}

/// Paso actual de un no renovado según su formato de baja; null si no aplica.
int? _pasoFormatoBaja(FormatoBajaEstado? formatoBaja) => switch (formatoBaja) {
  FormatoBajaEstado.pendiente => 2,
  FormatoBajaEstado.conAbogadas => 3,
  FormatoBajaEstado.conContadores => 4,
  FormatoBajaEstado.finiquitoRecibido => 5,
  null => null,
};

int _fase2CurrentStep(Fase2Stage stage) => switch (stage) {
  Fase2Stage.pendienteEnvio => -1,
  Fase2Stage.enviado => 0,
  Fase2Stage.archivado => 1,
  Fase2Stage.evaluacionPendiente => 1,
  Fase2Stage.evaluacionRespondida => 2,
  Fase2Stage.contratoFirmado => 3,
  Fase2Stage.bajaIniciada => 3,
};

/// Progreso de "Fase 2" (seguimiento posterior a la contratación) de un
/// candidato ya contratado -- se muestra junto a su fila en la pestaña
/// "Pendientes" de Reclutamiento, debajo del `StepTimeline` de 6 pasos de
/// `CandidatoStage`. Contrato "indeterminado": 2 pasos, termina en "Alta
/// archivada". Contrato "determinado": 4 pasos -- al vencer su periodo de
/// prueba/capacitación, el jefe directo contesta la evaluación (actividad
/// 16, desde su propia pantalla, no desde aquí) y eso ejecuta directo el
/// contrato nuevo o la no renovación; RH solo archiva el contrato
/// definitivo ya firmado (actividad 18) una vez que vuelve firmado.
///
/// Cada acción/indicador aparece directo en la fila, condicionado al paso
/// en el que va el empleado -- en cualquier momento se ve solo lo que
/// corresponde a ese paso, nunca todo junto. "Ver documento" del PDF de
/// alta IMSS NO vive aquí -- esa es la única función de la pestaña "Altas
/// IMSS" (`fase2_altas_imss_section.dart`). `mostrarAcciones` controla si
/// se ven los botones de subir (solo RH).
class Fase2ProgressPanel extends StatefulWidget {
  const Fase2ProgressPanel({
    super.key,
    required this.item,
    required this.viewmodel,
    required this.mostrarAcciones,
    this.onFormatoBaja,
  });

  final AltaImssItem item;
  final AltasImssViewmodel viewmodel;
  final bool mostrarAcciones;

  /// Abre Revisar en la tarjeta del formato de baja.
  final VoidCallback? onFormatoBaja;

  @override
  State<Fase2ProgressPanel> createState() => _Fase2ProgressPanelState();
}

class _Fase2ProgressPanelState extends State<Fase2ProgressPanel> {
  @override
  void initState() {
    super.initState();
    widget.viewmodel.subirAltaImss.addListener(_onSubirAltaImss);
    widget.viewmodel.subirContratoDefinitivo.addListener(_onSubirContratoDefinitivo);
  }

  @override
  void dispose() {
    widget.viewmodel.subirAltaImss.removeListener(_onSubirAltaImss);
    widget.viewmodel.subirContratoDefinitivo.removeListener(_onSubirContratoDefinitivo);
    super.dispose();
  }

  void _onSubirAltaImss() {
    if (widget.viewmodel.subirAltaImss.completed) {
      widget.viewmodel.subirAltaImss.clearResult();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Alta IMSS archivada en el expediente')),
      );
      return;
    }
    if (widget.viewmodel.subirAltaImss.error) {
      final error = widget.viewmodel.subirAltaImss.result;
      widget.viewmodel.subirAltaImss.clearResult();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('No se pudo subir el archivo: $error')),
      );
    }
  }

  void _onSubirContratoDefinitivo() {
    if (widget.viewmodel.subirContratoDefinitivo.completed) {
      widget.viewmodel.subirContratoDefinitivo.clearResult();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Contrato definitivo archivado en el expediente')),
      );
      return;
    }
    if (widget.viewmodel.subirContratoDefinitivo.error) {
      final error = widget.viewmodel.subirContratoDefinitivo.result;
      widget.viewmodel.subirContratoDefinitivo.clearResult();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('No se pudo subir el archivo: $error')),
      );
    }
  }

  Future<void> _elegirYSubirAltaImss() async {
    final result = await FilePicker.pickFiles(type: FileType.custom, withData: true, allowedExtensions: ['pdf']);
    if (result == null || result.files.isEmpty) return;
    final archivo = result.files.first;
    if (!mounted) return;

    final confirmado = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        // En celular la ventana usa casi todo el ancho de la pantalla.
        insetPadding: esNavegadorMovil
            ? const EdgeInsets.symmetric(horizontal: 16, vertical: 24)
            : null,
        title: const Text('Subir alta IMSS'),
        content: Text(
          '¿Archivar "${archivo.name}" como el acuse de alta IMSS de ${widget.item.nombreCompleto}?',
        ),
        actions: [
          TextButton(onPressed: () => Navigator.of(context).pop(false), child: const Text('Cancelar')),
          ElevatedButton(onPressed: () => Navigator.of(context).pop(true), child: const Text('Subir')),
        ],
      ),
    );
    if (confirmado != true) return;

    widget.viewmodel.subirAltaImss.execute((empleadoId: widget.item.id, archivo: archivo));
  }

  Future<void> _elegirYSubirContratoDefinitivo() async {
    final result = await FilePicker.pickFiles(type: FileType.custom, withData: true, allowedExtensions: ['pdf']);
    if (result == null || result.files.isEmpty) return;
    final archivo = result.files.first;
    if (!mounted) return;

    final confirmado = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        // En celular la ventana usa casi todo el ancho de la pantalla.
        insetPadding: esNavegadorMovil
            ? const EdgeInsets.symmetric(horizontal: 16, vertical: 24)
            : null,
        title: const Text('Subir contrato definitivo'),
        content: Text(
          '¿Archivar "${archivo.name}" como el contrato definitivo firmado de ${widget.item.nombreCompleto}?',
        ),
        actions: [
          TextButton(onPressed: () => Navigator.of(context).pop(false), child: const Text('Cancelar')),
          ElevatedButton(onPressed: () => Navigator.of(context).pop(true), child: const Text('Subir')),
        ],
      ),
    );
    if (confirmado != true) return;

    widget.viewmodel.subirContratoDefinitivo.execute((empleadoId: widget.item.id, archivo: archivo));
  }

  String _estadoTexto(AltaImssItem item) => switch (item.fase2Stage) {
    Fase2Stage.pendienteEnvio => 'Pendiente del envío del viernes',
    Fase2Stage.enviado => 'Solicitud enviada, esperando acuse del contador',
    Fase2Stage.archivado => 'Alta archivada en el expediente',
    Fase2Stage.evaluacionPendiente => 'Alta archivada, esperando que el jefe directo conteste la evaluación',
    Fase2Stage.evaluacionRespondida => 'Evaluación contestada, pendiente el contrato definitivo',
    Fase2Stage.contratoFirmado => 'Contrato definitivo firmado y archivado',
    Fase2Stage.bajaIniciada when item.formatoBaja != null => 'No se renueva -- ${item.formatoBaja!.texto}',
    Fase2Stage.bajaIniciada => 'No se renueva -- pasa a proceso de finiquito el día que vence su periodo',
  };

  static Widget _procesoCompletadoChip(RhColores c) => Chip(
    avatar: Icon(Icons.check_circle, size: 16, color: c.exitoFuerte),
    label: const Text('Proceso completado'),
    backgroundColor: c.exitoSuave,
  );

  /// Lo único que se muestra junto al `StepTimeline`, según el paso actual
  /// -- nunca más de una cosa a la vez.
  List<Widget> _accionInline(AltaImssItem item) {
    switch (item.fase2Stage) {
      case Fase2Stage.enviado:
        if (!widget.mostrarAcciones) return const [];
        return [
          ListenableBuilder(
            listenable: widget.viewmodel.subirAltaImss,
            builder: (context, _) => TextButton.icon(
              onPressed: widget.viewmodel.subirAltaImss.running ? null : _elegirYSubirAltaImss,
              icon: const Icon(Icons.upload_outlined, size: 16),
              label: const Text('Subir alta IMSS'),
            ),
          ),
        ];

      case Fase2Stage.evaluacionPendiente:
        // El chip para contestarla solo le sale al jefe directo (ver
        // _CandidatoRow en vacantes_screen.dart) -- aquí basta el texto.
        return const [];

      case Fase2Stage.evaluacionRespondida:
        return [
          Text(
            item.evaluacionRespuesta == EvaluacionRespuesta.renovar
                ? 'El jefe recomendó renovar'
                : 'El jefe recomendó no renovar: ${item.evaluacionMotivoNoRenovacion}',
            style: TextStyle(fontSize: 11, color: context.rh.etiqueta),
          ),
          if (widget.mostrarAcciones)
            ListenableBuilder(
              listenable: widget.viewmodel.subirContratoDefinitivo,
              builder: (context, _) => TextButton.icon(
                onPressed: widget.viewmodel.subirContratoDefinitivo.running ? null : _elegirYSubirContratoDefinitivo,
                icon: const Icon(Icons.upload_outlined, size: 16),
                label: const Text('Subir contrato definitivo'),
              ),
            ),
        ];

      case Fase2Stage.contratoFirmado:
        // Renovó y ya se archivó el contrato definitivo -- no queda nada
        // más por hacer para este empleado.
        return [_procesoCompletadoChip(context.rh)];

      case Fase2Stage.bajaIniciada:
        // Los avisados antes del formato (sin estado) solo llevan el chip.
        if (item.formatoBaja == null) return const [ChipSinLaborar('No se renueva')];
        final onFormatoBaja = widget.onFormatoBaja;
        return [
          if (item.formatoBaja != FormatoBajaEstado.pendiente) const ChipSinLaborar('No se renueva'),
          if (item.evaluacionMotivoNoRenovacion.isNotEmpty)
            Text(
              'El jefe decidió no renovar: ${item.evaluacionMotivoNoRenovacion}',
              style: TextStyle(fontSize: 11, color: context.rh.etiqueta),
            ),
          if (item.formatoBaja == FormatoBajaEstado.finiquitoRecibido && item.finiquitoUrl != null)
            VerFiniquitoBoton(url: item.finiquitoUrl!)
          else if (item.formatoBaja == FormatoBajaEstado.conContadores && item.formatoBajaLlenoUrl != null)
            VerFormatoLlenoBoton(url: item.formatoBajaLlenoUrl!)
          else if (widget.mostrarAcciones && onFormatoBaja != null)
            FormatoBajaBoton(estado: item.formatoBaja!, onPressed: onFormatoBaja),
        ];

      case Fase2Stage.archivado:
        // Para "indeterminado" (2 pasos) este SÍ es el último paso -- no
        // hay evaluación/contrato definitivo después, así que ya terminó
        // todo su seguimiento. Para "determinado" (4 pasos) es solo un
        // paso intermedio (le sigue la evaluación), nada que mostrar aquí
        // todavía.
        return item.fase2TotalSteps == 2 ? [_procesoCompletadoChip(context.rh)] : const [];

      case Fase2Stage.pendienteEnvio:
        return const [];
    }
  }

  @override
  Widget build(BuildContext context) {
    final item = widget.item;

    return Wrap(
      spacing: 8,
      runSpacing: 4,
      crossAxisAlignment: .center,
      children: [
        StepTimeline(
          length: _fase2StepLabels(item.fase2TotalSteps, item.evaluacionRespuesta, formatoBaja: item.formatoBaja).length,
          currentStep: _pasoFormatoBaja(item.formatoBaja) ?? _fase2CurrentStep(item.fase2Stage),
          stepLabels: _fase2StepLabels(item.fase2TotalSteps, item.evaluacionRespuesta, formatoBaja: item.formatoBaja),
          color: Colors.blue,
        ),
        Text(_estadoTexto(item), style: TextStyle(fontSize: 11, color: context.rh.etiqueta)),
        // En "no se renueva" sí se muestra: es el día en que pasa a proceso
        // de finiquito.
        if (item.fechaVencimientoPeriodo != null &&
            item.fase2Stage != Fase2Stage.contratoFirmado)
          Text(
            'Vence el ${item.fechaVencimientoPeriodo!.toShortIsoString()}',
            style: TextStyle(fontSize: 11, color: context.rh.etiqueta),
          ),
        ..._accionInline(item),
      ],
    );
  }
}

/// Chip de empleado que deja de laborar: "No se renueva" en su seguimiento,
/// y en la tarjeta de Reclutamiento una vez que ya no está activo (ver
/// `CandidatoStageGetters.avisoBaja`).
class ChipSinLaborar extends StatelessWidget {
  const ChipSinLaborar(this.texto, {super.key});

  final String texto;

  @override
  Widget build(BuildContext context) {
    return Chip(
      avatar: Icon(Icons.person_off_outlined, size: 16, color: context.rh.segun(claro: const Color(0xFF9A3412), oscuro: const Color(0xFFFF9254))),
      label: Text(texto),
      backgroundColor: context.rh.acentoSuave,
    );
  }
}

const _stagePorValor = {
  'pendiente_envio': Fase2Stage.pendienteEnvio,
  'enviado': Fase2Stage.enviado,
  'archivado': Fase2Stage.archivado,
  'evaluacion_pendiente': Fase2Stage.evaluacionPendiente,
  'evaluacion_respondida': Fase2Stage.evaluacionRespondida,
  'contrato_firmado': Fase2Stage.contratoFirmado,
  'baja_iniciada': Fase2Stage.bajaIniciada,
};

/// Contratado que ya no labora: ya no viene en la lista de Altas IMSS (solo
/// trae activos), así que sus pasos azules se arman con lo que trae el
/// candidato -- en el paso donde se quedó -- y junto a ellos el aviso de
/// baja (`aviso`, ej. "No se renovó · Proceso de finiquito"). Sin esos datos
/// (servidor viejo) solo se muestra el aviso.
class Fase2PasosSinLaborar extends StatelessWidget {
  const Fase2PasosSinLaborar({
    super.key,
    required this.aviso,
    required this.fase2Stage,
    required this.fase2TotalSteps,
    required this.noRenovado,
    this.formatoBaja,
    this.motivo,
    this.accion,
  });

  final String aviso;
  final String? fase2Stage;
  final int? fase2TotalSteps;
  final bool noRenovado;

  /// En qué va su formato de baja (aunque ya no labore).
  final FormatoBajaEstado? formatoBaja;

  /// El motivo que dio el jefe al no renovar.
  final String? motivo;

  /// "Llenar formato de baja" (solo RH), "Ver formato lleno" o "Ver finiquito".
  final Widget? accion;

  @override
  Widget build(BuildContext context) {
    final stage = _stagePorValor[fase2Stage];
    final total = fase2TotalSteps;
    final Widget? pasos;
    if (stage == null || total == null) {
      pasos = null;
    } else {
      final respuesta = noRenovado
          ? EvaluacionRespuesta.noRenovar
          : (stage == Fase2Stage.evaluacionRespondida || stage == Fase2Stage.contratoFirmado)
              ? EvaluacionRespuesta.renovar
              : null;
      final etiquetas = _fase2StepLabels(total, respuesta, formatoBaja: formatoBaja);
      pasos = StepTimeline(
        length: etiquetas.length,
        currentStep: _pasoFormatoBaja(formatoBaja) ?? _fase2CurrentStep(stage),
        stepLabels: etiquetas,
        color: Colors.blue,
      );
    }
    final textoFormato = formatoBaja?.texto;
    final pendiente = textoFormato == null
        ? null
        : Text(textoFormato, style: TextStyle(fontSize: 11, color: context.rh.etiqueta));
    final motivoTexto = (motivo == null || motivo!.isEmpty || formatoBaja == null)
        ? null
        : Text('El jefe decidió no renovar: $motivo', style: TextStyle(fontSize: 11, color: context.rh.etiqueta));

    if (esNavegadorMovil) {
      // En celular el aviso completo no cabe junto a los pasos ni en un
      // renglón del chip: el estatus va abajo, en texto chico.
      final [motivo, estatus] = aviso.split(' · ');
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 4,
        children: [
          ?pasos,
          ChipSinLaborar(motivo),
          Text(estatus, style: TextStyle(fontSize: 11, color: context.rh.etiqueta)),
          ?pendiente,
          ?motivoTexto,
          ?accion,
        ],
      );
    }
    return Wrap(
      spacing: 8,
      runSpacing: 4,
      crossAxisAlignment: .center,
      children: [?pasos, ChipSinLaborar(aviso), ?pendiente, ?motivoTexto, ?accion],
    );
  }
}

/// Lleva a Revisar, directo en la tarjeta del formato de baja: "Llenar
/// formato de baja" mientras RH no lo envía a las abogadas, y "Ver formato de
/// baja" después (ahí se puede corregir y reenviar).
class FormatoBajaBoton extends StatelessWidget {
  const FormatoBajaBoton({super.key, required this.estado, required this.onPressed});

  final FormatoBajaEstado estado;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final pendiente = estado == FormatoBajaEstado.pendiente;
    return TextButton.icon(
      onPressed: onPressed,
      icon: Icon(pendiente ? Icons.edit_note_outlined : Icons.description_outlined, size: 16),
      label: Text(pendiente ? 'Llenar formato de baja' : 'Ver formato de baja'),
    );
  }
}

/// "Ver formato lleno": el formato de baja que llenaron las abogadas y se
/// mandó a los contadores.
class VerFormatoLlenoBoton extends StatelessWidget {
  const VerFormatoLlenoBoton({super.key, required this.url});

  final String url;

  void _ver(BuildContext context) {
    showDocumentViewer(
      context,
      name: 'Formato de baja lleno',
      url: url,
      viewmodel: FilePreviewViewmodel(log: context.read(), fileDownloadService: context.read()),
      onDownload: () => context.read<DownloadViewmodel>().downloadFile.execute(
        DownloadFileParams(filename: url.split('/').last, url: url),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return TextButton.icon(
      onPressed: () => _ver(context),
      icon: const Icon(Icons.visibility_outlined, size: 16),
      label: const Text('Ver formato lleno'),
    );
  }
}

/// "Ver finiquito": el que subieron los contadores. Si es PDF se abre en el
/// visor; si es Excel se descarga.
class VerFiniquitoBoton extends StatelessWidget {
  const VerFiniquitoBoton({super.key, required this.url});

  final String url;

  void _ver(BuildContext context) {
    if (Uri.parse(url).path.toLowerCase().endsWith('.pdf')) {
      showDocumentViewer(
        context,
        name: 'Finiquito',
        url: url,
        viewmodel: FilePreviewViewmodel(log: context.read(), fileDownloadService: context.read()),
        onDownload: () => _descargar(context),
      );
      return;
    }
    _descargar(context);
  }

  void _descargar(BuildContext context) {
    context.read<DownloadViewmodel>().downloadFile.execute(
      DownloadFileParams(filename: Uri.parse(url).pathSegments.last, url: url),
    );
  }

  @override
  Widget build(BuildContext context) {
    return TextButton.icon(
      onPressed: () => _ver(context),
      icon: const Icon(Icons.request_quote_outlined, size: 16),
      label: const Text('Ver finiquito'),
    );
  }
}
