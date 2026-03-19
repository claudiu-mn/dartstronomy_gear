import 'dart:async';

abstract class Connectable<CI, CO, DI, DO> {
  bool get isConnected;

  /// Throws [TimeoutException]
  Future<CO> connect(CI data, Duration timeLimit);

  /// Throws [TimeoutException]
  Future<DO> disconnect(DI data, Duration timeLimit);
}
