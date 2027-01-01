// The Tower's ink palette (v1.1004, UX-2): near-black, cold greys and paper
// white; deep red only for what matters (health, your turn, the aimed foe, a
// x3, the lit die, the one button that goes on). The five greys are the
// ones of docs/art/palette-apollo.md's ink set.
import 'package:flutter/material.dart';

/// The page: near-black.
const Color inkBlack = Color(0xFF05060A);

/// The ink of the sprites and plates (the darkest of the five greys).
const Color inkDeep = Color(0xFF090A14);

/// Cold greys, dark to light.
const Color inkDark = Color(0xFF202E37);

/// The ground of a skill card's own picture (Art's A2 ink, 2.10.524).
const Color inkCardGround = Color(0xFF151D28);
const Color inkSlate = Color(0xFF394A50);
const Color inkGrey = Color(0xFF9AA3A7);

/// The lighter bone of the floor page's small words over the painted rooms
/// (the band, the floor's name, a won floor's choice: QA's read of 2.10.566).
const Color inkBoneLight = Color(0xFFD8D2C4);

/// Paper white.
const Color inkPaper = Color(0xFFEFEDE8);

/// The one accent.
const Color inkRed = Color(0xFFC1121A);

/// The ink text of a paper panel.
const Color inkOnPaper = Color(0xFF0B0C14);

/// The deep red of dried ink, a wax seal, the foot of a blood bar.
const Color inkRedDeep = Color(0xFF8E141A);

/// The dust and the sand of the weather on a piece.
const Color inkSand = Color(0xFFB9A27A);

/// The card styles of the Tower's tables (v2.10.26, the user's pick): the
/// gold edge and band of a rank-up and of a purse, the violet stock of a spell
/// and the iron stock of gear. Gift cards use the clan's own hue; a bundle
/// uses [inkSand].
const Color inkGold = Color(0xFFC9A24B);
const Color inkViolet = Color(0xFF1B1533);
const Color inkIron = Color(0xFF454E53);

/// The stat-pick card's stock (rules 4): its own family, verdigris.
const Color inkVerdigris = Color(0xFF2E6F68);

/// The health bar's states (v2.10.222): poison's green, its next tick's deep
/// green, a stun's ice blue, a weakening's grey stripes, a guard's light blue.
const Color inkPoison = Color(0xFF4F9A3A);
const Color inkPoisonDeep = Color(0xFF2D5E22);
const Color inkIce = Color(0xFF6FB6D6);
const Color inkWeak = Color(0xFF6F7478);
const Color inkGuardLight = Color(0xFFBFD3E0);
