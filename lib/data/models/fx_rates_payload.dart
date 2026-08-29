import 'package:json_annotation/json_annotation.dart';

part 'fx_rates_payload.g.dart';

/// Response shape of `https://open.er-api.com/v6/latest/USD` (verified
/// against a live request — field names below, `rates` a flat map of
/// ISO currency code to USD-based rate):
/// `{"result":"success","base_code":"USD","rates":{"USD":1,"AED":3.6725,...}}`
@JsonSerializable()
class FxRatesPayload {
  FxRatesPayload({
    required this.result,
    required this.baseCode,
    required this.rates,
  });

  factory FxRatesPayload.fromJson(Map<String, dynamic> json) =>
      _$FxRatesPayloadFromJson(json);

  final String result;

  @JsonKey(name: 'base_code')
  final String baseCode;

  final Map<String, double> rates;

  Map<String, dynamic> toJson() => _$FxRatesPayloadToJson(this);
}
