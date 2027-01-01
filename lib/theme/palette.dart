// The game's shared colours (v1.885): every colour that two or more files
// drew with, in one place, with the hex it always had. The eight semantic
// tokens of the theme (`InkColors`, dark and light) come first and are the
// source of the theme's values; the others are named by hue and lightness
// (`amber77` is a warm yellow at 77% lightness), a name to rename the day a
// colour gets a role. A colour only one painter uses stays beside it.
import 'package:flutter/material.dart' show Colors, MaterialColor;
import 'package:flutter/painting.dart';

abstract final class Palette {
  Palette._();

  // --- tokens
  static const Color bloodLight = Color(0xFFA5302A);
  static const Color emberLight = Color(0xFFA84E12);
  static const Color tideLight = Color(0xFF226565);
  static const Color healLight = Color(0xFF3D7A2C);
  static const Color seamLight = Color(0xFFCFC4AE);

  /// The pale shell of the shared pixel palette (the flat city plans' land
  /// on Parchment, a ship's side).
  static const Color shell = Color(0xFFE8E0C8);
  static const Color ashLight = Color(0xFF6B6356);
  static const Color ashDark = Color(0xFFA8A194);
  static const Color bloodDark = Color(0xFFD9544D);
  static const Color emberDark = Color(0xFFE0762B);
  static const Color goldDark = Color(0xFFF2C14E);
  static const Color goldLight = Color(0xFF8A5A00);

  /// Apollo's darkest ink and its cream (docs/art/palette-apollo.md): the
  /// outline and the light text of the card and block pieces.
  static const Color apolloOutline = Color(0xFF090A14);
  static const Color apolloCream = Color(0xFFEBEDE9);

  /// More of Apollo's (the fight's effect words, effect_word.dart): the navy
  /// ink of the cold words, the sand and the sky of a flame and a spark, the
  /// blood of a critical.
  static const Color apolloNavy = Color(0xFF172038);
  static const Color apolloSand = Color(0xFFE8C170);
  static const Color apolloSky = Color(0xFF73BED3);
  static const Color apolloBlood = Color(0xFFA53030);
  static const Color apolloIce = Color(0xFFA4DDDB);
  static const Color apolloMid = Color(0xFF4F8FBA);
  static const Color apolloSlate = Color(0xFF202E37);

  /// What a thing gives and takes, on the Tower's dark pages: a soft green
  /// for the good half (the weather's figures), a soft red for the bad and
  /// for a warning (the Elite door).
  static const Color gainGreen = Color(0xFF8FD694);
  static const Color warnRed = Color(0xFFFF7A6E);

  /// Apollo's night (the iron pop-ups' centre, the clan cards' ground) and
  /// its steel grey (the iron pop-ups' disabled text).
  static const Color apolloNight = Color(0xFF10141F);
  static const Color apolloSteel = Color(0xFF577277);

  /// The dark ink of a mark cut on paper (the cut-paper dice) and of the VFX
  /// gallery's panels.
  static const Color paperInk = Color(0xFF1B1A22);

  /// The night veil, the deep blue of dice pips and the ember of cracks,
  /// drawn by the fight backdrop, the field effects and the dice.
  static const Color veilNight = Color(0xFF05060F);
  static const Color deepBlue = Color(0xFF0B1220);
  static const Color crackEmber = Color(0xFFE08A3C);
  static const Color healDark = Color(0xFF7DBE6A);
  static const Color seamDark = Color(0xFF3B3743);
  static const Color tideDark = Color(0xFF4FB0B0);
  static const Color voidDark = Color(0xFFA987EA);
  static const Color voidLight = Color(0xFF6A4FB0);

  /// The Tower's pixel pieces (the pre-fight screen, v2.10.292): the ember red
  /// of a plaque, the cream of a pixel label and the slate of a stone frame.
  static const Color pixelEmber = Color(0xFFCF573C);
  static const Color pixelCream = Color(0xFFE8DFC8);
  static const Color pixelSlate = Color(0xFF394A50);

