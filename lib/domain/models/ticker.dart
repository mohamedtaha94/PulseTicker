import 'package:collection/collection.dart';
import 'package:meta/meta.dart';

const _listEquality = ListEquality<double>();

/// A single tracked coin's live state: current price, 24h change and a
/// rolling window of recent prices used to draw the sparkline/chart.
///
/// Hand-written rather than freezed-generated: freezed's codegen for a
/// class with a `List<T>` field wraps it behind a private field + getter
/// for deep equality, and that generated pattern currently fails to
/// compile under this project's Dart SDK (a `final`-modifier parser error
/// in the generated constructor) — see `price_alert.dart` for the same
/// model shape without a collection field, which freezed handles fine.
@immutable
class Ticker {
  const Ticker({
    required this.binanceSymbol,
    required this.displaySymbol,
    required this.name,
    required this.price,
    required this.changePercent,
    required this.priceHistory,
  });

  final String binanceSymbol;
  final String displaySymbol;
  final String name;
  final double price;
  final double changePercent;
  final List<double> priceHistory;

  bool get isUp => changePercent >= 0;

  Ticker copyWith({
    String? binanceSymbol,
    String? displaySymbol,
    String? name,
    double? price,
    double? changePercent,
    List<double>? priceHistory,
  }) {
    return Ticker(
      binanceSymbol: binanceSymbol ?? this.binanceSymbol,
      displaySymbol: displaySymbol ?? this.displaySymbol,
      name: name ?? this.name,
      price: price ?? this.price,
      changePercent: changePercent ?? this.changePercent,
      priceHistory: priceHistory ?? this.priceHistory,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Ticker &&
          runtimeType == other.runtimeType &&
          binanceSymbol == other.binanceSymbol &&
          displaySymbol == other.displaySymbol &&
          name == other.name &&
          price == other.price &&
          changePercent == other.changePercent &&
          _listEquality.equals(priceHistory, other.priceHistory);

  @override
  int get hashCode => Object.hash(
    binanceSymbol,
    displaySymbol,
    name,
    price,
    changePercent,
    _listEquality.hash(priceHistory),
  );

  @override
  String toString() =>
      'Ticker(displaySymbol: $displaySymbol, price: $price, changePercent: $changePercent)';
}
