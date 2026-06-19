import 'dart:async';
import 'dart:convert';
import 'package:flutter/cupertino.dart';
import 'package:web_socket_channel/web_socket_channel.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'remote_connection_service.g.dart';

@Riverpod(keepAlive: true)
RemoteConnectionService remoteConnectionService(RemoteConnectionServiceRef ref) {
  return RemoteConnectionService();
}

class RemoteConnectionService {
  WebSocketChannel? _channel;
  final StreamController<Map<String, dynamic>> _messageController =
      StreamController<Map<String, dynamic>>.broadcast();
  final StreamController<bool> _connectionStateController =
      StreamController<bool>.broadcast();

  bool _isConnected = false;

  Stream<Map<String, dynamic>> get messages => _messageController.stream;
  Stream<bool> get connectionState => _connectionStateController.stream;
  bool get isConnected => _isConnected;

  Future<void> connect(String host, int port) async {
    final url = Uri.parse('ws://192.168.100.35:$port');
    debugPrint("===============================$url============================");
    try {
      _channel = WebSocketChannel.connect(url);
     // await _channel?.ready;
      _isConnected = true;
      _connectionStateController.add(true);

      _channel!.stream.listen(
        (message) {
          final decoded = jsonDecode(message as String) as Map<String, dynamic>;
          _messageController.add(decoded);
        },
        onDone: () {
          _handleDisconnect();
        },
        onError: (error) {
          _handleDisconnect();
        },
      );
    }
    on WebSocketChannelException catch (e) {
       rethrow;
    }  catch (e) {
      _handleDisconnect();
      rethrow;
    }
  }

  void _handleDisconnect() {
    _isConnected = false;
    _connectionStateController.add(false);
    _channel = null;
  }

  void disconnect() {
    _channel?.sink.close();
    _handleDisconnect();
  }

  void send(Map<String, dynamic> data) {
    if (_isConnected && _channel != null) {
      _channel!.sink.add(jsonEncode(data));
    }
  }

  void dispose() {
    _messageController.close();
    _connectionStateController.close();
    disconnect();
  }
}
