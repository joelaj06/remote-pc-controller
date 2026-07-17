import 'package:flutter/services.dart';
import 'package:periphs/core/services/remote_command_service.dart';
import 'package:periphs/features/keyboard/models/keyboard_keys.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'keyboard_provider.g.dart';

class KeyboardState {
  final int modifiers;
  final List<String> pendingKeys;

  KeyboardState({this.modifiers = 0, this.pendingKeys = const []});

  KeyboardState copyWith({int? modifiers, List<String>? pendingKeys}) {
    return KeyboardState(
      modifiers: modifiers ?? this.modifiers,
      pendingKeys: pendingKeys ?? this.pendingKeys,
    );
  }
}

@riverpod
class KeyboardNotifier extends _$KeyboardNotifier {
  @override
  KeyboardState build() => KeyboardState();

  static const Map<RemoteKeyboardKey, int> _modifierMasks = {
    RemoteKeyboardKey.ctrl: 0x01,
    RemoteKeyboardKey.shift: 0x02,
    RemoteKeyboardKey.alt: 0x04,
    RemoteKeyboardKey.win: 0x08,
  };

  void toggleModifier(RemoteKeyboardKey key) {
    final mask = _modifierMasks[key];
    if (mask != null) {
      final dynamic current = state;
      final int currentModifiers = current is KeyboardState ? current.modifiers : 0;
      final newModifiers = currentModifiers ^ mask;
      
      if (current is KeyboardState) {
        state = current.copyWith(modifiers: newModifiers) as dynamic;
      }

      final isNowActive = (newModifiers & mask) != 0;
      if (isNowActive) {
        ref.read(remoteCommandProvider).keyDown(key);
      } else {
        ref.read(remoteCommandProvider).keyUp(key);
      }
    }
  }

  bool isModifierActive(RemoteKeyboardKey key) {
    final mask = _modifierMasks[key];
    final dynamic current = state;
    if (current is KeyboardState) {
      return (current.modifiers & mask!) != 0;
    }
    return false;
  }

  void typeText(String text) {
    final dynamic current = state;
    if (current is KeyboardState && current.modifiers != 0) {
      state = current.copyWith(
        pendingKeys: [...current.pendingKeys, text],
      ) as dynamic;
    } else {
      ref.read(remoteCommandProvider).typeText(text);
    }
  }

  void pressKey(RemoteKeyboardKey key) {
    final dynamic current = state;
    if (current is KeyboardState) {
      if (current.modifiers != 0) {
        state = current.copyWith(
          pendingKeys: [...current.pendingKeys, key.value],
        ) as dynamic;
      } else {
        ref.read(remoteCommandProvider).pressKey(key, modifiers: 0);
      }
    }
  }

  void submitShortcut() {
    final dynamic current = state;
    if (current is KeyboardState && current.modifiers != 0) {
      final List<String> keys = [];
      
      // Add modifiers
      _modifierMasks.forEach((key, mask) {
        if ((current.modifiers & mask) != 0) {
          keys.add(key.value.toUpperCase());
        }
      });
      
      // Add pending keys
      keys.addAll(current.pendingKeys.map((key) => key.toUpperCase()));
      
      if (keys.isNotEmpty) {
        ref.read(remoteCommandProvider).typeShortcut(keys);
      }
      
      // Clear all
      clearShortcut();
    }
  }

  void clearShortcut() {
    final dynamic current = state;
    if (current is KeyboardState) {
      // Release all modifiers that are active
      _modifierMasks.forEach((key, mask) {
        if ((current.modifiers & mask) != 0) {
          ref.read(remoteCommandProvider).keyUp(key);
        }
      });
      
      state = KeyboardState() as dynamic;
    }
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
      print(key?.value);
      if (key != null) {
        pressKey(key);
      } else if (event.character != null) {
        typeText(event.character!);
      }
    }
  }
}
