// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'horas_extra_semana.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_HorasExtraSemana _$HorasExtraSemanaFromJson(Map<String, dynamic> json) =>
    _HorasExtraSemana(
      semana: DateTime.parse(json['semana'] as String),
      hasta: json['hasta'] == null
          ? null
          : DateTime.parse(json['hasta'] as String),
      saldoAnterior: (json['saldo_anterior'] as num).toDouble(),
      reales: (json['reales'] as List<dynamic>)
          .map((e) => (e as num).toDouble())
          .toList(),
      reporte: (json['reporte'] as List<dynamic>)
          .map((e) => (e as num).toDouble())
          .toList(),
      saldo: (json['saldo'] as num).toDouble(),
    );

Map<String, dynamic> _$HorasExtraSemanaToJson(_HorasExtraSemana instance) =>
    <String, dynamic>{
      'semana': instance.semana.toIso8601String(),
      'hasta': instance.hasta?.toIso8601String(),
      'saldo_anterior': instance.saldoAnterior,
      'reales': instance.reales,
      'reporte': instance.reporte,
      'saldo': instance.saldo,
    };
