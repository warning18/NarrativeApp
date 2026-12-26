# Settings: one screen of closed sections (real-code prototype, 384 wide)

The one question: **"Is there something I want to change?"** (it is rare, and the answer is usually one of five: language, look, fight speed, voice, updates).
Pictures: `settings-old-board.png` (today: the page cut into four columns, 4637 dp tall, about five and a half screens), `settings-new-board.png` (new: all closed = 770 dp, one screen; Combat open with its four groups; Combat > Fights open).

| Block | Verdict | How |
|---|---|---|
| App Mode (Edit / In-Game) | FOLD, value on the row ("Edit") | a developer switch the player rarely meets |
| Tutorials switch, "Show all tutorials again", "Replay the intro" | FOLD inside App Mode | |
| Language | FOLD, value on the row ("English") | one switch of two buttons; its coverage note stays inside |
| Map theme | FOLD | six lines of explanation before one dropdown |
| Colour palette | FOLD | seven swatches are a picker, not a page |
| Appearance (System / Light / Dark) | FOLD, value on the row | |
| Combat (19 settings, one list) | FOLD, then four groups: Fights (5), The Tower (7), Ship battles (2), Story rules (3) | the same settings, sorted by where they bite |
| Each long description (Permadeath: 8 lines, Tower transitions, armour meter, ...) | TWO LINES + a visible (i) that opens the whole text | details one tap away |
| Interface (clans hint, companion name) | FOLD | |
| Read-aloud voice (two switches, nine lines on ElevenLabs) | FOLD | |
| Updates, version, feedback notes, slow frames | FOLD, version on the row | |
| GitHub sync and Developer tools | FOLD under "Developer Tools" (edit mode only, as today) | |

Already right: the switches and segmented buttons themselves (large, labelled, the state readable), the order (personal first).
Not done: the page keeps its own cream "paper" theme, unlike the Tower's dark pages; that is a UX-wide question (the Settings screen is shared with the story side), not changed here.
Prototype branch `claude/ux-2-review-settings` @ 9a484d2cc (pictures only; the settings tests are not re-pinned; four strings added: settings_group_fights/tower/ships/story).
