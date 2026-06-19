import 'package:periphs/core/services/remote_command_service.dart';
import 'package:periphs/features/settings/providers/settings_provider.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'trackpad_provider.g.dart';

@riverpod
class TrackpadNotifier extends _$TrackpadNotifier {
  int _lastWriteTime = 0;
  static const int _throttleMs = 16; // ~60Hz

  @override
  void build() {}

  void onMove(double dx, double dy) {
    final now = DateTime.now().millisecondsSinceEpoch;
    if (now - _lastWriteTime < _throttleMs) return;
    _lastWriteTime = now;

    final sensitivity = (ref.read(settingsProvider).sensitivity / 50.0) * 2.0;
    
    ref.read(remoteCommandProvider).mouseMove(
      dx * sensitivity,
      dy * sensitivity,
    );
  }

  void onClick(int buttonMask) {
    final remote = ref.read(remoteCommandProvider);
    if (buttonMask == 0x01) {
      remote.leftClick();
    } else if (buttonMask == 0x02) {
      remote.rightClick();
    }
  }

  void onScroll(int delta) {
    ref.read(remoteCommandProvider).scroll(delta.toDouble());
  }

  void onDragStart() {
    ref.read(remoteCommandProvider).mouseDown();
  }

  void onDragEnd() {
    ref.read(remoteCommandProvider).mouseUp();
  }
}
