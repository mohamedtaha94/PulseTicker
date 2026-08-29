import 'dart:async';
import 'dart:convert';

import 'package:web_socket_channel/web_socket_channel.dart';

/// Thin wrapper around a single WebSocket connection: decodes incoming
/// frames as JSON and exposes connect/close. One instance per socket URL —
/// the repository owns *when* to open/close/retry, this class only owns
/// *how* to talk to a socket.
abstract interface class BinanceWebSocketDataSource {
  Stream<Map<String, dynamic>> get messages;

  Future<void> connect(String url);

  Future<void> close();
}

class WebSocketChannelDataSource implements BinanceWebSocketDataSource {
  WebSocketChannel? _channel;
  StreamSubscription<dynamic>? _subscription;
  final StreamController<Map<String, dynamic>> _controller =
      StreamController<Map<String, dynamic>>.broadcast();

  @override
  Stream<Map<String, dynamic>> get messages => _controller.stream;

  @override
  Future<void> connect(String url) async {
    await close();
    final channel = WebSocketChannel.connect(Uri.parse(url));
    _channel = channel;
    await channel.ready;
    _subscription = channel.stream.listen(
      _handleFrame,
      onError: _controller.addError,
      onDone: () => _controller.addError(const SocketClosedException()),
    );
  }

  void _handleFrame(dynamic raw) {
    if (raw is! String) return;
    final decoded = jsonDecode(raw);
    if (decoded is Map<String, dynamic>) {
      _controller.add(decoded);
    }
  }

  @override
  Future<void> close() async {
    await _subscription?.cancel();
    _subscription = null;
    await _channel?.sink.close();
    _channel = null;
  }
}

/// Signals the remote end closed the socket (as opposed to a transport
/// error) so the repository's reconnect loop treats both the same way.
class SocketClosedException implements Exception {
  const SocketClosedException();
}
