/// Constants for BLE communication.
class BleConstants {
  static const String serviceUuid = "12345678-1234-1234-1234-123456789abc";
  static const String mouseCharUuid = "12345678-1234-1234-1234-123456789ab1";
  static const String keyboardCharUuid = "12345678-1234-1234-1234-123456789ab2";
  static const String mediaCharUuid = "12345678-1234-1234-1234-123456789ab3";
  static const String configCharUuid = "12345678-1234-1234-1234-123456789ab4";

  static const int eventTypeMouse = 0x01;
  static const int eventTypeKeyboard = 0x02;
  static const int eventTypeMedia = 0x03;
  static const int eventTypeConfig = 0x04;
}
