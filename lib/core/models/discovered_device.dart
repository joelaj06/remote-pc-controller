import 'package:freezed_annotation/freezed_annotation.dart';

part 'discovered_device.freezed.dart';
part 'discovered_device.g.dart';

@freezed
class DiscoveredDevice with _$DiscoveredDevice {
  const factory DiscoveredDevice({
    required String name,
    required String host,
    required int port,
  }) = _DiscoveredDevice;

  factory DiscoveredDevice.fromJson(Map<String, dynamic> json) =>
      _$DiscoveredDeviceFromJson(json);
}
