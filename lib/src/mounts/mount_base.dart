import 'dart:async';

import 'package:dartstronomy_gear/src/connection/serial_connection.dart';
import 'package:dartstronomy_gear/src/mounts/mount.dart';
import 'package:dartstronomy_gear/src/mounts/mount_request.dart';
import 'package:meta/meta.dart';

class MountBase<CI, CO, DI, DO, RI, RO> {
  MountBase({
    required this.connection,
    this.timeLimit = const Duration(milliseconds: 100),
  });

  Duration timeLimit;

  // @protected
  final SerialConnection<CI, CO, DI, DO, RI, RO> connection;

  /// Throws [TimeoutException].
  @protected
  Future<RO> makeRequest(MountRequest<RI> request) =>
      connection.request(request.objectForConnection, timeLimit);
}

mixin MountExtras<CI, CO, DI, DO, RI, RO>
    implements MountBase<CI, CO, DI, DO, RI, RO>, Mount {
  @override
  Duration? get timeoutImminence {
    final op = connection.currentOperation;
    if (op == null) return null;
    return timeLimit - op.stopwatch.elapsed;
  }

  @override
  int get hashCode => connection.hashCode;

  @override
  bool operator ==(covariant Object other) {
    if (other is! MountExtras) return false;
    return connection == other.connection;
  }
}
