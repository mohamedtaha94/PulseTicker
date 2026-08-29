/// Socket-level connection state, distinct from device connectivity
/// (see ConnectivityRepository) — a device can be online while the socket
/// is still reconnecting, or the socket can be "connected" briefly before
/// the OS reports the network as gone.
enum ConnectionStatus { connected, reconnecting, offline }
