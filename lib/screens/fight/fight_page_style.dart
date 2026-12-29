// The colours and the words' style of the Tower's and the Descent's fight page
// (UX-2's page, UX-3's parts, the giants' page): every colour two of them draw
// with lives here, nowhere else as a literal (palette_test).
import 'package:flutter/material.dart';

const fxBlood = Color(0xFF461014);
const fxOutline = Color(0xFF08080C);
const fxRed = Color(0xFFCD2828);
const fxRedPale = Color(0xFFE79090);
const fxBacking = Color(0x99101014);
const fxPaper = Color(0xFFECE4D0);
const fxShadow = Color(0xFF0A0A0E);
const fxGuard = Color(0xFF468CEB);
const fxAffliction = Color(0xFFEE8C28);
const fxWindUp = Color(0xFFFFB36B);
const fxSkyText = Color(0xFFB6DCF2);

/// The page's words: PixelifySans, an outline of [fxShadow] so they read on
/// any sky.
TextStyle fightText(double size, Color color) => TextStyle(
        fontFamily: 'PixelifySans',
        fontSize: size,
        color: color,
        fontWeight: FontWeight.w600,
        shadows: const [
          Shadow(color: fxShadow, offset: Offset(1, 0)),
          Shadow(color: fxShadow, offset: Offset(-1, 0)),
          Shadow(color: fxShadow, offset: Offset(0, 1)),
          Shadow(color: fxShadow, offset: Offset(0, -1)),
        ]);
