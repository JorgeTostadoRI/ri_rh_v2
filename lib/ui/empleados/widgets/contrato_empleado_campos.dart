import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:provider/provider.dart';
import 'package:ri_rh_v2/domain/models/empleados/empleado.dart';
import 'package:ri_rh_v2/domain/models/empleados/tipo_contrato.dart';
import 'package:ri_rh_v2/ui/core/ui/confirm_action_dialog.dart';
import 'package:ri_rh_v2/ui/core/ui/form/date_form_field.dart';
import 'package:ri_rh_v2/ui/core/ui/snack_bar.dart';
import 'package:ri_rh_v2/ui/core/viewmodels/download_viewmodel.dart';
import 'package:ri_rh_v2/ui/core/viewmodels/file_preview_viewmodel.dart';
import 'package:ri_rh_v2/ui/empleados/viewmodels/empleado_expediente_viewmodel.dart';
import 'package:ri_rh_v2/ui/expediente/widgets/document_viewer_dialog.dart';
import 'package:ri_rh_v2/utils/command.dart';
import 'package:ri_rh_v2/utils/plataforma.dart';
import 'package:ri_rh_v2/utils/result.dart';

/// TIPO DE CONTRATO y FECHA DE TERMINACIÓN en Datos Laborales del
/// expediente. Los de Reclutamiento vienen de su candidatura; los dados de
/// alta con "Nuevo empleado" los captura RH una sola vez (corregirlos solo
/// se puede desde el admin de Django -- el backend lo valida igual). Ya
/// renovado (contrato definitivo firmado) es indeterminado, sin fecha.
List<Widget> camposContratoEmpleado(EmpleadoExpedienteViewmodel viewmodel) {
  final empleado = viewmodel.empleado;
  final tipo = empleado.tipoContrato;
  final fecha = empleado.fechaTerminacionContrato;

  return [
    Builder(
      builder: (context) => TextFormField(
        // Se recrea al capturarlo, para que tome el valor nuevo.
        key: ValueKey('tipo-contrato-$tipo'),
        readOnly: true,
        initialValue: tipo?.etiqueta ?? 'Sin capturar',
        decoration: InputDecoration(
          labelText: 'TIPO DE CONTRATO',
          suffixIcon: empleado.contratoEditable
              ? Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: TextButton(
                    onPressed: () => showDialog(
                      context: context,
                      builder: (context) => CapturarContratoDialog(viewmodel: viewmodel),
                    ),
                    child: const Text('Capturar'),
                  ),
                )
              : null,
        ),
      ),
    ),
    TextFormField(
      key: ValueKey('fecha-terminacion-$tipo-$fecha'),
      readOnly: true,
      initialValue: switch ((tipo, fecha)) {
        (_, final DateTime fecha) => DateFormat('dd/MM/yy').format(fecha),
        (TipoContrato.indeterminado, _) => 'No aplica',
        _ => 'Sin capturar',
      },
      decoration: const InputDecoration(labelText: 'FECHA DE TERMINACIÓN'),
    ),
  ];
}

class CapturarContratoDialog extends StatefulWidget {
  const CapturarContratoDialog({super.key, required this.viewmodel});

  final EmpleadoExpedienteViewmodel viewmodel;

  @override
  State<CapturarContratoDialog> createState() => _CapturarContratoDialogState();
}

class _CapturarContratoDialogState extends State<CapturarContratoDialog> {
  TipoContrato? _tipo;
  DateTime? _fecha;
  late final FilePreviewViewmodel _preview;

  Command1<void, ({TipoContrato tipo, DateTime? fechaTerminacion})> get _command => widget.viewmodel.capturarContrato;

  Empleado get _empleado => widget.viewmodel.empleado;

  bool get _completo => _tipo != null && (!_tipo!.vence || _fecha != null);

  @override
  void initState() {
    super.initState();
    _preview = FilePreviewViewmodel(log: context.read(), fileDownloadService: context.read());
    _command.addListener(_onResult);
  }

