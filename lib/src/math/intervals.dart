import 'package:collection/collection.dart';

final class IntegerInterval extends Interval {
  /// {@template dartstronomy_gear.src.math.Interval.doubles}
  /// Supplied [double]s will be truncated to [int]s.
  /// {@endtemplate}
  IntegerInterval._(super._infimumEndpoint, super._supremumEndpoint);

  /// {@macro dartstronomy_gear.src.math.Interval.emptySet}
  IntegerInterval.fromTheEmptySet() : super.open(0, 0);

  /// {@macro dartstronomy_gear.src.math.Interval.fromTheSingletonSet}
  ///
  /// {@macro dartstronomy_gear.src.math.Interval.doubles}
  IntegerInterval.fromSingletonSet(super.value) : super.fromTheSingletonSet();

  /// {@macro dartstronomy_gear.src.math.Interval.closed}
  ///
  /// {@macro dartstronomy_gear.src.math.Interval.doubles}
  IntegerInterval.closed(super.infimum, super.supremum) : super.closed();

  /// {@macro dartstronomy_gear.src.math.Interval.open}
  ///
  /// {@macro dartstronomy_gear.src.math.Interval.doubles}
  IntegerInterval.open(super.infimum, super.supremum) : super.open();

  /// {@macro dartstronomy_gear.src.math.Interval.halfOpenInfimum}
  ///
  /// {@macro dartstronomy_gear.src.math.Interval.doubles}
  IntegerInterval.openInfimum(super.infimum, super.supremum)
    : super.halfOpenInfimum();

  /// {@macro dartstronomy_gear.src.math.Interval.halfOpenSupremum}
  ///
  /// {@macro dartstronomy_gear.src.math.Interval.doubles}
  IntegerInterval.openSupremum(super.infimum, super.supremum)
    : super.halfOpenSupremum();

  @override
  num get _infimumValue => _truncateIfFinite(_infimumEndpoint.$1);
  @override
  num get _supremumValue => _truncateIfFinite(_supremumEndpoint.$1);

  num _truncateIfFinite(num n) => n.isFinite ? n.truncate() : n;

  // TODO (claudiu-mn): Is there a case where infinities are involved?
  // TODO (claudiu-mn): Can the Set be lazy?
  /// The set of all integers contained within this.
  /// Will be `null` if [isBounded] is `false`.
  Set<int>? get elements => !isBounded
      ? null
      : Set.of(
          Iterable<int>.generate(
            elementCount.truncate(),
            (i) =>
                _infimumEndpoint.$1.truncate() +
                i +
                (_infimumEndpoint.$2 == _EndpointBelonging.included ? 0 : 1),
          ),
        );

  @override
  num get _boundedMultipleElementCount =>
      (_supremumEndpoint.$1.toInt() - _infimumEndpoint.$1.toInt() + 1) -
      (_infimumEndpoint.$2 == _EndpointBelonging.excluded ? 1 : 0) -
      (_supremumEndpoint.$2 == _EndpointBelonging.excluded ? 1 : 0);

  @override
  bool contains(num n) {
    if (!super.contains(n)) return false;
    if (n.isInfinite) return true;
    return n.truncate() == n;
  }

  IntegerInterval get _normalized {
    if (isClosed) return this;
    if (elementCount == 0) return this;

    final normalizedInfimum =
        _infimumValue.isFinite &&
            _infimumEndpoint.$2 == _EndpointBelonging.excluded
        ? (_infimumValue + 1, _EndpointBelonging.included)
        : _infimumEndpoint;

    final normalizedSupremum =
        _supremumValue.isFinite &&
            _supremumEndpoint.$2 == _EndpointBelonging.excluded
        ? (_supremumValue - 1, _EndpointBelonging.included)
        : _supremumEndpoint;

    return IntegerInterval._(normalizedInfimum, normalizedSupremum);
  }

  @override
  String get _superSetSymbol => 'ℤ';

  @override
  Iterable<_IntervalEndpoint> get _equalityEndpoints {
    final normalized = _normalized;
    return [
      normalized._infimumEndpoint,
      normalized._supremumEndpoint,
      // HACK (claudiu-mn): To distinguish IntegerInterval from DoubleInterval
      (double.nan, _EndpointBelonging.excluded),
    ];
  }
}

final class DoubleInterval extends Interval {
  /// {@macro dartstronomy_gear.src.math.Interval.emptySet}
  DoubleInterval.fromTheEmptySet() : super.open(0, 0);

