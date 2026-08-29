# PulseTicker

A real-time cryptocurrency ticker for Flutter, streaming live prices straight from
Binance's public WebSocket feed — no backend, no API key, no signup. Built as a
portfolio piece to demonstrate clean layering, a real reconnect/backoff strategy,
and a Cubit-per-feature state architecture under a live, high-frequency data source.

## Demo

![live demo](screenshots/demo.gif)

Live ticker list, dark theme, streaming real Binance prices via `flutter run -d windows`.

## Screenshots

| Dark · EN (widget capture) | Light · EN (widget capture) | Dark · EN (live `flutter run -d windows`) |
|---|---|---|
| ![dark en](screenshots/ticker_list_dark_en.png) | ![light en](screenshots/ticker_list_light_en.png) | ![live windows](screenshots/windows_live_dark_en.png) |

`tool/screenshot_capture_test.dart` renders the real widget tree against seeded
sample data (no live socket needed) via a `RepaintBoundary.toImage()` capture and
saves the frames to `screenshots/`. It lives under `tool/`, not `test/`, and is
never picked up by a bare `flutter test` — run it explicitly:

```
flutter test tool/screenshot_capture_test.dart
```

**Known limitation:** `flutter test`'s host environment doesn't load real font
glyphs, so text in those two captures renders as placeholder blocks rather than
readable type — this is a layout/structure check, not a visual one. For a real
render, `flutter run -d windows` was used instead (`windows_live_dark_en.png`,
captured via a Win32 window screenshot) — fonts, spacing and the dark palette
render correctly there, confirming the actual app. That build's sandbox had no
outbound access to Binance's WebSocket, though, so the list is showing the seed
symbols with no price data yet (the loading state before the first tick) rather
than live numbers, and the light/AR/RTL variants weren't captured this way for
the same reason (no time budget for driving in-app theme/language toggles via
window automation). On a machine with real network access, `flutter run` +
tapping through Settings would produce all four full-data variants cleanly —
that's the recommended path for polished store-listing screenshots.

## Getting started

```
flutter pub get
dart run build_runner build --delete-conflicting-outputs   # freezed + json_serializable
flutter gen-l10n                                            # or just `flutter run`, it runs this automatically
flutter run
```

That's it — **no `.env` file, no API key, no backend to stand up.** Binance's
combined ticker stream (`wss://stream.binance.com:9443/stream`) and depth stream
are public and unauthenticated, and so is the FX-rate source behind the currency
picker: `https://open.er-api.com/v6/latest/USD` (see below) needs no key either.
That's a deliberate choice for this project: a portfolio piece should be
clone-and-run, not clone-and-configure. If a future data source needed a key, it
would be introduced via `.env` (`flutter_dotenv`) and an `.env.example` committed
alongside it — there's nothing to put in one today.

### Currency conversion

The Settings currency picker (USD/EUR/GBP/AED) does real conversion, not just
relabeling: `FxRateRepositoryImpl` fetches USD-based rates from
`open.er-api.com` — free, no API key, and it publishes AED (Frankfurter.app's
ECB-sourced dataset doesn't, which is why it wasn't used here). The upstream
data itself only updates about once a day, so the repository treats a cached
fetch as fresh for 24h before refetching, rather than polling; the fetched
rates are cached in Hive (`fx_rate_cache`, same plain-map pattern as the ticker
cache) so a stale rate — not a raw USD passthrough — is what's shown across a
network hiccup, and an *empty* cache with no network falls back to treating
every currency as 1:1 with USD rather than crashing or blocking the ticker
list. `FxRatesCubit` exposes the current rate map app-wide; every price display
(ticker rows, the coin-detail price and order book, and the Converter card)
goes through the shared `PriceText` widget, which combines it with
`CurrencyCubit`'s selected code via the pure `CurrencyMath.convertFromUsd`
helper — so a currency change re-renders every visible price immediately, and
the conversion math itself is unit-tested independently of any widget.

### Running the test suite

