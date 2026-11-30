import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:ri_rh_v2/domain/models/base_empleado/base_empleado.dart';
import 'package:ri_rh_v2/domain/models/user/user.dart';
import 'package:ri_rh_v2/ui/core/themes/app_theme_provider.dart';
import 'package:ri_rh_v2/ui/core/ui/form/date_form_field.dart';
import 'package:ri_rh_v2/ui/core/ui/icon_card.dart';
import 'package:ri_rh_v2/ui/expediente/widgets/jefe_field.dart';
import 'package:ri_rh_v2/utils/command.dart';
import 'package:ri_rh_v2/utils/plataforma.dart';

class ExpedienteForm extends StatefulWidget {
  const ExpedienteForm({
    super.key,
    required this.baseEmpleado,
    required this.readOnly,
    required this.jefeCandidates,
    required this.assignJefe,
    this.fechaTerminacion,
    this.contrato,
  });

  final BaseEmpleado baseEmpleado;
  final bool readOnly;
  final List<User> jefeCandidates;
  final Command1<void, int> assignJefe;

  /// Campo que va debajo de "FECHA ALTA" en Datos Laborales -- solo lo pasa
  /// el expediente de practicantes; en empleados no se muestra nada.
  final Widget? fechaTerminacion;

  /// Tipo de contrato y fecha de terminación, en un renglón de Datos
  /// Laborales debajo de FECHA ALTA -- solo lo pasa el de empleados.
  final List<Widget>? contrato;

  @override
  State<ExpedienteForm> createState() => _ExpedienteFormState();
}

class _ExpedienteFormState extends State<ExpedienteForm> {
  final DateFormat ddMMyy = DateFormat('dd/MM/yy');
  final NumberFormat currencyFormat = NumberFormat.decimalPatternDigits(locale: 'en', decimalDigits: 2);

  late final TextEditingController _nombre;
  late final TextEditingController _nss;
  late final TextEditingController _curp;
  late final TextEditingController _rfc;
  late final TextEditingController _puesto;
  late final TextEditingController _salario;
  late final TextEditingController _alta;
  late final TextEditingController _nombreEmergencia;
  late final TextEditingController _contactoEmergencia;
  late final TextEditingController _direccion;
  late final TextEditingController _usuario;

  @override
  void initState() {
    super.initState();
    final base = widget.baseEmpleado;
    _nombre = TextEditingController(text: base.nombre);
    _nss = TextEditingController(text: base.nss);
    _curp = TextEditingController(text: base.curp);
    _rfc = TextEditingController(text: base.rfc);
    _puesto = TextEditingController(text: base.puesto.nombre);
    _salario = TextEditingController(text: currencyFormat.format(base.salario));
    _alta = TextEditingController(text: base.registradoEn != null ? ddMMyy.format(base.registradoEn!) : null);
    _nombreEmergencia = TextEditingController(text: base.numeroContacto);
    _contactoEmergencia = TextEditingController(text: base.contactoEmergencia);
    _direccion = TextEditingController(text: base.direccion);
    _usuario = TextEditingController(text: base.user?.username);
  }

  @override
  void dispose() {
    _nombre.dispose();
    _nss.dispose();
    _curp.dispose();
    _rfc.dispose();
    _puesto.dispose();
    _salario.dispose();
    _alta.dispose();
    _nombreEmergencia.dispose();
    _contactoEmergencia.dispose();
    _direccion.dispose();
    super.dispose();
  }

  static const double _crossSpacing = 24;

  /// Un par de campos: lado a lado en computadora; en navegador de celular
  /// uno debajo de otro (lado a lado quedarían de ~80 px cada uno).
  Widget _fila(List<Widget> campos) {
    if (esNavegadorMovil) {
      return Column(
        crossAxisAlignment: .stretch,
        spacing: _crossSpacing,
        children: campos,
      );
    }
    return Row(
      spacing: _crossSpacing,
      children: [
        for (final campo in campos) Flexible(child: campo),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: .start,
      crossAxisAlignment: .stretch,
      mainAxisSize: .min,
      children: [
        IconCard(
          icon: LucideIcons.user,
          title: 'Datos Generales',
          children: [
            _fila([
              TextFormField(
                readOnly: widget.readOnly,
                controller: _nombre,
                decoration: InputDecoration(
                  labelText: 'NOMBRE COMPLETO',
                ),
              ),
              TextField(
                readOnly: widget.readOnly,
                controller: _nss,
                decoration: InputDecoration(
                  labelText: 'NSS',
                ),
              ),
            ]),
            _fila([
              TextFormField(
                readOnly: widget.readOnly,
                controller: _curp,
                decoration: InputDecoration(
                  labelText: 'CURP',
                ),
              ),
              TextFormField(
                readOnly: widget.readOnly,
                controller: _rfc,
                decoration: InputDecoration(
                  labelText: 'RFC',
                ),
              ),
            ]),
            TextFormField(
              readOnly: true,
              controller: _usuario,
              decoration: InputDecoration(
                labelText: 'USUARIO ASOCIADO',
              ),
            ),
          ],
        ),
        IconCard(
          icon: LucideIcons.briefcase,
          title: 'Datos Laborales',
          children: [
            _fila([
              TextFormField(
                readOnly: widget.readOnly,
                controller: _puesto,
                decoration: InputDecoration(
                  labelText: 'PUESTO',
                ),
              ),
              TextFormField(
                readOnly: widget.readOnly,
                controller: _salario,
                decoration: InputDecoration(
                  prefixIcon: Icon(LucideIcons.dollarSign, color: context.rh.etiqueta),
                  labelText: 'SALARIO DIARIO',
                ),
              ),
            ]),
            _fila([
              DateFormField(
                readOnly: widget.readOnly,
                controller: _alta,
                decoration: InputDecoration(
                  labelText: 'FECHA ALTA',
                ),
              ),
              JefeField(
                candidates: widget.jefeCandidates,
                currentUserId: widget.baseEmpleado.user?.id,
                selectedJefeId: widget.baseEmpleado.user?.jefeId,
                assignJefe: widget.assignJefe,
              ),
            ]),
            if (widget.fechaTerminacion != null)
              _fila([
                widget.fechaTerminacion!,
                // Mitad derecha vacía: el campo queda alineado bajo FECHA ALTA.
                // (En celular no se agrega: va solo a todo el ancho.)
                if (!esNavegadorMovil) const SizedBox.shrink(),
              ]),
            if (widget.contrato != null) _fila(widget.contrato!),
          ],
        ),
        IconCard(
          icon: LucideIcons.phone,
          title: 'Contacto y Dirección',
          children: [
            _fila([
              TextFormField(
                readOnly: widget.readOnly,
                controller: _nombreEmergencia,
                decoration: InputDecoration(
                  labelText: 'NOMBRE EMERGENCIA',
                ),
              ),
              TextFormField(
                readOnly: widget.readOnly,
                controller: _contactoEmergencia,
                decoration: InputDecoration(
                  labelText: 'CONTACTO EMERGENCIA',
                ),
              ),
            ]),
            Flexible(
              child: TextFormField(
                readOnly: widget.readOnly,
                controller: _direccion,
                maxLines: 3,
                decoration: InputDecoration(
                  labelText: 'DIRECCIÓN',
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