  /// {@macro dartstronomy_gear.src.math.Interval.fromTheSingletonSet}
  DoubleInterval.fromTheSingletonSet(super.value) : super.fromTheSingletonSet();

  /// {@macro dartstronomy_gear.src.math.Interval.closed}
  DoubleInterval.closed(super.infimum, super.supremum) : super.closed();

  /// {@macro dartstronomy_gear.src.math.Interval.open}
  DoubleInterval.open(super.infimum, super.supremum) : super.open();

  /// {@macro dartstronomy_gear.src.math.Interval.halfOpenInfimum}
  DoubleInterval.halfOpenInfimum(super.infimum, super.supremum)
    : super.halfOpenInfimum();

  /// {@macro dartstronomy_gear.src.math.Interval.halfOpenSupremum}
  DoubleInterval.halfOpenSupremum(super.infimum, super.supremum)
    : super.halfOpenSupremum();

  @override
  num get _boundedMultipleElementCount => double.infinity;

  @override
  String get _superSetSymbol => 'ℝ';
}

enum _EndpointBelonging { included, excluded }

typedef _IntervalEndpoint = (num, _EndpointBelonging);

abstract final class Interval {
  /// {@template dartstronomy_gear.src.math.Interval.emptySet}
  /// `∅` (the empty set) is yielded by an open interval with the same value
  /// for the infimum and supremum.
  /// {@endtemplate}
  Interval(this._infimumEndpoint, this._supremumEndpoint);

  /// {@template dartstronomy_gear.src.math.Interval.fromTheSingletonSet}
  /// Constructs a closed interval containing [value] as the single number.
  /// {@endtemplate}
  Interval.fromTheSingletonSet(num value)
    : _infimumEndpoint = (value, _EndpointBelonging.included),
      _supremumEndpoint = (value, _EndpointBelonging.included) {
    _throwIfNecessary(_infimumEndpoint, _supremumEndpoint);
  }

  /// {@template dartstronomy_gear.src.math.Interval.closed}
  /// Constructs a closed interval (**includes** both the [infimum] and [supremum]).
  ///
  /// [infimum] must be less than or equal to [supremum].
  /// {@endtemplate}
  Interval.closed(num infimum, num supremum)
    : _infimumEndpoint = (infimum, _EndpointBelonging.included),
      _supremumEndpoint = (supremum, _EndpointBelonging.included) {
    _throwIfNecessary(_infimumEndpoint, _supremumEndpoint);
  }

  /// {@template dartstronomy_gear.src.math.Interval.open}
  /// Creates an open interval (**excludes** both the [infimum] and [supremum]).
  ///
  /// [infimum] must be less than or equal to [supremum].
  /// {@endtemplate}
  Interval.open(num infimum, num supremum)
    : _infimumEndpoint = (infimum, _EndpointBelonging.excluded),
      _supremumEndpoint = (supremum, _EndpointBelonging.excluded) {
    _throwIfNecessary(_infimumEndpoint, _supremumEndpoint);
  }

  /// {@template dartstronomy_gear.src.math.Interval.halfOpenInfimum}
  /// Constructs a half-open interval that **excludes** the [infimum]
  /// and **includes** the [supremum].
  ///
  /// [infimum] and [supremum] must not be equal.
  /// {@endtemplate}
  Interval.halfOpenInfimum(num infimum, num supremum)
    : _infimumEndpoint = (infimum, _EndpointBelonging.excluded),
      _supremumEndpoint = (supremum, _EndpointBelonging.included) {
    _throwIfNecessary(_infimumEndpoint, _supremumEndpoint);
  }

  /// {@template dartstronomy_gear.src.math.Interval.halfOpenSupremum}
  /// Constructs a half-open interval that **includes** the [infimum]
  /// and excludes the [supremum].
  ///
  /// [infimum] and [supremum] must not be equal.
  /// {@endtemplate}
  Interval.halfOpenSupremum(num infimum, num supremum)
    : _infimumEndpoint = (infimum, _EndpointBelonging.included),
      _supremumEndpoint = (supremum, _EndpointBelonging.excluded) {
    _throwIfNecessary(_infimumEndpoint, _supremumEndpoint);
  }

  final _IntervalEndpoint _infimumEndpoint;
  final _IntervalEndpoint _supremumEndpoint;

  num get _infimumValue => _infimumEndpoint.$1;
  num get _supremumValue => _supremumEndpoint.$1;