  /// The straight strokes of the strike skills (v2.10.294): the hot core and
  /// the orange edge, with goldDark, pixelEmber and apolloOutline.
  static const Color strokeCore = Color(0xFFFFF6E0);
  static const Color strokeOrange = Color(0xFFDE9E41);

  /// Apollo's green and blue (the print cards' hairlines, the effect words).
  static const Color apolloGreen = Color(0xFF468232);
  static const Color apolloBlueDeep = Color(0xFF3C5E8B);

  /// The green of a rise (the inventory's compare bar).
  static const Color pixelRise = Color(0xFF6FBF73);

  // --- white
  static const Color white = Color(0xFFFFFFFF);

  // --- black
  static const Color black = Color(0xFF000000);

  // --- clear
  static const Color clear = Color(0x00000000);

  // --- night
  static const Color alpha33Night0 = Color(0x33000000);
  static const Color night11 = Color(0xFF1A181E);
  static const Color night11a = Color(0xFF1C1B1F);
  static const Color night14 = Color(0xFF2A241D);
  static const Color night15 = Color(0xFF2B2420);
  static const Color night15a = Color(0xFF24212A);
  static const Color night16 = Color(0xFF2B2A28);
  static const Color night17 = Color(0xFF2A2233);
  static const Color night17a = Color(0xFF2A2433);
  static const Color night17b = Color(0xFF2B2830);
  static const Color night18 = Color(0xFF2C2A30);
  static const Color night23 = Color(0xFF38343F);
  static const Color night25 = Color(0xFF3A3A44);
  static const Color night28 = Color(0xFF5A4636);
  static const Color night30 = Color(0xFF4A4552);
  static const Color night7 = Color(0xFF14110F);
  static const Color night8 = Color(0xFF141217);
  static const Color night8a = Color(0xFF141218);
  static const Color night8b = Color(0xFF1B1710);
  static const Color night8c = Color(0xFF14121A);
  static const Color night9 = Color(0xFF17151B);

  // --- stone
  static const Color stone35 = Color(0xFF6E5A46);
  static const Color stone35a = Color(0xFF5F5B55);
  static const Color stone35b = Color(0xFF6E6246);
  static const Color stone36 = Color(0xFF5A5463);
  static const Color stone39 = Color(0xFF7A4A7C);
  static const Color stone42 = Color(0xFF7C735B);
  static const Color stone43 = Color(0xFF6E6A73);
  static const Color stone48 = Color(0xFF8E8468);
  static const Color stone50 = Color(0xFFA3865A);
  static const Color stone50a = Color(0xFF8F8771);
  static const Color stone51 = Color(0xFF8C857A);
  static const Color stone57 = Color(0xFF8A8F98);
  static const Color stone57a = Color(0xFF7F92A6);
  static const Color stone60 = Color(0xFF8C98A6);
  static const Color stone61 = Color(0xFF9A93A6);
  static const Color stone62 = Color(0xFF9E9E9E);
  static const Color stone63 = Color(0xFFA7A39C);
  static const Color stone65 = Color(0xFFA3A3AA);
  static const Color stone65a = Color(0xFF9AA7B4);
  static const Color stone66 = Color(0xFFA9B59A);
  static const Color stone67 = Color(0xFFAAAAAA);
  static const Color stone69 = Color(0xFF9FB0C2);

  // --- paper
  static const Color alpha00Paper100 = Color(0x00FFFFFF);
  static const Color paper79 = Color(0xFFD8D0BC);
  static const Color paper85 = Color(0xFFD9DDD2);
  static const Color paper88 = Color(0xFFE4E2DC);
  static const Color paper89 = Color(0xFFECE7DC);
  static const Color paper89a = Color(0xFFE9E6DF);
  static const Color paper93 = Color(0xFFF2F0EA);
  static const Color paper95 = Color(0xFFEFF3F6);

