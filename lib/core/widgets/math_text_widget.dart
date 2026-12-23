import 'package:flutter/material.dart';
import 'package:flutter_math_fork/flutter_math.dart';
import '../utils/text_sanitizer.dart';

class MathTextWidget extends StatelessWidget {
  const MathTextWidget({
    super.key,
    required this.text,
    this.baseStyle,
  });

  final String text;
  final TextStyle? baseStyle;

  @override
  Widget build(BuildContext context) {
    final defaultStyle = baseStyle ??
        Theme.of(context).textTheme.bodyLarge ??
        const TextStyle(fontSize: 15, height: 1.5);
    final lines = text.trim().split('\n');

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: _buildBlocks(context, lines, defaultStyle),
    );
  }

  List<Widget> _buildBlocks(
    BuildContext context,
    List<String> lines,
    TextStyle defaultStyle,
  ) {
    final widgets = <Widget>[];
    for (final rawLine in lines) {
      final line = rawLine.trimRight();
      final trimmed = line.trim();
      if (trimmed.isEmpty) {
        widgets.add(const SizedBox(height: 8));
        continue;
      }

      if (trimmed.startsWith(r'$$') &&
          trimmed.endsWith(r'$$') &&
          trimmed.length > 4) {
        final tex = trimmed
            .substring(2, trimmed.length - 2)
            .trim()
            .replaceAll('*', r' \times ')
            .replaceAll('#', '');
        widgets.add(
          Container(
            width: double.infinity,
            margin: const EdgeInsets.symmetric(vertical: 8),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.07),
              borderRadius: BorderRadius.circular(12),
            ),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Math.tex(
                tex,
                textStyle: defaultStyle.copyWith(fontSize: 16),
                onErrorFallback: (_) => Text(
                  TextSanitizer.clean(tex),
                  style: defaultStyle,
                ),
              ),
            ),
          ),
        );
        continue;
      }

      if (trimmed == '---') {
        widgets.add(const Divider(height: 20));
        continue;
      }

      if (trimmed.startsWith('Judul: ') || trimmed.startsWith('# ')) {
        final content = trimmed.startsWith('Judul: ')
            ? trimmed.substring(7)
            : trimmed.substring(2);
        widgets.add(
          Padding(
            padding: const EdgeInsets.only(top: 6, bottom: 4),
            child: _buildRichLine(
              TextSanitizer.clean(content),
              Theme.of(context).textTheme.headlineSmall ??
                  defaultStyle.copyWith(fontSize: 20, fontWeight: FontWeight.w700),
            ),
          ),
        );
        continue;
      }
      if (trimmed.startsWith('Bagian: ') || trimmed.startsWith('## ')) {
        final content = trimmed.startsWith('Bagian: ')
            ? trimmed.substring(8)
            : trimmed.substring(3);
        widgets.add(
          Padding(
            padding: const EdgeInsets.only(top: 12, bottom: 4),
            child: _buildRichLine(
              TextSanitizer.clean(content),
              Theme.of(context).textTheme.titleLarge ??
                  defaultStyle.copyWith(fontSize: 17, fontWeight: FontWeight.w700),
            ),
          ),
        );
        continue;
      }
      if (trimmed.startsWith('Subbagian: ') || trimmed.startsWith('### ')) {
        final content = trimmed.startsWith('Subbagian: ')
            ? trimmed.substring(11)
            : trimmed.substring(4);
        widgets.add(
          Padding(
            padding: const EdgeInsets.only(top: 10, bottom: 4),
            child: _buildRichLine(
              TextSanitizer.clean(content),
              Theme.of(context).textTheme.titleMedium ??
                  defaultStyle.copyWith(fontSize: 16, fontWeight: FontWeight.w700),
            ),
          ),
        );
        continue;
      }

      if (trimmed.startsWith('> ')) {
        final calloutText = TextSanitizer.clean(trimmed.substring(2));
        widgets.add(
          Container(
            width: double.infinity,
            margin: const EdgeInsets.symmetric(vertical: 6),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color:
                  Theme.of(context).colorScheme.tertiary.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(12),
              border: Border(
                left: BorderSide(
                  color: Theme.of(context).colorScheme.tertiary,
                  width: 4,
                ),
              ),
            ),
            child: _buildRichLine(calloutText, defaultStyle),
          ),
        );
        continue;
      }

      widgets.add(
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 2),
          child: _buildRichLine(TextSanitizer.clean(line), defaultStyle),
        ),
      );
    }
    return widgets;
  }

  Widget _buildRichLine(String line, TextStyle style) {
    final spans = <InlineSpan>[];
    final mathRegex = RegExp(r'\$(.+?)\$');
    int lastEnd = 0;

    for (final match in mathRegex.allMatches(line)) {
      if (match.start > lastEnd) {
        spans.add(
          TextSpan(
            text: line.substring(lastEnd, match.start),
            style: style,
          ),
        );
      }
      final tex = (match.group(1) ?? '')
          .replaceAll('*', r' \times ')
          .replaceAll('#', '');
      spans.add(
        WidgetSpan(
          alignment: PlaceholderAlignment.middle,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 2),
            child: Math.tex(
              tex,
              textStyle: style,
              onErrorFallback: (_) => Text(
                TextSanitizer.clean(tex),
                style: style,
              ),
            ),
          ),
        ),
      );
      lastEnd = match.end;
    }

    if (lastEnd < line.length) {
      spans.add(
        TextSpan(
          text: line.substring(lastEnd),
          style: style,
        ),
      );
    }

    return Text.rich(TextSpan(children: spans));
  }
}