```
flutter analyze   # zero warnings
flutter test      # unit, bloc_test and widget tests
```

## Architecture

```
lib/
  core/            theme, DI wiring, constants, failures, pure utils (chart math,
                   price formatting, alert evaluation, reconnect backoff)
  domain/          repository interfaces + entities (Ticker, OrderBook, PriceAlert) —
                   no Flutter, no Binance, no Hive imports
  data/            Binance WebSocket data source, Hive/SharedPreferences data
                   sources, repository implementations
  presentation/    cubits (one folder per feature), screens, reusable widgets
  l10n/            ARB source strings + flutter gen-l10n output
```

**UI → repository → data source**, one direction only. Cubits depend on
`TickerRepository`/`AlertsRepository`/etc. — abstract interfaces declared in
`domain/repositories` — never on `TickerRepositoryImpl` or `web_socket_channel`
directly. `get_it` wires the concrete implementation once in
`core/di/injection.dart`. Swapping Binance for another exchange, or a WebSocket
for a fake in tests, means writing one new class against the same interface;
nothing above the repository layer changes. `test/presentation/cubit/*` exercises
every cubit against a `mocktail` fake of its repository instead of a real socket.

### Why Cubit, not Bloc

Every state transition here is a direct reaction to an external event (a socket
message, a connectivity change, a button press) with no need for the
event-sourcing/replay machinery Bloc's event classes buy you. A `TickerListCubit`
that maps `Stream<List<Ticker>>` onto four states is genuinely simpler to read as
`emit(...)` calls than as an `on<TickerReceived>` event handler that exists only to
call the same `emit`. Bloc earns its keep when you need to log/replay/test a
stream of *inputs*; PulseTicker's interesting behavior is entirely in its
*outputs* (backoff timing, threshold crossing, rebuild scoping), so Cubit is the
right amount of ceremony.

### Why interfaces at every layer boundary

Two concrete payoffs, not abstraction for its own sake:

1. **Testability without a socket.** Every cubit test in `test/presentation/cubit`
   mocks `TickerRepository`/`AlertsRepository` and drives it with a plain
   `StreamController` — no fake server, no `bloc_test` flakiness from real network
   timing.
2. **The data source is genuinely swappable.** `TickerRepositoryImpl` is the only
   class that knows Binance's stream URL shape or its JSON field names (`c`, `P`,
   `s`). Nothing in `domain/` or `presentation/` would need to change to point this
   app at a different exchange.

### Four explicit states per cubit

`TickerListCubit`, `CoinDetailCubit` and `AlertsCubit` each expose a sealed
`Loading | Data | Empty | Error` state (see `presentation/cubit/*/**_state.dart`) —
no `isLoading`/`hasError` booleans that can silently disagree with each other.
`ConnectionCubit` is the one deliberate exception: its entire state space already
*is* a clean three-value enum (`connected` / `reconnecting` / `offline`), so
wrapping it in a second state machine would be indirection with no payoff — see
the doc comment on `ConnectionCubit` for the full reasoning.

## Challenges & decisions

### Reconnection strategy

`TickerRepositoryImpl` owns one socket connection and retries with exponential
backoff on any close or error: 1s, 2s, 4s, 8s, 16s, capped at **30s**
(`ReconnectBackoff.delayForAttempt`, unit-tested in isolation in
`test/core/reconnect_backoff_test.dart`). The cap is deliberate — an outage that
lasts minutes shouldn't mean the app waits minutes between probes once Binance
recovers; 30s is a reasonable balance between "don't hammer the endpoint" and
"notice quickly." A manual retry (the offline banner's Retry button, or
`ConnectionCubit.retry()`) resets the attempt counter and reconnects immediately
rather than waiting out whatever backoff was in flight.

Socket-level status (`connected`/`reconnecting`, from `TickerRepository`) is kept
**separate** from device-level connectivity (`ConnectivityRepository`, backed by
`connectivity_plus`) and only combined in `ConnectionCubit`, which is also where
the "device offline always wins" rule lives — see its doc comment. This is the
"detect connectivity loss distinctly from socket disconnects" requirement: a
socket that hasn't yet noticed the network is gone shouldn't make the UI claim
it's still trying to reconnect over a connection that doesn't exist.

