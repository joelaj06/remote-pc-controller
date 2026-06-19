import 'package:periphs/core/services/remote_command_service.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'media_provider.g.dart';

@riverpod
class MediaNotifier extends _$MediaNotifier {
  @override
  void build() {}

  void playPause() => ref.read(remoteCommandProvider).mediaPlayPause();
  void next() => ref.read(remoteCommandProvider).mediaNext();
  void previous() => ref.read(remoteCommandProvider).mediaPrevious();
  void volumeUp() => ref.read(remoteCommandProvider).volumeUp();
  void volumeDown() => ref.read(remoteCommandProvider).volumeDown();
  void mute() => ref.read(remoteCommandProvider).mute();
  void lockPc() => ref.read(remoteCommandProvider).lockPc();
}
