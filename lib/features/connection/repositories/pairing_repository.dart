import 'dart:async';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../../../core/services/remote_connection_service.dart';
import '../../../core/services/secure_storage_service.dart';

part 'pairing_repository.g.dart';

@Riverpod(keepAlive: true)
PairingRepository pairingRepository(PairingRepositoryRef ref) {
  final connectionService = ref.watch(remoteConnectionServiceProvider);
  final secureStorage = ref.watch(secureStorageServiceProvider);
  return PairingRepository(connectionService, secureStorage);
}

class PairingRepository {
  final RemoteConnectionService _connectionService;
  final SecureStorageService _secureStorage;

  PairingRepository(this._connectionService, this._secureStorage);

  Future<bool> pair(String code) async {
    final completer = Completer<bool>();
    StreamSubscription? subscription;

    subscription = _connectionService.messages.listen((message) async {
      print(message);
      if (message.containsKey('success')) {
        final success = message['success'] as bool;
        if (success) {
          // Handle both top-level token and nested data.token
          String? token;
          if (message.containsKey('token')) {
            token = message['token'] as String;
          } else if (message.containsKey('data')) {
            final data = message['data'] as Map<String, dynamic>;
            token = data['token'] as String?;
          }

          if (token != null) {
            await _secureStorage.saveToken(token);
            if (!completer.isCompleted) completer.complete(true);
            await subscription?.cancel();
          }
        } else {
          if (!completer.isCompleted) completer.complete(false);
          await subscription?.cancel();
        }
      }
    }, onError: (error) {
      completer.completeError(error);
      subscription?.cancel();
    });

    _connectionService.send({
      'type': 'pair',
      'code': code,
    });

    // Timeout handling
    return completer.future.timeout(
      const Duration(seconds: 5),
      onTimeout: () {
        subscription?.cancel();
        return false;
      },
    );
  }

  Future<String?> getToken() => _secureStorage.getToken();
  Future<void> clearToken() => _secureStorage.clearToken();
  Future<void> saveToken(String token) => _secureStorage.saveToken(token);
}
