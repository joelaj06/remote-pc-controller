import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:periphs/app.dart';

void main() async {
  // Ensure Flutter bindings are initialized before any plugins are used.
  WidgetsFlutterBinding.ensureInitialized();
  
  runApp(
    // ProviderScope manages the state of all Riverpod providers.
    const ProviderScope(
      child: RemoteDeskApp(),
    ),
  );
}
