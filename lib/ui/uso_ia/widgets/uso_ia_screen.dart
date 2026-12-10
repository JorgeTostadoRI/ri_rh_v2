import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:ri_rh_v2/domain/models/uso_ia/uso_ia.dart';
import 'package:ri_rh_v2/ui/core/themes/app_theme_provider.dart';
import 'package:ri_rh_v2/ui/core/ui/page_header.dart';
import 'package:ri_rh_v2/ui/uso_ia/viewmodels/uso_ia_viewmodel.dart';
import 'package:ri_rh_v2/utils/plataforma.dart';

final _tokens = NumberFormat.decimalPattern('es_MX');
String _usd(double valor) => '\$${valor.toStringAsFixed(valor < 1 ? 4 : 2)} USD';

/// Visor del uso de la IA de RH: tokens y costo estimado de la lectura de
/// documentos de candidatos. Solo lo ven los usuarios de RH_USO_IA_USUARIOS.
class UsoIAScreen extends StatelessWidget {
  const UsoIAScreen({super.key, required this.viewmodel});

  final UsoIAViewmodel viewmodel;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.rh.fondo,
      body: SingleChildScrollView(
        padding: esNavegadorMovil ? const EdgeInsets.all(16) : const EdgeInsets.all(40),
        child: ListenableBuilder(
          listenable: Listenable.merge([viewmodel, viewmodel.load]),
          builder: (context, _) {
            final uso = viewmodel.uso;
            return Column(
              crossAxisAlignment: .start,
              spacing: 24,
              children: [
                Row(
                  crossAxisAlignment: .start,
                  children: [
                    const Expanded(
                      child: PageHeader(
                        title: 'Uso de IA',
                        subtitle: 'Tokens y costo de la lectura de documentos de candidatos con la llave de RH.',
                      ),
                    ),
                    IconButton(
                      tooltip: 'Actualizar',
                      onPressed: viewmodel.load.running ? null : viewmodel.load.execute,
                      icon: const Icon(LucideIcons.rotateCcw),
                    ),
                  ],
                ),
                if (uso == null)
                  _estado(context)
                else ...[
                  _Periodos(periodos: uso.periodos),
                  _GraficaDias(dias: uso.porDia),
                  _Ultimas(validaciones: uso.ultimas),
                  _Notas(uso: uso),
                ],
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _estado(BuildContext context) {
    if (viewmodel.load.running) {
      return const Center(child: Padding(padding: EdgeInsets.all(24), child: CircularProgressIndicator()));
    }
    if (viewmodel.sinAcceso) {
      return Text('No tienes acceso a esta sección.', style: TextStyle(color: context.rh.etiqueta));
    }
    return Column(
      crossAxisAlignment: .start,
      spacing: 16,
      children: [
        const Text('No se pudo cargar el uso de IA'),
        ElevatedButton.icon(
          onPressed: viewmodel.load.execute,
          icon: const Icon(LucideIcons.rotateCcw),
          label: const Text('Reintentar'),
        ),
      ],
    );
  }
}

class _Tarjeta extends StatelessWidget {
  const _Tarjeta({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: context.rh.superficie,
        border: Border.all(color: context.rh.borde),
        borderRadius: BorderRadius.circular(12),
      ),
      child: child,
    );
  }
}

class _Periodos extends StatelessWidget {
  const _Periodos({required this.periodos});

  final List<PeriodoUsoIA> periodos;

  @override
  Widget build(BuildContext context) {
    final texto = TextTheme.of(context);
    return Wrap(
      spacing: 16,
      runSpacing: 16,
      children: [
        for (final p in periodos)
          SizedBox(
            width: esNavegadorMovil ? double.infinity : 300,
            child: _Tarjeta(
              child: Column(
                crossAxisAlignment: .start,
                spacing: 6,
                children: [
                  Text(p.etiqueta, style: texto.titleSmall?.copyWith(color: context.rh.etiqueta)),
                  Text(_usd(p.costoUsd), style: texto.headlineMedium?.copyWith(fontWeight: FontWeight.w800)),
                  Text('${_tokens.format(p.tokensTotales)} tokens', style: texto.titleMedium),
                  Text(
                    'Entrada ${_tokens.format(p.tokensEntrada)} · Salida ${_tokens.format(p.tokensSalida)}',
                    style: texto.bodySmall?.copyWith(color: context.rh.etiqueta),
                  ),
                  Text(
                    '${p.validaciones} ${p.validaciones == 1 ? 'validación' : 'validaciones'} de candidatos',
                    style: texto.bodySmall?.copyWith(color: context.rh.etiqueta),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

/// Barras de tokens por día del mes; al pasar el mouse, el detalle del día.
class _GraficaDias extends StatelessWidget {
  const _GraficaDias({required this.dias});

  final List<DiaUsoIA> dias;

  static const _alto = 160.0;

  @override
  Widget build(BuildContext context) {
    final maximo = dias.fold(0, (m, d) => d.tokensTotales > m ? d.tokensTotales : m);
    final texto = TextTheme.of(context);
    return _Tarjeta(
      child: Column(
        crossAxisAlignment: .start,
        spacing: 12,
        children: [
          Text('Tokens por día de este mes', style: texto.titleMedium),
          if (maximo == 0)
            Text('Sin uso este mes.', style: TextStyle(color: context.rh.etiqueta))
          else
            SizedBox(
              height: _alto + 22,
              child: Row(
                crossAxisAlignment: .end,
                spacing: 3,
                children: [
                  for (final d in dias)
                    Expanded(
                      child: Tooltip(
                        message: '${DateFormat('dd/MM').format(d.fecha)}\n'
                            '${_tokens.format(d.tokensTotales)} tokens · ${_usd(d.costoUsd)}\n'
                            '${d.validaciones} ${d.validaciones == 1 ? 'validación' : 'validaciones'}',
                        child: Column(
                          mainAxisAlignment: .end,
                          children: [
                            Container(
                              height: d.tokensTotales == 0 ? 2 : (_alto * d.tokensTotales / maximo).clamp(4, _alto),
                              decoration: BoxDecoration(
                                color: d.tokensTotales == 0 ? context.rh.borde : context.rh.primario,
                                borderRadius: const BorderRadius.vertical(top: Radius.circular(3)),
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '${d.fecha.day}',
                              style: texto.labelSmall?.copyWith(color: context.rh.etiquetaSuave, fontSize: 9),
                              maxLines: 1,
                              overflow: TextOverflow.clip,
                            ),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _Ultimas extends StatelessWidget {
  const _Ultimas({required this.validaciones});

  final List<ValidacionUsoIA> validaciones;

  Color _colorEstado(BuildContext context, String estado) => switch (estado) {
    'valido' => context.rh.exitoTexto,
    'invalido' => context.rh.falloTexto,
    _ => context.rh.avisoTexto,
  };

  @override
  Widget build(BuildContext context) {
    final texto = TextTheme.of(context);
    final fecha = DateFormat('dd/MM/yyyy HH:mm');
    return _Tarjeta(
      child: Column(
        crossAxisAlignment: .start,
        spacing: 12,
        children: [
          Text('Últimas validaciones', style: texto.titleMedium),
          if (validaciones.isEmpty)
            Text('Todavía no hay validaciones.', style: TextStyle(color: context.rh.etiqueta))
          else
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: DataTable(
                columnSpacing: 24,
                headingTextStyle: texto.labelLarge?.copyWith(color: context.rh.etiqueta),
                columns: const [
                  DataColumn(label: Text('Fecha')),
                  DataColumn(label: Text('Candidato')),
                  DataColumn(label: Text('Puesto')),
                  DataColumn(label: Text('Tokens entrada'), numeric: true),
                  DataColumn(label: Text('Tokens salida'), numeric: true),
                  DataColumn(label: Text('Costo'), numeric: true),
                  DataColumn(label: Text('Resultado')),
                  DataColumn(label: Text('Modelo')),
                ],
                rows: [
                  for (final v in validaciones)
                    DataRow(cells: [
                      DataCell(Text(fecha.format(v.fecha))),
                      DataCell(Text(v.candidato)),
                      DataCell(Text(v.puesto)),
                      DataCell(Text(_tokens.format(v.tokensEntrada))),
                      DataCell(Text(_tokens.format(v.tokensSalida))),
                      DataCell(Text(_usd(v.costoUsd))),
                      DataCell(Text(v.estadoTexto, style: TextStyle(color: _colorEstado(context, v.estado)))),
                      DataCell(Text(v.modelo)),
                    ]),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _Notas extends StatelessWidget {
  const _Notas({required this.uso});

  final UsoIA uso;

  @override
  Widget build(BuildContext context) {
    final estilo = TextTheme.of(context).bodySmall?.copyWith(color: context.rh.etiqueta);
    return Column(
      crossAxisAlignment: .start,
      spacing: 4,
      children: [
        Text(
          'Modelo actual: ${uso.modelo}. Precios usados para estimar: '
          '${_usd(uso.precioEntradaMillonUsd)} por millón de tokens de entrada y '
          '${_usd(uso.precioSalidaMillonUsd)} por millón de salida.',
          style: estilo,
        ),
        Text(
          'El costo es una estimación; lo cobrado de verdad está en el panel de OpenAI de la llave de RH. '
          'Una lectura que falla a la mitad no guarda sus tokens, así que la cifra puede quedar un poco abajo.',
          style: estilo,
        ),
      ],
    );
  }
}
