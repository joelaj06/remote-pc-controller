import 'dart:async';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../../../core/services/remote_connection_service.dart';
import '../../../core/services/secure_storage_service.dart';
import '../models/connection_state.dart';

part 'connection_provider.g.dart';

@Riverpod(keepAlive: true)
class ConnectionNotifier extends _$ConnectionNotifier {
  StreamSubscription? _statusSubscription;
  String? _currentHost;
  int? _currentPort;
  int _reconnectAttempts = 0;
  static const int _maxReconnectAttempts = 10;

  @override
  RemoteConnectionState build() {
    final service = ref.watch(remoteConnectionServiceProvider);
    
    // Listen to service connection state
    _statusSubscription?.cancel();
    _statusSubscription = service.connectionState.listen((isConnected) {
      if (!isConnected && state is! Disconnected && state is! Connecting) {
        _handleUnexpectedDisconnect();
      }
    });

    ref.onDispose(() {
      _statusSubscription?.cancel();
    });

    // Startup logic
    _tryAutoConnect();

    return const RemoteConnectionState.disconnected();
  }

  Future<void> _tryAutoConnect() async {
    final secureStorage = ref.read(secureStorageServiceProvider);
    final (host, port) = await secureStorage.getLastConnection();
    if (host != null && port != null) {
      await connect(host, port);
    }
  }

  Future<void> connect(String host, int port) async {
    _currentHost = host;
    _currentPort = port;
    _reconnectAttempts = 0;

    state = const RemoteConnectionState.connecting();
    
    try {
      final service = ref.read(remoteConnectionServiceProvider);
      await service.connect(host, port);
      
      final secureStorage = ref.read(secureStorageServiceProvider);
      await secureStorage.saveLastConnection(host, port);
      
      state = const RemoteConnectionState.connected();
    } catch (e) {
      state = RemoteConnectionState.error(e.toString());
    }
  }

  Future<void> disconnect() async {
    final service = ref.read(remoteConnectionServiceProvider);
    service.disconnect();
    state = const RemoteConnectionState.disconnected();
    _currentHost = null;
    _currentPort = null;
    
    final secureStorage = ref.read(secureStorageServiceProvider);
    await secureStorage.clearLastConnection();
  }

  void _handleUnexpectedDisconnect() {
    if (_reconnectAttempts < _maxReconnectAttempts) {
      _reconnect();
    } else {
      state = const RemoteConnectionState.disconnected();
    }
  }

  Future<void> _reconnect() async {
    if (_currentHost == null || _currentPort == null) return;

    _reconnectAttempts++;
    state = RemoteConnectionState.reconnecting(attempt: _reconnectAttempts);

    await Future.delayed(const Duration(seconds: 3));

    try {
      final service = ref.read(remoteConnectionServiceProvider);
      await service.connect(_currentHost!, _currentPort!);
      state = const RemoteConnectionState.connected();
      _reconnectAttempts = 0;
    } catch (e) {
      _handleUnexpectedDisconnect();
    }
  }
}
