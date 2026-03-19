import 'package:dartstronomy_gear/src/ascii/ascii_byte.dart';
import 'package:dartstronomy_gear/src/math/intervals.dart';
import 'package:dartstronomy_gear/src/mounts/synta/synta_messages.dart';
import 'package:meta/meta.dart';

@immutable
sealed class SyntaMountResponse {
  SyntaMountResponse({required this.body});

  final Iterable<AsciiByte> body;

  @override
  String toString() => '$body';
}

@immutable
final class NormalSyntaMountResponse extends SyntaMountResponse {
  /// {@macro src.mounts.synta.SyntaMessages.normal}
  NormalSyntaMountResponse({required super.body}) {
    _throwContentLengthErrorIfNecessary(
      body,
      SyntaMessages.normalResponseBodyLengthRange,
    );
  }

  @override
  String toString() => '$NormalSyntaMountResponse${super.toString()}';
}

@immutable
final class AbnormalSyntaMountResponse extends SyntaMountResponse {
  /// {@macro src.mounts.synta.SyntaMessages.abnormal}
  AbnormalSyntaMountResponse({required super.body}) {
    _throwContentLengthErrorIfNecessary(
      body,
      SyntaMessages.abnormalResponseBodyLengthRange,
    );
  }

  @override
  String toString() => '$AbnormalSyntaMountResponse${super.toString()}';
}

void _throwContentLengthErrorIfNecessary(
  Iterable<AsciiByte> content,
  IntegerInterval lengthRange,
) {
  if (content.length.isMemberOf(lengthRange)) return;
  throw ArgumentError.value(
    content,
    'content',
    // TODO (claudiu-mn): Simplify this
    'its length (${content.length}) must satisfy the interval $lengthRange',
  );
}
