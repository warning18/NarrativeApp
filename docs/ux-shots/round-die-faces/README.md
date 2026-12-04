# Die faces on the die card and the "Fight with <die>" buttons (picture first, no code)

From the Player's playtest (item 4). `die-faces-360.png`: two real 360 captures with the
faces drawn on them.

- **The die card** (left, the Flame Die offered as a reward): its body is empty under
  "DIE d8", so the faces fit there: one disc each, 4 across, the same discs as the Dice
  tab (`tower_bookmarks.dart`): the value and the kind (ATK, DEF, HEAL, MANA) on a
  round dark disc; a **skill face is a gold star** ringed in gold (SKL), whatever the
  skill. A die of 6 faces fills one row and a half.
- **"Fight with <die>"** (right, the landing with two dice): a row of the die's faces
  under each button, in the same discs, smaller (about 24 px), so the choice of die is
  made on what it does. A die of 8 faces fits one row at 360.
- Source of the faces: `towerDiceOf(run, data)`; nothing new is needed from Core.

Open question: a skill face shows only a star here. Its name (Fireball, Meteor, Heavy
Blow) could be a tap (a tip, as the Dice tab shows it) rather than shown in the disc.