  // --- red
  static const Color red29 = Color(0xFF6E3527);
  static const Color red32 = Color(0xFF8A1A1A);
  static const Color red39 = Color(0xFF9B2A2A);
  static const Color red41 = Color(0xFFB3261E);
  static const Color red44 = Color(0xFFB0472E);
  static const Color red46 = Color(0xFFC0392B);
  static const Color red50 = Color(0xFFCF3E2F);
  static const Color red55 = Color(0xFFE53935);
  static const Color red58 = Color(0xFFE8473F);
  static const Color red59 = Color(0xFFEC407A);

  // --- orange
  static const Color orange11 = Color(0xFF2A1C10);
  static const Color orange16 = Color(0xFF3A2818);
  static const Color orange17 = Color(0xFF3A2A1E);
  static const Color orange17a = Color(0xFF3A2A1C);
  static const Color orange22 = Color(0xFF4A3426);
  static const Color orange25 = Color(0xFF5A3A26);
  static const Color orange28 = Color(0xFF5E4630);
  static const Color orange30 = Color(0xFF6B4A2E);
  static const Color orange35 = Color(0xFF7A5A3A);
  static const Color orange35a = Color(0xFF7A5B3A);
  static const Color orange38 = Color(0xFF8A6038);
  static const Color orange44 = Color(0xFF9A7448);
  static const Color orange45 = Color(0xFFB8862B);
  static const Color orange52 = Color(0xFFE0752B);
  static const Color orange52a = Color(0xFFB08A58);
  static const Color orange52b = Color(0xFFE0702A);
  static const Color orange54 = Color(0xFFB5935F);
  static const Color orange55 = Color(0xFFD9A441);
  static const Color orange56 = Color(0xFFFF6A1F);
  static const Color orange56a = Color(0xFFF2992E);
  static const Color orange58 = Color(0xFFB59A74);
  static const Color orange59 = Color(0xFFFF7A2E);
  static const Color orange60 = Color(0xFFC9A46A);
  static const Color orange60a = Color(0xFFC9A86A);
  static const Color orange61 = Color(0xFFC9A070);
  static const Color orange62 = Color(0xFFFF8A3D);
  static const Color orange62a = Color(0xFFFF8A3C);
  static const Color orange65 = Color(0xFFE5B566);
  static const Color orange65a = Color(0xFFF2B85A);
  static const Color orange68 = Color(0xFFF2A36B);
  static const Color orange71 = Color(0xFFFFC96B);
  static const Color orange71a = Color(0xFFFFC66B);
  static const Color orange73 = Color(0xFFE2B890);
  static const Color orange73a = Color(0xFFE9B48A);
  static const Color orange74 = Color(0xFFFFD27A);

  // --- brown
  static const Color brown13 = Color(0xFF2B2118);

  // --- amber
  static const Color amber46 = Color(0xFFD4A017);
  static const Color amber47 = Color(0xFFC9A227);
  static const Color amber61 = Color(0xFFE8B94E);
  static const Color amber66 = Color(0xFFC9B58A);
  static const Color amber7 = Color(0xFF1A1408);
  static const Color amber74 = Color(0xFFDCCB9F);
  static const Color amber77 = Color(0xFFFFE08A);
  static const Color amber77a = Color(0xFFD9CDB0);
  static const Color amber77b = Color(0xFFFFE48A);
  static const Color amber83 = Color(0xFFFFE9A8);
  static const Color amber84 = Color(0xFFE8DFC4);
  static const Color amber84a = Color(0xFFEADFC2);
  static const Color amber85 = Color(0xFFE6DFCB);
  static const Color amber86 = Color(0xFFEDE3C8);
  static const Color amber87 = Color(0xFFEFE6CF);
  static const Color amber88 = Color(0xFFEFE6D2);
  static const Color amber88a = Color(0xFFEDE6D6);
  static const Color amber91 = Color(0xFFF1EBDD);

  // --- green
  /// Apollo's leaf green (the poison word's edge, the volley's arrows).
  static const Color apolloLeaf = Color(0xFF75A743);

