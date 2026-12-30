import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:provider/provider.dart';
import 'package:ri_rh_v2/domain/models/reportes/observaciones_nomina.dart';
import 'package:ri_rh_v2/ui/core/themes/app_theme_provider.dart';
import 'package:ri_rh_v2/ui/core/ui/snack_bar.dart';
import 'package:ri_rh_v2/ui/core/viewmodels/download_viewmodel.dart';
import 'package:ri_rh_v2/ui/core/viewmodels/file_preview_viewmodel.dart';
import 'package:ri_rh_v2/ui/expediente/widgets/document_viewer_dialog.dart';
import 'package:ri_rh_v2/ui/reportes/viewmodels/reporte_incidencia_nomina_viewmodel.dart';
import 'package:ri_rh_v2/utils/command.dart';
import 'package:ri_rh_v2/utils/plataforma.dart';
import 'package:ri_rh_v2/utils/result.dart';

/// Máximo que acepta el backend (ri_rh/observaciones_nomina.py).
const maxCaracteresObservaciones = 5000;

/// Lo que se puede adjuntar a las observaciones, como en el backend
/// (ri_rh/observaciones_nomina.py). PDF e imágenes se ven en el visor; Word
/// y Excel solo se descargan.
const extensionesDocumentoObservaciones = ['pdf', 'jpg', 'jpeg', 'png', 'doc', 'docx', 'xls', 'xlsx'];
const _extensionesConVista = {'pdf', 'jpg', 'jpeg', 'png'};
const maxMbDocumentoObservaciones = 10;
const _maxCaracteresNombreDocumento = 200;

// Debajo de este ancho (celular) los botones de un documento van en su
// propio renglón.
const _anchoParaUnRenglon = 420.0;

/// Abre el selector con los tipos que se aceptan; null si no eligió nada.
Future<PlatformFile?> elegirDocumentoObservaciones() async {
  final resultado = await FilePicker.pickFiles(
    type: FileType.custom,
    withData: true,
    allowedExtensions: extensionesDocumentoObservaciones,
  );
  return resultado?.files.firstOrNull;
}

/// Por qué no se puede adjuntar [archivo] (los mismos mensajes del
/// backend), o null si sí se puede.
String? problemaConDocumento(PlatformFile archivo) {
  if (!extensionesDocumentoObservaciones.contains((archivo.extension ?? '').toLowerCase())) {
    return 'Solo se pueden adjuntar PDF, imágenes (JPG o PNG), Word o Excel.';
  }
  if (archivo.size > maxMbDocumentoObservaciones * 1024 * 1024) {
    return 'El archivo pesa más de $maxMbDocumentoObservaciones MB.';
  }
  if (archivo.bytes == null) return 'No se pudo leer el archivo.';
  return null;
}

/// "230 KB", "1.4 MB".
String tamanoDeArchivo(int bytes) {
  const mb = 1024 * 1024;
  if (bytes < mb) return '${(bytes / 1024).ceil()} KB';
  return '${(bytes / mb).toStringAsFixed(1)} MB';
}

IconData _iconoDeDocumento(String extension) => switch (extension.toLowerCase()) {
  'pdf' || 'doc' || 'docx' => LucideIcons.fileText,
  'jpg' || 'jpeg' || 'png' => LucideIcons.fileImage,
  'xls' || 'xlsx' => LucideIcons.fileSpreadsheet,
  _ => LucideIcons.file,
};

/// Qué tipo de archivo es, para leerlo junto al nombre.
String _tipoDeDocumento(String extension) => switch (extension.toLowerCase()) {
  'pdf' => 'PDF',
  'jpg' || 'jpeg' || 'png' => 'Imagen',
  'doc' || 'docx' => 'Word',
  'xls' || 'xlsx' => 'Excel',
  final otro => otro.toUpperCase(),
};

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
/// ya hay texto o documentos. Se puede editar aunque el correo ya haya
/// salido.
class ObservacionesNominaBoton extends StatelessWidget {
  const ObservacionesNominaBoton({
    super.key,
    required this.viewmodel,
    this.elegirArchivo = elegirDocumentoObservaciones,
  });

  final ReporteIncidenciaNominaViewmodel viewmodel;
  // Para las pruebas, que no pueden abrir el selector de archivos.
  final Future<PlatformFile?> Function() elegirArchivo;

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
      builder: (context) => ObservacionesNominaDialog(viewmodel: viewmodel, elegirArchivo: elegirArchivo),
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
        final tieneAlgo = (observaciones?.texto.isNotEmpty ?? false) || (observaciones?.documentos.isNotEmpty ?? false);
        final cargando = viewmodel.cargarObservaciones.running;

