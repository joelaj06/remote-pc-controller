import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:periphs/core/ble/reconnect_manager.dart';
import 'package:periphs/router/app_router.dart';

class RemoteDeskApp extends ConsumerWidget {
  const RemoteDeskApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Initialize ReconnectManager to start listening to connection events
    ref.watch(reconnectManagerProvider);
    
    final router = ref.watch(routerProvider);
    
    return MaterialApp.router(
      title: 'RemoteDesk',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF6B5CE7),
          brightness: Brightness.dark,
        ),
        brightness: Brightness.dark,
        navigationBarTheme: NavigationBarThemeData(
          indicatorColor: const Color(0xFF6B5CE7).withValues(alpha:0.2),
        ),
      ),
      routerConfig: router,
    );
  }
}
