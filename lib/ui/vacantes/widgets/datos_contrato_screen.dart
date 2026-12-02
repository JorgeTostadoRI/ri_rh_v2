import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:ri_rh_v2/data/repositories/empleados/empleados_repository.dart';
import 'package:ri_rh_v2/domain/models/empleados/datos_contrato.dart';
import 'package:ri_rh_v2/domain/models/vacantes/candidato_detalle.dart';
import 'package:ri_rh_v2/ui/core/themes/app_theme_provider.dart';
import 'package:ri_rh_v2/ui/core/ui/icon_card.dart';
import 'package:ri_rh_v2/ui/core/ui/page_header.dart';
import 'package:ri_rh_v2/ui/core/ui/snack_bar.dart';
import 'package:ri_rh_v2/ui/core/viewmodels/download_viewmodel.dart';
import 'package:ri_rh_v2/ui/vacantes/viewmodels/datos_contrato_viewmodel.dart';
import 'package:ri_rh_v2/utils/plataforma.dart';
import 'package:ri_rh_v2/utils/result.dart';

/// Ancho de los campos: en navegador de celular todo el ancho.
double _ancho(double ancho) => esNavegadorMovil ? double.infinity : ancho;

final _fecha = DateFormat('dd/MM/yyyy');

/// "Datos del contrato" de un empleado de alta manual al que su jefe le
/// contestó que continúa (Reclutamiento → Contratos por vencer). RH captura
/// lo que el expediente no tiene, revisa el Word y lo manda a las abogadas
/// -- mismos campos que "Detalles de contratación" de un candidato.
class DatosContratoScreen extends StatefulWidget {
  const DatosContratoScreen({super.key, required this.viewmodel});

  final DatosContratoViewmodel viewmodel;

  @override
  State<DatosContratoScreen> createState() => _DatosContratoScreenState();
}

class _DatosContratoScreenState extends State<DatosContratoScreen> {
  @override
  void initState() {
    super.initState();
    widget.viewmodel.guardar.addListener(_onGuardar);
    widget.viewmodel.vistaPrevia.addListener(_onVistaPrevia);
    widget.viewmodel.solicitar.addListener(_onSolicitar);
  }

  @override
  void dispose() {
    widget.viewmodel.guardar.removeListener(_onGuardar);
    widget.viewmodel.vistaPrevia.removeListener(_onVistaPrevia);
    widget.viewmodel.solicitar.removeListener(_onSolicitar);
    super.dispose();
  }

  void _onGuardar() {
    // Vista previa y Enviar también guardan; su propio aviso basta.
    if (widget.viewmodel.vistaPrevia.running || widget.viewmodel.solicitar.running) return;
    final guardar = widget.viewmodel.guardar;
    if (guardar.completed) {
      guardar.clearResult();
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Datos del contrato guardados')));
    } else if (guardar.error) {
      final error = guardar.result;
      guardar.clearResult();
      ScaffoldMessenger.of(context).showSnackBar(errorSnackBar(context, 'No se pudieron guardar los datos', error: error));
    }
  }

  void _onVistaPrevia() {
    final vistaPrevia = widget.viewmodel.vistaPrevia;
    if (vistaPrevia.completed) {
      final archivo = (vistaPrevia.result as Ok<VistaPreviaAltaImss>).value;
      vistaPrevia.clearResult();
      context.read<DownloadViewmodel>().downloadFile.execute(
        DownloadFileParams(filename: archivo.nombreArchivo, url: archivo.url),
      );
    } else if (vistaPrevia.error) {
      final error = vistaPrevia.result;
      vistaPrevia.clearResult();
      ScaffoldMessenger.of(context).showSnackBar(errorSnackBar(context, 'No se pudo generar el Word', error: error));
    }
  }

