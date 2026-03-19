import 'package:meta/meta.dart';
import 'package:universal_io/io.dart';

@immutable
final class Network {
  Network._();

  static Future<Set<NetworkInterface>> get supportedNetworkInterfaces async {
    final list = await NetworkInterface.list(type: InternetAddressType.IPv4);
    return list.toSet();
  }
}

extension Subnet on InternetAddress {
  /// This must not be called on any other [type] of address.
  Set<InternetAddress> get ipV4Subnet {
    if (type != InternetAddressType.IPv4) {
      throw UnsupportedError('Subnet enumeration is not supported on $type');
    }

    final lastDotIndex = address.lastIndexOf('.');

    final subnet = address.substring(0, lastDotIndex);

    final myHostNumber = int.parse(address.substring(lastDotIndex + 1));

    final otherAddresses = <InternetAddress>{};

    // Skip 3 IPs:
    // - ###.###.###.0 because it's the network address
    // - ###.###.###.255 because it's the broadcast address
    // - this device's address
    for (var i = 1; i < 255; i++) {
      if (i == myHostNumber) continue;
      otherAddresses.add(InternetAddress('$subnet.$i', type: type));
    }

    return otherAddresses;
  }
}
