import 'package:test/test.dart';

void expectCased(dynamic actual, dynamic matcher, int index, [Object? c]) {
  final targetPart = c == null ? '' : ': $c';
  expect(actual, matcher, reason: 'Check case at index $index$targetPart');
}
