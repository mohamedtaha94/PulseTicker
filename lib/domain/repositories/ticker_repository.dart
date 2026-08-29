import '../models/connection_status.dart';
import '../models/order_book_row.dart';
import '../models/ticker.dart';

/// Owns the live-price socket connection lifecycle and exposes the data it
/// produces as streams. Concrete implementation talks to Binance; cubits
/// depend only on this abstraction so the source is swappable/mockable.
abstract interface class TickerRepository {
  /// Emits the full list of tracked tickers every time any of them updates.
  Stream<List<Ticker>> watchTickers();

  /// Emits socket-level connection status transitions.
  Stream<ConnectionStatus> watchConnectionStatus();

  /// Emits order book snapshots for whichever symbol is currently subscribed
  /// via [watchOrderBook].
  Stream<OrderBook> watchOrderBook(String displaySymbol);

  /// Starts the socket connection(s). Safe to call when already connected.
  Future<void> connect();

  /// Tears down the socket connection(s) without disposing the repository.
  Future<void> disconnect();

  /// User-triggered reconnect: resets backoff state and connects immediately.
  Future<void> reconnect();

  /// Called when the app is backgrounded — closes sockets to save battery
  /// without discarding the last-known prices.
  Future<void> pause();

  /// Called when the app returns to the foreground — resumes streaming.
  Future<void> resume();

  /// The most recently known tickers, if any (used to seed cold starts).
  List<Ticker> get lastKnownTickers;

  Future<void> dispose();
}
