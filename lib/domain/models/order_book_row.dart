import 'package:collection/collection.dart';
import 'package:meta/meta.dart';

/// Hand-written rather than freezed-generated — see the note on [Ticker]
/// for why classes with `List<T>` fields are written by hand in this
/// codebase.
@immutable
class OrderBookRow {
  const OrderBookRow({required this.price, required this.size});

  final double price;
  final double size;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is OrderBookRow &&
          runtimeType == other.runtimeType &&
          price == other.price &&
          size == other.size;

  @override
  int get hashCode => Object.hash(price, size);
}

const _rowListEquality = ListEquality<OrderBookRow>();

@immutable
class OrderBook {
  const OrderBook({required this.bids, required this.asks});

  static const empty = OrderBook(bids: [], asks: []);

  final List<OrderBookRow> bids;
  final List<OrderBookRow> asks;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is OrderBook &&
          runtimeType == other.runtimeType &&
          _rowListEquality.equals(bids, other.bids) &&
          _rowListEquality.equals(asks, other.asks);

  @override
  int get hashCode =>
      Object.hash(_rowListEquality.hash(bids), _rowListEquality.hash(asks));
}