        return Tooltip(
          message: enviado
              ? 'Ya salieron en el correo de nómina; se pueden seguir editando'
              : 'Texto para el correo de nómina del ${diaDeEnvio(observaciones)}',
          child: OutlinedButton.icon(
            style: OutlinedButton.styleFrom(
              backgroundColor: context.rh.superficie,
              foregroundColor: context.rh.titulo,
              iconColor: primaryColor,
            ),
            onPressed: cargando ? null : () => _abrir(context),
            icon: Badge(
              isLabelVisible: tieneAlgo,
              smallSize: 8,
              backgroundColor: primaryColor,
              child: const Icon(LucideIcons.messageSquareText),
            ),
            label: const Text('Observaciones'),
          ),
        );
      },
    );
  }
}

/// Ventana de las observaciones de la semana: el texto de RH, sus
/// documentos, las bajas que agrega el sistema y cuándo se envían. Se puede
/// editar siempre (pedido de RH, 2026-12-30); si el correo ya salió lo dice,
/// y lo que se cambie ya no va en él (solo en su reenvío manual a los
/// contadores). Guarda ella misma; si falla se queda abierta con el texto.
/// Regresa true al guardar el texto. Los documentos (pedido de RH,
/// 2026-12-30) van adjuntos en el correo y se guardan al momento: adjuntar,
/// ver, descargar, editar (nombre o archivo) y borrar.
class ObservacionesNominaDialog extends StatefulWidget {
  const ObservacionesNominaDialog({
    super.key,
    required this.viewmodel,
    this.elegirArchivo = elegirDocumentoObservaciones,
  });

  final ReporteIncidenciaNominaViewmodel viewmodel;
  final Future<PlatformFile?> Function() elegirArchivo;

  @override
  State<ObservacionesNominaDialog> createState() => _ObservacionesNominaDialogState();
}

class _ObservacionesNominaDialogState extends State<ObservacionesNominaDialog> {
  static final _fechaHora = DateFormat("EEEE d 'de' MMMM 'a las' H:mm", 'es_ES');

  late final TextEditingController _controller = TextEditingController(
    text: widget.viewmodel.observaciones?.texto ?? '',
  );
  String? _error;
  String? _errorDocumentos;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  bool get _ocupadoConDocumentos {
    final vm = widget.viewmodel;
    return vm.subirDocumento.running || vm.editarDocumento.running || vm.borrarDocumento.running;
  }

  // Corre [comando] y deja su error (o ninguno) debajo de los documentos.
  Future<void> _conDocumento<T>(Command1<void, T> comando, T args, String siFalla) async {
    setState(() => _errorDocumentos = null);
    await comando.execute(args);
    final result = comando.result;
    comando.clearResult();
    if (!mounted) return;
    if (result case Error(:final error)) {
      setState(() => _errorDocumentos = ReporteIncidenciaNominaViewmodel.mensajeDeDocumento(error, siFalla));
    }
  }

  Future<void> _adjuntar() async {
    final archivo = await widget.elegirArchivo();
    if (archivo == null || !mounted) return;
    final problema = problemaConDocumento(archivo);
    if (problema != null) {
      setState(() => _errorDocumentos = problema);
      return;
    }
    await _conDocumento(widget.viewmodel.subirDocumento, archivo, 'No se pudo adjuntar el documento');
  }

  void _descargar(DocumentoObservaciones documento) {
    context.read<DownloadViewmodel>().downloadFile.execute(
      DownloadFileParams(filename: documento.nombreArchivo, url: documento.url),
    );
  }

  void _ver(DocumentoObservaciones documento) {
    showDocumentViewer(
      context,
      name: documento.nombre,
      url: documento.url,
      viewmodel: FilePreviewViewmodel(log: context.read(), fileDownloadService: context.read()),
      onDownload: () => _descargar(documento),
    );
  }

  Future<void> _editar(DocumentoObservaciones documento) async {
    setState(() => _errorDocumentos = null);
    await showDialog<bool>(
      context: context,
      builder: (context) => _EditarDocumentoDialog(
        documento: documento,
        viewmodel: widget.viewmodel,
        elegirArchivo: widget.elegirArchivo,
      ),
    );
  }

