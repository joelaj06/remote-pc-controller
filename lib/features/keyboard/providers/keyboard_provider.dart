import 'package:flutter/services.dart';
import 'package:periphs/core/services/remote_command_service.dart';
import 'package:periphs/features/keyboard/models/keyboard_keys.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'keyboard_provider.g.dart';

@riverpod
class KeyboardNotifier extends _$KeyboardNotifier {
  int _modifiers = 0;

  @override
  void build() {}

  void toggleModifier(int mask) {
    _modifiers ^= mask;
    ref.notifyListeners();
  }

  bool isModifierActive(int mask) => (_modifiers & mask) != 0;

  void typeText(String text) {
    ref.read(remoteCommandProvider).typeText(text);
  }

  void pressKey(RemoteKeyboardKey key) {
    ref.read(remoteCommandProvider).pressKey(key);
  }

  static final Map<LogicalKeyboardKey, RemoteKeyboardKey> _keyMap = {
    LogicalKeyboardKey.enter: RemoteKeyboardKey.enter,
    LogicalKeyboardKey.escape: RemoteKeyboardKey.esc,
    LogicalKeyboardKey.tab: RemoteKeyboardKey.tab,
    LogicalKeyboardKey.space: RemoteKeyboardKey.space,
    LogicalKeyboardKey.backspace: RemoteKeyboardKey.backspace,
    LogicalKeyboardKey.arrowUp: RemoteKeyboardKey.up,
    LogicalKeyboardKey.arrowDown: RemoteKeyboardKey.down,
    LogicalKeyboardKey.arrowLeft: RemoteKeyboardKey.left,
    LogicalKeyboardKey.arrowRight: RemoteKeyboardKey.right,
    LogicalKeyboardKey.controlLeft: RemoteKeyboardKey.ctrl,
    LogicalKeyboardKey.controlRight: RemoteKeyboardKey.ctrl,
    LogicalKeyboardKey.shiftLeft: RemoteKeyboardKey.shift,
    LogicalKeyboardKey.shiftRight: RemoteKeyboardKey.shift,
    LogicalKeyboardKey.altLeft: RemoteKeyboardKey.alt,
    LogicalKeyboardKey.altRight: RemoteKeyboardKey.alt,
    LogicalKeyboardKey.metaLeft: RemoteKeyboardKey.win,
    LogicalKeyboardKey.metaRight: RemoteKeyboardKey.win,
    LogicalKeyboardKey.f1: RemoteKeyboardKey.f1,
    LogicalKeyboardKey.f2: RemoteKeyboardKey.f2,
    LogicalKeyboardKey.f3: RemoteKeyboardKey.f3,
    LogicalKeyboardKey.f4: RemoteKeyboardKey.f4,
    LogicalKeyboardKey.f5: RemoteKeyboardKey.f5,
    LogicalKeyboardKey.f6: RemoteKeyboardKey.f6,
    LogicalKeyboardKey.f7: RemoteKeyboardKey.f7,
    LogicalKeyboardKey.f8: RemoteKeyboardKey.f8,
    LogicalKeyboardKey.f9: RemoteKeyboardKey.f9,
    LogicalKeyboardKey.f10: RemoteKeyboardKey.f10,
    LogicalKeyboardKey.f11: RemoteKeyboardKey.f11,
    LogicalKeyboardKey.f12: RemoteKeyboardKey.f12,
  };

  void handleHardwareKey(KeyEvent event) {
    if (event is KeyDownEvent) {
      final key = _keyMap[event.logicalKey];
      if (key != null) {
        pressKey(key);
      } else if (event.character != null) {
        typeText(event.character!);
      }
    }
  }
}
