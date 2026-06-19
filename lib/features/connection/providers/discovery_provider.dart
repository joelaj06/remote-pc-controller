import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../../../core/models/discovered_device.dart';
import '../repositories/connection_repository.dart';

part 'discovery_provider.g.dart';

@riverpod
class Discovery extends _$Discovery {
  @override
  FutureOr<List<DiscoveredDevice>> build() async {
    return [];
  }

  Future<void> startDiscovery() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      final repository = ref.read(connectionRepositoryProvider);
      return await repository.discoverDevices();
    });
  }

  Future<void> refresh() async {
    await startDiscovery();
  }
}
