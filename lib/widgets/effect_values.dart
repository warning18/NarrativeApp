// The effect values of the weather and the like in colour and bold (the
// user's note 24 of 9 December: "Color and bold the positive and negative
// effect value"): a rise ("+20%") in green, a drop ("−30%") in red, the words
// round it left as they are ("Fire", "Water"). One scan of the text for a
// signed percentage, so the floor's weather tag, the arrival pop-in and any
// line that carries one read the same way.
import 'package:flutter/material.dart';

/// A rise, a drop: Apollo's green and red, bright enough on the dark cards.
const Color effectRiseColor = Color(0xFFA8CA58);
const Color effectDropColor = Color(0xFFCF573C);

final RegExp _signedPercent = RegExp(
  r'[+−\-–][\s \u202f]?\d+(?:[.,]\d+)?[\s \u202f]?%',
);

/// [text] as spans: each signed percentage bold, green for a rise (+) and red
/// for a drop (−, the minus sign or a hyphen), the rest in [base].
List<InlineSpan> effectValueSpans(String text, TextStyle? base) {
  final spans = <InlineSpan>[];
  var at = 0;
  for (final m in _signedPercent.allMatches(text)) {
    if (m.start > at) {
      spans.add(TextSpan(text: text.substring(at, m.start), style: base));
    }
    final rise = text[m.start] == '+';
    spans.add(
      TextSpan(
        text: m.group(0),
        style: (base ?? const TextStyle()).copyWith(
          color: rise ? effectRiseColor : effectDropColor,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
    at = m.end;
  }
  if (at < text.length) {
    spans.add(TextSpan(text: text.substring(at), style: base));
  }
  return spans;
}

/// A text whose signed percentages are coloured and bold.
class EffectValueText extends StatelessWidget {
  const EffectValueText(
    this.text, {
    super.key,
    this.style,
    this.textAlign,
    this.maxLines,
    this.overflow,
  });

  final String text;
  final TextStyle? style;
  final TextAlign? textAlign;
  final int? maxLines;
  final TextOverflow? overflow;

  @override
  Widget build(BuildContext context) => Text.rich(
        TextSpan(children: effectValueSpans(text, style)),
        textAlign: textAlign,
        maxLines: maxLines,
        overflow: overflow,
      );
}
