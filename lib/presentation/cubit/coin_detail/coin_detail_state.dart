import '../../../domain/models/order_book_row.dart';
import '../../../domain/models/ticker.dart';

sealed class CoinDetailState {
  const CoinDetailState();
}

class CoinDetailLoading extends CoinDetailState {
  const CoinDetailLoading();
}

class CoinDetailData extends CoinDetailState {
  const CoinDetailData({required this.ticker, required this.orderBook});

  final Ticker ticker;
  final OrderBook orderBook;
}

/// The coin isn't in the tracked list (or hasn't produced a price yet).
class CoinDetailEmpty extends CoinDetailState {
  const CoinDetailEmpty();
}

class CoinDetailError extends CoinDetailState {
  const CoinDetailError(this.message);

  final String message;
}
