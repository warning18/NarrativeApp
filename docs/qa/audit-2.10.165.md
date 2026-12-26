# Whole-game audit on main v2.10.165 (`ec1ed45b5`), 2026-12-05

Asked by the user: what Story and Tower could share, dead code and improvements, and a security check. Read-only (no test run, nothing profiled);
the items marked "checked" were re-read by QA in the code. Full reports in [audit-2.10.165/](audit-2.10.165/).

## Issues filed

| issue | owner | what |
|---|---|---|
| #1398 | Core, High | the Deaf Smith Bargain's faces never reach the played Tower fight (checked) |
| #1399 | Core/UX, Medium | the clan-rank Settings switch is not read by the start screen and the Marks shop (checked) |
| #1400 | Manager, High | release signing key exposed to PR builds (checked), debug-key fallback, actions pinned by tag |
| #1401 | Core, Medium | tokens in plain preferences, updater checks no hash or certificate |
| #1402 | Core/UX, Medium | story tips and die chooser inside Tower fights, wrong killer on the story death screen, ten Bargain lines unwired |
| #1403 | Cleanup | about 1,000 lines of dead code, 39 unused strings, three switches with no way on |

## Story and Tower: what to unify ([report](audit-2.10.165/unify-story-tower.md))

Most big systems are already shared (fight screen, headless fight, loot roll, spoils sheet, weather rules, hero doll). Left, best first:
1. die face changes as the story's `DieUpgrades` (fixes #1398; then Temper, Inscribe and Recast come to the Tower's smith almost free);
2. Quick Resolve and Fast rounds, two auto-play loops in one fight screen (the story gains the weak-face reroll and the danger stop);
3. the fight's opening (Elite, doctrine, affix roll; foe scaling), written three times with different rounding; needs care, seeds depend on the draw order;
4. simulated hero to session (`towerSessionOf`, `simSessionSave`); 5. clan gift skills and tables parsed twice; 6. skill merge, clan card, gear score, weather tag line.

Keep separate: currencies, the two saves, clan rank scales, the Tower's pinned foes and sky table, stores, the two bots, the end screens.
Largest removal available: the rules-1 Tower paths, now that new climbs play rules 16.

## Dead code and improvements ([report](audit-2.10.165/dead-code-improvements.md))

Dead: see #1403. No unused dependency, no unreachable skill, item, enemy, die or spell, no unused picture.
Improvements, read not profiled: `journey_screen.dart:604` is a 1,786-line `build` with 39 `ref.watch`; `playerSessionProvider` is watched whole 91 times;
`chart_map_painter.dart:2548` repaints always; 54 files over 1,000 lines; 51 of 65 catches are `catch (_)` and `player_session_provider.dart:258` drops a corrupt
saved-defaults JSON silently. Slowest test files: `boss_balance` 55 s, `qa_tower_heat_ladder` 42 s, `tower_auto_roll` 36 s.

## Security ([report](audit-2.10.165/security.md))

No secret in the tree or the fetched history. One High (#1400), four Medium (#1400, #1401), about ten Low. Sound: updater over HTTPS to a fixed repo with no
downgrade path, feedback stays on the device, no cleartext traffic, safe CI triggers, all dependencies from pub.dev with a lockfile.
Not checkable from here: GitHub settings (secrets, branch protection), a real release APK.
