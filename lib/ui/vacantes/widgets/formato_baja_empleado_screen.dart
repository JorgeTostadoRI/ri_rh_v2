import 'package:flutter/material.dart';
import 'package:ri_rh_v2/ui/core/themes/app_theme_provider.dart';
import 'package:ri_rh_v2/ui/core/ui/page_header.dart';
import 'package:ri_rh_v2/ui/vacantes/viewmodels/formato_baja_empleado_viewmodel.dart';
import 'package:ri_rh_v2/ui/vacantes/widgets/formato_baja_card.dart';
import 'package:ri_rh_v2/utils/plataforma.dart';

/// Formato de baja de un empleado: el de alta manual al que su jefe no
/// renovó (Reclutamiento → Contratos por vencer → "Llenar formato de baja")
/// o el de cualquier baja (sección Bajas → "Formato de baja"). La misma
/// tarjeta que en Revisar de un candidato contratado.
class FormatoBajaEmpleadoScreen extends StatelessWidget {
  const FormatoBajaEmpleadoScreen({super.key, required this.viewmodel});

  final FormatoBajaEmpleadoViewmodel viewmodel;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.rh.fondo,
      body: SingleChildScrollView(
        child: Container(
          padding: EdgeInsets.all(esNavegadorMovil ? 16 : 40),
          child: ListenableBuilder(
            listenable: Listenable.merge([viewmodel, viewmodel.load]),
            builder: (context, _) {
              final formato = viewmodel.formato;
              if (formato == null) {
                return Column(
                  crossAxisAlignment: .start,
                  spacing: 16,
                  children: [
                    const PageHeader(title: 'Formato de baja', showBackButton: true),
                    if (viewmodel.load.error) ...[
                      const Text('No se pudo cargar el formato de baja'),
                      ElevatedButton.icon(
                        onPressed: viewmodel.load.execute,
                        icon: const Icon(Icons.refresh),
                        label: const Text('Reintentar'),
                      ),
                    ] else
                      const Center(child: CircularProgressIndicator()),
                  ],
                );
              }
              return Column(
                crossAxisAlignment: .stretch,
                spacing: esNavegadorMovil ? 16 : 32,
                children: [
                  PageHeader(
                    title: 'Formato de baja',
                    subtitle: [formato.datos.nombre, formato.datos.puesto].where((t) => t.isNotEmpty).join(' · '),
                    showBackButton: true,
                  ),
                  FormatoBajaCard(
                    // Ya enviado, se vuelve a llenar con lo que quedó en el servidor.
                    key: ValueKey((formato.estado, formato.enviadoEn)),
                    formato: formato,
                    guardar: viewmodel.guardar,
                    vistaPrevia: viewmodel.vistaPrevia,
                    enviar: viewmodel.enviar,
                    subirCartaRenuncia: viewmodel.subirCartaRenuncia,
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}
