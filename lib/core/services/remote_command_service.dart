import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'remote_connection_service.dart';
import 'secure_storage_service.dart';
import '../../features/keyboard/models/keyboard_keys.dart';

part 'remote_command_service.g.dart';

@Riverpod(keepAlive: true)
RemoteCommandService remoteCommand(RemoteCommandRef ref) {
  final connection = ref.watch(remoteConnectionServiceProvider);
  final storage = ref.watch(secureStorageServiceProvider);
  return RemoteCommandService(connection, storage);
}

class RemoteCommandService {
  final RemoteConnectionService _connection;
  final SecureStorageService _storage;

  RemoteCommandService(this._connection, this._storage);

  Future<void> _send(String type, [Map<String, dynamic>? extra]) async {
    final token = await _storage.getToken();
    if (token == null) return;

    final payload = {
      'token': token,
      'type': type,
      ...?extra,
    };
    _connection.send(payload);
  }

  // Mouse
  void mouseMove(double dx, double dy) => _send('mouseMove', {'dx': dx, 'dy': dy});
  void leftClick() => _send('leftClick');
  void rightClick() => _send('rightClick');
  void doubleClick() => _send('doubleClick');
  void mouseDown() => _send('mouseDown');
  void mouseUp() => _send('mouseUp');
  void scroll(double amount) => _send('scroll', {'amount': amount});

  // Keyboard
  void typeText(String text) => _send('typeText', {'text': text});
  void pressKey(RemoteKeyboardKey key, {int modifiers = 0}) =>
      _send('keyPress', {'key': key.value, 'modifiers': modifiers});
  void typeShortcut(List<String> keys) => _send('typeShortCut', {'keys': keys});
  void keyDown(RemoteKeyboardKey key) => _send('keyPress', {'key': key.value});
  void keyUp(RemoteKeyboardKey key) => _send('keyRelease', {'key': key.value});

  // Media
  void mediaPlayPause() => _send('mediaPlayPause');
  void mediaNext() => _send('mediaNext');
  void mediaPrevious() => _send('mediaPrevious');
  void volumeUp() => _send('volumeUp');
  void volumeDown() => _send('volumeDown');
  void mute() => _send('mute');

  // System
  void launchApplication(String app) => _send('launchApplication', {'app': app});
  void lockPc() => _send('lockPc');
}