  @override
  void dispose() {
    _command.removeListener(_onResult);
    super.dispose();
  }

  void _onResult() {
    if (_command.completed) {
      _command.clearResult();
      if (mounted) Navigator.of(context).pop();
      return;
    }

    if (_command.error) {
      final error = (_command.result as Error).error;
      _command.clearResult();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          errorSnackBar(context, 'No se pudo capturar el contrato', error: error),
        );
      }
    }
  }

  void _verContrato() {
    final url = _empleado.alta.contratoLaboralUrl!;
    showDocumentViewer(
      context,
      name: 'Contrato laboral',
      url: url,
      viewmodel: _preview,
      onDownload: () => context.read<DownloadViewmodel>().downloadFile.execute(
        DownloadFileParams(filename: url.split('/').last, url: url),
      ),
    );
  }

  Future<void> _confirmarYCapturar() async {
    final tipo = _tipo!;
    final fecha = tipo.vence ? _fecha : null;
    final confirmado = await showDialog<bool>(
      context: context,
      builder: (context) => ConfirmActionDialog(
        title: const Text('Capturar contrato'),
        content: Text(
          fecha == null
              ? '¿Estás seguro de capturar el contrato como ${tipo.etiqueta}? Ya no se podrá cambiar.'
              : '¿Estás seguro de capturar el contrato como ${tipo.etiqueta}, con fecha de terminación '
                  'el ${DateFormat('dd/MM/yyyy').format(fecha)}? Ya no se podrá cambiar.',
        ),
      ),
    );
    if (confirmado == true) _command.execute((tipo: tipo, fechaTerminacion: fecha));
  }

  @override
  Widget build(BuildContext context) {
    final tieneContrato = _empleado.alta.contratoLaboralUrl != null;
    return ListenableBuilder(
      listenable: _command,
      builder: (context, _) {
        final running = _command.running;
        return AlertDialog(
          // En celular el diálogo usa casi todo el ancho de la pantalla.
          insetPadding: esNavegadorMovil ? const EdgeInsets.symmetric(horizontal: 16, vertical: 24) : null,
          title: const Text('Capturar contrato'),
          content: SizedBox(
            width: 380,
            child: Column(
              mainAxisSize: .min,
              crossAxisAlignment: .start,
              spacing: 12,
              children: [
                const Text('Cópialo del contrato laboral. Solo se captura una vez.'),
                if (tieneContrato)
                  OutlinedButton.icon(
                    onPressed: _verContrato,
                    icon: const Icon(LucideIcons.eye, size: 16),
                    label: const Text('Ver contrato'),
                  )
                else
                  const Text('No tiene contrato laboral en su expediente.'),
                DropdownButtonFormField<TipoContrato>(
                  initialValue: _tipo,
                  isExpanded: true,
                  decoration: const InputDecoration(labelText: 'TIPO DE CONTRATO'),
                  items: [
                    for (final tipo in TipoContrato.values)
                      DropdownMenuItem(value: tipo, child: Text(tipo.etiqueta, overflow: .ellipsis)),
                  ],
                  onChanged: running ? null : (value) => setState(() => _tipo = value),
                ),
                if (_tipo?.vence ?? false)
                  DateFormField(
                    decoration: const InputDecoration(labelText: 'FECHA DE TERMINACIÓN'),
                    required: true,
                    fourDigitYear: true,
                    firstDate: DateTime(2000),
                    lastDate: DateTime.now().add(const Duration(days: 365 * 5)),
                    onDateSaved: (value) => setState(() => _fecha = value),
                  ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: running ? null : () => Navigator.of(context).pop(),
              child: const Text('Cancelar'),
            ),
            ElevatedButton(
              onPressed: running || !_completo ? null : _confirmarYCapturar,
              child: running
                  ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2))
                  : const Text('Capturar'),
            ),
          ],
        );
      },
    );
  }
}
