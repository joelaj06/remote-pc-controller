import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:periphs/features/connection/models/auth_state.dart';
import 'package:periphs/features/connection/models/connection_state.dart';
import 'package:periphs/features/connection/providers/auth_provider.dart';
import 'package:periphs/features/connection/providers/connection_provider.dart';
import 'package:periphs/features/connection/views/pairing_screen.dart';
import 'package:periphs/features/connection/views/scan_screen.dart';
import 'package:periphs/features/keyboard/views/keyboard_screen.dart';
import 'package:periphs/features/media/views/media_screen.dart';
import 'package:periphs/features/settings/views/settings_screen.dart';
import 'package:periphs/features/trackpad/views/trackpad_screen.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'app_router.g.dart';

@riverpod
GoRouter router(RouterRef ref) {
  final connectionState = ref.watch(connectionNotifierProvider);
  final authState = ref.watch(authProvider);

  return GoRouter(
    initialLocation: '/scan',
    // We watch the providers above, so this GoRouter will be re-created
    // whenever connectionState or authState changes, triggering a new redirect check.
    redirect: (context, state) {
      final isConnected = connectionState is Connected;
      final isPaired = authState is Paired;
      
      final path = state.matchedLocation;
      final isScanning = path == '/scan';
      final isPairing = path == '/pairing';

      // 1. Not connected -> Must scan
      if (!isConnected) {
        if (isScanning) return null;
        return '/scan';
      }

      // 2. Connected but not paired -> Must pair
      if (!isPaired) {
        if (isPairing) return null;
        return '/pairing';
      }

      // 3. Connected and Paired -> Go to home (if on scan/pairing)
      if (isScanning || isPairing) {
        return '/home/trackpad';
      }

      // No redirect needed
      return null;
    },
    routes: [
      GoRoute(
        path: '/scan',
        builder: (context, state) => const ScanScreen(),
      ),
      GoRoute(
        path: '/pairing',
        builder: (context, state) => const PairingScreen(),
      ),
      ShellRoute(
        builder: (context, state, child) {
          return Scaffold(
            body: child,
            bottomNavigationBar: NavigationBar(
              selectedIndex: _calculateSelectedIndex(state.matchedLocation),
              onDestinationSelected: (index) {
                switch (index) {
                  case 0: context.go('/home/trackpad'); break;
                  case 1: context.go('/home/keyboard'); break;
                  case 2: context.go('/home/media'); break;
                  case 3: context.go('/settings'); break;
                }
              },
              destinations: const [
                NavigationDestination(icon: Icon(Icons.touch_app), label: 'Trackpad'),
                NavigationDestination(icon: Icon(Icons.keyboard), label: 'Keyboard'),
                NavigationDestination(icon: Icon(Icons.music_note), label: 'Media'),
                NavigationDestination(icon: Icon(Icons.settings), label: 'Settings'),
              ],
            ),
          );
        },
        routes: [
          GoRoute(path: '/home/trackpad', builder: (context, state) => const TrackpadScreen()),
          GoRoute(path: '/home/keyboard', builder: (context, state) => const KeyboardScreen()),
          GoRoute(path: '/home/media', builder: (context, state) => const MediaScreen()),
          GoRoute(path: '/settings', builder: (context, state) => const SettingsScreen()),
        ],
      ),
    ],
  );
}

int _calculateSelectedIndex(String location) {
  if (location.startsWith('/home/trackpad')) return 0;
  if (location.startsWith('/home/keyboard')) return 1;
  if (location.startsWith('/home/media')) return 2;
  if (location.startsWith('/settings')) return 3;
  return 0;
}
