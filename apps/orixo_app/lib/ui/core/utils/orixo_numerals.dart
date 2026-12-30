/// Context-aware numeral formatting for ORIXO-FIT (Modam Pro Standard).
///
/// Rules:
/// 1. When a number has Latin letters adjacent to it (e.g. `3D`, `1RM`, `12.1 MB`,
///    `+120 XP`, `ROM 92°`) OR the string contains NO Persian letters at all
///    (e.g. `3D ✓`, `684 3D`, `15 / 20`, `09123456789`), digits stay **English (0-9)**.
/// 2. When a number is surrounded by / accompanied by Persian words without
///    touching Latin letters (e.g. `684 حرکت 3D`, `ست 3 از 4`, `3 بعدی`),
///    those contextual digits become **Persian (۰-۹)** while `3D` stays `3D`.
abstract final class OrixoNumerals {
  static final RegExp _persianLetter = RegExp(r'[\u0600-\u06FF]');
  static final RegExp _latinLetter = RegExp(r'[A-Za-z]');
  static final RegExp _numberToken = RegExp(r'[0-9]+(?:[.,][0-9]+)?');

  static const List<String> _faDigits = [
    '۰', '۱', '۲', '۳', '۴', '۵', '۶', '۷', '۸', '۹',
  ];

  /// Converts ASCII digits in [input] to Persian digits ONLY where context is Persian.
  static String smartFormat(String input, {bool isPersianLocale = true}) {
    if (!isPersianLocale) return toLatin(input);
    // If there are no Persian letters anywhere in the string, keep digits English.
    if (!_persianLetter.hasMatch(input)) return toLatin(input);

    return input.replaceAllMapped(_numberToken, (match) {
      final token = match.group(0)!;
      final start = match.start;
      final end = match.end;

      // Immediate neighbors (e.g. `3D`, `1RM`, `v2`, `B12`)
      final charBefore = start > 0 ? input[start - 1] : '';
      final charAfter = end < input.length ? input[end] : '';
      if (_latinLetter.hasMatch(charBefore) || _latinLetter.hasMatch(charAfter)) {
        return token;
      }

      // Check nearest non-space/punctuation neighbor on left and right
      // (e.g. `12.1 MB`, `+120 XP`, `80 kg`, `ROM 92°`)
      final prevWordChar = _nearestLetter(input, start - 1, -1);
      final nextWordChar = _nearestLetter(input, end, 1);

      final nearLatin = (prevWordChar != null && _latinLetter.hasMatch(prevWordChar)) ||
          (nextWordChar != null && _latinLetter.hasMatch(nextWordChar));
      final nearPersian = (prevWordChar != null && _persianLetter.hasMatch(prevWordChar)) ||
          (nextWordChar != null && _persianLetter.hasMatch(nextWordChar));

      if (nearLatin && !nearPersian) {
        return token;
      }
      if (nextWordChar != null && _latinLetter.hasMatch(nextWordChar)) {
        return token;
      }
      if (nearPersian) {
        return _toPersianDigits(token);
      }
      return token;
    });
  }

  static String toLatin(String input) {
    final buf = StringBuffer();
    for (final rune in input.runes) {
      if (rune >= 0x06F0 && rune <= 0x06F9) {
        buf.writeCharCode(0x30 + (rune - 0x06F0));
      } else if (rune >= 0x0660 && rune <= 0x0669) {
        buf.writeCharCode(0x30 + (rune - 0x0660));
      } else {
        buf.writeCharCode(rune);
      }
    }
    return buf.toString();
  }

  static String _toPersianDigits(String input) {
    final buf = StringBuffer();
    for (final rune in input.runes) {
      if (rune >= 0x30 && rune <= 0x39) {
        buf.write(_faDigits[rune - 0x30]);
      } else {
        buf.writeCharCode(rune);
      }
    }
    return buf.toString();
  }

  static String? _nearestLetter(String text, int index, int step) {
    var i = index;
    var skipped = 0;
    while (i >= 0 && i < text.length && skipped < 4) {
      final ch = text[i];
      if (_latinLetter.hasMatch(ch) || _persianLetter.hasMatch(ch)) {
        return ch;
      }
      if (ch == '•' || ch == '|' || ch == '(' || ch == ')' || ch == '\n') {
        return null;
      }
      i += step;
      skipped++;
    }
    return null;
  }
}
