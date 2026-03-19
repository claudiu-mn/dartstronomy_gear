import 'dart:async';
import 'dart:math';

import 'package:dartstronomy_gear/src/connection/serial_connection.dart';
import 'package:dartstronomy_gear/src/connection/serial_connection_mixin.dart';
import 'package:dartstronomy_gear/src/exception_record.dart';

enum SimulatedSerialConnectionExceptions { simulatedRequestProblem }

typedef SimulatedSerialConnectionException =
    ExceptionRecord<SimulatedSerialConnectionExceptions>;

class SimulatedSerialConnection
    extends SerialConnection<void, void, void, void, void, void>
    with SerialConnectionMixin {
  /// Calling [request] on [SimulatedSerialConnection]s created with the same [seed] and
  /// [reliability] will yield the same outcome sequences (failures vs successes).
  /// [reliability] will be clamped to [0, 1].
  SimulatedSerialConnection({required double reliability, this.seed})
    : reliability = reliability.clamp(0, 1),
      _random = Random(seed);

  final double reliability;
  final int? seed;

  final Random _random;

  /// Throws:
  /// - [SimulatedSerialConnectionException]
  /// - [TimeoutException]
  @override
  Future<void> connect(void _, Duration timeLimit) {
    final record = seriallyConnect(null, timeLimit);
    record.$1.complete();
    return record.$2;
  }

  /// Throws:
  /// - [SimulatedSerialConnectionException]
  /// - [TimeoutException]
  @override
  Future<void> request(void _, Duration timeLimit) {
    final record = startSerialRequest(null, timeLimit);
    _randomlyComplete(record.$1, timeLimit);
    return record.$2;
  }

  /// Throws:
  /// - [SimulatedSerialConnectionException]
  /// - [TimeoutException]
  @override
  Future<void> disconnect(void _, Duration timeLimit) {
    final record = seriallyDisconnect(null, timeLimit);
    record.$1.complete();
    return record.$2;
  }

  /// Throws:
  /// - [SimulatedSerialConnectionException]
  /// - [TimeoutException]
  void _randomlyComplete<T>(Completer<T> completer, Duration timeLimit) {
    final willSucceed = reliability == 1 || _random.nextDouble() < reliability;

    final validDuration = Duration(
      milliseconds: _random.nextInt(timeLimit.inMilliseconds - 1),
    );

    if (willSucceed) {
      Future.delayed(validDuration, () => completer.complete());
      return;
    }

    final willTimeOut = _random.nextBool();
    if (willTimeOut) return;

    Future.delayed(
      validDuration,
      () => completer.completeError((
        SimulatedSerialConnectionExceptions.simulatedRequestProblem,
        'Fake problem',
      )),
    );
  }

  @override
  String toString() {
    final seedStr = seed == null ? '' : ' ($seed)';
    var numStr = (reliability * 100).toString();
    if (numStr.endsWith('.0')) numStr = numStr.substring(0, numStr.length - 2);
    return '$numStr% reliable sim conn$seedStr';
  }

  @override
  int get hashCode => reliability.hashCode;

  @override
  bool operator ==(Object other) {
    if (other is! SimulatedSerialConnection) return false;
    return reliability == other.reliability;
  }
}
