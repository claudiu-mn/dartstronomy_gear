import 'dart:async';

abstract class Requestable<I, O> {
  /// Throws [TimeoutException]
  Future<O> request(I data, Duration timeLimit);
}
