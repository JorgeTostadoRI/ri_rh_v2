import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:ri_rh_v2/domain/models/bajas/baja.dart';
import 'package:ri_rh_v2/ui/core/ui/document_picker_row.dart';
import 'package:ri_rh_v2/ui/core/ui/snack_bar.dart';
import 'package:ri_rh_v2/ui/bajas/viewmodels/bajas_viewmodel.dart';
import 'package:ri_rh_v2/utils/command.dart';
import 'package:ri_rh_v2/utils/plataforma.dart';
import 'package:ri_rh_v2/utils/result.dart';

/// Subir los documentos de separación de un empleado conforme los tenga
/// (no hace falta tenerlos todos); el que ya estaba se puede reemplazar.
class SubirDocumentosDialog extends StatefulWidget {
  const SubirDocumentosDialog({super.key, required this.baja, required this.subirDocumentos});

  final Baja baja;
  final Command1<Baja, SubirDocumentosParams> subirDocumentos;

  @override
  State<SubirDocumentosDialog> createState() => _SubirDocumentosDialogState();
}

class _SubirDocumentosDialogState extends State<SubirDocumentosDialog> {
  final Map<String, PlatformFile> _archivos = {};

  @override
  void initState() {
    super.initState();
    widget.subirDocumentos.addListener(_onResultado);
  }

  @override
  void dispose() {
    widget.subirDocumentos.removeListener(_onResultado);
    super.dispose();
  }

  void _onResultado() {
    final comando = widget.subirDocumentos;
    if (comando.completed) {
      comando.clearResult();
      if (!mounted) return;
      Navigator.of(context).pop(true);
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Documentos subidos')));
      return;
    }
    if (comando.error) {
      final error = (comando.result as Error).error;
      comando.clearResult();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          errorSnackBar(context, 'No se pudieron subir los documentos', error: error),
        );
      }
    }
  }

  Future<void> _elegir(String campo) async {
    final resultado = await FilePicker.pickFiles(
      type: FileType.custom,
      withData: true,
      allowedExtensions: ['pdf', 'jpg', 'jpeg', 'png'],
    );
    if (resultado != null && resultado.files.isNotEmpty) {
      setState(() => _archivos[campo] = resultado.files.first);
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.subirDocumentos,
      builder: (context, _) {
        final subiendo = widget.subirDocumentos.running;
        return AlertDialog(
          insetPadding: esNavegadorMovil ? const EdgeInsets.symmetric(horizontal: 16, vertical: 24) : null,
          title: const Text('Documentos de separación'),
          content: SizedBox(
            width: 460,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 12,
                children: [
                  Text(
                    'Sube los documentos de ${widget.baja.nombre} conforme los tengas. '
                    'Para marcarlo como finiquitado se necesitan los 5.',
                  ),
                  for (final documento in widget.baja.documentos)
                    DocumentPickerRow(
                      label: _archivos[documento.campo] == null && documento.subido
                          ? '${documento.nombre} (ya subido)'
                          : documento.nombre,
                      file: _archivos[documento.campo],
                      enabled: !subiendo,
                      onPick: () => _elegir(documento.campo),
                    ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: subiendo ? null : () => Navigator.of(context).pop(false),
              child: const Text('Cancelar'),
            ),
            ElevatedButton(
              onPressed: subiendo || _archivos.isEmpty
                  ? null
                  : () => widget.subirDocumentos.execute((empleadoId: widget.baja.id, archivos: Map.of(_archivos))),
              child: subiendo
                  ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2))
                  : const Text('Subir'),
            ),
          ],
        );
      },
    );
  }
}
