import '../../../domain/models/ticker.dart';

sealed class TickerListState {
  const TickerListState();
}

class TickerListLoading extends TickerListState {
  const TickerListLoading();
}

class TickerListData extends TickerListState {
  const TickerListData(this.tickers);

  final List<Ticker> tickers;
}

class TickerListEmpty extends TickerListState {
  const TickerListEmpty();
}

class TickerListError extends TickerListState {
  const TickerListError(this.message);

  final String message;
}
