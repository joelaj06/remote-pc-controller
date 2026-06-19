import 'package:freezed_annotation/freezed_annotation.dart';

part 'connection_state.freezed.dart';

@freezed
class RemoteConnectionState with _$RemoteConnectionState {
  const factory RemoteConnectionState.disconnected() = Disconnected;
  const factory RemoteConnectionState.connecting() = Connecting;
  const factory RemoteConnectionState.connected() = Connected;
  const factory RemoteConnectionState.reconnecting({required int attempt}) = Reconnecting;
  const factory RemoteConnectionState.error(String message) = ConnectionError;
}
