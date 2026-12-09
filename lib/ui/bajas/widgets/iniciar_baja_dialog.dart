import 'package:flutter/material.dart';
import 'package:ri_rh_v2/domain/models/empleados/empleado.dart';
import 'package:ri_rh_v2/domain/models/practicante/practicante.dart';
import 'package:ri_rh_v2/ui/core/themes/app_theme_provider.dart';
import 'package:ri_rh_v2/utils/plataforma.dart';

/// A quién se le inicia la baja: un empleado activo o un practicante en
/// alta. Uno de los dos.
typedef ElegidoParaBaja = ({Empleado? empleado, Practicante? practicante});

/// "Iniciar baja": buscar a la persona. Después la pantalla abre el mismo
/// diálogo de Empleados ("Pasar a proceso de finiquito") o de Practicantes
/// ("Pasar a proceso de baja"), con el motivo y la fecha de baja.
class IniciarBajaDialog extends StatefulWidget {
  const IniciarBajaDialog({super.key, required this.empleados, required this.practicantes});

  final List<Empleado> empleados;
  final List<Practicante> practicantes;

  @override
  State<IniciarBajaDialog> createState() => _IniciarBajaDialogState();
}

class _IniciarBajaDialogState extends State<IniciarBajaDialog> {
  String _busqueda = '';

  @override
  Widget build(BuildContext context) {
    final texto = _busqueda.trim().toLowerCase();
    bool coincide(String nombre) => texto.isEmpty || nombre.toLowerCase().contains(texto);
    final opciones = <(String, String, ElegidoParaBaja)>[
      for (final empleado in widget.empleados)
        if (coincide(empleado.base.nombre))
          (empleado.base.nombre, 'Empleado', (empleado: empleado, practicante: null)),
      for (final practicante in widget.practicantes)
        if (coincide(practicante.base.nombre))
          (practicante.base.nombre, 'Practicante', (empleado: null, practicante: practicante)),
    ]..sort((a, b) => a.$1.toLowerCase().compareTo(b.$1.toLowerCase()));

    return AlertDialog(
      insetPadding: esNavegadorMovil ? const EdgeInsets.symmetric(horizontal: 16, vertical: 24) : null,
      title: const Text('Iniciar baja'),
      content: SizedBox(
        width: 460,
        height: 420,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 12,
          children: [
            const Text(
              'Busca a la persona. Después se piden la fecha y el motivo; el tipo de baja (renuncia, mutuo '
              'acuerdo…) se elige en el formato de baja.',
            ),
            TextField(
              autofocus: true,
              decoration: const InputDecoration(labelText: 'Nombre', prefixIcon: Icon(Icons.search)),
              onChanged: (valor) => setState(() => _busqueda = valor),
            ),
            Expanded(
              child: opciones.isEmpty
                  ? const Center(child: Text('Nadie activo con ese nombre'))
                  : ListView.builder(
                      itemCount: opciones.length,
                      itemBuilder: (context, indice) {
                        final (nombre, tipo, elegido) = opciones[indice];
                        return ListTile(
                          dense: true,
                          title: Text(nombre),
                          subtitle: Text(tipo, style: TextStyle(color: context.rh.etiqueta)),
                          onTap: () => Navigator.of(context).pop(elegido),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text('Cancelar')),
      ],
    );
  }
}
