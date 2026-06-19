import 'dart:async';
import 'dart:math';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';
import 'package:periphs/core/utils/logger.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'reconnect_manager.g.dart';

@Riverpod(keepAlive: true)
class ReconnectManager extends _$ReconnectManager {
  Timer? _reconnectTimer;
  int _retryCount = 0;
  BluetoothDevice? _lastDevice;

  @override
  void build() {
    FlutterBluePlus.events.onConnectionStateChanged.listen((event) {
      if (event.connectionState == BluetoothConnectionState.disconnected) {
        _handleDisconnect(event.device);
      } else if (event.connectionState == BluetoothConnectionState.connected) {
        _retryCount = 0;
        _reconnectTimer?.cancel();
      }
    });
  }

  void _handleDisconnect(BluetoothDevice device) {
    _lastDevice = device;
    _scheduleReconnect();
  }

  void _scheduleReconnect() {
    if (_retryCount >= 5) {
      AppLogger.w('Reconnect failed after 5 attempts. Reconnect manually.');
      return;
    }

    final delay = Duration(seconds: pow(2, _retryCount).toInt());
    _retryCount++;

    _reconnectTimer?.cancel();
    _reconnectTimer = Timer(delay, () async {
      if (_lastDevice != null) {
        AppLogger.i('Attempting to reconnect (Attempt $_retryCount)...');
        try {
          await _lastDevice!.connect();
        } catch (e) {
          AppLogger.e('Reconnect attempt failed: $e');
        }
      }
    });
  }
}
