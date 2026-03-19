import 'dart:async';

import 'package:dartstronomy_gear/src/connection/serial_connection.dart';
import 'package:meta/meta.dart';

mixin SerialConnectionMixin<CI, CO, DI, DO, RI, RO>
    on SerialConnection<CI, CO, DI, DO, RI, RO> {
  @override
  bool get isConnected => _isConnected;
  bool _isConnected = false;

  @override
  ConnectionOperation<dynamic, dynamic>? get currentOperation =>
      _currentOperation;
  ConnectionOperation<dynamic, dynamic>? _currentOperation;

  @protected
  (Completer<CO>, Future<CO>) seriallyConnect(CI input, Duration timeLimit) {
    if (isConnected) throw StateError("Already connected!");
    return _startNewOperation<CI, CO>(
      input,
      timeLimit,
      onSuccess: (_) => _isConnected = true,
    );
  }

  @protected
  (Completer<RO>, Future<RO>) startSerialRequest(RI input, Duration timeLimit) {
    if (!isConnected) {
      throw StateError(
        "Forgot to call [$SerialConnectionMixin.seriallyConnect] first?",
      );
    }
    return _startNewOperation<RI, RO>(input, timeLimit);
  }

  @protected
  (Completer<DO>, Future<DO>) seriallyDisconnect(DI input, Duration timeLimit) {
    if (!isConnected) throw StateError("Not connected!");
    return _startNewOperation<DI, DO>(
      input,
      timeLimit,
      onSuccess: (_) => _isConnected = false,
      onFailure: (_, _) => _isConnected = true,
    );
  }

  (Completer<O>, Future<O>) _startNewOperation<I, O>(
    dynamic input,
    Duration timeLimit, {
    void Function(O)? onSuccess,
    void Function(Object?, StackTrace)? onFailure,
  }) {
    if (currentOperation != null) {
      throw StateError(
        "Can't start a new operation because another one is already running",
      );
    }

    final completer = Completer<O>();
    final operation = (
      input: input,
      completer: completer,
      stopwatch: Stopwatch()..start(),
    );

    _currentOperation = operation;

    return (
      completer,
      completer.future.timeout(timeLimit)
        ..then(
          (v) => onSuccess?.call(v),
          onError: (Object? object, StackTrace trace) {
            onFailure?.call(object, trace);
          },
        ).whenComplete(() => _currentOperation = null),
    );
  }
}
