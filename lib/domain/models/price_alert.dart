import 'package:freezed_annotation/freezed_annotation.dart';

part 'price_alert.freezed.dart';

enum AlertDirection { above, below }

@freezed
abstract class PriceAlert with _$PriceAlert {
  const factory PriceAlert({
    required String id,
    required String coinSymbol,
    required AlertDirection direction,
    required double threshold,
    @Default(false) bool triggered,
  }) = _PriceAlert;
}
