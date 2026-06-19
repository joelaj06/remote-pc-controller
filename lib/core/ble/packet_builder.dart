import 'dart:typed_data';
import 'package:periphs/core/ble/ble_constants.dart';

/// Helper class to build 8-byte binary packets for BLE communication.
class PacketBuilder {
  /// Builds a mouse packet (8 bytes).
  /// Byte 0: type (0x01)
  /// Byte 1: buttons mask
  /// Bytes 2-3: dx (int16, little-endian)
  /// Bytes 4-5: dy (int16, little-endian)
  /// Byte 6: 0x00
  /// Byte 7: scroll (int8)
  static Uint8List buildMousePacket(int dx, int dy, int buttons, int scroll) {
    final buffer = ByteData(8);
    buffer.setUint8(0, BleConstants.eventTypeMouse);
    buffer.setUint8(1, buttons);
    buffer.setInt16(2, dx, Endian.little);
    buffer.setInt16(4, dy, Endian.little);
    buffer.setUint8(6, 0);
    buffer.setInt8(7, scroll);
    return buffer.buffer.asUint8List();
  }

  /// Builds a keyboard packet (8 bytes).
  /// Byte 0: type (0x02)
  /// Byte 1: modifiers mask
  /// Bytes 2-5: 0x00
  /// Byte 6: keycode
  /// Byte 7: 0x00
  static Uint8List buildKeyPacket(int keycode, int modifiers) {
    final buffer = ByteData(8);
    buffer.setUint8(0, BleConstants.eventTypeKeyboard);
    buffer.setUint8(1, modifiers);
    buffer.setUint32(2, 0);
    buffer.setUint8(6, keycode);
    buffer.setUint8(7, 0);
    return buffer.buffer.asUint8List();
  }

  /// Builds a media packet (8 bytes).
  static Uint8List buildMediaPacket(int command) {
    final buffer = ByteData(8);
    buffer.setUint8(0, BleConstants.eventTypeMedia);
    buffer.setUint8(1, 0);
    buffer.setUint32(2, 0);
    buffer.setUint8(6, command);
    buffer.setUint8(7, 0);
    return buffer.buffer.asUint8List();
  }

  /// Builds a config packet (8 bytes).
  static Uint8List buildConfigPacket(int sensitivity) {
    final buffer = ByteData(8);
    buffer.setUint8(0, BleConstants.eventTypeConfig);
    buffer.setUint8(1, sensitivity);
    buffer.setUint32(2, 0);
    buffer.setUint8(6, 0);
    buffer.setUint8(7, 0);
    return buffer.buffer.asUint8List();
  }
}
