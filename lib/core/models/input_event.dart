import 'package:freezed_annotation/freezed_annotation.dart';

part 'input_event.freezed.dart';

@freezed
class InputEvent with _$InputEvent {
  const factory InputEvent.mouse({
    required int dx,
    required int dy,
    required int buttons,
    required int scroll,
  }) = MouseInputEvent;

  const factory InputEvent.keyboard({
    required int keycode,
    required int modifiers,
  }) = KeyboardInputEvent;

  const factory InputEvent.media({
    required int command,
  }) = MediaInputEvent;

  const factory InputEvent.config({
    required int sensitivity,
  }) = ConfigInputEvent;
}

enum MediaCommand {
  play(0x01),
  pause(0x02),
  stop(0x03),
  next(0x04),
  prev(0x05),
  volUp(0x06),
  volDown(0x07),
  mute(0x08),
  brightnessUp(0x09),
  brightnessDown(0x0A),
  lockPc(0x0B),
  screenshot(0x0C),
  showDesktop(0x0D);

  final int value;
  const MediaCommand(this.value);
}
