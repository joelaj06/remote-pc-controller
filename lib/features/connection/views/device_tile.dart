import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:periphs/core/models/discovered_device.dart';
import 'package:periphs/features/connection/providers/connection_provider.dart';

class DeviceTile extends ConsumerWidget {
  final DiscoveredDevice device;

  const DeviceTile({super.key, required this.device});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return ListTile(
      leading: const Icon(Icons.computer),
      title: Text(device.name),
      subtitle: Text(device.host),
      trailing: const Icon(Icons.chevron_right),
      onTap: () async {
        await ref.read(connectionNotifierProvider.notifier).connect(device.host, device.port);
      },
    );
  }
}
