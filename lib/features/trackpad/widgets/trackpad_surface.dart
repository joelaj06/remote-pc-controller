import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:periphs/core/utils/haptics.dart';
import 'package:periphs/features/trackpad/providers/trackpad_provider.dart';

class TrackpadSurface extends ConsumerStatefulWidget {
  const TrackpadSurface({super.key});

  @override
  ConsumerState<TrackpadSurface> createState() => _TrackpadSurfaceState();
}

class _TrackpadSurfaceState extends ConsumerState<TrackpadSurface> {
  Offset? _cursorPos;
  DateTime? _lastTapTime;
  bool _isDragging = false;
  static const _doubleTapTimeout = Duration(milliseconds: 300);

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        // Main Trackpad Area
        Expanded(
          flex: 9,
          child: RawGestureDetector(
            gestures: <Type, GestureRecognizerFactory>{
              PanGestureRecognizer: GestureRecognizerFactoryWithHandlers<PanGestureRecognizer>(
                () => PanGestureRecognizer(),
                (PanGestureRecognizer instance) {
                  instance
                    ..onStart = (details) {
                      setState(() => _cursorPos = details.localPosition);
                      
                      final now = DateTime.now();
                      if (_lastTapTime != null && now.difference(_lastTapTime!) < _doubleTapTimeout) {
                        _isDragging = true;
                        AppHaptics.mediumImpact();
                        ref.read(trackpadNotifierProvider.notifier).onDragStart();
                      }
                    }
                    ..onUpdate = (details) {
                      setState(() => _cursorPos = details.localPosition);
                      ref.read(trackpadNotifierProvider.notifier).onMove(
                            details.delta.dx,
                            details.delta.dy,
                          );
                    }
                    ..onEnd = (_) {
                      setState(() => _cursorPos = null);
                      if (_isDragging) {
                        _isDragging = false;
                        ref.read(trackpadNotifierProvider.notifier).onDragEnd();
                      }
                    };
                },
              ),
              TapGestureRecognizer: GestureRecognizerFactoryWithHandlers<TapGestureRecognizer>(
                () => TapGestureRecognizer(),
                (TapGestureRecognizer instance) {
                  instance.onTap = () {
                    _lastTapTime = DateTime.now();
                    AppHaptics.lightImpact();
                    ref.read(trackpadNotifierProvider.notifier).onClick(0x01); // Left click
                  };
                },
              ),
              LongPressGestureRecognizer: GestureRecognizerFactoryWithHandlers<LongPressGestureRecognizer>(
                () => LongPressGestureRecognizer(),
                (LongPressGestureRecognizer instance) {
                  instance.onLongPress = () {
                    AppHaptics.mediumImpact();
                    ref.read(trackpadNotifierProvider.notifier).onClick(0x02); // Right click
                  };
                },
              ),
            },
            child: Container(
              decoration: BoxDecoration(
                color: Colors.black26,
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(16),
                  bottomLeft: Radius.circular(16),
                ),
                border: Border.all(color: Colors.white10),
              ),
              child: CustomPaint(
                painter: TrackpadPainter(cursorPos: _cursorPos, isDragging: _isDragging),
                size: Size.infinite,
              ),
            ),
          ),
        ),
        
        const SizedBox(width: 4),

        // Dedicated Scroll Area
        Expanded(
          flex: 1,
          child: GestureDetector(
            onVerticalDragUpdate: (details) {
              if (details.delta.dy.abs() > 0.5) {
                ref.read(trackpadNotifierProvider.notifier).onScroll(details.delta.dy > 0 ? -1 : 1);
              }
            },
            child: Container(
              decoration: BoxDecoration(
                color: Colors.black45,
                borderRadius: const BorderRadius.only(
                  topRight: Radius.circular(16),
                  bottomRight: Radius.circular(16),
                ),
                border: Border.all(color: Colors.white10),
              ),
              child: const Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.unfold_more, color: Colors.white24, size: 24),
                  SizedBox(height: 8),
                  Text(
                    'S\nC\nR\nO\nL\nL',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Colors.white10,
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 2,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class TrackpadPainter extends CustomPainter {
  final Offset? cursorPos;
  final bool isDragging;

  TrackpadPainter({this.cursorPos, this.isDragging = false});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withValues(alpha: 0.05)
      ..style = PaintingStyle.fill;

    // Draw grid dots
    const spacing = 30.0;
    for (double x = 0; x < size.width; x += spacing) {
      for (double y = 0; y < size.height; y += spacing) {
        canvas.drawCircle(Offset(x, y), 1, paint);
      }
    }

    if (cursorPos != null) {
      final cursorPaint = Paint()
        ..color = (isDragging ? Colors.orange : const Color(0xFF6B5CE7)).withValues(alpha: 0.5)
        ..style = PaintingStyle.fill;
      canvas.drawCircle(cursorPos!, 20, cursorPaint);
    }
  }

  @override
  bool shouldRepaint(TrackpadPainter oldDelegate) => 
      oldDelegate.cursorPos != cursorPos || oldDelegate.isDragging != isDragging;
}
