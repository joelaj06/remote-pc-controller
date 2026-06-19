import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:periphs/core/utils/haptics.dart';
import 'package:periphs/features/trackpad/providers/trackpad_provider.dart';

class MouseButtons extends ConsumerWidget {
  const MouseButtons({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0),
      child: Row(
        children: [
          Expanded(
            child: _MouseButton(
              label: 'LEFT',
              onTap: () => ref.read(trackpadNotifierProvider.notifier).onClick(0x01),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: _MouseButton(
              label: 'RIGHT',
              onTap: () => ref.read(trackpadNotifierProvider.notifier).onClick(0x02),
            ),
          ),
        ],
      ),
    );
  }
}

class _MouseButton extends StatefulWidget {
  final String label;
  final VoidCallback onTap;

  const _MouseButton({required this.label, required this.onTap});

  @override
  State<_MouseButton> createState() => _MouseButtonState();
}

class _MouseButtonState extends State<_MouseButton> {
  bool _isPressed = false;
  Timer? _repeatTimer;

  void _startRepeat() {
    widget.onTap();
    _repeatTimer = Timer.periodic(const Duration(milliseconds: 33), (timer) {
      widget.onTap();
    });
  }

  void _stopRepeat() {
    _repeatTimer?.cancel();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) {
        setState(() => _isPressed = true);
        AppHaptics.lightImpact();
        _startRepeat();
      },
      onTapUp: (_) {
        setState(() => _isPressed = false);
        _stopRepeat();
      },
      onTapCancel: () {
        setState(() => _isPressed = false);
        _stopRepeat();
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 50),
        height: 80,
        decoration: BoxDecoration(
          color: _isPressed 
              ? Theme.of(context).colorScheme.primary 
              : Theme.of(context).colorScheme.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Center(
          child: Text(
            widget.label,
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: _isPressed ? Colors.white : null,
            ),
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _repeatTimer?.cancel();
    super.dispose();
  }
}
