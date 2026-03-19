import 'package:dartstronomy_gear/src/math/intervals.dart';
import 'package:test/test.dart';

import '../../expect_cased.dart';

void main() {
  group('Interval constructors', () {
    test('fromTheEmptySet', () {
      final cases = [
        (IntegerInterval.fromTheEmptySet(), returnsNormally),
        (DoubleInterval.fromTheEmptySet(), returnsNormally),
      ];

      for (var i = 0; i < cases.length; i++) {
        final c = cases[i];
        expectCased(() => c.$1, c.$2, i);
      }
    });

    test('fromSingletonSet', () {
      final cases = [
        (-4234, returnsNormally),
        (-0, returnsNormally),
        (5.0, returnsNormally),
        (double.infinity, returnsNormally),
        (double.negativeInfinity, returnsNormally),
        (-double.infinity, returnsNormally),
        (-double.negativeInfinity, returnsNormally),
        (6, returnsNormally),
        (double.nan, throwsArgumentError),
      ];

      for (var i = 0; i < cases.length; i++) {
        final c = cases[i];
        expectCased(() => IntegerInterval.fromSingletonSet(c.$1), c.$2, i);
        expectCased(() => DoubleInterval.fromTheSingletonSet(c.$1), c.$2, i);
      }
    });

    test('closed', () {
      final cases = [
        (60, -4234, throwsArgumentError),
        (-0, 0, returnsNormally),
        (5.0, 5.0, returnsNormally),
        (double.infinity, double.negativeInfinity, throwsArgumentError),
        (double.negativeInfinity, double.negativeInfinity, returnsNormally),
        (-double.infinity, -double.negativeInfinity, returnsNormally),
        (345, -double.negativeInfinity, returnsNormally),
        (6.0, 432, returnsNormally),
        (double.nan, 23, throwsArgumentError),
      ];

      for (var i = 0; i < cases.length; i++) {
        final c = cases[i];
        expectCased(() => IntegerInterval.closed(c.$1, c.$2), c.$3, i);
        expectCased(() => DoubleInterval.closed(c.$1, c.$2), c.$3, i);
      }
    });

    test('open', () {
      final cases = [
        (60, -4234, throwsArgumentError),
        (-0, 0, returnsNormally),
        (5.0, 5.0, returnsNormally),
        (double.infinity, double.negativeInfinity, throwsArgumentError),
        (double.negativeInfinity, double.negativeInfinity, returnsNormally),
        (-double.infinity, -double.negativeInfinity, returnsNormally),
        (345, -double.negativeInfinity, returnsNormally),
        (6.0, 432, returnsNormally),
        (double.minPositive, double.nan, throwsArgumentError),
      ];

      for (var i = 0; i < cases.length; i++) {
        final c = cases[i];
        expectCased(() => IntegerInterval.open(c.$1, c.$2), c.$3, i);
        expectCased(() => DoubleInterval.open(c.$1, c.$2), c.$3, i);
      }
    });

    test('openInfimum', () {
      final cases = [
        (60, -4234, throwsArgumentError),
        (-0, 0, throwsArgumentError),
        (5.0, 5.0, throwsArgumentError),
        (double.infinity, double.negativeInfinity, throwsArgumentError),
        (double.negativeInfinity, double.negativeInfinity, throwsArgumentError),
        (-double.infinity, -double.negativeInfinity, returnsNormally),
        (345, -double.negativeInfinity, returnsNormally),
        (6.0, 432, returnsNormally),
        (double.nan, 123, throwsArgumentError),
      ];

      for (var i = 0; i < cases.length; i++) {
        final c = cases[i];
        expectCased(() => IntegerInterval.openInfimum(c.$1, c.$2), c.$3, i);
        expectCased(() => DoubleInterval.halfOpenInfimum(c.$1, c.$2), c.$3, i);
      }
    });

    test('openSupremum', () {
      final cases = [
        (60, -4234, throwsArgumentError),
        (-0, 0, throwsArgumentError),
        (5.0, 5.0, throwsArgumentError),
        (double.infinity, double.negativeInfinity, throwsArgumentError),
        (double.negativeInfinity, double.negativeInfinity, throwsArgumentError),
        (-double.infinity, -double.negativeInfinity, returnsNormally),
        (345, -double.negativeInfinity, returnsNormally),
        (6.0, 432, returnsNormally),
        (double.nan, double.nan, throwsArgumentError),
      ];

      for (var i = 0; i < cases.length; i++) {
        final c = cases[i];
        expectCased(() => IntegerInterval.openInfimum(c.$1, c.$2), c.$3, i);
        expectCased(() => DoubleInterval.halfOpenInfimum(c.$1, c.$2), c.$3, i);
      }
    });
  });

  test('[Interval.contains]', () {
    final cases = [
      (DoubleInterval.closed(0, 0), double.minPositive, false),
      (IntegerInterval.fromSingletonSet(14.3), 14, true),
      (
        IntegerInterval.closed(double.negativeInfinity, double.infinity),
        double.maxFinite,
        false,
      ),
      (
        IntegerInterval.open(double.negativeInfinity, double.infinity),
        double.infinity,
        false,
      ),
    ];

    for (var i = 0; i < cases.length; i++) {
      final c = cases[i];
      expectCased(
        c.$1,
        isA<Interval>().having(
          (e) => e.contains(c.$2),
          'containing ${c.$2}',
          c.$3,
        ),
        i,
      );
    }
  });

  test('Interval equality', () {
    final cases = [
      (
        DoubleInterval.open(-double.infinity, double.infinity),
        DoubleInterval.closed(double.negativeInfinity, double.infinity),
        false,
      ),
      (
        IntegerInterval.openInfimum(2, 3),
        DoubleInterval.fromTheSingletonSet(3),
        true,
      ),
      (DoubleInterval.open(5.4, 5.4), DoubleInterval.fromTheEmptySet(), true),
      (
        DoubleInterval.halfOpenSupremum(34, double.infinity),
        IntegerInterval.openSupremum(34, double.infinity),
        false,
      ),
      (IntegerInterval.openSupremum(0, 1), DoubleInterval.closed(0, 0), true),
      (
        DoubleInterval.open(double.negativeInfinity, double.infinity),
        IntegerInterval.closed(-double.infinity, double.infinity),
        false,
      ),
      (
        IntegerInterval.openInfimum(-234, 76243),
        IntegerInterval.openSupremum(-233, 76244),
        true,
      ),
      (IntegerInterval.closed(30, 90), IntegerInterval.open(29, 91), true),
      (
        IntegerInterval.closed(-double.infinity, double.infinity),
        IntegerInterval.closed(double.negativeInfinity, double.infinity),
        true,
      ),
    ];

    for (var i = 0; i < cases.length; i++) {
      final c = cases[i];
      expectCased(c.$1, c.$3 ? c.$2 : isNot(c.$2), i);
    }
  });
}
