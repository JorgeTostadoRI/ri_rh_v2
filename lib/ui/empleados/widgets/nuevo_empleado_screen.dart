import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:ri_rh_v2/data/services/api/api_client.dart';
import 'package:ri_rh_v2/domain/models/empleados/empleado.dart';
import 'package:ri_rh_v2/domain/models/puestos/puesto.dart';
import 'package:ri_rh_v2/routing/routes.dart';
import 'package:ri_rh_v2/ui/core/themes/app_theme_provider.dart';
import 'package:ri_rh_v2/ui/core/ui/credenciales_dialog.dart';
import 'package:ri_rh_v2/ui/core/ui/document_picker_row.dart';
import 'package:ri_rh_v2/ui/core/ui/form/date_form_field.dart';
import 'package:ri_rh_v2/ui/core/ui/icon_card.dart';
import 'package:ri_rh_v2/ui/core/ui/page_header.dart';
import 'package:ri_rh_v2/ui/core/ui/snack_bar.dart';
import 'package:ri_rh_v2/ui/empleados/viewmodels/nuevo_empleado_viewmodel.dart';
import 'package:ri_rh_v2/ui/puestos/widgets/puesto_form_dialog.dart';
import 'package:ri_rh_v2/utils/result.dart';
import 'package:ri_rh_v2/domain/models/empleados/tipo_contrato.dart';
import 'package:ri_rh_v2/utils/plataforma.dart';

const _documentSections = [
  (
    'Identificación y datos personales',
    [
      ('identificacionOficial', 'Identificación oficial'),
      ('actaNacimiento', 'Acta de nacimiento'),
      ('pdfCurp', 'CURP (PDF)'),
      ('constanciaEstudio', 'Constancia de estudios'),
    ],
  ),
  (
    'Seguro social y fiscal',
    [
      ('comprobanteNss', 'Comprobante NSS'),
      ('altaImss', 'Alta IMSS'),
      ('constanciaSituacionFiscal', 'Constancia de situación fiscal'),
      ('comprobanteDomicilio', 'Comprobante de domicilio'),
      ('estadoCuenta', 'Estado de cuenta'),
      ('avisoRetencionInfonavit', 'Aviso de retención Infonavit'),
    ],
  ),
  (
    'Documentos laborales',
    [
      ('contratoLaboral', 'Contrato laboral'),
      ('curriculumVitae', 'Curriculum vitae'),
      ('cartaOferta', 'Carta oferta'), 
      ('cartaRecomendacion1', 'Carta de recomendación 1'),
      ('examenMedico', 'Examen médico'),
      ('cartaRecomendacion2', 'Carta de recomendación 2'),
      ('cartaNoAntecedentesPenales', 'Carta de no antecedentes penales'),
      ('cartaRecomendacion3', 'Carta de recomendación 3'),
    ],
  ),
];

final _documentFields = [
  for (final (_, fields) in _documentSections) ...fields,
];

/// Únicos documentos que no hacen falta para dar de alta (2109): Alta IMSS
/// se tramita después. El aviso de retención Infonavit solo si hay monto de
/// retención (ver _esObligatorio). El backend valida lo mismo
/// (DOCUMENTOS_ALTA_EMPLEADO en ri_rh/serializers/empleados.py).
const _documentosOpcionales = {'altaImss'};

class NuevoEmpleadoScreen extends StatefulWidget {
  const NuevoEmpleadoScreen({
    super.key,
    required this.viewmodel,
  });

  final NuevoEmpleadoViewmodel viewmodel;

  @override
  State<NuevoEmpleadoScreen> createState() => _NuevoEmpleadoScreenState();
}

class _NuevoEmpleadoScreenState extends State<NuevoEmpleadoScreen> {
  final _formKey = GlobalKey<FormState>();

  final _nombreCompleto = TextEditingController();
  final _clabeInterbancaria = TextEditingController();
  final _telefono = TextEditingController();
  final _numeroContacto = TextEditingController();
  final _contactoEmergencia = TextEditingController();
  final _rfc = TextEditingController();
  final _curp = TextEditingController();
  final _numeroSeguroSocial = TextEditingController();
  final _direccionCompleta = TextEditingController();
  final _correo = TextEditingController();
  final _salarioDiario = TextEditingController();
  final _montoRetencionInfonavit = TextEditingController(text: '0.00');

