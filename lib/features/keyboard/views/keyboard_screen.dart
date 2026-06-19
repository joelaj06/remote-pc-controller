import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:periphs/features/connection/widgets/connection_status_bar.dart';
import 'package:periphs/features/keyboard/providers/keyboard_provider.dart';
import 'package:periphs/features/keyboard/widgets/modifier_keys.dart';
import 'package:periphs/features/keyboard/widgets/soft_keyboard.dart';

class KeyboardScreen extends ConsumerStatefulWidget {
  const KeyboardScreen({super.key});

  @override
  ConsumerState<KeyboardScreen> createState() => _KeyboardScreenState();
}

class _KeyboardScreenState extends ConsumerState<KeyboardScreen> {
  final FocusNode _hardwareFocusNode = FocusNode(debugLabel: 'HardwareKeyboard');
  final FocusNode _softwareFocusNode = FocusNode(debugLabel: 'SoftwareKeyboard');
  final TextEditingController _controller = TextEditingController();

  @override
  void dispose() {
    _hardwareFocusNode.dispose();
    _softwareFocusNode.dispose();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Keyboard'),
        bottom: const ConnectionStatusBar(),
      ),
      body: GestureDetector(
        onTap: () => _softwareFocusNode.requestFocus(),
        child: KeyboardListener(
          focusNode: _hardwareFocusNode,
          autofocus: true,
          onKeyEvent: (event) {
            if (event is KeyDownEvent) {
              ref.read(keyboardNotifierProvider.notifier).handleHardwareKey(event);
            }
          },
          child: Column(
            children: [
              const Expanded(
                child: Center(
                  child: SoftKeyboard(),
                ),
              ),
              const ModifierKeys(),
              // Invisible TextField to capture software keyboard input
              Opacity(
                opacity: 0,
                child: SizedBox(
                  height: 1,
                  child: TextField(
                    controller: _controller,
                    focusNode: _softwareFocusNode,
                    autocorrect: false,
                    enableSuggestions: false,
                    onChanged: (text) {
                      if (text.isNotEmpty) {
                        ref.read(keyboardNotifierProvider.notifier).typeText(text);
                        _controller.clear();
                      }
                    },
                  ),
                ),
              ),
              const Padding(
                padding: EdgeInsets.all(16.0),
                child: Text(
                  'Tap anywhere to focus keyboard',
                  style: TextStyle(color: Colors.white38, fontSize: 12),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
