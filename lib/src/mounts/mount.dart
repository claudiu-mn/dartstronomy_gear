import 'package:dartstronomy_gear/src/exception_record.dart';
import 'package:dartstronomy_gear/src/mounts/movement.dart';

enum MountExceptions {
  busy,
  timedOut,
  connectionProblem,
  errorResponse,
  undecodableResponse,
  general,
}

typedef MountException = ExceptionRecord<MountExceptions>;

abstract interface class Mount {
  Future<String> get name;

  Duration get timeLimit;
  set timeLimit(Duration value);

  /// Returns:
  ///   - `null` if the communication line is idle
  ///   - the estimated time until the current operation potentially times out
  Duration? get timeoutImminence;

  /// You must call this before calling other methods on [Mount].
  /// The initial call sets up the mount for it to be used.
  /// Subsequent calls do nothing.
  ///
  /// Throws [OldMountException].
  Future<void> setUp();

  /// Throws [OldMountException].
  Future<void> cruise(Movement movement);

  /// Throws [OldMountException].
  Future<void> shoot(Movement movement);

  /// Abruptly stops any mount movement.
  ///
  /// Throws [OldMountException].
  Future<void> emergencyBrake();
}
