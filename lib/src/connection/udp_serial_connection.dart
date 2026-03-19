import 'dart:async';
import 'dart:typed_data';

import 'package:dartstronomy_gear/src/connection/serial_connection.dart';
import 'package:dartstronomy_gear/src/connection/serial_connection_mixin.dart';
import 'package:dartstronomy_gear/src/connection/udp_router.dart';
import 'package:dartstronomy_gear/src/exception_record.dart';
import 'package:dartstronomy_gear/src/logging/log.dart';
import 'package:universal_io/io.dart';

enum UdpSerialConnectionExceptions { sendDropped, sendFailed }

typedef UdpSerialConnectionException =
    ExceptionRecord<UdpSerialConnectionExceptions>;

final class UdpSerialConnection
    extends SerialConnection<void, void, void, void, Uint8List, Uint8List>
    with SerialConnectionMixin {
  UdpSerialConnection({
    required UdpRouter router,
    required this.remoteAddress,
    required this.remotePort,
  }) : _router = router;

  final InternetAddress remoteAddress;
  final int remotePort;

  final UdpRouter _router;

  /// Throws [TimeoutException]
  @override
  Future<void> connect(void _, Duration timeLimit) {
    final record = seriallyConnect(null, timeLimit);

    _router.addListener(remoteAddress, remotePort, _onData);

    record.$1.complete();

    return record.$2;
  }

  /// Throws [TimeoutException]
  @override
  Future<void> disconnect(void _, Duration timeLimit) {
    final record = seriallyDisconnect(null, timeLimit);
    _router.removeListener(remoteAddress, remotePort, _onData);
    record.$1.complete();
    return record.$2;
  }

  /// Throws:
  /// - [TimeoutException]
  /// - [UdpSerialConnectionException]
  @override
  Future<Uint8List> request(Uint8List data, Duration timeLimit) async {
    final record = startSerialRequest(data, timeLimit);

    final length = await _router.send(data, remoteAddress, remotePort);
    if (length == 0) {
      record.$1.completeError((
        UdpSerialConnectionExceptions.sendDropped,
        null,
      ));
    } else if (length != data.length) {
      record.$1.completeError((
        UdpSerialConnectionExceptions.sendFailed,
        'Got $length',
      ));
    }

    return record.$2;
  }

  void _onData(Uint8List data) {
    final responseCompleter = currentOperation?.completer;
    if (responseCompleter == null) {
      log("$UdpSerialConnection wasn't expecting data:\n$data");
      return;
    }
    responseCompleter.complete(data);
  }

  @override
  int get hashCode => Object.hashAll([remoteAddress, remotePort]);

  @override
  bool operator ==(Object other) {
    if (other is! UdpSerialConnection) return false;
    return remoteAddress == other.remoteAddress &&
        remotePort == other.remotePort;
  }
}
