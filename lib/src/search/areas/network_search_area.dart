import 'dart:async';

import 'package:dartstronomy_gear/src/connection/udp_router.dart';
import 'package:dartstronomy_gear/src/connection/udp_serial_connection.dart';
import 'package:dartstronomy_gear/src/logging/log.dart';
import 'package:dartstronomy_gear/src/mounts/mount.dart';
import 'package:dartstronomy_gear/src/mounts/synta/serial_synta_mount.dart';
import 'package:dartstronomy_gear/src/network/network.dart';
import 'package:dartstronomy_gear/src/search/areas/network_mount_search_area.dart';
import 'package:meta/meta.dart';
import 'package:universal_io/io.dart';

const _syntaUdpPorts = [11880];

@immutable
final class NetworkSearchArea implements NetworkMountSearchArea {
  const NetworkSearchArea({required this.interfaceName, required this.address});

  @override
  final String interfaceName;

  @override
  final InternetAddress address;

  @override
  Stream<NamedMount> startSearch([
    Duration timeLimit = const Duration(milliseconds: 100),
  ]) {
    final iterator = _syntaUdpTargets.iterator;

    var isPaused = true;
    var isCanceled = false;

    final controller = StreamController<NamedMount>();

    Future<void> startSubnetSearch(Duration timeLimit) async {
      while (true) {
        while (isPaused) {
          if (isCanceled) return;
        }
        if (isCanceled) return;

        if (!iterator.moveNext()) break;
        final destination = iterator.current;

        final mount = await _getUdpSerialSyntaMountOrNull(
          address,
          destination.$1,
          destination.$2,
          timeLimit,
        );

        while (isPaused) {
          if (isCanceled) return;
        }
        if (isCanceled) return;

        if (mount != null) controller.add(mount);
      }

      unawaited(controller.close());
    }

    controller.onListen = () {
      isPaused = false;
      startSubnetSearch(timeLimit);
    };
    controller.onPause = () => isPaused = true;
    controller.onResume = () => isPaused = false;
    controller.onCancel = () => isCanceled = true;

    return controller.stream;
  }

  Iterable<(InternetAddress, int)> get _syntaUdpTargets =>
      address.ipV4Subnet.expand((a) => _syntaUdpPorts.map((p) => (a, p)));

  Future<NamedMount?> _getUdpSerialSyntaMountOrNull(
    InternetAddress address,
    InternetAddress remoteAddress,
    int remotePort,
    Duration timeLimit,
  ) async {
    final RawDatagramSocket udpSocket;
    try {
      udpSocket = await RawDatagramSocket.bind(
        address,
        0,
        reuseAddress: true,
        reusePort: false,
        ttl: 1,
      );
    } on SocketException catch (e) {
      log('Failed to bind to UDP socket for $address: $e');
      return null;
    }

    final udpRouter = UdpRouter(socket: udpSocket);

    final connection = UdpSerialConnection(
      router: udpRouter,
      remoteAddress: remoteAddress,
      remotePort: remotePort,
    );
    try {
      await connection.connect(null, timeLimit);
    } on TimeoutException catch (e) {
      log('${remoteAddress.address}:$remotePort connect timed out: $e');
      await udpRouter.dispose();
      udpSocket.close();
      return null;
    }

    final serialSyntaMount = SerialSyntaMount(
      connection: connection,
      timeLimit: timeLimit,
    );

    try {
      return (name: await serialSyntaMount.name, mount: serialSyntaMount);
    } on MountException {
      //
    }

    await connection.disconnect(null, timeLimit);
    await udpRouter.dispose();
    udpSocket.close();

    return null;
  }

  @override
  int get hashCode => Object.hashAll([interfaceName, address]);

  @override
  bool operator ==(covariant NetworkSearchArea other) {
    if (identical(this, other)) return true;
    return interfaceName == other.interfaceName && address == other.address;
  }
}
