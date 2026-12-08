import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:ri_rh_v2/data/repositories/vacantes/vacantes_repository.dart';
import 'package:ri_rh_v2/domain/models/vacantes/formato_baja.dart';
import 'package:ri_rh_v2/ui/core/themes/rh_colores.dart';
import 'package:ri_rh_v2/ui/core/ui/icon_card.dart';
import 'package:ri_rh_v2/ui/core/ui/snack_bar.dart';
import 'package:ri_rh_v2/ui/core/viewmodels/download_viewmodel.dart';
import 'package:ri_rh_v2/ui/core/viewmodels/file_preview_viewmodel.dart';
import 'package:ri_rh_v2/ui/expediente/widgets/document_viewer_dialog.dart';
import 'package:ri_rh_v2/ui/vacantes/widgets/fase2_progress_panel.dart';
import 'package:ri_rh_v2/utils/command.dart';
import 'package:ri_rh_v2/utils/datetime_extensions.dart';
import 'package:ri_rh_v2/utils/plataforma.dart';
import 'package:ri_rh_v2/utils/result.dart';

double _ancho(double ancho) => esNavegadorMovil ? double.infinity : ancho;

/// Abre un PDF en el visor (con botón para descargarlo).
void verPdf(BuildContext context, {required String nombre, required String url}) {
  showDocumentViewer(
    context,
    name: nombre,
    url: url,
    viewmodel: FilePreviewViewmodel(log: context.read(), fileDownloadService: context.read()),
    onDownload: () => context.read<DownloadViewmodel>().downloadFile.execute(
      DownloadFileParams(filename: url.split('/').last, url: url),
    ),
  );
}

/// Formato de BAJAS ("Solicitud de baja y determinación para finiquito") de
/// un contratado al que su jefe no renovó -- en Revisar, debajo de
/// "Completar alta". Sale lleno con lo que ya tiene el sistema; RH completa
/// los puntos 1, 2, 4 y 5 y lo envía a las abogadas, que llenan el punto 3 y
/// lo suben desde su correo (de ahí se manda a los contadores). Mientras no
/// lo suban, RH lo puede corregir y reenviar.
class FormatoBajaCard extends StatefulWidget {
  const FormatoBajaCard({
    super.key,
    required this.formato,
    required this.guardar,
    required this.vistaPrevia,
    required this.enviar,
    this.subirCartaRenuncia,
  });

  final FormatoBaja formato;
  final Command1<FormatoBaja, FormatoBajaDatos> guardar;
  final Command1<VistaPreviaDocumentos, FormatoBajaDatos> vistaPrevia;
  final Command1<FormatoBaja, FormatoBajaDatos> enviar;

  /// Desde la sección Bajas: subir (o cambiar) la carta de renuncia, que va
  /// adjunta en el aviso a las abogadas. Sin esto (Reclutamiento) no se
  /// muestra.
  final Command1<FormatoBaja, PlatformFile>? subirCartaRenuncia;

  @override
  State<FormatoBajaCard> createState() => _FormatoBajaCardState();
}

class _FormatoBajaCardState extends State<FormatoBajaCard> {
  final _nombre = TextEditingController();
  final _puesto = TextEditingController();
  final _empresa = TextEditingController();
  final _descripcion = TextEditingController();
  final _especificar = TextEditingController();
  final _responsable = TextEditingController();

  DateTime? _fechaIngreso;
  DateTime? _ultimoDia;
  DateTime? _fechaBaja;
  DateTime? _fechaAutorizacion;
  String _causa = '';
  final Set<String> _documentos = {};
  bool _confirmacion = false;

  @override
  void initState() {
    super.initState();
    final d = widget.formato.datos;
    _nombre.text = d.nombre;
    _puesto.text = d.puesto;
    _empresa.text = d.empresa;
    _descripcion.text = d.descripcion;
    _especificar.text = d.especificar;
    _responsable.text = d.responsable;
    _fechaIngreso = d.fechaIngreso;
    _ultimoDia = d.ultimoDia;
    _fechaBaja = d.fechaBaja;
    _fechaAutorizacion = d.fechaAutorizacion;
    _causa = d.causa;
    _documentos.addAll(d.documentos);
    _confirmacion = d.confirmacion;
  }