  DateTime? _fechaNacimiento;
  DateTime? _fechaAlta = DateTime.now();
  // Sin valor por defecto: RH debe elegir el primer día de trabajo, o el
  // cálculo de asistencia le marca faltas desde que existe el usuario.
  DateTime? _fechaIngreso;
  TipoContrato? _tipoContrato;
  DateTime? _fechaTerminacionContrato;
  Puesto? _puesto;
  Escolaridad? _escolaridad;
  final Set<int> _departamentosSeleccionados = {};
  String? _rol;

  final Map<String, PlatformFile?> _files = {
    for (final (key, _) in _documentFields) key: null,
  };

  /// Ya se intentó dar de alta con documentos faltantes: se marcan en rojo.
  bool _mostrarFaltantes = false;

  bool _esObligatorio(String key) {
    if (_documentosOpcionales.contains(key)) return false;
    if (key == 'avisoRetencionInfonavit') {
      return (_parseDecimal(_montoRetencionInfonavit.text) ?? 0) > 0;
    }
    return true;
  }

  List<String> get _documentosFaltantes => [
    for (final (key, label) in _documentFields)
      if (_esObligatorio(key) && _files[key] == null) label,
  ];

  @override
  void initState() {
    super.initState();
    widget.viewmodel.create.addListener(_onCreateResult);
    widget.viewmodel.deletePuesto.addListener(_onDeletePuestoResult);
  }

  @override
  void dispose() {
    widget.viewmodel.create.removeListener(_onCreateResult);
    widget.viewmodel.deletePuesto.removeListener(_onDeletePuestoResult);
    _nombreCompleto.dispose();
    _clabeInterbancaria.dispose();
    _telefono.dispose();
    _numeroContacto.dispose();
    _contactoEmergencia.dispose();
    _rfc.dispose();
    _curp.dispose();
    _numeroSeguroSocial.dispose();
    _direccionCompleta.dispose();
    _correo.dispose();
    _salarioDiario.dispose();
    _montoRetencionInfonavit.dispose();
    super.dispose();
  }

  void _onCreateResult() {
    if (widget.viewmodel.create.completed) {
      final empleado = (widget.viewmodel.create.result as Ok<Empleado>).value;
      widget.viewmodel.create.clearResult();
      _showCredencialesAndNavigate(empleado);
      return;
    }

    if (widget.viewmodel.create.error) {
      final error = (widget.viewmodel.create.result as Error).error;
      widget.viewmodel.create.clearResult();
      ScaffoldMessenger.of(context).showSnackBar(
        errorSnackBar(context, 'No se pudo dar de alta al empleado', error: error),
      );
    }
  }

  void _onDeletePuestoResult() {
    if (widget.viewmodel.deletePuesto.completed) {
      final deletedId = (widget.viewmodel.deletePuesto.result as Ok<int>).value;
      widget.viewmodel.deletePuesto.clearResult();
      if (_puesto?.id == deletedId) {
        setState(() => _puesto = null);
      }
      return;
    }

    if (widget.viewmodel.deletePuesto.error) {
      final error = (widget.viewmodel.deletePuesto.result as Error).error;
      widget.viewmodel.deletePuesto.clearResult();
      ScaffoldMessenger.of(context).showSnackBar(
        errorSnackBar(context, 'No se pudo eliminar el puesto', error: error),
      );
    }
  }

  Future<void> _showCredencialesAndNavigate(Empleado empleado) async {
    final credenciales = empleado.credencialesGeneradas;
    if (credenciales != null) {
      await CredencialesDialog.show(context, nombre: empleado.base.nombre, credenciales: credenciales);
    }

    if (!mounted) return;
    context.go(Routes.expedienteOfEmpleado(empleado));
  }

  Future<void> _pickFile(String key) async {
    final result = await FilePicker.pickFiles(
      type: FileType.custom,
      withData: true,
      allowedExtensions: ['pdf', 'jpg', 'jpeg', 'png'],
    );
    if (result != null && result.files.isNotEmpty) {
      setState(() => _files[key] = result.files.first);
    }
  }

  Future<void> _openCreatePuestoDialog() async {
    final puesto = await showDialog<Puesto>(
      context: context,
      builder: (context) => PuestoFormDialog(
        createPuesto: widget.viewmodel.createPuesto,
        editPuesto: widget.viewmodel.editPuesto,
        departamentos: widget.viewmodel.departamentos,
      ),
    );
    if (puesto != null) {
      setState(() {
        _puesto = puesto;
        _applyPuestoDefaults(puesto);
      });
    }
  }

