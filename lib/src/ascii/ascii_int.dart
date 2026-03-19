const int _asciiMask = 0x7F;

extension AsciiInt on int {
  bool get isAscii {
    // Got this check and the mask from [_SimpleAsciiDecoderSink].
    // You can find it by importing 'dart:convert', going to the 'ascii.dart' file,
    // then scrolling towards the end of it (as of Dart 3.9.0).
    return (this & ~_asciiMask) == 0;
  }
}
