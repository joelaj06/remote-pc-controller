import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class SoftKeyboard extends ConsumerWidget {
  const SoftKeyboard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: Colors.black45,
        borderRadius: BorderRadius.circular(12),
      ),
      child: const Text(
        'Visual Keyboard Feedback Area',
        style: TextStyle(color: Colors.white54),
      ),
    );
  }
}
