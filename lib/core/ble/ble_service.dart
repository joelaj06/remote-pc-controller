import 'dart:async';
import 'dart:io';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';
import 'package:periphs/core/ble/ble_constants.dart';
import 'package:periphs/core/ble/packet_builder.dart';
import 'package:periphs/core/models/input_event.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:periphs/core/utils/logger.dart';
import 'package:permission_handler/permission_handler.dart';

part 'ble_service.g.dart';

@Riverpod(keepAlive: true)
class BleService extends _$BleService {
  BluetoothDevice? _connectedDevice;
  BluetoothCharacteristic? _mouseChar;
  BluetoothCharacteristic? _keyboardChar;
  BluetoothCharacteristic? _mediaChar;
  BluetoothCharacteristic? _configChar;

  @override
  Stream<BluetoothConnectionState> build() {
    return FlutterBluePlus.events.onConnectionStateChanged
        .map((event) => event.connectionState);
  }

  Future<void> requestPermissions() async {
    if (Platform.isAndroid) {
      await [
        Permission.bluetoothScan,
        Permission.bluetoothConnect,
        Permission.location,
      ].request();
    }
  }

  Stream<List<ScanResult>> scan() async* {
    await requestPermissions();
    await FlutterBluePlus.startScan(timeout: const Duration(seconds: 15));
    yield* FlutterBluePlus.scanResults;
  }

  Future<void> connect(BluetoothDevice device) async {
    try {
      await device.connect();
      _connectedDevice = device;
      
      List<BluetoothService> services = await device.discoverServices();
      for (var service in services) {
        if (service.uuid.toString() == BleConstants.serviceUuid) {
          for (var char in service.characteristics) {
            if (char.uuid.toString() == BleConstants.mouseCharUuid) _mouseChar = char;
            if (char.uuid.toString() == BleConstants.keyboardCharUuid) _keyboardChar = char;
            if (char.uuid.toString() == BleConstants.mediaCharUuid) _mediaChar = char;
            if (char.uuid.toString() == BleConstants.configCharUuid) _configChar = char;
          }
        }
      }
    } catch (e) {
      AppLogger.e('Connection failed: $e');
      rethrow;
    }
  }

  Future<void> disconnect() async {
    await _connectedDevice?.disconnect();
    _connectedDevice = null;
    _mouseChar = null;
    _keyboardChar = null;
    _mediaChar = null;
    _configChar = null;
  }

  Future<void> writeEvent(InputEvent event) async {
    if (_connectedDevice == null) return;

    try {
      await event.when(
        mouse: (dx, dy, buttons, scroll) async {
          if (_mouseChar != null) {
            final packet = PacketBuilder.buildMousePacket(dx, dy, buttons, scroll);
            await _mouseChar!.write(packet, withoutResponse: true);
          }
        },
        keyboard: (keycode, modifiers) async {
          if (_keyboardChar != null) {
            final packet = PacketBuilder.buildKeyPacket(keycode, modifiers);
            await _keyboardChar!.write(packet, withoutResponse: true); // HID keys should be fast too
          }
        },
        media: (command) async {
          if (_mediaChar != null) {
            final packet = PacketBuilder.buildMediaPacket(command);
            await _mediaChar!.write(packet, withoutResponse: false);
          }
        },
        config: (sensitivity) async {
          if (_configChar != null) {
            final packet = PacketBuilder.buildConfigPacket(sensitivity);
            await _configChar!.write(packet, withoutResponse: false);
          }
        },
      );
    } catch (e) {
      AppLogger.e('Write failed: $e');
    }
  }
}
