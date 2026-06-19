import 'package:flutter/material.dart';
import 'package:periphs/features/connection/widgets/connection_status_bar.dart';
import 'package:periphs/features/trackpad/widgets/mouse_buttons.dart';
import 'package:periphs/features/trackpad/widgets/trackpad_surface.dart';
import 'package:periphs/features/trackpad/widgets/sensitivity_slider.dart';

class TrackpadScreen extends StatelessWidget {
  const TrackpadScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Trackpad'),
        bottom: const ConnectionStatusBar(),
      ),
      body: const Column(
        children: [
          Expanded(
            child: Padding(
              padding: EdgeInsets.all(16.0),
              child: TrackpadSurface(),
            ),
          ),
          SensitivitySlider(),
          MouseButtons(),
          SizedBox(height: 16),
        ],
      ),
    );
  }
}
