import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:periphs/features/connection/widgets/connection_status_bar.dart';
import 'package:periphs/features/media/providers/media_provider.dart';

class MediaScreen extends ConsumerWidget {
  const MediaScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final mediaNotifier = ref.read(mediaNotifierProvider.notifier);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Media Control'),
        bottom: const ConnectionStatusBar(),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            const Spacer(),
            _buildMediaButtons(mediaNotifier),
            const Spacer(),
            _VolumeControl(notifier: mediaNotifier),
            const SizedBox(height: 32),
            _buildQuickActions(mediaNotifier),
            const Spacer(),
          ],
        ),
      ),
    );
  }

  Widget _buildMediaButtons(MediaNotifier notifier) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        IconButton(
          iconSize: 48,
          icon: const Icon(Icons.skip_previous),
          onPressed: () => notifier.previous(),
        ),
        IconButton(
          iconSize: 64,
          icon: const Icon(Icons.play_circle_filled),
          onPressed: () => notifier.playPause(),
        ),
        IconButton(
          iconSize: 48,
          icon: const Icon(Icons.skip_next),
          onPressed: () => notifier.next(),
        ),
      ],
    );
  }

  Widget _buildQuickActions(MediaNotifier notifier) {
    return Wrap(
      spacing: 16,
      runSpacing: 16,
      alignment: WrapAlignment.center,
      children: [
        _QuickAction(
          icon: Icons.lock,
          label: 'Lock PC',
          onTap: () => notifier.lockPc(),
        ),
        _QuickAction(
          icon: Icons.volume_off,
          label: 'Mute',
          onTap: () => notifier.mute(),
        ),
      ],
    );
  }
}

class _VolumeControl extends StatelessWidget {
  final MediaNotifier notifier;
  const _VolumeControl({required this.notifier});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        IconButton(
          icon: const Icon(Icons.volume_down, size: 32),
          onPressed: () => notifier.volumeDown(),
        ),
        const SizedBox(width: 32),
        IconButton(
          icon: const Icon(Icons.volume_up, size: 32),
          onPressed: () => notifier.volumeUp(),
        ),
      ],
    );
  }
}

class _QuickAction extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _QuickAction({required this.icon, required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        width: 100,
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(
          border: Border.all(color: Colors.white10),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          children: [
            Icon(icon),
            const SizedBox(height: 8),
            Text(label, style: const TextStyle(fontSize: 12)),
          ],
        ),
      ),
    );
  }
}
