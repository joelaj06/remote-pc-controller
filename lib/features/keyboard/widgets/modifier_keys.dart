import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:periphs/features/keyboard/providers/keyboard_provider.dart';

class ModifierKeys extends ConsumerWidget {
  const ModifierKeys({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notifier = ref.watch(keyboardNotifierProvider.notifier);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          _ModifierButton(
            label: 'Shift',
            isActive: notifier.isModifierActive(0x02),
            onToggle: () => notifier.toggleModifier(0x02),
          ),
          _ModifierButton(
            label: 'Ctrl',
            isActive: notifier.isModifierActive(0x01),
            onToggle: () => notifier.toggleModifier(0x01),
          ),
          _ModifierButton(
            label: 'Alt',
            isActive: notifier.isModifierActive(0x04),
            onToggle: () => notifier.toggleModifier(0x04),
          ),
          _ModifierButton(
            label: 'Win',
            isActive: notifier.isModifierActive(0x08),
            onToggle: () => notifier.toggleModifier(0x08),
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
