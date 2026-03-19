import 'package:dartstronomy_gear/src/ascii/ascii_int.dart';
import 'package:test/test.dart';

import '../../expect_cased.dart';

void main() {
  test('[int.isAscii]', () {
    var cases = [
      (i: -0, s: true),
      (i: 0, s: true),
      (i: 127, s: true),
      //
      (i: -127, s: false),
      //
      (i: -1, s: false),
      (i: 128, s: false),
      //
      (i: 31, s: true),
      (i: -31, s: false),
      //
      (i: 255, s: false),
      (i: 256, s: false),
      (i: -256, s: false),
      (i: -255, s: false),
    ];

    for (var i = 0; i < cases.length; i++) {
      final c = cases[i];
      expectCased(
        c.i,
        isA<int>().having((e) => e.isAscii, 'ASCIIness', c.s),
        i,
        c,
      );
    }
  });
}
