import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:periphs/features/settings/providers/settings_provider.dart';

class SensitivitySlider extends ConsumerWidget {
  const SensitivitySlider({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider);

    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Sensitivity', style: TextStyle(fontWeight: FontWeight.bold)),
              Text('${settings.sensitivity}%'),
            ],
          ),
          Slider(
            value: settings.sensitivity.toDouble(),
            min: 1,
            max: 100,
            onChanged: (value) {
              ref.read(settingsProvider.notifier).updateSensitivity(value.toInt());
            },
          ),
        ],
      ),
    );
  }
}