  /// A heal aimed at a fighter: the rim round its plate.
  static const Color healAim = Color(0xFFD9457A);
  static const Color green40 = Color(0xFF3F8F5A);
  static const Color green43 = Color(0xFF3E9B57);
  static const Color green45 = Color(0xFF43A047);
  static const Color green53 = Color(0xFF6FBF4E);
  static const Color green63 = Color(0xFF6FD08C);
  static const Color green63a = Color(0xFF95D16F);
  static const Color green64 = Color(0xFFA8D96D);
  static const Color green74 = Color(0xFF9FD8A6);

  // --- teal
  static const Color teal53 = Color(0xFF38D6C0);
  static const Color teal79 = Color(0xFFA0F5E8);

  // --- cyan
  static const Color cyan34 = Color(0xFF2F5D7C);
  static const Color cyan64 = Color(0xFF4FC3F7);
  static const Color cyan69 = Color(0xFF8FC3CF);
  static const Color cyan73 = Color(0xFF9FC2D6);
  static const Color cyan75 = Color(0xFF80D8FF);
  static const Color cyan76 = Color(0xFF86D6FF);
  static const Color cyan87 = Color(0xFFCFE3EE);
  static const Color cyan88 = Color(0xFFC4EBFF);
  static const Color cyan93 = Color(0xFFE6F2F4);

  // --- blue
  static const Color blue12 = Color(0xFF0B1230);
  static const Color blue23 = Color(0xFF1E3F57);
  static const Color blue54 = Color(0xFF4C8FC7);
  static const Color blue61 = Color(0xFF42A5F5);
  static const Color blue71 = Color(0xFF8D6CFF);
  static const Color blue74 = Color(0xFF7C8CFF);
  static const Color blue78 = Color(0xFF8E9CFF);
  static const Color blue96 = Color(0xFFEAF4FF);
  static const Color blue97 = Color(0xFFF5F7FB);
  static const Color blue97a = Color(0xFFF4F7FA);

  // --- purple
  static const Color purple28 = Color(0xFF3A2A66);
  static const Color purple71 = Color(0xFF9A6BFF);

  // --- roles (the Material named colours the game used in 2+ files)
  /// A gain, a success, "better".
  static const MaterialColor good = Colors.green;

  /// Magic and the void-touched.
  static const MaterialColor arcane = Colors.deepPurple;

  /// A cool grey-blue for the plain and the technical.
  static const MaterialColor slate = Colors.blueGrey;

  /// Water and teal marks.
  static const MaterialColor lagoon = Colors.teal;

  /// Danger by fire.
  static const MaterialColor hot = Colors.deepOrange;

  /// No colour: unavailable, unknown.
  static const MaterialColor neutral = Colors.grey;

  /// A deeper good, for text.
  static const Color goodDeep = Color(0xFF388E3C);

  /// A warning, a hit.
  static const MaterialColor alert = Colors.red;

  /// A deep amber, for text on pale.
  static const Color amberDeep = Color(0xFFFF8F00);

  /// The second magic purple.
  static const MaterialColor violet = Colors.purple;

  /// A firm good, for numbers.
  static const Color goodStrong = Color(0xFF43A047);

  /// Warm orange.
  static const MaterialColor flame = Colors.orange;

  /// The practice fight's parchment (its hints and its offer sheet): the
  /// sheet, its edge, its ink, its quiet ink and the green of its Next.
  static const Color practiceParchment = Color(0xFFF0E4C6);
  static const Color practiceEdge = Color(0xFF6E5028);
  static const Color practiceInk = Color(0xFF322618);
  static const Color practiceQuiet = Color(0xFF786446);
  static const Color practiceGreen = Color(0xFF466E5A);

  /// The rogue's Edge: a steel blade on the bottom bar.
  static const Color edgeSteel = Color(0xFF466082);

  /// The ranger's Aim: a green sight on the bottom bar.
  static const Color aimGreen = Color(0xFF467846);

