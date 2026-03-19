import 'dart:typed_data';

import 'package:dartstronomy_gear/src/ascii/ascii_byte.dart';
import 'package:dartstronomy_gear/src/convert/convert.dart';
import 'package:dartstronomy_gear/src/mounts/synta/synta_mount_response.dart';
import 'package:test/test.dart';

import '../../expect_cased.dart';

void main() {
  test('[SyntaMountResponseCodec.encode]', () {
    var cases = <_Case>[
      ('=\r', _m(isA<NormalSyntaMountResponse>(), body: '')),
      ('=3\r', _m(isA<NormalSyntaMountResponse>(), body: '3')),
      ('', throwsFormatException),
      ('!', throwsFormatException),
      ('!0', throwsFormatException),
      ('!\r', throwsFormatException),
      ('=4C70\r', _m(isA<NormalSyntaMountResponse>(), body: '4C70')),
      ('!Fé\r', throwsFormatException),
      ('!56\r', _m(isA<AbnormalSyntaMountResponse>(), body: '56')),
      ('!Fer\r', throwsFormatException),
      ('\r', throwsFormatException),
    ];

    for (var i = 0; i < cases.length; i++) {
      final c = cases[i];

      final actual = switch (c.$2) {
        throwsFormatException => () => c.toSyntaMountResponse(),
        (TypeMatcher<SyntaMountResponse> _) => c.toSyntaMountResponse(),
        _ => throw UnimplementedError("No supported $TypeMatcher at index $i!"),
      };

      expectCased(actual, c.$2, i);
    }
  });
}

typedef _Case = (String, Matcher);

extension on _Case {
  /// Throws [FormatException]
  SyntaMountResponse toSyntaMountResponse() =>
      syntaMountResponse.encode(Uint8List.fromList($1.codeUnits));
}

TypeMatcher<SyntaMountResponse> _m(
  TypeMatcher<SyntaMountResponse> isMatcher, {
  required String body,
}) => isMatcher.having(
  (r) => r.body,
  'content',
  body.codeUnits.map((b) => AsciiByte(b)),
);
