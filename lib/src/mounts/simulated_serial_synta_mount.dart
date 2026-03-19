import 'dart:async';

import 'package:dartstronomy_gear/src/exception_record.dart';
import 'package:dartstronomy_gear/src/mounts/mount.dart';
import 'package:dartstronomy_gear/src/mounts/mount_base.dart';
import 'package:dartstronomy_gear/src/mounts/movement.dart';

final class SimulatedSerialSyntaMount
    extends MountBase<void, void, void, void, void, void>
    with MountExtras<void, void, void, void, void, void>
    implements Mount {
  SimulatedSerialSyntaMount({required super.connection});

  @override
  Future<String> get name async =>
      'Mount Sim [${identityHashCode(this).toRadixString(16).toUpperCase()}]\n'
      '$connection';

  bool _wasSetUp = false;

  @override
  Future<void> cruise(Movement movement) async {
    _throwIfNotSetUp();
    await _send();
  }

  @override
  Future<void> shoot(Movement movement) async {
    _throwIfNotSetUp();
    await _send();
  }

  @override
  Future<void> emergencyBrake() async {
    _throwIfNotSetUp();
    await _send();
  }

  @override
  Future<void> setUp() async {
    await _send();
    _wasSetUp = true;
  }

  Future<void> _send() async {
    if (timeoutImminence != null) {
      throw (MountExceptions.busy, 'Try again in $timeoutImminence tops!');
    }

    try {
      await connection.request(null, timeLimit);
    } on TimeoutException catch (e) {
      throw (MountExceptions.timedOut, e);
    } on ExceptionRecord<Enum> catch (e) {
      throw (MountExceptions.connectionProblem, e);
    }
  }

  void _throwIfNotSetUp() {
    if (!_wasSetUp) {
      throw (MountExceptions.general, '$SimulatedSerialSyntaMount not set up!');
    }
  }
}
