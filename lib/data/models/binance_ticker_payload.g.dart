// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'binance_ticker_payload.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

BinanceStreamEnvelope _$BinanceStreamEnvelopeFromJson(
  Map<String, dynamic> json,
) => BinanceStreamEnvelope(
  stream: json['stream'] as String,
  data: json['data'] as Map<String, dynamic>,
);

Map<String, dynamic> _$BinanceStreamEnvelopeToJson(
  BinanceStreamEnvelope instance,
) => <String, dynamic>{'stream': instance.stream, 'data': instance.data};

BinanceTickerPayload _$BinanceTickerPayloadFromJson(
  Map<String, dynamic> json,
) => BinanceTickerPayload(
  symbol: json['s'] as String,
  lastPrice: json['c'] as String,
  priceChangePercent: json['P'] as String,
);

Map<String, dynamic> _$BinanceTickerPayloadToJson(
  BinanceTickerPayload instance,
) => <String, dynamic>{
  's': instance.symbol,
  'c': instance.lastPrice,
  'P': instance.priceChangePercent,
};

BinanceDepthPayload _$BinanceDepthPayloadFromJson(Map<String, dynamic> json) =>
    BinanceDepthPayload(
      bids: (json['bids'] as List<dynamic>)
          .map((e) => (e as List<dynamic>).map((e) => e as String).toList())
          .toList(),
      asks: (json['asks'] as List<dynamic>)
          .map((e) => (e as List<dynamic>).map((e) => e as String).toList())
          .toList(),
    );

Map<String, dynamic> _$BinanceDepthPayloadToJson(
  BinanceDepthPayload instance,
) => <String, dynamic>{'bids': instance.bids, 'asks': instance.asks};
