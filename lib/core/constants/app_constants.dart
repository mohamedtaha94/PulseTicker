/// Static configuration for the app. Centralised here so no magic numbers
/// or hardcoded strings leak into cubits/widgets.
class AppConstants {
  const AppConstants._();

  static const String binanceWsBase = 'wss://stream.binance.com:9443';

  /// The coins tracked by the ticker list, matching the design's seed data.
  static const List<TrackedSymbol> trackedSymbols = [
    TrackedSymbol(
      binanceSymbol: 'btcusdt',
      displaySymbol: 'BTC',
      name: 'Bitcoin',
    ),
    TrackedSymbol(
      binanceSymbol: 'ethusdt',
      displaySymbol: 'ETH',
      name: 'Ethereum',
    ),
    TrackedSymbol(
      binanceSymbol: 'solusdt',
      displaySymbol: 'SOL',
      name: 'Solana',
    ),
    TrackedSymbol(binanceSymbol: 'bnbusdt', displaySymbol: 'BNB', name: 'BNB'),
    TrackedSymbol(binanceSymbol: 'xrpusdt', displaySymbol: 'XRP', name: 'XRP'),
    TrackedSymbol(
      binanceSymbol: 'adausdt',
      displaySymbol: 'ADA',
      name: 'Cardano',
    ),
    TrackedSymbol(
      binanceSymbol: 'dogeusdt',
      displaySymbol: 'DOGE',
      name: 'Dogecoin',
    ),
    TrackedSymbol(
      binanceSymbol: 'avaxusdt',
      displaySymbol: 'AVAX',
      name: 'Avalanche',
    ),
  ];

  /// How many price ticks are kept per coin for the sparkline/chart.
  static const int priceHistoryWindow = 40;

  /// Depth levels requested per side of the order book stream.
  static const int orderBookDepth = 10;

  /// Reconnect backoff: base delay doubled per attempt, capped at 30s so a
  /// long outage still retries often enough to recover quickly once the
  /// feed comes back, without hammering Binance.
  static const Duration reconnectBaseDelay = Duration(seconds: 1);
  static const Duration reconnectMaxDelay = Duration(seconds: 30);
  static const int reconnectMaxAttemptsForBackoff = 6;

  static const List<String> supportedCurrencies = ['USD', 'EUR', 'GBP', 'AED'];
}

class TrackedSymbol {
  const TrackedSymbol({
    required this.binanceSymbol,
    required this.displaySymbol,
    required this.name,
  });

  final String binanceSymbol;
  final String displaySymbol;
  final String name;
}
