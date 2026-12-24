// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'semana_nomina.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_SemanaNomina _$SemanaNominaFromJson(Map<String, dynamic> json) =>
    _SemanaNomina(
      inicio: DateTime.parse(json['inicio'] as String),
      fin: DateTime.parse(json['fin'] as String),
      completa: json['completa'] as bool? ?? false,
    );

Map<String, dynamic> _$SemanaNominaToJson(_SemanaNomina instance) =>
    <String, dynamic>{
      'inicio': instance.inicio.toIso8601String(),
      'fin': instance.fin.toIso8601String(),
      'completa': instance.completa,
    };
