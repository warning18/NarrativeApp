# Hero idle and walk-in: where each plays (storyboard, UX-2, 5 December 2026)

Picture first for Art's strips (`art/pixellab-hero-anim/final/` on `claude/art`, brief
`docs/art/handoff-ux-hero-anim.md`): `<people>_<calling>_idle_east` 4 frames at about 180 ms,
`_walk_east` / `_walk_west` 6 frames at about 100 ms, 48 x 48, feet on the last row.

- **Tower floor (the hero band):** walks in from the left edge of the band to its spot (about 0.7 s) when the
  floor is reached (after the arrival pop-in), then idles while the floor is up.
- **Fight board ("You" panel):** walks in when the fight opens (about 0.6 s), idles between rolls.
- **Level up:** idle. **Story journey:** its walk exists; the idle replaces the still when he stops.
  **Hero choice (the doll's turntable) and the pre-fight:** no change.
- **Once per screen:** the walk-in plays when the hero first comes in, never on a redraw.
- **Reduce Motion:** no walk-in and no idle; the hero is today's still. **FAST rounds:** no walk-in, the idle still
  plays. **Low-end phones (the cheap flag):** the idle drops to the still.
- **Build:** one widget (HeroAnim) plays the walk strip across a short distance then loops the idle; it falls back
  to today's still for a figure without a strip. The human row's walks exist already (only its idle is new).
  Frames: Art's 118 strips copied to `assets/visuals/heroes/anim/` (pubspec dir added) in the build PR.
