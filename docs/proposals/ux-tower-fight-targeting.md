# Tower fight: target the figure, read the threat at a glance (UX proposal, nothing built)

Pictures: `docs/ux-shots/round-fight-proposal/` (`board-412.png`, `board-360.png`, `perception-tiers.png`, `today-412.png`). Mock-ups drawn over today's fight screen; no code changed.

## 1. Targeting the character
- The die or skill is dragged (or tapped, then the figure tapped) onto a **figure**. While a die is held, valid targets get a paper bracket and a soft glow; invalid figures dim ("not a target"); the chosen one wears gold brackets, a gold chevron and a floating "Attack 5" label. The health bar stays a second, larger hit area.
- Variants: **A** outline + chevron, **B** foot rings (dashed paper = valid, solid gold = chosen), **C** drag trail with the dimmed hero. Recommended: **C's gesture with A's marks** (brackets read at a glance on 360 and 412; rings are small under the feet).

## 2. Foe intents without a tap
- A red arrow from the foe to the figure it targets, the targeted figure tinted red, the pending damage ghosted on the bar (hatched segment, "-7") (A); or an "AIMS AT You -7" plaque beside the foe (B). Recommended: **the arrow + tint + ghost** for the hero's own bar, the plaque only for an ally target.

## 3. Perception and the other stats, passive
- Perception tier (Core: <1 none, 1-4 target, 5-9 category, >=10 full): the foe fades from fogged (blurred, "?") to silhouette (category) to full (figure, number), with a small eye mark on the plate (closed / half / open). See `perception-tiers.png`.
- Core's odds helper, shown as three small pips by the hero figure: DODGE, CRIT, BLOCK (B).
- Charisma does nothing in a fight (Core): show it where it acts, a small CHA mark by the parley odds on the event and door cards.

## Needs from Core
`heroCombatOdds(member)` (dodge, crit, block, nudges, tier per foe) and the per-foe intent filtered by tier, both read-only, as Core planned.
