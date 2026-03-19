import 'dart:async';

import 'package:dartstronomy_gear/src/connection/connectable.dart';
import 'package:dartstronomy_gear/src/connection/requestable.dart';

typedef ConnectionOperation<I, O> = ({
  I input,
  Completer<O> completer,
  Stopwatch stopwatch,
});

abstract class SerialConnection<CI, CO, DI, DO, RI, RO>
    implements Connectable<CI, CO, DI, DO>, Requestable<RI, RO> {
  ConnectionOperation<dynamic, dynamic>? get currentOperation;
}
