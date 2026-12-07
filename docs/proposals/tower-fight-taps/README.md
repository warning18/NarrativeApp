# F8: fewer taps a round, as pictures (UX, no code)

For Core's `docs/proposals/tower-fight-taps.md` (branch `claude/core-transitions`).
Frames are real Tower fight frames at 360 x 780 (a classic foe, floor 1);
the overlays are drawn on them (a mock-up, not the app). English only.

- `option-a-first-roll-automatic.png`: today a round is Roll, then Confirm;
  with A it opens with the die already shown, so the first tap is Confirm or
  Reroll. The die, the face row and the Reroll / Confirm buttons keep their
  places, so a player who knows the screen loses nothing. A small "Round N -
  rolled" stamp (about 300 ms, a tap skips it) tells the round opened by
  itself. Reduce Motion: the stamp shows in place, no motion.
- `option-c-fast-rounds.png`: a pill under the header, "Fast off / on", only
  where Core offers it (no boss or warden, health above half, Heat 3 or less).
  While on, a one-line banner names each round as the bot plays it; it stops
  with a red "Fast stopped: HP < 50%" banner and the board is the player's
  again, on the same screen. The pill is read-only on floors where it is not
  offered (hidden, not greyed).

What I need from Core for A and C: the round's state before the first roll is
unchanged (the die slot, the face row and the buttons are the same widgets),
and C needs one event when it stops (and why) so the banner can say it.
`make_strips.py` regenerates the pictures from `o-NNN.png` frames.
