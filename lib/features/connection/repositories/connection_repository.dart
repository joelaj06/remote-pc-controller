import 'package:multicast_dns/multicast_dns.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../../../core/models/discovered_device.dart';

part 'connection_repository.g.dart';

@Riverpod(keepAlive: true)
ConnectionRepository connectionRepository(ConnectionRepositoryRef ref) {
  return ConnectionRepository();
}

class ConnectionRepository {
  static const String _serviceType = '_remote-control._tcp.local';

  Future<List<DiscoveredDevice>> discoverDevices() async {
    final client = MDnsClient();
    await client.start();

    final List<DiscoveredDevice> devices = [];

    await for (final PtrResourceRecord ptr in client.lookup<PtrResourceRecord>(
        ResourceRecordQuery.serverPointer(_serviceType))) {
      await for (final SrvResourceRecord srv in client.lookup<SrvResourceRecord>(
          ResourceRecordQuery.service(ptr.domainName))) {
        
        final host = srv.target;
        final port = srv.port;

        // Resolve IP address
        String ip = host;
        await for (final IPAddressResourceRecord ipRecord in client.lookup<IPAddressResourceRecord>(
            ResourceRecordQuery.addressIPv4(host))) {
          ip = ipRecord.address.address;
          break;
        }

        // Get Name from PTR or SRV or TXT if needed, but ptr.domainName is often like Name._remote-control._tcp.local
        final name = ptr.domainName.split('.').first;

        devices.add(DiscoveredDevice(
          name: name,
          host: ip,
          port: port,
        ));
      }
    }

    client.stop();
    return devices;
  }
}