  bool get _areEndpointsOfEqualValue => _infimumValue == _supremumValue;

  /// Returns:
  /// - `true` when _both_ endpoints have [_EndpointBelonging.included]
  /// - `false` when _any_ endpoint has [_EndpointBelonging.excluded]
  bool get isClosed =>
      (_infimumEndpoint.$2 == _EndpointBelonging.included) &&
      (_supremumEndpoint.$2 == _EndpointBelonging.included);

  bool contains(num n) {
    switch (_infimumEndpoint.$2) {
      case _EndpointBelonging.included:
        if (n < _infimumValue) return false;
        break;

      case _EndpointBelonging.excluded:
        if (n <= _infimumValue) return false;
        break;
    }

    switch (_supremumEndpoint.$2) {
      case _EndpointBelonging.included:
        if (n > _supremumValue) return false;
        break;

      case _EndpointBelonging.excluded:
        if (n >= _supremumValue) return false;
        break;
    }

    return true;
  }

  bool get isBounded => _infimumValue.isFinite && _supremumValue.isFinite;

  num get _boundedMultipleElementCount;

  num get elementCount {
    if (!isBounded) return double.infinity;
    if (_areEndpointsOfEqualValue) return isClosed ? 1 : 0;
    return _boundedMultipleElementCount;
  }

  String get _superSetSymbol;

  bool get _equalsSuperSet =>
      _infimumValue == double.negativeInfinity &&
      _infimumEndpoint.$2 == _EndpointBelonging.included &&
      _supremumValue == double.infinity &&
      _supremumEndpoint.$2 == _EndpointBelonging.included;

  @override
  String toString() {
    final infStr = _getNumberString(_infimumValue);
    final infSym = switch (_infimumEndpoint.$2) {
      _EndpointBelonging.included => '[',
      _EndpointBelonging.excluded => '(',
    };

    final supStr = _getNumberString(_supremumValue);
    final supSym = switch (_supremumEndpoint.$2) {
      _EndpointBelonging.included => ']',
      _EndpointBelonging.excluded => ')',
    };

    final relationSymbol = _equalsSuperSet ? '=' : '⊂';

    return '$infSym$infStr … $supStr$supSym $relationSymbol $_superSetSymbol';
  }

  Iterable<_IntervalEndpoint> get _equalityEndpoints => [
    _infimumEndpoint,
    _supremumEndpoint,
  ];

  Iterable<Object?> get _equalityIterable => switch (elementCount) {
    0 => [],
    1 => [
      _infimumEndpoint.$2 == _EndpointBelonging.included
          ? _infimumValue
          : _supremumValue,
    ],
    _ => _equalityEndpoints,
  };

  @override
  int get hashCode => IterableEquality<Object?>().hash(_equalityIterable);

  @override
  bool operator ==(Object other) {
    if (other is! Interval) return false;
    return IterableEquality<Object?>().equals(
      _equalityIterable,
      other._equalityIterable,
    );
  }
}

/// [infimum]'s value must be less than or equal to [supremum]'s.
/// {@template dartstronomy_gear.src.math.Interval.belongings}
/// If they are equal in value, they must have the same [_EndpointBelonging]s.
/// {@endtemplate}
///
/// See [this](https://en.wikipedia.org/wiki/Interval_(mathematics)#Definitions_and_terminology)
/// for research.
void _throwIfNecessary(_IntervalEndpoint infimum, _IntervalEndpoint supremum) {
  if (infimum.$1.isNaN) {
    throw ArgumentError.value(infimum, 'infimum', '$infimum is not a number!');
  } else if (supremum.$1.isNaN) {
    throw ArgumentError.value(
      supremum,
      'supremum',
      '$supremum is not a number!',
    );
  } else if (infimum.$1 > supremum.$1) {
    throw ArgumentError.value(
      infimum,
      'infimum',
      '$infimum must be less than or equal to supremum $supremum!',
    );
  } else if (infimum.$1 == supremum.$1 && infimum.$2 != supremum.$2) {
    throw ArgumentError(
      "The same value (${infimum.$1}) can't be simultaneously included and excluded!",
    );
  }
}

String _getNumberString(num n) {
  if (n.isInfinite) return '${n.isNegative ? '-' : ''}∞';
  var string = n.toString();
  if (string.endsWith('.0')) string = string.substring(0, string.length - 2);
  return string;
}

extension IntervalsOfNums on num {
  bool isMemberOf(Interval interval) => interval.contains(this);
}
