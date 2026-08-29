// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'fx_rates_payload.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

FxRatesPayload _$FxRatesPayloadFromJson(Map<String, dynamic> json) =>
    FxRatesPayload(
      result: json['result'] as String,
      baseCode: json['base_code'] as String,
      rates: (json['rates'] as Map<String, dynamic>).map(
        (k, e) => MapEntry(k, (e as num).toDouble()),
      ),
    );

Map<String, dynamic> _$FxRatesPayloadToJson(FxRatesPayload instance) =>
    <String, dynamic>{
      'result': instance.result,
      'base_code': instance.baseCode,
      'rates': instance.rates,
    };
