import 'package:json_annotation/json_annotation.dart';

part 'binance_ticker_payload.g.dart';

/// Raw shape of a Binance combined-stream envelope: `{"stream": "...", "data": {...}}`.
@JsonSerializable()
class BinanceStreamEnvelope {
  BinanceStreamEnvelope({required this.stream, required this.data});

  factory BinanceStreamEnvelope.fromJson(Map<String, dynamic> json) =>
      _$BinanceStreamEnvelopeFromJson(json);

  final String stream;
  final Map<String, dynamic> data;

  Map<String, dynamic> toJson() => _$BinanceStreamEnvelopeToJson(this);
}

/// A single `<symbol>@ticker` payload. Only the fields PulseTicker uses are
/// modelled — Binance sends many more, ignored via `fieldRename`-less
/// pass-through (unknown keys are simply not deserialized).
@JsonSerializable()
class BinanceTickerPayload {
  BinanceTickerPayload({
    required this.symbol,
    required this.lastPrice,
    required this.priceChangePercent,
  });

  factory BinanceTickerPayload.fromJson(Map<String, dynamic> json) =>
      _$BinanceTickerPayloadFromJson(json);

  @JsonKey(name: 's')
  final String symbol;

  @JsonKey(name: 'c')
  final String lastPrice;

  @JsonKey(name: 'P')
  final String priceChangePercent;

  Map<String, dynamic> toJson() => _$BinanceTickerPayloadToJson(this);
}

/// A single `<symbol>@depth<n>@100ms` snapshot: partial book depth levels.
@JsonSerializable()
class BinanceDepthPayload {
  BinanceDepthPayload({required this.bids, required this.asks});

  factory BinanceDepthPayload.fromJson(Map<String, dynamic> json) =>
      _$BinanceDepthPayloadFromJson(json);

  @JsonKey(name: 'bids')
  final List<List<String>> bids;

  @JsonKey(name: 'asks')
  final List<List<String>> asks;

  Map<String, dynamic> toJson() => _$BinanceDepthPayloadToJson(this);
}