  void _onSolicitar() {
    final solicitar = widget.viewmodel.solicitar;
    if (solicitar.completed) {
      solicitar.clearResult();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Solicitud de contrato enviada a las abogadas')),
      );
    } else if (solicitar.error) {
      final error = solicitar.result;
      solicitar.clearResult();
      ScaffoldMessenger.of(context).showSnackBar(errorSnackBar(context, 'No se pudo enviar la solicitud', error: error));
    }
  }

  @override
  Widget build(BuildContext context) {
    final vm = widget.viewmodel;
    return Scaffold(
      backgroundColor: context.rh.fondo,
      body: SingleChildScrollView(
        child: Container(
          padding: EdgeInsets.all(esNavegadorMovil ? 16 : 40),
          child: ListenableBuilder(
            listenable: Listenable.merge([vm, vm.load]),
            builder: (context, _) {
              final datos = vm.datos;
              if (datos == null) {
                return Column(
                  crossAxisAlignment: .start,
                  spacing: 16,
                  children: [
                    const PageHeader(title: 'Datos del contrato', showBackButton: true),
                    if (vm.load.error) ...[
                      Text(_mensajeError(vm.load.result)),
                      ElevatedButton.icon(
                        onPressed: vm.load.execute,
                        icon: const Icon(Icons.refresh),
                        label: const Text('Reintentar'),
                      ),
                    ] else
                      const Center(child: CircularProgressIndicator()),
                  ],
                );
              }
              return Column(
                crossAxisAlignment: .start,
                spacing: esNavegadorMovil ? 16 : 24,
                children: [
                  PageHeader(
                    title: 'Datos del contrato',
                    subtitle: '${datos.expediente.nombreCompleto} · ${datos.expediente.puesto}',
                    showBackButton: true,
                  ),
                  _Formulario(
                    // Al mandarse la solicitud se vuelve a armar ya de solo lectura.
                    key: ValueKey(datos.contratoSolicitadoEn),
                    datos: datos,
                    viewmodel: vm,
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  /// El 400 del backend ya trae el motivo (por ejemplo, si el jefe todavía no
  /// contesta).
  String _mensajeError(Result<dynamic>? result) {
    if (result case Error(:final error)) {
      final texto = error.toString();
      if (texto.isNotEmpty && !texto.startsWith('Instance of')) return texto;
    }
    return 'No se pudieron cargar los datos del contrato';
  }
}

class _BeneficiarioControllers {
  _BeneficiarioControllers([CandidatoBeneficiario? inicial])
    : nombre = TextEditingController(text: inicial?.nombreCompleto ?? ''),
      parentesco = TextEditingController(text: inicial?.parentesco ?? ''),
      direccion = TextEditingController(text: inicial?.direccion ?? ''),
      porcentaje = TextEditingController(text: inicial == null ? '' : '${inicial.porcentaje}');

  final TextEditingController nombre;
  final TextEditingController parentesco;
  final TextEditingController direccion;
  final TextEditingController porcentaje;

  bool get vacio => nombre.text.trim().isEmpty && parentesco.text.trim().isEmpty;

  CandidatoBeneficiario toBeneficiario() => CandidatoBeneficiario(
    nombreCompleto: nombre.text.trim().toUpperCase(),
    parentesco: parentesco.text.trim().toUpperCase(),
    direccion: direccion.text.trim().toUpperCase(),
    porcentaje: int.tryParse(porcentaje.text.trim()) ?? 0,
  );

  void dispose() {
    nombre.dispose();
    parentesco.dispose();
    direccion.dispose();
    porcentaje.dispose();
  }
}

class _EquipoControllers {
  _EquipoControllers([CandidatoEquipo? inicial])
    : descripcion = TextEditingController(text: inicial?.descripcion ?? ''),
      marca = TextEditingController(text: inicial?.marca ?? ''),
      modelo = TextEditingController(text: inicial?.modelo ?? ''),
      numeroSerie = TextEditingController(text: inicial?.numeroSerie ?? ''),
      accesorios = TextEditingController(text: inicial?.accesorios ?? ''),
      condicionesEntrega = TextEditingController(text: inicial?.condicionesEntrega ?? '');

  final TextEditingController descripcion;
  final TextEditingController marca;
  final TextEditingController modelo;
  final TextEditingController numeroSerie;
  final TextEditingController accesorios;
  final TextEditingController condicionesEntrega;

  bool get vacio => descripcion.text.trim().isEmpty;

  CandidatoEquipo toEquipo() => CandidatoEquipo(
    descripcion: descripcion.text.trim(),
    marca: marca.text.trim(),
    modelo: modelo.text.trim(),
    numeroSerie: numeroSerie.text.trim(),
    accesorios: accesorios.text.trim(),
    condicionesEntrega: condicionesEntrega.text.trim(),
  );

  void dispose() {
    descripcion.dispose();
    marca.dispose();
    modelo.dispose();
    numeroSerie.dispose();
    accesorios.dispose();
    condicionesEntrega.dispose();
  }
}

class _Formulario extends StatefulWidget {
  const _Formulario({super.key, required this.datos, required this.viewmodel});

  final DatosContratoEmpleado datos;
  final DatosContratoViewmodel viewmodel;

  @override
  State<_Formulario> createState() => _FormularioState();
}

class _FormularioState extends State<_Formulario> {
  late final TextEditingController _nacionalidad;
  late final TextEditingController _rotacionDetalle;
  late final TextEditingController _diasLaborados;
  late final TextEditingController _diaDescanso;
  late final TextEditingController _bonoAsistencia;
  late final TextEditingController _bonoPuntualidad;
  late final TextEditingController _comisionesDetalle;

  String? _sexo;
  String? _estadoCivil;
  String? _tipoJornada;
  TimeOfDay? _horaEntrada;
  TimeOfDay? _horaComidaInicio;
  TimeOfDay? _horaComidaFin;
  TimeOfDay? _horaSalida;
  String? _formaPago;
  String? _modalidadPago;
  bool? _valesMonedero;
  bool? _percibeComisiones;
  late bool _entregaEquipo;
  final List<_BeneficiarioControllers> _beneficiarios = [];
  final List<_EquipoControllers> _equipos = [];

  bool get _soloLectura => widget.datos.contratoSolicitadoEn != null;

  @override
  void initState() {
    super.initState();
    final c = widget.datos.captura;
    // El horario de su usuario se sugiere solo mientras RH no haya guardado
    // la jornada (igual que el turno de la vacante en Reclutamiento).
    final turno = c.tipoJornada.isEmpty ? widget.datos.turnoSugerido : null;

    _nacionalidad = TextEditingController(text: c.nacionalidad);
    _rotacionDetalle = TextEditingController(text: c.rotacionDetalle);
    _diasLaborados = TextEditingController(
      text: turno != null && turno.diasLaborados.isNotEmpty ? turno.diasLaborados : c.diasLaborados,
    );
    _diaDescanso = TextEditingController(
      text: turno != null && turno.diaDescanso.isNotEmpty ? turno.diaDescanso : c.diaDescanso,
    );
    _bonoAsistencia = TextEditingController(text: c.bonoAsistencia);
    _bonoPuntualidad = TextEditingController(text: c.bonoPuntualidad);
    _comisionesDetalle = TextEditingController(text: c.comisionesDetalle);
    _sexo = c.sexo.isEmpty ? null : c.sexo;
    _estadoCivil = c.estadoCivil.isEmpty ? null : c.estadoCivil;
    _tipoJornada = c.tipoJornada.isNotEmpty ? c.tipoJornada : (turno != null ? 'fijo' : null);
    _horaEntrada = _parseHora(c.horaEntrada) ?? _parseHora(turno?.horaEntrada);
    _horaComidaInicio = _parseHora(c.horaComidaInicio) ?? _parseHora(turno?.horaComidaInicio);
    _horaComidaFin = _parseHora(c.horaComidaFin) ?? _parseHora(turno?.horaComidaFin);
    _horaSalida = _parseHora(c.horaSalida) ?? _parseHora(turno?.horaSalida);
    _formaPago = c.formaPago.isEmpty ? null : c.formaPago;
    _modalidadPago = c.modalidadPago.isEmpty ? null : c.modalidadPago;
    _valesMonedero = c.valesDespensaMonedero;
    _percibeComisiones = c.percibeComisiones;
    _entregaEquipo = c.entregaEquipo;
    _beneficiarios.addAll(c.beneficiarios.map(_BeneficiarioControllers.new));
    _equipos.addAll(c.equiposEntregados.map(_EquipoControllers.new));
  }

  @override
  void dispose() {
    for (final controller in [
      _nacionalidad,
      _rotacionDetalle,
      _diasLaborados,
      _diaDescanso,
      _bonoAsistencia,
      _bonoPuntualidad,
      _comisionesDetalle,
    ]) {
      controller.dispose();
    }
    for (final b in _beneficiarios) {
      b.dispose();
    }
    for (final e in _equipos) {
      e.dispose();
    }
    super.dispose();
  }

  TimeOfDay? _parseHora(String? valor) {
    if (valor == null || valor.isEmpty) return null;
    final partes = valor.split(':');
    if (partes.length < 2) return null;
    return TimeOfDay(hour: int.tryParse(partes[0]) ?? 0, minute: int.tryParse(partes[1]) ?? 0);
  }

  String? _horaToString(TimeOfDay? hora) {
    if (hora == null) return null;
    return '${hora.hour.toString().padLeft(2, '0')}:${hora.minute.toString().padLeft(2, '0')}:00';
  }

  DatosContratoCaptura _captura() => DatosContratoCaptura(
    nacionalidad: _nacionalidad.text.trim(),
    sexo: _sexo ?? '',
    estadoCivil: _estadoCivil ?? '',
    tipoJornada: _tipoJornada ?? '',
    rotacionDetalle: _rotacionDetalle.text.trim(),
    diasLaborados: _diasLaborados.text.trim(),
    diaDescanso: _diaDescanso.text.trim(),
    horaEntrada: _horaToString(_horaEntrada),
    horaComidaInicio: _horaToString(_horaComidaInicio),
    horaComidaFin: _horaToString(_horaComidaFin),
    horaSalida: _horaToString(_horaSalida),
    formaPago: _formaPago ?? '',
    modalidadPago: _modalidadPago ?? '',
    bonoAsistencia: _bonoAsistencia.text.trim(),
    bonoPuntualidad: _bonoPuntualidad.text.trim(),
    valesDespensaMonedero: _valesMonedero,
    percibeComisiones: _percibeComisiones,
    comisionesDetalle: _comisionesDetalle.text.trim(),
    entregaEquipo: _entregaEquipo,
    // Renglones en blanco (se agregaron y no se llenaron) no se mandan.
    beneficiarios: [for (final b in _beneficiarios) if (!b.vacio) b.toBeneficiario()],
    equiposEntregados: [for (final e in _equipos) if (!e.vacio) e.toEquipo()],
  );

  Future<void> _elegirHora(TimeOfDay? actual, void Function(TimeOfDay) onElegida) async {
    final hora = await showTimePicker(context: context, initialTime: actual ?? TimeOfDay.now());
    if (hora != null) setState(() => onElegida(hora));
  }

  Future<void> _enviar() async {
    final confirmado = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        insetPadding: esNavegadorMovil ? const EdgeInsets.symmetric(horizontal: 16, vertical: 24) : null,
        title: const Text('Enviar a las abogadas'),
        content: Text(
          'Se le pedirá a las abogadas el contrato nuevo (indeterminado) de '
          '${widget.datos.expediente.nombreCompleto}, con el Word de estos datos. '
          'Después ya no podrás modificarlos. ¿Continuar?',
        ),
        actions: [
          OutlinedButton(onPressed: () => Navigator.of(context).pop(false), child: const Text('Cancelar')),
          ElevatedButton(onPressed: () => Navigator.of(context).pop(true), child: const Text('Enviar')),
        ],
      ),
    );
    if (confirmado == true) widget.viewmodel.solicitar.execute(_captura());
  }

  @override
  Widget build(BuildContext context) {
    final datos = widget.datos;
    final tarjetas = [
      _expediente(datos.expediente),
      _datosPersonales(),
      _beneficiariosCard(),
      _jornada(),
      _pago(datos.expediente),
      _equipoCard(),
    ];

    return Theme(
      // Etiquetas siempre arriba, aunque el campo esté vacío.
      data: Theme.of(context).copyWith(
        inputDecorationTheme: Theme.of(context).inputDecorationTheme.copyWith(
          floatingLabelBehavior: FloatingLabelBehavior.always,
        ),
      ),
      child: Column(
        crossAxisAlignment: .stretch,
        spacing: esNavegadorMovil ? 16 : 24,
        children: [
          if (_soloLectura)
            _Aviso(
              texto: 'Solicitud enviada a las abogadas el ${_fecha.format(datos.contratoSolicitadoEn!)}. '
                  'Cuando regresen el contrato firmado, súbelo desde "Contratos por vencer".',
              exito: true,
            )
          else if (datos.faltantes.isNotEmpty)
            _Aviso(texto: 'Falta para poder enviarlo: ${datos.faltantes.join(', ')}.'),
          AbsorbPointer(
            absorbing: _soloLectura,
            child: Opacity(
              opacity: _soloLectura ? 0.7 : 1,
              child: Column(crossAxisAlignment: .stretch, spacing: esNavegadorMovil ? 16 : 24, children: tarjetas),
            ),
          ),
          if (!_soloLectura) _botones(),
        ],
      ),
    );
  }

  Widget _expediente(ExpedienteContrato e) {
    String o(String texto) => texto.trim().isEmpty ? '—' : texto;
    final campos = <(String, String)>[
      ('Nombre', o(e.nombreCompleto)),
      ('Puesto', o(e.puesto)),
      ('Fecha de nacimiento', e.fechaNacimiento == null ? '—' : _fecha.format(e.fechaNacimiento!)),
      ('CURP', o(e.curp)),
      ('RFC', o(e.rfc)),
      ('NSS', o(e.numeroSeguroSocial)),
      ('Correo', o(e.correo)),
      ('Salario diario', e.salarioDiario == null ? '—' : NumberFormat.currency(symbol: r'$').format(e.salarioDiario)),
      ('Fecha de ingreso', e.fechaIngreso == null ? '—' : _fecha.format(e.fechaIngreso!)),
      ('Domicilio', o(e.domicilio)),
    ];
    return IconCard(
      icon: Icons.badge_outlined,
      title: 'Del expediente',
      children: [
        Text(
          'Así van al Word. Si algo está mal, corrígelo en el expediente del empleado.',
          style: TextStyle(fontSize: 12, color: context.rh.etiqueta),
        ),
        Wrap(
          spacing: 24,
          runSpacing: 12,
          children: [
            for (final (etiqueta, valor) in campos)
              SizedBox(
                width: _ancho(etiqueta == 'Domicilio' ? 480 : 220),
                child: Column(
                  crossAxisAlignment: .start,
                  spacing: 2,
                  children: [
                    Text(etiqueta, style: TextStyle(fontSize: 12, color: context.rh.etiqueta)),
                    Text(valor),
                  ],
                ),
              ),
          ],
        ),
      ],
    );
  }

  Widget _datosPersonales() {
    return IconCard(
      icon: Icons.person_outline,
      title: 'Datos personales',
      children: [
        Wrap(
          spacing: 16,
          runSpacing: 16,
          children: [
            SizedBox(
              width: _ancho(200),
              child: TextFormField(
                controller: _nacionalidad,
                decoration: const InputDecoration(labelText: 'Nacionalidad'),
              ),
            ),
            SizedBox(
              width: _ancho(200),
              child: _dropdown('Sexo', _sexo, CandidatoChoices.sexo, (v) => setState(() => _sexo = v)),
            ),
            SizedBox(
              width: _ancho(200),
              child: _dropdown(
                'Estado civil',
                _estadoCivil,
                CandidatoChoices.estadoCivil,
                (v) => setState(() => _estadoCivil = v),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _beneficiariosCard() {
    return IconCard(
      icon: Icons.family_restroom_outlined,
      title: 'Beneficiarios',
      children: [
        if (_beneficiarios.isEmpty)
          Text('Sin beneficiarios.', style: TextStyle(color: context.rh.etiqueta)),
        for (var i = 0; i < _beneficiarios.length; i++) _beneficiarioRow(i),
        Align(
          alignment: Alignment.centerLeft,
          child: OutlinedButton.icon(
            onPressed: () => setState(() => _beneficiarios.add(_BeneficiarioControllers())),
            icon: const Icon(Icons.add),
            label: const Text('Agregar beneficiario'),
          ),
        ),
      ],
    );
  }

  Widget _beneficiarioRow(int index) {
    final b = _beneficiarios[index];
    return _Renglon(
      onQuitar: () => setState(() {
        b.dispose();
        _beneficiarios.removeAt(index);
      }),
      children: [
        SizedBox(
          width: _ancho(260),
          child: TextFormField(controller: b.nombre, decoration: const InputDecoration(labelText: 'Nombre completo')),
        ),
        SizedBox(
          width: _ancho(160),
          child: TextFormField(controller: b.parentesco, decoration: const InputDecoration(labelText: 'Parentesco')),
        ),
        SizedBox(
          width: _ancho(300),
          child: TextFormField(controller: b.direccion, decoration: const InputDecoration(labelText: 'Dirección')),
        ),
        SizedBox(
          width: _ancho(110),
          child: TextFormField(
            controller: b.porcentaje,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(labelText: 'Porcentaje', suffixText: '%'),
          ),
        ),
      ],
    );
  }

  Widget _jornada() {
    final horas = [
      ('Hora de entrada', _horaEntrada, (TimeOfDay h) => _horaEntrada = h),
      ('Inicio de comida', _horaComidaInicio, (TimeOfDay h) => _horaComidaInicio = h),
      ('Fin de comida', _horaComidaFin, (TimeOfDay h) => _horaComidaFin = h),
      ('Hora de salida', _horaSalida, (TimeOfDay h) => _horaSalida = h),
    ];
    return IconCard(
      icon: Icons.schedule_outlined,
      title: 'Jornada y horario',
      children: [
        Wrap(
          spacing: 16,
          runSpacing: 16,
          children: [
            SizedBox(
              width: _ancho(180),
              child: _dropdown(
                'Tipo de jornada',
                _tipoJornada,
                CandidatoChoices.tipoJornada,
                (v) => setState(() => _tipoJornada = v),
              ),
            ),
            if (_tipoJornada == 'rotativo')
              SizedBox(
                width: _ancho(260),
                child: TextFormField(
                  controller: _rotacionDetalle,
                  decoration: const InputDecoration(labelText: 'Detalle de rotación'),
                ),
              ),
            SizedBox(
              width: _ancho(220),
              child: TextFormField(
                controller: _diasLaborados,
                decoration: const InputDecoration(labelText: 'Días laborados'),
              ),
            ),
            SizedBox(
              width: _ancho(220),
              child: TextFormField(
                controller: _diaDescanso,
                decoration: const InputDecoration(labelText: 'Día(s) de descanso'),
              ),
            ),
            for (final (etiqueta, valor, onElegida) in horas)
              SizedBox(
                width: esNavegadorMovil ? 150 : 160,
                child: InkWell(
                  onTap: () => _elegirHora(valor, onElegida),
                  child: InputDecorator(
                    decoration: InputDecoration(labelText: etiqueta),
                    child: Text(valor?.format(context) ?? 'Elegir hora'),
                  ),
                ),
              ),
          ],
        ),
      ],
    );
  }

  Widget _pago(ExpedienteContrato expediente) {
    return IconCard(
      icon: Icons.payments_outlined,
      title: 'Pago y funciones',
      children: [
        Wrap(
          spacing: 16,
          runSpacing: 16,
          children: [
            SizedBox(
              width: _ancho(200),
              child: _dropdown(
                'Forma de pago',
                _formaPago,
                CandidatoChoices.formaPago,
                (v) => setState(() => _formaPago = v),
              ),
            ),
            SizedBox(
              width: _ancho(200),
              child: _dropdown(
                'Modalidad de pago',
                _modalidadPago,
                CandidatoChoices.modalidadPago,
                (v) => setState(() => _modalidadPago = v),
              ),
            ),
            SizedBox(
              width: _ancho(200),
              child: TextFormField(
                controller: _bonoAsistencia,
                decoration: const InputDecoration(labelText: 'Bono de asistencia'),
              ),
            ),
            SizedBox(
              width: _ancho(200),
              child: TextFormField(
                controller: _bonoPuntualidad,
                decoration: const InputDecoration(labelText: 'Bono de puntualidad'),
              ),
            ),
            SizedBox(
              width: _ancho(220),
              child: _siNo(
                'Vales de despensa (monedero)',
                _valesMonedero,
                (v) => setState(() => _valesMonedero = v),
              ),
            ),
            SizedBox(
              width: _ancho(220),
              child: _siNo('¿Percibe comisiones?', _percibeComisiones, (v) => setState(() => _percibeComisiones = v)),
            ),
            if (_percibeComisiones == true)
              SizedBox(
                width: _ancho(300),
                child: TextFormField(
                  controller: _comisionesDetalle,
                  decoration: const InputDecoration(labelText: 'Procedimiento de comisiones'),
                ),
              ),
          ],
        ),
        TextFormField(
          initialValue: expediente.puestoResponsabilidades.isEmpty
              ? 'El puesto no tiene responsabilidades cargadas.'
              : expediente.puestoResponsabilidades,
          readOnly: true,
          maxLines: null,
          style: TextStyle(color: context.rh.etiqueta),
          decoration: const InputDecoration(
            labelText: 'Funciones (responsabilidades del puesto)',
            helperText: 'Así va a salir en el documento -- se edita desde el puesto, no aquí.',
          ),
        ),
      ],
    );
  }

  Widget _equipoCard() {
    return IconCard(
      icon: Icons.laptop_outlined,
      title: 'Equipo',
      children: [
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: const Text('¿Se entrega equipo?'),
          subtitle: const Text('Va como tabla en Herramientas del Word; si no, Herramientas dirá N/A.'),
          value: _entregaEquipo,
          onChanged: (v) => setState(() => _entregaEquipo = v),
        ),
        if (_entregaEquipo) ...[
          for (var i = 0; i < _equipos.length; i++) _equipoRow(i),
          Align(
            alignment: Alignment.centerLeft,
            child: OutlinedButton.icon(
              onPressed: () => setState(() => _equipos.add(_EquipoControllers())),
              icon: const Icon(Icons.add),
              label: const Text('Agregar equipo'),
            ),
          ),
        ],
      ],
    );
  }

  Widget _equipoRow(int index) {
    final e = _equipos[index];
    final campos = [
      ('Descripción', e.descripcion, 220.0),
      ('Marca', e.marca, 140.0),
      ('Modelo', e.modelo, 160.0),
      ('No. de serie', e.numeroSerie, 160.0),
      ('Accesorios', e.accesorios, 180.0),
      ('Condiciones de entrega', e.condicionesEntrega, 200.0),
    ];
    return _Renglon(
      onQuitar: () => setState(() {
        e.dispose();
        _equipos.removeAt(index);
      }),
      children: [
        for (final (etiqueta, controller, ancho) in campos)
          SizedBox(
            width: _ancho(ancho),
            child: TextFormField(controller: controller, decoration: InputDecoration(labelText: etiqueta)),
          ),
      ],
    );
  }

  Widget _botones() {
    final vm = widget.viewmodel;
    final botones = [
      ListenableBuilder(
        listenable: vm.guardar,
        builder: (context, _) => OutlinedButton.icon(
          onPressed: vm.guardar.running ? null : () => vm.guardar.execute(_captura()),
          icon: const Icon(Icons.save_outlined),
          label: const Text('Guardar'),
        ),
      ),
      ListenableBuilder(
        listenable: vm.vistaPrevia,
        builder: (context, _) => OutlinedButton.icon(
          onPressed: vm.vistaPrevia.running ? null : () => vm.vistaPrevia.execute(_captura()),
          icon: const Icon(Icons.download_outlined),
          label: const Text('Vista previa del Word'),
        ),
      ),
      ListenableBuilder(
        listenable: vm.solicitar,
        builder: (context, _) => ElevatedButton.icon(
          onPressed: vm.solicitar.running ? null : _enviar,
          icon: const Icon(Icons.send_outlined),
          label: const Text('Enviar a las abogadas'),
        ),
      ),
    ];
    if (esNavegadorMovil) return Column(crossAxisAlignment: .stretch, spacing: 12, children: botones);
    return Wrap(alignment: .end, spacing: 12, runSpacing: 12, children: botones);
  }

  Widget _dropdown(String label, String? value, List<(String, String)> opciones, ValueChanged<String?> onChanged) {
    return DropdownButtonFormField<String>(
      initialValue: value,
      isExpanded: true,
      decoration: InputDecoration(labelText: label),
      items: [
        for (final (v, l) in opciones) DropdownMenuItem(value: v, child: Text(l, overflow: .ellipsis)),
      ],
      onChanged: onChanged,
    );
  }

  Widget _siNo(String label, bool? value, ValueChanged<bool?> onChanged) {
    return DropdownButtonFormField<bool?>(
      initialValue: value,
      isExpanded: true,
      decoration: InputDecoration(labelText: label),
      items: const [
        DropdownMenuItem(value: null, child: Text('—')),
        DropdownMenuItem(value: true, child: Text('Sí')),
        DropdownMenuItem(value: false, child: Text('No')),
      ],
      onChanged: onChanged,
    );
  }
}

/// Renglón con borde (un beneficiario o un equipo) y su botón "Quitar".
class _Renglon extends StatelessWidget {
  const _Renglon({required this.children, required this.onQuitar});

  final List<Widget> children;
  final VoidCallback onQuitar;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        border: Border.all(color: context.rh.borde),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: .start,
        spacing: 8,
        children: [
          Wrap(spacing: 12, runSpacing: 12, children: children),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton.icon(
              onPressed: onQuitar,
              icon: Icon(Icons.delete_outline, color: context.rh.error),
              label: Text('Quitar', style: TextStyle(color: context.rh.error)),
            ),
          ),
        ],
      ),
    );
  }
}

class _Aviso extends StatelessWidget {
  const _Aviso({required this.texto, this.exito = false});

  final String texto;
  final bool exito;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: exito ? context.rh.exitoFondo : context.rh.avisoFondo,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        texto,
        style: TextStyle(color: exito ? context.rh.exitoTexto : context.rh.avisoTexto, fontWeight: .w600),
      ),
    );
  }
}
