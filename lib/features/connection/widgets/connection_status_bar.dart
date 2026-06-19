import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:periphs/features/connection/models/connection_state.dart';
import 'package:periphs/features/connection/providers/connection_provider.dart';

class ConnectionStatusBar extends ConsumerWidget implements PreferredSizeWidget {
  const ConnectionStatusBar({super.key});

  @override
  Size get preferredSize => const Size.fromHeight(32);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final connectionState = ref.watch(connectionNotifierProvider);

    return _buildBar(connectionState);
  }

  Widget _buildBar(RemoteConnectionState state) {
    final (color, text) = state.when(
      disconnected: () => (Colors.red, 'DISCONNECTED'),
      connecting: () => (Colors.orange, 'CONNECTING...'),
      connected: () => (Colors.green, 'CONNECTED'),
      reconnecting: (attempt) => (Colors.orange, 'RECONNECTING (ATTEMPT $attempt)...'),
      error: (message) => (Colors.red, 'ERROR: ${message.toUpperCase()}'),
    );

    return Container(
      height: 32,
      color: color.withValues(alpha: 0.2),
      child: Center(
        child: Text(
          text,
          style: TextStyle(
            color: color,
            fontSize: 12,
            fontWeight: FontWeight.bold,
            letterSpacing: 1.2,
          ),
        ),
      ),
    );
  }
}