  @override
  void didUpdateWidget(FormatoBajaCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Recién subida la carta: se marca "Renuncia firmada" en el punto 4.
    if (oldWidget.formato.cartaRenunciaUrl == null && widget.formato.cartaRenunciaUrl != null) {
      setState(() => _documentos.add('renuncia'));
    }
  }

  @override
  void dispose() {
    for (final c in [_nombre, _puesto, _empresa, _descripcion, _especificar, _responsable]) {
      c.dispose();
    }
    super.dispose();
  }

  bool get _conAbogadas => widget.formato.estado == 'con_abogadas';

  /// Renuncia sin la carta: el backend no deja enviarlo.
  bool get _faltaCarta =>
      widget.subirCartaRenuncia != null && _causa == 'renuncia' && widget.formato.cartaRenunciaUrl == null;
  /// Las abogadas ya subieron el punto 3: ya no se cambia.
  bool get _terminado => const {'con_contadores', 'finiquito_recibido'}.contains(widget.formato.estado);

  FormatoBajaDatos _datos() => FormatoBajaDatos(
    nombre: _nombre.text.trim(),
    puesto: _puesto.text.trim(),
    empresa: _empresa.text.trim(),
    fechaIngreso: _fechaIngreso,
    ultimoDia: _ultimoDia,
    fechaBaja: _fechaBaja,
    causa: _causa,
    descripcion: _descripcion.text.trim(),
    documentos: [for (final (valor, _) in documentosSoporte) if (_documentos.contains(valor)) valor],
    especificar: _especificar.text.trim(),
    responsable: _responsable.text.trim(),
    fechaAutorizacion: _fechaAutorizacion,
    confirmacion: _confirmacion,
  );

  /// Corre el comando y avisa en un SnackBar; regresa el resultado si salió.
  Future<T?> _ejecutar<T>(Command1<T, FormatoBajaDatos> command, {required String error, String? exito}) async {
    final messenger = ScaffoldMessenger.of(context);
    await command.execute(_datos());
    final resultado = command.result;
    command.clearResult();
    switch (resultado) {
      case Ok(:final value):
        if (exito != null) messenger.showSnackBar(SnackBar(content: Text(exito)));
        return value;
      case Error(error: final causa):
        if (mounted) messenger.showSnackBar(errorSnackBar(context, error, error: causa));
        return null;
      case null:
        return null;
    }
  }

  Future<void> _guardar() => _ejecutar(widget.guardar, error: 'No se pudo guardar', exito: 'Formato de baja guardado');

  Future<void> _vistaPrevia() async {
    final vista = await _ejecutar(widget.vistaPrevia, error: 'No se pudo generar la vista previa');
    if (vista != null && mounted) verPdf(context, nombre: 'Formato de baja', url: vista.url);
  }