  /// Wood and earth.
  static const MaterialColor earth = Colors.brown;

  /// A deep gold for the coin.
  static const Color goldDeep = Color(0xFFFFA000);

  /// A soft red-pink.
  static const MaterialColor rose = Colors.pink;

  /// Evening indigo.
  static const MaterialColor dusk = Colors.indigo;

  /// A firm red, for damage.
  static const Color danger = Color(0xFFD32F2F);

  /// The fight page's near-black (its panels, its strip's text backing).
  static const Color fightInk = Color(0xFF0E0E14);

  /// Light wood: the market's shelves, the promise sword's hilt.
  static const Color woodLight = Color(0xFF8A5A33);

  /// Pale steel: a clan rank going down, the rogue's promise shield.
  static const Color steelPale = Color(0xFF8FA3B8);

  /// The Naga's swell: its cup, its numbers, a blow it lowered.
  static const Color swellTeal = Color(0xFF3FD0A8);
}

/// The Apollo palette's tones for skill effects: four per family, highlight,
/// middle, shadow and deep (ARGB ints, the form `VfxPalette` takes). The
/// middle tone is what a skill's icon and its effect read as; the strips of
/// `assets/visuals/pixel_fx` are drawn in the four.
abstract final class ApolloTones {
  ApolloTones._();

  static const List<int> fire = [
    0xFFF2C14E,
    0xFFDA863E,
    0xFFCF573C,
    0xFF752438
  ];
  static const List<int> water = [
    0xFFA4DDDB,
    0xFF4F8FBA,
    0xFF3C5E8B,
    0xFF172038
  ];
  static const List<int> ice = [0xFFEBEDE9, 0xFFA4DDDB, 0xFF577277, 0xFF202E37];
  static const List<int> earth = [
    0xFFE7D5B3,
    0xFFC09473,
    0xFF7A4841,
    0xFF241527
  ];
  static const List<int> wind = [
    0xFFD0DA91,
    0xFFA8CA58,
    0xFF25562E,
    0xFF19332D
  ];
  static const List<int> voidTones = [
    0xFFDF84A5,
    0xFFA23E8C,
    0xFF7A367B,
    0xFF402751
  ];
  static const List<int> light = [
    0xFFFFF6E0,
    0xFFE8C170,
    0xFF884B2B,
    0xFF341C27
  ];
  static const List<int> electricity = [
    0xFFFFF6E0,
    0xFFF2C14E,
    0xFF3C5E8B,
    0xFF172038
  ];
  static const List<int> enemy = [
    0xFFCF573C,
    0xFFA53030,
    0xFF602C2C,
    0xFF341C27
  ];
  static const List<int> poison = [
    0xFFA8CA58,
    0xFF468232,
    0xFF25562E,
    0xFF19332D
  ];
  static const List<int> mana = [
    0xFFA4DDDB,
    0xFF73BED3,
    0xFF3C5E8B,
    0xFF172038
  ];
  static const List<int> shield = [
    0xFFEBEDE9,
    0xFF4F8FBA,
    0xFF3C5E8B,
    0xFF172038
  ];
  static const List<int> gold = [
    0xFFFFF6E0,
    0xFFF2C14E,
    0xFFBE772B,
    0xFF602C2C
  ];
  static const List<int> weaken = [
    0xFFA8B5B2,
    0xFFCF573C,
    0xFF752438,
    0xFF411D31
  ];
  static const List<int> miss = [
    0xFFEBEDE9,
    0xFFA8B5B2,
    0xFF577277,
    0xFF202E37
  ];
  static const List<int> phase = [
    0xFFDF84A5,
    0xFFA53030,
    0xFF752438,
    0xFF411D31
  ];
  static const List<int> smoke = [
    0xFFC7CFCC,
    0xFF819796,
    0xFF394A50,
    0xFF10141F
  ];
  static const List<int> heal = [
    0xFFFFF6E0,
    0xFFA8CA58,
    0xFF468232,
    0xFF19332D
  ];
}
