import 'dart:collection';

import 'package:dartstronomy_gear/src/math/intervals.dart';
import 'package:dartstronomy_gear/src/math/positional_numeral_system.dart';
import 'package:dartstronomy_gear/src/math/positional_numeral_system_symbol_sets.dart';
import 'package:meta/meta.dart';

/// {@template dartstronomy_gear.src.mounts.synta.SyntaMessages}
/// Written according to [this motor controller PDF][sw-comm-pdf]
/// (backed up to this repo in the 'meta' folder) from the
/// [Sky-Watcher application development manuals page][sw-dev-mans].
///
/// **IMPORTANT:**
/// The PDF has contradictory information. The text on page 3 says that a
/// **normal** mount response _body_ contains 1 to 6 bytes, whereas the table on
/// page 4 allows the possibility of 0-length **normal** mount response bodies
/// (an example is the `A`-type response). According to tests on a real mount,
/// the table is correct.
///
/// [sw-comm-pdf]: https://inter-static.skywatcher.com/downloads/skywatcher_motor_controller_command_set.pdf
/// [sw-dev-mans]: https://skywatcher.com/download/manual/application-development/
/// {@endtemplate}
@immutable
final class SyntaMessages {
  SyntaMessages._();

  /// It goes by many names:
  /// ```
  /// String str =  '=';
  ///    int dec =   61;
  ///    int hex = 0x3D;
  /// ```
  static const normalResponseStart = 0x3D;

  /// It goes by many names:
  /// ```
  /// String str =  '!';
  ///    int dec =   33;
  ///    int hex = 0x21;
  /// ```
  static const abnormalResponseStart = 0x21;

  /// It goes by many names:
  /// ```
  /// String str =  ':';
  ///    int dec =   58;
  ///    int hex = 0x3A;
  /// ```
  static const requestStart = 0x3A;

  /// It goes by many names:
  /// ```
  /// String str = '\r';
  ///    int dec =   13;
  ///    int hex = 0x0D;
  /// ```
  static const messageEnd = 0x0D;

  /// {@template src.mounts.synta.SyntaMessages.abnormal}
  /// **Abnormal** Synta response message _bodies_ are precisely 2 bytes long.
  /// {@endtemplate}
  static final abnormalResponseBodyLengthRange =
      IntegerInterval.fromSingletonSet(2);

  /// {@template src.mounts.synta.SyntaMessages.normal}
  /// **Normal** Synta response message _bodies_ are 0 to 6 bytes long.
  /// {@endtemplate}
  static final normalResponseBodyLengthRange = IntegerInterval.closed(0, 6);

  static final validResponseLengths = SplayTreeSet<int>.from({
    //        account for 1 start and 1 end byte, thus the + 2
    ...normalResponseBodyLengthRange.elements!.map((i) => i + 2),
    //         account for 1 start and 1 end bytes, thus the + 2
    ...abnormalResponseBodyLengthRange.elements!.map((i) => i + 2),
  });

  static final bodyPositionalNumeralSystem = PositionalNumeralSystem(
    PositionalNumeralSystemSymbolSets.uppercaseHexadecimal,
    // PositionalNumeralSystemSymbolSets.heartsadecimal,
  );
}