  Future<void> _borrar(DocumentoObservaciones documento) async {
    final borrar = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        insetPadding: esNavegadorMovil ? const EdgeInsets.symmetric(horizontal: 16, vertical: 24) : null,
        title: const Text('Borrar documento'),
        content: Text('¿Borrar «${documento.nombre}» de las observaciones?'),
        actions: [
          OutlinedButton(onPressed: () => Navigator.of(context).pop(false), child: const Text('Cancelar')),
          ElevatedButton(onPressed: () => Navigator.of(context).pop(true), child: const Text('Borrar')),
        ],
      ),
    );
    if (borrar != true || !mounted) return;
    await _conDocumento(widget.viewmodel.borrarDocumento, documento.id, 'No se pudo borrar el documento');
  }

  Widget _documentos(ObservacionesNomina observaciones, TextStyle suave) {
    final ocupado = _ocupadoConDocumentos;
    final subiendo = widget.viewmodel.subirDocumento.running;
    final error = _errorDocumentos;
    return Column(
      crossAxisAlignment: .stretch,
      spacing: 8,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                'Documentos',
                style: TextStyle(color: context.rh.titulo, fontWeight: FontWeight.w600),
              ),
            ),
            TextButton.icon(
              onPressed: ocupado ? null : _adjuntar,
              icon: subiendo
                  ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2))
                  : const Icon(LucideIcons.paperclip, size: 18),
              label: Text(subiendo ? 'Adjuntando…' : 'Adjuntar documento'),
            ),
          ],
        ),
        for (final documento in observaciones.documentos) _documento(documento, ocupado, suave),
        Text(
          [
            if (observaciones.documentos.isEmpty) 'Sin documentos.',
            'PDF, imagen, Word o Excel, hasta $maxMbDocumentoObservaciones MB. '
                'Van adjuntos en el correo de nómina. Se guardan al momento, sin presionar Guardar.',
          ].join(' '),
          style: suave,
        ),
        if (error != null) Text(error, style: TextStyle(color: context.rh.error, fontSize: 13)),
      ],
    );
  }

  Widget _documento(DocumentoObservaciones documento, bool ocupado, TextStyle suave) {
    final conVista = _extensionesConVista.contains(documento.extension.toLowerCase());
    final tamano = documento.tamano;
    final detalle = [
      _tipoDeDocumento(documento.extension),
      if (tamano != null) tamanoDeArchivo(tamano),
      ?documento.subidoPor,
    ].join(' · ');
    IconButton boton(String tooltip, IconData icono, VoidCallback? onPressed) => IconButton(
      tooltip: tooltip,
      visualDensity: VisualDensity.compact,
      iconSize: 18,
      icon: Icon(icono),
      onPressed: onPressed,
    );

    final nombre = Row(
      spacing: 10,
      children: [
        Icon(_iconoDeDocumento(documento.extension), size: 20, color: primaryColor),
        Expanded(
          child: Column(
            crossAxisAlignment: .start,
            children: [
              Text(
                documento.nombre,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(color: context.rh.titulo, fontWeight: FontWeight.w600, fontSize: 14),
              ),
              Text(detalle, style: suave.copyWith(fontSize: 12)),
            ],
          ),
        ),
      ],
    );
    final botones = [
      if (conVista) boton('Ver', LucideIcons.eye, () => _ver(documento)),
      boton('Descargar', LucideIcons.download, () => _descargar(documento)),
      boton('Editar', LucideIcons.pencil, ocupado ? null : () => _editar(documento)),
      boton('Borrar', LucideIcons.trash2, ocupado ? null : () => _borrar(documento)),
    ];

    return Container(
      padding: const EdgeInsets.only(left: 12, top: 4, bottom: 4, right: 4),
      decoration: BoxDecoration(
        color: context.rh.superficieTenue,
        border: Border.all(color: context.rh.borde),
        borderRadius: BorderRadius.circular(8),
      ),
      // En pantallas angostas (celular) los botones van abajo del nombre,
      // para que no lo aprieten.
      child: LayoutBuilder(
        builder: (context, constraints) => constraints.maxWidth < _anchoParaUnRenglon
            ? Column(
                crossAxisAlignment: .stretch,
                children: [
                  Padding(padding: const EdgeInsets.only(top: 6, right: 8), child: nombre),
                  Row(mainAxisAlignment: .end, children: botones),
                ],
              )
            : Row(children: [Expanded(child: nombre), ...botones]),
      ),
    );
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
      listenable: Listenable.merge([
        widget.viewmodel,
        widget.viewmodel.guardarObservaciones,
        widget.viewmodel.subirDocumento,
        widget.viewmodel.editarDocumento,
        widget.viewmodel.borrarDocumento,
      ]),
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
                  _documentos(observaciones, suave),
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
                            if (enviado) ...[
                              enviadoEn == null
                                  ? 'Ya salieron en el correo de nómina.'
                                  : 'Ya salieron en el correo de nómina del ${_fechaHora.format(enviadoEn)}.',
                              'Si las cambias, el correo no se vuelve a mandar solo.',
                            ] else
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
          actions: [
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

/// Le cambia el nombre a un documento de las observaciones y/o le reemplaza
/// el archivo. Guarda ella misma; si falla se queda abierta con el mensaje.
/// Regresa true al guardar.
class _EditarDocumentoDialog extends StatefulWidget {
  const _EditarDocumentoDialog({
    required this.documento,
    required this.viewmodel,
    required this.elegirArchivo,
  });

  final DocumentoObservaciones documento;
  final ReporteIncidenciaNominaViewmodel viewmodel;
  final Future<PlatformFile?> Function() elegirArchivo;

  @override
  State<_EditarDocumentoDialog> createState() => _EditarDocumentoDialogState();
}

class _EditarDocumentoDialogState extends State<_EditarDocumentoDialog> {
  late final TextEditingController _nombre = TextEditingController(text: widget.documento.nombre);
  PlatformFile? _archivo;
  String? _error;

  @override
  void dispose() {
    _nombre.dispose();
    super.dispose();
  }

  Future<void> _reemplazar() async {
    final archivo = await widget.elegirArchivo();
    if (archivo == null || !mounted) return;
    final problema = problemaConDocumento(archivo);
    setState(() {
      _error = problema;
      if (problema == null) _archivo = archivo;
    });
  }

  Future<void> _guardar() async {
    final nombre = _nombre.text.trim();
    if (nombre.isEmpty) {
      setState(() => _error = 'Escribe el nombre del documento.');
      return;
    }
    final archivo = _archivo;
    final nombreNuevo = nombre == widget.documento.nombre ? null : nombre;
    if (nombreNuevo == null && archivo == null) {
      Navigator.of(context).pop(false);
      return;
    }
    setState(() => _error = null);
    final editar = widget.viewmodel.editarDocumento;
    await editar.execute((id: widget.documento.id, nombre: nombreNuevo, archivo: archivo));
    final result = editar.result;
    editar.clearResult();
    if (!mounted) return;
    if (result case Error(:final error)) {
      setState(() => _error = ReporteIncidenciaNominaViewmodel.mensajeDeDocumento(error, 'No se pudo guardar el documento'));
      return;
    }
    Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.viewmodel.editarDocumento,
      builder: (context, _) {
        final guardando = widget.viewmodel.editarDocumento.running;
        final archivo = _archivo;
        final suave = TextStyle(color: context.rh.etiquetaSuave, fontSize: 13);
        final error = _error;

        return AlertDialog(
          insetPadding: esNavegadorMovil ? const EdgeInsets.symmetric(horizontal: 16, vertical: 24) : null,
          title: const Text('Editar documento'),
          content: SizedBox(
            width: 460,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: .min,
                crossAxisAlignment: .stretch,
                spacing: 16,
                children: [
                  TextField(
                    controller: _nombre,
                    autofocus: true,
                    enabled: !guardando,
                    maxLength: _maxCaracteresNombreDocumento,
                    decoration: const InputDecoration(labelText: 'Nombre', border: OutlineInputBorder()),
                  ),
                  LayoutBuilder(
                    builder: (context, constraints) {
                      final elArchivo = Row(
                        spacing: 10,
                        children: [
                          Icon(
                            _iconoDeDocumento(archivo?.extension ?? widget.documento.extension),
                            size: 20,
                            color: primaryColor,
                          ),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: .start,
                              children: [
                                Text(
                                  archivo?.name ?? widget.documento.nombreArchivo,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                Text(
                                  archivo == null
                                      ? 'Archivo actual'
                                      : 'Reemplaza al actual (${tamanoDeArchivo(archivo.size)})',
                                  style: suave,
                                ),
                              ],
                            ),
                          ),
                        ],
                      );
                      final reemplazar = OutlinedButton.icon(
                        onPressed: guardando ? null : _reemplazar,
                        icon: const Icon(LucideIcons.fileUp, size: 16),
                        label: const Text('Reemplazar archivo'),
                      );
                      // En celular el botón va abajo del archivo.
                      if (constraints.maxWidth < _anchoParaUnRenglon) {
                        return Column(
                          crossAxisAlignment: .start,
                          spacing: 8,
                          children: [elArchivo, reemplazar],
                        );
                      }
                      return Row(spacing: 10, children: [Expanded(child: elArchivo), reemplazar]);
                    },
                  ),
                  if (error != null) Text(error, style: TextStyle(color: context.rh.error, fontSize: 13)),
                ],
              ),
            ),
          ),
          actions: [
            OutlinedButton(
              onPressed: guardando ? null : () => Navigator.of(context).pop(false),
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
