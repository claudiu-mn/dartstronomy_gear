import 'package:dartstronomy_gear/src/ascii/ascii_int.dart';
import 'package:meta/meta.dart';

/// A single
/// {@template dartstronomy_gear.src.ascii.AsciiByte}
/// 7-bit ASCII character.
///
/// See [this](https://en.wikipedia.org/wiki/ASCII) for research.
/// {@endtemplate}
@immutable
final class AsciiByte {
  /// [i] must satisfy
  /// {@template dartstronomy_gear.src.ascii.AsciiByte.range}
  /// `0 ≤ i ≤ 127`
  /// {@endtemplate}
  /// .
  AsciiByte(int i) : _int = i {
    if (i.isAscii) return;
    throw ArgumentError.value(
      i,
      'i',
      'expected an `int` in the range [0, 127]!',
    );
  }

  /// [s] must be a single
  /// {@macro dartstronomy_gear.src.ascii.AsciiByte}
  factory AsciiByte.fromString(String s) {
    final codeUnits = s.codeUnits;
    final len = codeUnits.length;
    if (len == 0) {
      throw ArgumentError.value(s, 's', 'is empty');
    } else if (len > 1) {
      throw ArgumentError.value(s, 's', 'has multiple characters ($len)!');
    }
    return AsciiByte(codeUnits.single);
  }

  final int _int;

  /// Returns an integer `i` that satisfies
  /// {@macro dartstronomy_gear.src.ascii.AsciiByte.range}
  /// .
  int toInt() => _int;

  @override
  String toString() => String.fromCharCode(_int);

  @override
  int get hashCode => _int.hashCode;

  @override
  bool operator ==(covariant AsciiByte other) => _int == other._int;
}
