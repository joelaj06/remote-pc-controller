import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'secure_storage_service.g.dart';

@Riverpod(keepAlive: true)
SecureStorageService secureStorageService(SecureStorageServiceRef ref) {
  return SecureStorageService();
}

class SecureStorageService {
  final _storage = const FlutterSecureStorage();

  static const _keyToken = 'auth_token';
  static const _keyLastHost = 'last_host';
  static const _keyLastPort = 'last_port';

  Future<void> saveToken(String token) async {
    await _storage.write(key: _keyToken, value: token);
  }

  Future<String?> getToken() async {
    return await _storage.read(key: _keyToken);
  }

  Future<void> clearToken() async {
    await _storage.delete(key: _keyToken);
  }

  Future<void> saveLastConnection(String host, int port) async {
    await _storage.write(key: _keyLastHost, value: host);
    await _storage.write(key: _keyLastPort, value: port.toString());
  }

  Future<(String?, int?)> getLastConnection() async {
    final host = await _storage.read(key: _keyLastHost);
    final portStr = await _storage.read(key: _keyLastPort);
    final port = portStr != null ? int.tryParse(portStr) : null;
    return (host, port);
  }

  Future<void> clearLastConnection() async {
    await _storage.delete(key: _keyLastHost);
    await _storage.delete(key: _keyLastPort);
  }
}
