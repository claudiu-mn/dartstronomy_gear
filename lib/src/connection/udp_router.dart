import 'dart:async';
import 'dart:typed_data';

import 'package:dartstronomy_gear/src/logging/log.dart';
import 'package:dartstronomy_gear/src/meta/dev_contact_info.dart';
import 'package:meta/meta.dart';
import 'package:universal_io/io.dart';

typedef _UdpRouterListener = (InternetAddress, int, void Function(Uint8List));

@immutable
final class UdpRouter {
  UdpRouter({required RawDatagramSocket socket}) : _socket = socket {
    _subscription = _socket.listen(_onData, onError: _onError, onDone: _onDone);
  }

  final RawDatagramSocket _socket;
  late final StreamSubscription<RawSocketEvent> _subscription;
  final _writeReadyCompleter = Completer<void>();

  final _listeners = <_UdpRouterListener>[];

  void _onData(RawSocketEvent event) {
    switch (event) {
      case RawSocketEvent.closed:
        break;

      case RawSocketEvent.read:
        final udp = _socket.receive();

        if (udp == null) {
          log('No datagram at ${_socket.addressAndPort}!');
          break;
        }

        final address = udp.address;
        final port = udp.port;

        for (final l in _listeners) {
          if (l.$1 == address && l.$2 == port) l.$3(udp.data);
        }

        break;

      case RawSocketEvent.readClosed:
        throw UnsupportedError('Ask $devContactInfo to check UDP router');

      case RawSocketEvent.write:
        _writeReadyCompleter.complete();
        break;
    }
  }

  void _onError(Object error, StackTrace trace) {
    log(
      'Error on ${_socket.address.address}:${_socket.port} UDP socket: $error\n',
    );
  }

  void _onDone() {
    // TODO (claudiu-mn): Do we do something here?
  }

  Future<int> send(List<int> buffer, InternetAddress address, int port) async {
    await _writeReadyCompleter.future;
    return _socket.send(buffer, address, port);
  }

  void addListener(
    InternetAddress address,
    int port,
    void Function(Uint8List) onData,
  ) => _listeners.add((address, port, onData));

  void removeListener(
    InternetAddress address,
    int port,
    void Function(Uint8List) onData,
  ) => _listeners.remove((address, port, onData));

  Future<void> dispose() {
    _listeners.clear();
    return _subscription.cancel();
  }
}

extension on RawDatagramSocket {
  String get addressAndPort => '${address.address}:$port';
}
