class TextSanitizer {
  TextSanitizer._();

  static final RegExp _mathSegmentPattern = RegExp(
    r'(\$\$[\s\S]+?\$\$|\$[^$\n]+?\$)',
  );

  static String clean(String input) {
    if (input.isEmpty) return input;

    final buffer = StringBuffer();
    int lastEnd = 0;

    for (final match in _mathSegmentPattern.allMatches(input)) {
      if (match.start > lastEnd) {
        buffer.write(_cleanNonMath(input.substring(lastEnd, match.start)));
      }
      final mathBlock = match.group(0)!;
      buffer.write(mathBlock.replaceAll('*', r' \times '));
      lastEnd = match.end;
    }

    if (lastEnd < input.length) {
      buffer.write(_cleanNonMath(input.substring(lastEnd)));
    }

    return buffer.toString().trim();
  }

  static String _cleanNonMath(String raw) {
    final lines = raw.split('\n');
    final cleanedLines = <String>[];

    for (final rawLine in lines) {
      var line = rawLine;

      line = line.replaceFirst(RegExp(r'^\s*#{1,6}\s*'), '');

      line = line.replaceFirst(RegExp(r'^(\s*)\*\s+'), r'$1• ');

      line = line.replaceAllMapped(
        RegExp(r'(\w|\))\s*\*\s*(\w|\()'),
        (m) => '${m.group(1)} × ${m.group(2)}',
      );

      line = line.replaceAllMapped(
        RegExp(r'\*\*(.+?)\*\*'),
        (m) => m.group(1) ?? '',
      );
      line = line.replaceAllMapped(
        RegExp(r'\*([^*\n]+?)\*'),
        (m) => m.group(1) ?? '',
      );

      line = line.replaceAll('*', '').replaceAll('#', '');

      cleanedLines.add(line);
    }

    return cleanedLines.join('\n');
  }
}
