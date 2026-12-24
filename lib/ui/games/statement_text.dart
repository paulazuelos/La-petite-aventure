import 'package:material_ui/material_ui.dart';

import '../shared/typography.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme.dart';

/// Texte à lire. `*mot*` est mis en valeur, `_` devient une case à compléter.
class StatementText extends StatelessWidget {
  const StatementText(
    this.text, {
    super.key,
    this.fontSize = 28,
    this.align = TextAlign.center,
    this.filled,
  });

  final String text;
  final double fontSize;
  final TextAlign align;

  /// Réponse en cours de saisie, écrite dans la case.
  final String? filled;

  @override
  Widget build(BuildContext context) {
    final style = readingStyle.copyWith(fontSize: fontSize);
    final spans = <InlineSpan>[];
    var strong = false;
    for (final part in splitKeeping(
      _keepTogether(frenchSpaces(text)),
      RegExp('[*_]'),
    )) {
      if (part == '*') {
        strong = !strong;
      } else if (part == '_') {
        spans.add(
          WidgetSpan(
            alignment: PlaceholderAlignment.middle,
            child: Container(
              constraints: BoxConstraints(
                minWidth: fontSize * 1.9,
                minHeight: fontSize * 1.5,
              ),
              margin: const EdgeInsets.symmetric(horizontal: 3, vertical: 2),
              padding: const EdgeInsets.symmetric(horizontal: 8),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: const Color(0xFF1F6FD1), width: 3),
              ),
              child: Text(
                filled ?? '',
                textAlign: TextAlign.center,
                style: style.copyWith(fontWeight: FontWeight.w700),
              ),
            ),
          ),
        );
      } else {
        spans.add(
          TextSpan(
            text: part,
            style: strong
                ? const TextStyle(
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF7A3FC4),
                    decoration: TextDecoration.underline,
                    decorationThickness: 2,
                    decorationColor: AppColors.star,
                  )
                : null,
          ),
        );
      }
    }
    return Text.rich(
      TextSpan(children: spans, style: style),
      textAlign: align,
    );
  }
}

/// « a-t-il », « prends-tu » ne se coupent pas en fin de ligne.
String _keepTogether(String text) => text.replaceAllMapped(
  RegExp(r'-(t-)?(il|elle|on|ils|elles|tu|vous|je|nous|ce)\b'),
  (m) => m[0]!.replaceAll('-', '\u2011'),
);

/// Découpe [text] en gardant les séparateurs.
List<String> splitKeeping(String text, RegExp separator) {
  final parts = <String>[];
  var start = 0;
  for (final match in separator.allMatches(text)) {
    if (match.start > start) parts.add(text.substring(start, match.start));
    parts.add(match[0]!);
    start = match.end;
  }
  if (start < text.length) parts.add(text.substring(start));
  return parts;
}
