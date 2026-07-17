import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:periphs/features/keyboard/models/keyboard_keys.dart';
import 'package:periphs/features/keyboard/providers/keyboard_provider.dart';

class ModifierKeys extends ConsumerWidget {
  const ModifierKeys({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.watch(keyboardNotifierProvider);
    final notifier = ref.read(keyboardNotifierProvider.notifier);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          _ModifierButton(
            label: 'Shift',
            isActive: notifier.isModifierActive(RemoteKeyboardKey.shift),
            onToggle: () => notifier.toggleModifier(RemoteKeyboardKey.shift),
          ),
          _ModifierButton(
            label: 'Ctrl',
            isActive: notifier.isModifierActive(RemoteKeyboardKey.ctrl),
            onToggle: () => notifier.toggleModifier(RemoteKeyboardKey.ctrl),
          ),
          _ModifierButton(
            label: 'Alt',
            isActive: notifier.isModifierActive(RemoteKeyboardKey.alt),
            onToggle: () => notifier.toggleModifier(RemoteKeyboardKey.alt),
          ),
          _ModifierButton(
            label: 'Win',
            isActive: notifier.isModifierActive(RemoteKeyboardKey.win),
            onToggle: () => notifier.toggleModifier(RemoteKeyboardKey.win),
          ),
          _ModifierButton(
            label: 'Enter',
            isActive: false,
            onToggle: () => notifier.pressKey(RemoteKeyboardKey.enter),
          ),
        ],
      ),
    );
  }
}

class _ModifierButton extends StatelessWidget {
  final String label;
  final bool isActive;
  final VoidCallback onToggle;

  const _ModifierButton({
    required this.label,
    required this.isActive,
    required this.onToggle,
  });

  @override
  Widget build(BuildContext context) {
    return ElevatedButton(
      style: ElevatedButton.styleFrom(
        backgroundColor: isActive ? Theme.of(context).colorScheme.primary : null,
        foregroundColor: isActive ? Colors.white : null,
      ),
      onPressed: onToggle,
      child: Text(label),
    );
  }
}
