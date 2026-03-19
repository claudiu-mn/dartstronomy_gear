part of 'package:dartstronomy_gear/src/convert/convert.dart';

final SyntaMountResponseCodec syntaMountResponse = SyntaMountResponseCodec();

/// {@macro dartstronomy_gear.src.mounts.synta.SyntaMessages}
@immutable
final class SyntaMountResponseCodec
    extends Codec<Uint8List, SyntaMountResponse> {
  SyntaMountResponseCodec();

  /// Throws [FormatException].
  @override
  SyntaMountResponse encode(Uint8List input) => encoder.convert(input);

  @override
  Uint8List decode(SyntaMountResponse encoded) =>
      throw UnimplementedError(_unsupportedDecodingString);

  @override
  SyntaMountResponseEncoder get encoder => const SyntaMountResponseEncoder();

  @override
  Converter<SyntaMountResponse, Uint8List> get decoder =>
      throw UnimplementedError(_unsupportedDecodingString);

  final _unsupportedDecodingString =
      "Ask $devContactInfo to "
      "implement $SyntaMountResponse decoding!";
}

@immutable
class SyntaMountResponseEncoder
    extends Converter<Uint8List, SyntaMountResponse> {
  const SyntaMountResponseEncoder();

  @override
  SyntaMountResponse convert(Uint8List input) {
    final length = input.length;

    final validResponseLengths = SyntaMessages.validResponseLengths;

    if (validResponseLengths.isEmpty) {
      throw StateError(
        "Ask $devContactInfo to check valid Synta response lengths (they are empty)!",
      );
    }

    if (!validResponseLengths.contains(length)) {
      throw FormatException(
        "$SyntaMountResponseEncoder expected a response that's "
        "${validResponseLengths.prettyEnumeration} bytes long, "
        "but it measures $length bytes!",
      );
    }

    final endIndex = length - 1;

    final lastChar = input[endIndex];

    if (lastChar != SyntaMessages.messageEnd) {
      throw FormatException(
        '$SyntaMountResponseEncoder expected a `carriage return` at the end!',
        input,
        endIndex,
      );
    }

    final firstByte = input[0];

    if (!{
      SyntaMessages.normalResponseStart,
      SyntaMessages.abnormalResponseStart,
    }.contains(firstByte)) {
      throw FormatException(
        '$SyntaMountResponseEncoder encountered an unexpected character!',
        input,
        0,
      );
    }

    final body = <AsciiByte>[];

    for (var i = 1; i < endIndex; i++) {
      final unit = input[i];

      if (!unit.isAscii) {
        throw FormatException(
          '$SyntaMountResponseEncoder encountered a non-ASCII character!',
          input,
          i,
        );
      }

      final asciiByte = AsciiByte(unit);

      final numeralSystem = SyntaMessages.bodyPositionalNumeralSystem;

      if (!numeralSystem.digits.contains(asciiByte.toString())) {
        throw FormatException(
          '$SyntaMountResponseEncoder found the character at offset $i '
          'to not be part of $numeralSystem',
        );
      }

      body.add(asciiByte);
    }

    final bodyLength = body.length;

    if (firstByte == SyntaMessages.normalResponseStart) {
      _throwBodyFormatExceptionIfNecessary(
        NormalSyntaMountResponse,
        bodyLength,
        SyntaMessages.normalResponseBodyLengthRange,
        input,
      );

      return NormalSyntaMountResponse(body: body);
    }

    _throwBodyFormatExceptionIfNecessary(
      AbnormalSyntaMountResponse,
      bodyLength,
      SyntaMessages.abnormalResponseBodyLengthRange,
      input,
    );

    return AbnormalSyntaMountResponse(body: body);
  }
}

extension on SplayTreeSet<int> {
  String get prettyEnumeration {
    if (isEmpty) return '';
    if (length == 1) return '$single';

    final or = ' or ';

    if (length == 2) return '$first$or$last';

    final comma = ', ';

    var string = '';
    var largestStep = -1;
    for (var i = 0; i < length; i++) {
      string += i == 0
          ? ''
          : i == length - 1
          ? comma
          : or;
      final current = elementAt(i);
      string += '$current';
      if (i != 0) largestStep = max(largestStep, current - elementAt(i - 1));
    }

    return largestStep == 1 ? '$first to $last' : string;
  }
}

void _throwBodyFormatExceptionIfNecessary(
  Type responseType,
  int bodyLength,
  IntegerInterval lengthRange,
  Uint8List input,
) {
  if (!bodyLength.isMemberOf(lengthRange)) {
    final typeString = switch (responseType) {
      (== NormalSyntaMountResponse) => 'a normal',
      (== AbnormalSyntaMountResponse) => 'an abnormal',
      _ => throw ArgumentError.value(
        "Ask $devContactInfo to check Synta response types!",
      ),
    };
    throw FormatException(
      "$SyntaMountResponseEncoder expected $typeString response body length of "
      "${lengthRange.toPrettyByteCount()}, not $bodyLength!",
      input,
    );
  }
}

extension on IntegerInterval {
  String toPrettyByteCount() {
    final count = elementCount;
    if (count == 0 || count == double.infinity) {
      throw StateError('Ask $devContactInfo to check Synta responses ($this)!');
    }
    final byteCounts = elements!;
    const singular = 'byte';
    const plural = 'bytes';
    if (count == 1) {
      return switch (byteCounts.single) {
        0 => '0 $plural',
        1 => '1 $singular',
        final n => '$n $plural',
      };
    }
    final first = byteCounts.first;
    final last = byteCounts.last;
    return '$first to $last $plural';
  }
}