  Future<void> _enviar() async {
    final confirmado = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        insetPadding: esNavegadorMovil ? const EdgeInsets.symmetric(horizontal: 16, vertical: 24) : null,
        title: Text(_conAbogadas ? 'Reenviar a las abogadas' : 'Enviar a las abogadas'),
        content: Text(
          _conAbogadas
              ? 'Se les enviará el formato corregido y el botón del correo anterior dejará de servir. ¿Continuar?'
              : widget.formato.noRenovado
              ? 'Se enviará a las abogadas el aviso de no renovación con el motivo y este formato adjunto, '
                    'para que llenen el punto 3 y lo suban. En cuanto lo suban se mandará a los contadores. '
                    '¿Continuar?'
              : 'Se enviará a las abogadas el aviso de baja con el motivo y este formato'
                    '${widget.formato.cartaRenunciaUrl != null ? ' y la carta de renuncia' : ''} adjuntos, '
                    'para que llenen el punto 3 y lo suban. En cuanto lo suban se mandará a los contadores. '
                    '¿Continuar?',
        ),
        actions: [
          OutlinedButton(onPressed: () => Navigator.of(context).pop(false), child: const Text('Cancelar')),
          ElevatedButton(onPressed: () => Navigator.of(context).pop(true), child: const Text('Enviar')),
        ],
      ),
    );
    if (confirmado != true || !mounted) return;
    await _ejecutar(
      widget.enviar,
      error: 'No se pudo enviar el formato',
      exito: _conAbogadas ? 'Formato corregido reenviado a las abogadas' : 'Formato de baja enviado a las abogadas',
    );
  }

  Future<void> _subirCarta() async {
    final comando = widget.subirCartaRenuncia!;
    final resultado = await FilePicker.pickFiles(
      type: FileType.custom,
      withData: true,
      allowedExtensions: ['pdf', 'jpg', 'jpeg', 'png'],
    );
    if (resultado == null || resultado.files.isEmpty || !mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    await comando.execute(resultado.files.first);
    final respuesta = comando.result;
    comando.clearResult();
    switch (respuesta) {
      case Ok():
        messenger.showSnackBar(const SnackBar(content: Text('Carta de renuncia subida')));
      case Error(error: final causa):
        if (mounted) messenger.showSnackBar(errorSnackBar(context, 'No se pudo subir la carta', error: causa));
      case null:
    }
  }

  Future<void> _elegirFecha(DateTime? actual, void Function(DateTime) onElegida) async {
    final hoy = DateTime.now();
    final fecha = await showDatePicker(
      context: context,
      initialDate: actual ?? hoy,
      firstDate: DateTime(hoy.year - 10),
      lastDate: DateTime(hoy.year + 2),
    );
    if (fecha != null) setState(() => onElegida(fecha));
  }

  @override
  Widget build(BuildContext context) {
    final formato = widget.formato;
    final c = context.rh;

    return Theme(
      data: Theme.of(context).copyWith(
        inputDecorationTheme: Theme.of(context).inputDecorationTheme.copyWith(
          floatingLabelBehavior: FloatingLabelBehavior.always,
        ),
      ),
      child: IconCard(
        icon: Icons.person_off_outlined,
        title: 'Formato de baja',
        children: [
          _Aviso(
            color: c.acentoSuave,
            texto: !formato.noRenovado
                ? (formato.motivoBaja.isEmpty
                      ? 'En proceso de finiquito.'
                      : 'En proceso de finiquito. Motivo: ${formato.motivoBaja}')
                : formato.motivoJefe.isEmpty
                ? 'El jefe decidió no renovar el contrato.'
                : 'El jefe decidió no renovar el contrato. Motivo: ${formato.motivoJefe}',
          ),
          if (_conAbogadas)
            _Aviso(
              color: c.exitoSuave,
              colorTexto: c.exitoFuerte,
              texto: 'Enviado a las abogadas el ${formato.enviadoEn?.toLocal().toShortIsoString() ?? ''}. '
                  'Falta que suban el formato con el punto 3 lleno. Si corriges algo, vuelve a enviarlo: '
                  'el botón del correo anterior dejará de servir.',
            ),
          if (formato.estado == 'con_contadores')
            _Aviso(
              color: c.exitoSuave,
              colorTexto: c.exitoFuerte,
              texto: 'Las abogadas subieron el formato con el punto 3 lleno y se les pidió el finiquito a los '
                  'contadores. Falta que lo suban.',
            ),
          if (formato.estado == 'finiquito_recibido')
            _Aviso(
              color: c.exitoSuave,
              colorTexto: c.exitoFuerte,
              texto: 'Los contadores subieron el finiquito'
                  '${formato.finiquitoEnviadoEn == null ? '' : ' el ${formato.finiquitoEnviadoEn!.toLocal().toShortIsoString()}'}'
                  ' y se envió a las abogadas.',
            ),
          AbsorbPointer(
            absorbing: _terminado,
            child: Opacity(opacity: _terminado ? 0.6 : 1, child: _formulario()),
          ),
          Wrap(
            alignment: .end,
            spacing: 12,
            runSpacing: 12,
            children: [
              if (formato.formatoLlenoUrl != null)
                OutlinedButton.icon(
                  onPressed: () => verPdf(context, nombre: 'Formato de baja lleno', url: formato.formatoLlenoUrl!),
                  icon: const Icon(Icons.visibility_outlined),
                  label: const Text('Ver formato lleno'),
                ),
              if (formato.finiquitoUrl != null) VerFiniquitoBoton(url: formato.finiquitoUrl!),
              if (!_terminado) ...[
                ListenableBuilder(
                  listenable: widget.guardar,
                  builder: (context, _) => OutlinedButton.icon(
                    onPressed: widget.guardar.running ? null : _guardar,
                    icon: const Icon(Icons.save_outlined),
                    label: const Text('Guardar'),
                  ),
                ),
                ListenableBuilder(
                  listenable: widget.vistaPrevia,
                  builder: (context, _) => OutlinedButton.icon(
                    onPressed: widget.vistaPrevia.running ? null : _vistaPrevia,
                    icon: const Icon(Icons.visibility_outlined),
                    label: const Text('Vista previa'),
                  ),
                ),
                ListenableBuilder(
                  listenable: widget.enviar,
                  builder: (context, _) => ElevatedButton.icon(
                    onPressed: widget.enviar.running || _faltaCarta ? null : _enviar,
                    icon: const Icon(Icons.send_outlined),
                    label: Text(_conAbogadas ? 'Reenviar a abogadas' : 'Enviar a abogadas'),
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }

  Widget _formulario() {
    return Column(
      crossAxisAlignment: .start,
      spacing: 16,
      children: [
        const _Seccion('1. Datos del trabajador'),
        Wrap(
          spacing: 16,
          runSpacing: 16,
          children: [
            SizedBox(width: _ancho(360), child: _texto(_nombre, 'Nombre completo')),
            SizedBox(width: _ancho(300), child: _texto(_puesto, 'Puesto')),
            SizedBox(width: _ancho(420), child: _texto(_empresa, 'Centro de trabajo / empresa')),
            SizedBox(
              width: _ancho(180),
              child: _fecha('Fecha de ingreso', _fechaIngreso, (f) => _fechaIngreso = f),
            ),
            SizedBox(
              width: _ancho(180),
              child: _fecha('Último día laborado', _ultimoDia, (f) => _ultimoDia = f),
            ),
            SizedBox(
              width: _ancho(180),
              child: _fecha('Fecha efectiva de baja', _fechaBaja, (f) => _fechaBaja = f),
            ),
          ],
        ),
        const _Seccion('2. Causa de terminación'),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final (valor, etiqueta) in causasTerminacion)
              ChoiceChip(
                label: Text(etiqueta),
                selected: _causa == valor,
                onSelected: (sel) => setState(() => _causa = sel ? valor : ''),
              ),
          ],
        ),
        TextFormField(
          controller: _descripcion,
          minLines: 2,
          maxLines: 5,
          maxLength: 2000,
          decoration: const InputDecoration(labelText: 'Descripción / fundamento / observaciones'),
        ),
        const _Seccion('3. Conceptos y proporciones autorizadas por Legal'),
        Text(
          'Lo llenan las abogadas: en el formato se deja en blanco.',
          style: TextStyle(fontSize: 13, color: context.rh.etiqueta),
        ),
        const _Seccion('4. Documentación soporte'),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final (valor, etiqueta) in documentosSoporte)
              FilterChip(
                label: Text(etiqueta),
                selected: _documentos.contains(valor),
                onSelected: (sel) => setState(() => sel ? _documentos.add(valor) : _documentos.remove(valor)),
              ),
          ],
        ),
        if (widget.subirCartaRenuncia != null) _cartaRenuncia(),
        SizedBox(width: _ancho(420), child: _texto(_especificar, 'Especificar')),
        const _Seccion('5. Autorización y entrega a nómina'),
        Wrap(
          spacing: 16,
          runSpacing: 16,
          children: [
            SizedBox(width: _ancho(360), child: _texto(_responsable, 'Responsable Legal / RH')),
            SizedBox(
              width: _ancho(180),
              child: _fecha('Fecha', _fechaAutorizacion, (f) => _fechaAutorizacion = f),
            ),
          ],
        ),
        CheckboxListTile(
          value: _confirmacion,
          onChanged: (v) => setState(() => _confirmacion = v ?? false),
          controlAffinity: ListTileControlAffinity.leading,
          contentPadding: EdgeInsets.zero,
          title: const Text(
            'Confirmo que la causa, conceptos y días anteriores son los definitivos autorizados para cálculo.',
          ),
        ),
      ],
    );
  }

  /// Estado de la carta de renuncia con su botón; en rojo si la causa es
  /// renuncia y todavía no se sube.
  Widget _cartaRenuncia() {
    final url = widget.formato.cartaRenunciaUrl;
    final comando = widget.subirCartaRenuncia!;
    final c = context.rh;
    return ListenableBuilder(
      listenable: comando,
      builder: (context, _) => Wrap(
        spacing: 8,
        runSpacing: 4,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Icon(
            url != null ? Icons.check_circle_outline : Icons.error_outline,
            size: 18,
            color: url != null ? c.exitoTexto : (_faltaCarta ? c.falloTexto : c.etiqueta),
          ),
          Text(
            url != null
                ? 'Carta de renuncia subida: va adjunta en el aviso a las abogadas.'
                : _faltaCarta
                ? 'Falta la carta de renuncia: súbela para poder enviar el formato.'
                : 'Carta de renuncia (si la hay, va adjunta en el aviso a las abogadas).',
            style: TextStyle(
              fontSize: 13,
              color: url == null && _faltaCarta ? c.falloTexto : null,
              fontWeight: url == null && _faltaCarta ? .w600 : null,
            ),
          ),
          if (url != null)
            TextButton(
              onPressed: () => verPdf(context, nombre: 'Carta de renuncia', url: url),
              child: const Text('Ver'),
            ),
          TextButton.icon(
            onPressed: comando.running ? null : _subirCarta,
            icon: comando.running
                ? const SizedBox(width: 14, height: 14, child: CircularProgressIndicator(strokeWidth: 2))
                : const Icon(Icons.upload_file_outlined, size: 18),
            label: Text(url != null ? 'Cambiar' : 'Subir carta'),
          ),
        ],
      ),
    );
  }

  Widget _texto(TextEditingController controller, String etiqueta) =>
      TextFormField(controller: controller, decoration: InputDecoration(labelText: etiqueta));

  Widget _fecha(String etiqueta, DateTime? valor, void Function(DateTime) onElegida) {
    return InkWell(
      onTap: () => _elegirFecha(valor, onElegida),
      child: InputDecorator(
        decoration: InputDecoration(labelText: etiqueta),
        child: Text(valor?.toShortIsoString() ?? 'Elegir fecha'),
      ),
    );
  }
}

class _Seccion extends StatelessWidget {
  const _Seccion(this.titulo);

  final String titulo;

  @override
  Widget build(BuildContext context) {
    return Text(titulo, style: const TextStyle(fontSize: 14, fontWeight: .w700));
  }
}

class _Aviso extends StatelessWidget {
  const _Aviso({required this.color, required this.texto, this.colorTexto});

  final Color color;
  final Color? colorTexto;
  final String texto;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(12)),
      child: Text(texto, style: TextStyle(color: colorTexto, fontWeight: .w600)),
    );
  }
}
