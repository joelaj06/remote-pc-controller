import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:periphs/features/connection/providers/auth_provider.dart';
import 'package:periphs/features/connection/providers/connection_provider.dart';
import 'package:periphs/features/settings/providers/settings_provider.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider);
    final settingsNotifier = ref.read(settingsProvider.notifier);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings'),
      ),
      body: ListView(
        children: [
          const _SectionHeader(title: 'General'),
          SwitchListTile(
            title: const Text('Haptic Feedback'),
            subtitle: const Text('Vibrate on clicks and taps'),
            value: settings.hapticsEnabled,
            onChanged: (value) => settingsNotifier.toggleHaptics(value),
          ),
          const Divider(),
          const _SectionHeader(title: 'Connection'),
          ListTile(
            title: const Text('Disconnect Device'),
            subtitle: const Text('Close remote control connection'),
            trailing: const Icon(Icons.exit_to_app, color: Colors.red),
            onTap: () async {
              // 1. Clear stored token FIRST to force re-pairing on next connection
              await ref.read(authProvider.notifier).unpair();
              // 2. Then clear connection state and saved host/port
              await ref.read(connectionNotifierProvider.notifier).disconnect();
            },
          ),
          const Divider(),
          const _SectionHeader(title: 'About'),
          const ListTile(
            title: Text('Version'),
            trailing: Text('1.0.0'),
          ),
          const ListTile(
            title: Text('Developer'),
            trailing: Text('RemoteDesk Team'),
          ),
        ],
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;
  const _SectionHeader({required this.title});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      child: Text(
        title.toUpperCase(),
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.bold,
          color: Theme.of(context).colorScheme.primary,
          letterSpacing: 1.1,
        ),
      ),
    );
  }
}
