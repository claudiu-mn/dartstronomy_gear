import 'package:dartstronomy_gear/src/ascii/ascii_byte.dart';
import 'package:test/test.dart';

import '../../expect_cased.dart';

/// **Warning**: This might print control characters in cases of failure, so you
/// might get weird outputs, e.g. when printing an `\r` (carriage return) the
/// cursor will be moved to the beginning of the current line and overwrite some
/// of it with what is left in the string after the `\r`!
void main() {
  test('[AsciiByte.fromString]', () {
    var cases = <({String s, int? i})>[
      (s: '\r', i: 13),
      (s: ' ', i: 32),
      (s: '\n ', i: null),
      (s: '1', i: 49),
      (s: '35', i: null),
      (s: '', i: null),
      (s: 'ö', i: null),
      (s: 'Çá', i: null),
    ];

    for (var i = 0; i < cases.length; i++) {
      final c = cases[i];
      final (actual, expected) = switch (c.i) {
        (int j) => (
          AsciiByte.fromString(c.s),
          isA<AsciiByte>().having((b) => b.toInt(), 'int value', j),
        ),
        null => (() => AsciiByte.fromString(c.s), throwsArgumentError),
      };
      expectCased(actual, expected, i, c);
    }
  });
}
