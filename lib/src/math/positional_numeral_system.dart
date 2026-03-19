import 'package:meta/meta.dart';

@immutable
final class PositionalNumeralSystem<N> {
  /// [digits] must have at least 2 elements.
  PositionalNumeralSystem(this.digits) {
    if (digits.length < 2) {
      throw ArgumentError.value(
        digits,
        'digits',
        'must have at least 2 elements',
      );
    }
  }

  final Set<N> digits;

  /// Returns the number of the unique digits in this system. Another name for
  /// it is "the base".
  int get radix => digits.length;

  @override
  String toString() => '⟨${PositionalNumeralSystem<N>} (base-$radix) $digits⟩';
}