### Avoiding rebuild storms on high-frequency ticks

Binance can push a `@ticker` update for every symbol multiple times a second.
`TickerListScreen` splits into two layers to keep that from repainting the whole
list on every tick:

- An outer `BlocBuilder` with `buildWhen` that only fires when the **set of
  symbols** changes (`listEquals` over the display-symbol list) — i.e. on the
  loading→data transition, or empty/error, never on a price tick for an
  already-known coin.
- Each row is its own `BlocSelector<TickerListCubit, TickerListState, Ticker?>`
  keyed by symbol. Because `Ticker` has value equality (including its
  `priceHistory` list, via `package:collection`'s `ListEquality`), a tick for BTC
  only triggers a rebuild of the BTC row's selector — every other row's selector
  sees an unchanged `Ticker` and skips rebuilding entirely.

The coin-detail sparkline/chart repaints happen at the `CustomPainter` level
(`Sparkline`, `PriceAreaChart`), which is cheap even at tick frequency since
there's no widget-tree diffing involved, just a `Canvas` redraw.

### Offline / cache invalidation strategy

`HiveTickerCacheDataSource` writes the full ticker snapshot to a Hive box after
every successfully parsed tick (`TickerRepositoryImpl._handleTickerMessage`).
On cold start, `TickerRepositoryImpl`'s constructor seeds its in-memory map from
that cache *before* the socket has connected, and `TickerListCubit` emits that
cached snapshot as its first `Data` state immediately — so the list is never
blank on a cold start with no internet, it just shows the last prices it knew
with the offline banner up top.

There's no explicit invalidation/expiry: the cache is a *display* cache, not a
correctness-critical store, and a live socket update always overwrites it
wholesale (whole-snapshot writes, not per-field merges, so there's no risk of a
half-updated stale row). The tradeoff is that a very old cached price could be
shown, unlabeled as stale, for a few seconds on a cold start before the first
live tick arrives — acceptable here since the offline/reconnecting banner is
already telling the user the data might not be current.

## What's included vs. deliberately skipped

Built to the portfolio-relevant bar from the project's `CHECKLIST.md`:

- ✅ Clean layering, DI via `get_it`, sealed states, freezed/json_serializable
  models for the wire payloads (`data/models/binance_ticker_payload.dart`)
- ✅ Reconnect/backoff, offline detection, Hive caching
- ✅ Local price alerts with `flutter_local_notifications`
- ✅ Coin-detail currency converter — a two-way crypto↔fiat amount field pair
  (`_ConverterCard` in `presentation/screens/coin_detail_screen.dart`) driven
  by the coin's own live price, converted into the selected display currency;
  whichever field was edited last is authoritative, the other re-derives from
  it (pure math in `core/utils/currency_converter.dart`).
- ✅ Real currency conversion (not just relabeling) via `open.er-api.com`,
  cached in Hive and refreshed ~daily — see "Currency conversion" above
- ✅ Light/dark/system theming and EN/AR + RTL localization, both persisted
- ✅ `flutter analyze` at zero warnings under a stricter-than-default
  `analysis_options.yaml`; `bloc_test` for every cubit; widget tests for the
  ticker row, connection status chip, converter card and currency-change
  propagation; unit tests for every pure helper
- ✅ Generated app icon and splash screen (`flutter_launcher_icons` /
  `flutter_native_splash`, source art in `assets/icon/`)
- ⏭️ Client/payment-specific checklist items (in-app purchases, analytics SDKs,
  crash reporting vendor wiring, store-listing metadata) were out of scope for a
  portfolio piece and skipped intentionally, per the project brief.

## Design source

UI tokens (color, type scale, spacing, radii) and every screen layout were
extracted from the Claude Design handoff bundle in `design/` — see
`lib/core/theme/` for where each token landed in `ThemeData`.
