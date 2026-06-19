import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../models/auth_state.dart';
import '../repositories/pairing_repository.dart';
import '../../../core/services/secure_storage_service.dart';

part 'auth_provider.g.dart';

@Riverpod(keepAlive: true)
class Auth extends _$Auth {
  @override
  AuthState build() {
    _init();
    return const AuthState.unpaired();
  }

  Future<void> _init() async {
    final secureStorage = ref.read(secureStorageServiceProvider);
    final token = await secureStorage.getToken();
    if (token != null) {
      state = const AuthState.paired();
    }
  }

  Future<void> pair(String code) async {
    state = const AuthState.pairing();
    try {
      final repository = ref.read(pairingRepositoryProvider);
      final success = await repository.pair(code);
      if (success) {
        state = const AuthState.paired();
      } else {
        state = const AuthState.failed('Invalid pairing code');
      }
    } catch (e) {
      state = AuthState.failed(e.toString());
    }
  }

  Future<void> unpair() async {
    final repository = ref.read(pairingRepositoryProvider);
    await repository.clearToken();
    state = const AuthState.unpaired();

  }
}
