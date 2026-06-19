import 'package:freezed_annotation/freezed_annotation.dart';

part 'failures.freezed.dart';

@freezed
class RemoteControlFailure with _$RemoteControlFailure implements Exception {
  const factory RemoteControlFailure.connection([String? message]) = ConnectionFailure;
  const factory RemoteControlFailure.authentication([String? message]) = AuthenticationFailure;
  const factory RemoteControlFailure.discovery([String? message]) = DiscoveryFailure;
  const factory RemoteControlFailure.webSocket([String? message]) = WebSocketFailure;
  const factory RemoteControlFailure.timeout([String? message]) = TimeoutFailure;
}