  Future<void> _openEditPuestoDialog() async {
    final actual = _puesto;
    if (actual == null) return;
    final puesto = await showDialog<Puesto>(
      context: context,
      builder: (context) => PuestoFormDialog(
        createPuesto: widget.viewmodel.createPuesto,
        editPuesto: widget.viewmodel.editPuesto,
        departamentos: widget.viewmodel.departamentos,
        initialPuesto: actual,
      ),
    );
    if (puesto != null) {
      setState(() => _puesto = puesto);
    }
  }

  Future<void> _confirmDeletePuesto() async {
    final actual = _puesto;
    if (actual == null) return;
    final confirmado = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        // En celular la ventana usa casi todo el ancho de la pantalla.
        insetPadding: esNavegadorMovil
            ? const EdgeInsets.symmetric(horizontal: 16, vertical: 24)
            : null,
        title: Text('Eliminar puesto'),
        content: Text('¿Eliminar "${actual.nombre}"? Esta acción no se puede deshacer.'),
        actions: [
          TextButton(onPressed: () => Navigator.of(context).pop(false), child: Text('Cancelar')),
          ElevatedButton(onPressed: () => Navigator.of(context).pop(true), child: Text('Eliminar')),
        ],
      ),
    );
    if (confirmado != true) return;
    if (!mounted) return;
    widget.viewmodel.deletePuesto.execute(actual.id!);
  }

  /// Prellena ROL/DEPARTAMENTO (USUARIO) con lo definido en el Puesto,
  /// reemplazando la selección anterior (no se acumula entre puestos). Sin
  /// restringir las opciones disponibles de esos dropdowns: el usuario de RH
  /// puede seguir cambiándolos libremente después.
  void _applyPuestoDefaults(Puesto puesto) {
    _rol = (puesto.rol != null && rolOptions.any((r) => r.$1 == puesto.rol)) ? puesto.rol : null;
    _departamentosSeleccionados
      ..clear()
      ..addAll(puesto.departamentos);
  }

  double? _parseDecimal(String value) => double.tryParse(value.trim());

  String _formatDate(DateTime date) {
    final dd = date.day.toString().padLeft(2, '0');
    final mm = date.month.toString().padLeft(2, '0');
    return '$dd/$mm/${date.year}';
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    if (_puesto == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Selecciona un puesto')),
      );
      return;
    }
    if (_fechaNacimiento == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Ingresa la fecha de nacimiento')),
      );
      return;
    }
    if (_fechaIngreso == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Ingresa la fecha de ingreso')),
      );
      return;
    }
    if (_fechaAlta != null && _fechaIngreso!.isBefore(_fechaAlta!)) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('La fecha de ingreso no puede ser anterior a la fecha de alta')),
      );
      return;
    }
    if (_tipoContrato == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Selecciona el tipo de contrato')),
      );
      return;
    }
    if (_tipoContrato!.vence) {
      if (_fechaTerminacionContrato == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Ingresa la fecha de terminación del contrato')),
        );
        return;
      }
      if (!_fechaTerminacionContrato!.isAfter(_fechaIngreso!)) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('La fecha de terminación debe ser posterior a la fecha de ingreso')),
        );
        return;
      }
    }
    if (_departamentosSeleccionados.isEmpty || _rol == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Selecciona al menos un departamento y el rol del usuario')),
      );
      return;
    }
    final faltantes = _documentosFaltantes;
    if (faltantes.isNotEmpty) {
      setState(() => _mostrarFaltantes = true);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Falta adjuntar: ${faltantes.join(', ')}.')),
      );
      return;
    }

    final params = EmpleadoCreateParams(
      nombreCompleto: _nombreCompleto.text.trim(),
      fechaNacimiento: _fechaNacimiento!,
      escolaridad: _escolaridad!,
      salarioDiario: _parseDecimal(_salarioDiario.text)!,
      clabeInterbancaria: _clabeInterbancaria.text.trim(),
      numeroContacto: _numeroContacto.text.trim(),
      contactoEmergencia: _contactoEmergencia.text.trim(),
      rfc: _rfc.text.trim(),
      curp: _curp.text.trim(),
      numeroSeguroSocial: _numeroSeguroSocial.text.trim(),
      direccionCompleta: _direccionCompleta.text.trim(),
      montoRetencionInfonavit: _parseDecimal(_montoRetencionInfonavit.text) ?? 0,
      puestoId: _puesto!.id!,
      telefono: _telefono.text.trim(),
      correo: _correo.text.trim().isEmpty ? null : _correo.text.trim(),
      departamentoIds: _departamentosSeleccionados.toList(),
      rol: _rol,
      fechaAlta: _fechaAlta,
      fechaIngreso: _fechaIngreso!,
      tipoContrato: _tipoContrato,
      fechaTerminacionContrato: _tipoContrato!.vence ? _fechaTerminacionContrato : null,
      identificacionOficial: _files['identificacionOficial'],
      actaNacimiento: _files['actaNacimiento'],
      constanciaEstudio: _files['constanciaEstudio'],
      estadoCuenta: _files['estadoCuenta'],
      constanciaSituacionFiscal: _files['constanciaSituacionFiscal'],
      pdfCurp: _files['pdfCurp'],
      comprobanteNss: _files['comprobanteNss'],
      altaImss: _files['altaImss'],
      comprobanteDomicilio: _files['comprobanteDomicilio'],
      avisoRetencionInfonavit: _files['avisoRetencionInfonavit'],
      cartaRecomendacion1: _files['cartaRecomendacion1'],
      cartaRecomendacion2: _files['cartaRecomendacion2'],
      cartaRecomendacion3: _files['cartaRecomendacion3'],
      cartaNoAntecedentesPenales: _files['cartaNoAntecedentesPenales'],
      contratoLaboral: _files['contratoLaboral'],
      curriculumVitae: _files['curriculumVitae'],
      cartaOferta: _files['cartaOferta'],
      examenMedico: _files['examenMedico'],
    );

    widget.viewmodel.create.execute(params);
  }

  String? _requiredValidator(String? value) => (value == null || value.trim().isEmpty) ? 'Campo requerido' : null;

  String? _decimalValidator(String? value) {
    if (value == null || value.trim().isEmpty) return 'Campo requerido';
    if (_parseDecimal(value) == null) return 'Ingresa un número válido';
    return null;
  }

  Widget _documentSection(String title, List<(String, String)> fields) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        border: Border.all(color: context.rh.borde, width: 0.8),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: .start,
        spacing: 12,
        children: [
          Text(
            title.toUpperCase(),
            style: TextTheme.of(context).labelMedium?.copyWith(fontWeight: .w700, color: primaryColor),
          ),
          // Navegador de celular: uno por fila; dos por fila el nombre del
          // documento casi no se ve junto a "Adjuntar".
          if (esNavegadorMovil)
            for (final field in fields) _documentPicker(field)
          else
            for (var i = 0; i < fields.length; i += 2)
              Row(
                spacing: 24,
                crossAxisAlignment: .start,
                children: [
                  Expanded(child: _documentPicker(fields[i])),
                  Expanded(child: i + 1 < fields.length ? _documentPicker(fields[i + 1]) : const SizedBox.shrink()),
                ],
              ),
        ],
      ),
    );
  }

  Widget _documentPicker((String, String) field) {
    final (key, label) = field;
    return DocumentPickerRow(
      label: label,
      file: _files[key],
      onPick: () => _pickFile(key),
      faltante: _mostrarFaltantes && _esObligatorio(key) && _files[key] == null,
    );
  }

  Widget _text(
    String label,
    TextEditingController controller, {
    bool required = true,
    TextInputType? keyboardType,
    int maxLines = 1,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      maxLines: maxLines,
      decoration: InputDecoration(labelText: label.toUpperCase()),
      validator: validator ?? (required ? _requiredValidator : null),
    );
  }

  /// Campos lado a lado; en navegador de celular, uno debajo de otro (lado a
  /// lado cada campo queda de ~125 px y las etiquetas salen cortadas).
  Widget _fila(List<Widget> campos, {CrossAxisAlignment crossAxisAlignment = CrossAxisAlignment.center}) {
    if (esNavegadorMovil) {
      return Column(crossAxisAlignment: .stretch, spacing: 24, children: campos);
    }
    return Row(
      spacing: 24,
      crossAxisAlignment: crossAxisAlignment,
      children: [for (final campo in campos) Expanded(child: campo)],
    );
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Container(
        padding: EdgeInsets.all(esNavegadorMovil ? 16 : 40),
        child: Form(
          key: _formKey,
          child: Column(
            spacing: esNavegadorMovil ? 16 : 32,
            crossAxisAlignment: .start,
            children: [
              PageHeader(
                title: 'Nuevo Empleado',
                subtitle: 'Da de alta a un nuevo empleado. El sistema creará y vinculará su usuario automáticamente.',
                showBackButton: true,
              ),
              IconCard(
                icon: Icons.person,
                title: 'Datos Generales',
                children: [
                  _fila([
                    _text('Nombre completo', _nombreCompleto),
                    DateFormField(
                      decoration: InputDecoration(labelText: 'FECHA DE NACIMIENTO'),
                      required: true,
                      fourDigitYear: true,
                      firstDate: DateTime(1950),
                      lastDate: DateTime.now(),
                      onDateSaved: (value) => _fechaNacimiento = value,
                    ),
                  ]),
                  _fila([
                    _text('CURP', _curp),
                    _text('RFC', _rfc),
                  ]),
                  _text('Número de seguro social', _numeroSeguroSocial),
                ],
              ),
              IconCard(
                icon: Icons.work,
                title: 'Datos Laborales',
                children: [
                  ListenableBuilder(
                    listenable: widget.viewmodel.loadCatalogos,
                    builder: (context, _) {
                      final puesto = DropdownButtonFormField<Puesto>(
                        key: ValueKey(_puesto?.id),
                        initialValue: _puesto,
                        isExpanded: true,
                        decoration: InputDecoration(labelText: 'PUESTO'),
                        items: widget.viewmodel.puestos
                            .map((p) => DropdownMenuItem(
                                  value: p,
                                  child: Text(p.nombre, overflow: TextOverflow.ellipsis),
                                ))
                            .toList(),
                        onChanged: (value) => setState(() {
                          _puesto = value;
                          if (value != null) _applyPuestoDefaults(value);
                        }),
                        validator: (value) => value == null ? 'Selecciona un puesto' : null,
                      );
                      final botones = [
                        IconButton(
                          tooltip: 'Crear puesto nuevo',
                          onPressed: _openCreatePuestoDialog,
                          icon: Icon(Icons.add_circle_outline),
                        ),
                        IconButton(
                          tooltip: 'Editar puesto',
                          onPressed: _puesto == null ? null : _openEditPuestoDialog,
                          icon: Icon(Icons.edit_outlined),
                        ),
                        ListenableBuilder(
                          listenable: widget.viewmodel.deletePuesto,
                          builder: (context, _) {
                            final running = widget.viewmodel.deletePuesto.running;
                            return IconButton(
                              tooltip: 'Eliminar puesto',
                              onPressed: _puesto == null || running ? null : _confirmDeletePuesto,
                              icon: running
                                  ? SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2))
                                  : Icon(Icons.delete_outline),
                            );
                          },
                        ),
                      ];
                      // Navegador de celular: junto a los 3 botones la lista
                      // queda de ~100 px; los botones bajan a la derecha.
                      if (esNavegadorMovil) {
                        return Column(
                          crossAxisAlignment: .stretch,
                          children: [
                            puesto,
                            Row(mainAxisAlignment: .end, children: botones),
                          ],
                        );
                      }
                      return Row(
                        spacing: 12,
                        crossAxisAlignment: .end,
                        children: [
                          Expanded(child: puesto),
                          ...botones,
                        ],
                      );
                    },
                  ),
                  _fila([
                    DateFormField(
                      decoration: InputDecoration(labelText: 'FECHA DE ALTA'),
                      required: true,
                      fourDigitYear: true,
                      firstDate: DateTime(2000),
                      lastDate: DateTime.now().add(const Duration(days: 365)),
                      initialValue: _formatDate(_fechaAlta!),
                      onDateSaved: (value) => _fechaAlta = value,
                    ),
                    DateFormField(
                      decoration: InputDecoration(labelText: 'FECHA DE INGRESO'),
                      required: true,
                      fourDigitYear: true,
                      firstDate: DateTime(2000),
                      lastDate: DateTime.now().add(const Duration(days: 365)),
                      onDateSaved: (value) => _fechaIngreso = value,
                    ),
                  ]),
                  // Se copian del contrato laboral; después ya no se pueden
                  // cambiar desde la app (ver el expediente).
                  _fila([
                    DropdownButtonFormField<TipoContrato>(
                      initialValue: _tipoContrato,
                      isExpanded: true,
                      decoration: InputDecoration(labelText: 'TIPO DE CONTRATO'),
                      items: [
                        for (final tipo in TipoContrato.values)
                          DropdownMenuItem(value: tipo, child: Text(tipo.etiqueta, overflow: TextOverflow.ellipsis)),
                      ],
                      onChanged: (value) => setState(() => _tipoContrato = value),
                      validator: (value) => value == null ? 'Selecciona el tipo de contrato' : null,
                    ),
                    if (_tipoContrato?.vence ?? false)
                      DateFormField(
                        key: const ValueKey('fecha-terminacion-contrato'),
                        decoration: InputDecoration(labelText: 'FECHA DE TERMINACIÓN'),
                        required: true,
                        fourDigitYear: true,
                        firstDate: DateTime(2000),
                        lastDate: DateTime.now().add(const Duration(days: 365 * 5)),
                        onDateSaved: (value) => _fechaTerminacionContrato = value,
                      )
                    else if (!esNavegadorMovil)
                      // Indeterminado no vence: el renglón conserva su
                      // acomodo (en celular va solo, a todo el ancho).
                      const SizedBox.shrink(),
                  ]),
                  _fila([
                    DropdownButtonFormField<Escolaridad>(
                      initialValue: _escolaridad,
                      decoration: InputDecoration(labelText: 'ESCOLARIDAD'),
                      items: Escolaridad.values
                          .map((e) => DropdownMenuItem(value: e, child: Text(e.name)))
                          .toList(),
                      onChanged: (value) => setState(() => _escolaridad = value),
                      validator: (value) => value == null ? 'Selecciona una escolaridad' : null,
                    ),
                    _text(
                      'Salario diario',
                      _salarioDiario,
                      keyboardType: TextInputType.numberWithOptions(decimal: true),
                      validator: _decimalValidator,
                    ),
                  ]),
                  _fila([
                    _text('CLABE interbancaria', _clabeInterbancaria),
                    _text(
                      'Monto retención infonavit',
                      _montoRetencionInfonavit,
                      required: false,
                      keyboardType: TextInputType.numberWithOptions(decimal: true),
                      validator: _decimalValidator,
                    ),
                  ]),
                  ListenableBuilder(
                    listenable: widget.viewmodel.loadCatalogos,
                    builder: (context, _) {
                      return Column(
                        crossAxisAlignment: .start,
                        spacing: 12,
                        children: [
                          DropdownButtonFormField<String>(
                            key: ValueKey(_rol),
                            initialValue: _rol,
                            decoration: InputDecoration(labelText: 'ROL (USUARIO)'),
                            items: rolOptions
                                .map((r) => DropdownMenuItem(value: r.$1, child: Text(r.$2)))
                                .toList(),
                            onChanged: (value) => setState(() => _rol = value),
                            validator: (value) => value == null ? 'Selecciona un rol' : null,
                          ),
                          Text('DEPARTAMENTOS (USUARIO)', style: TextTheme.of(context).labelMedium),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: widget.viewmodel.departamentos.map((d) {
                              final selected = _departamentosSeleccionados.contains(d.id);
                              return FilterChip(
                                label: Text(d.nombre),
                                selected: selected,
                                onSelected: (sel) => setState(() {
                                  if (sel) {
                                    _departamentosSeleccionados.add(d.id);
                                  } else {
                                    _departamentosSeleccionados.remove(d.id);
                                  }
                                }),
                              );
                            }).toList(),
                          ),
                        ],
                      );
                    },
                  ),
                ],
              ),
              IconCard(
                icon: Icons.contact_phone,
                title: 'Contacto y Dirección',
                children: [
                  _text('Teléfono del empleado', _telefono),
                  _fila([
                    _text('Nombre de contacto de emergencia', _numeroContacto),
                    _text('Teléfono de contacto de emergencia', _contactoEmergencia),
                  ]),
                  _text('Dirección completa', _direccionCompleta, maxLines: 3),
                  _text(
                    'Correo',
                    _correo,
                    required: false,
                    keyboardType: TextInputType.emailAddress,
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) return null;
                      if (!value.contains('@')) return 'Correo inválido';
                      return null;
                    },
                  ),
                ],
              ),
              IconCard(
                icon: Icons.folder,
                title: 'Documentos',
                children: [
                  for (final (sectionTitle, fields) in _documentSections)
                    _documentSection(sectionTitle, fields),
                ],
              ),
              ListenableBuilder(
                listenable: widget.viewmodel.create,
                builder: (context, _) {
                  final running = widget.viewmodel.create.running;
                  final boton = ElevatedButton(
                    onPressed: running ? null : _submit,
                    child: running
                        ? SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2))
                        : Text('Dar de alta'),
                  );
                  // En celular a todo el ancho, fácil de presionar.
                  if (esNavegadorMovil) return SizedBox(width: double.infinity, child: boton);
                  return Align(
                    alignment: .centerRight,
                    child: boton,
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
