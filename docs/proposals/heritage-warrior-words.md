# The sixth face: the five warrior skills, the peoples and the short words (EN and FR)

For 2.10.565 (the user approved the 25 skills with Core's corrections, "start
with the warriors"). Tower and Descent only; the story's race names and texts
do not move now. Voidkin: rumours only. Figures are `{slots}` Core fills from
`peoples-skills-check.md` (no number typed). French uses a non-breaking space
before `: ; ! ?`; no gendered participle depending on the hero; « manche » for
a round; « santé » not « vie ».

Key scheme: `heritage_<calling>_<people>_name | _line (card, one sentence) |
_detail (on tap) | _log…` (log lines have their own suffixes). Slots:
`{n}` main figure, `{m}` night figure, `{v}` version, `{h}` health cost,
`{name}` the foe.

## 1. The five warrior skills

### Troll: Elder’s Rite / Rite de l’ancien (die: Rite) — updated: the sky no longer alternates each turn
- `heritage_warrior_troll_line`: EN "It turns the sky: day guards, night strikes." / FR « Il tourne le ciel\u00a0: le jour protège, la nuit frappe. »
- `_detail`: EN "As soon as this face appears it turns the sky to day or to night. The sky stays from one fight to the next, and turns by itself after {t} turns. By day your guards block more. By night your strikes hit harder, but you get fewer rolls. The Rite itself guards for {n} by day and strikes for {m} by night." / FR « Dès que cette face apparaît, elle tourne le ciel vers le jour ou vers la nuit. Le ciel reste d’un combat à l’autre, et tourne de lui-même après {t} tours. Le jour, vos gardes bloquent plus. La nuit, vos coups frappent plus fort, mais vous avez moins de lancers. Le rite protège de {n} le jour et frappe pour {m} la nuit. »
- `_log_day`: EN "Day: your guards block more." / FR « Jour\u00a0: vos gardes bloquent plus. »
- `_log_night`: EN "Night: your strikes hit harder, with fewer rolls." / FR « Nuit\u00a0: vos coups frappent plus fort, avec moins de lancers. »
- Signs (UX-3's `heritage_day_line` / `heritage_night_line`, which said "Next turn, night: {n} rolls", are no longer true): `heritage_day_line` EN "Day: guards block more." / FR « Jour\u00a0: les gardes bloquent plus. » — `heritage_night_line` EN "Night: strikes hit harder, fewer rolls." / FR « Nuit\u00a0: les coups frappent plus fort, moins de lancers. » — `heritage_turn_line` EN "It turns by itself in {t} turns." / FR « Il tourne de lui-même dans {t} tours. »
- `people_day_log` / `people_night_log` (Core's): the same as `_log_day` / `_log_night` above.

### Goblin: Boom Hammer / Marteau boum
- `_line`: EN "It hits harder every time you use it. It may explode." / FR « Il frappe plus fort à chaque usage. Il peut exploser. »
- `_detail`: EN "Each use raises its version, up to version 3: version {v} hits for {n}. The version carries over from one fight to the next in a climb. Version 3 may explode and hurt everyone, you too, but never to your last point. Then it starts again at version 1." / FR « Chaque usage augmente sa version, jusqu’à la version 3\u00a0: la version {v} frappe pour {n}. La version se conserve d’un combat à l’autre durant une ascension. La version 3 peut exploser et blesser tout le monde, vous aussi, mais jamais jusqu’à votre dernier point. Ensuite, il repart de la version 1. »
- `_log`: EN "Boom Hammer, version {v}: {n} damage." / FR « Marteau boum, version {v}\u00a0: {n} dégâts. »
- `_log_boom`: EN "It exploded! Everyone takes {n}." / FR « Ça a explosé\u00a0! Tout le monde subit {n}. »

### Naga: Rising Wave / Vague montante
- `_line`: EN "A wave breaks as your next turn opens." / FR « Une vague déferle à l’ouverture de votre prochain tour. »
- `_detail`: EN "The drawing hits for {d} at once. Then the wave hits for {n} as your next turn opens. Nature answers to the sky: rain heals you, fog weakens the foe, dust strips its guard, ash burns it, snow chills it, and a guardian’s storm sends the wave at a second foe." / FR « Le tracé frappe aussitôt pour {d}. Puis la vague frappe pour {n} à l’ouverture de votre prochain tour. La nature répond au ciel : la pluie vous soigne, le brouillard affaiblit l’ennemi, la poussière brise sa garde, la cendre le brûle, la neige le glace, et l’orage d’un gardien envoie la vague sur un second ennemi. »
- `_log_set`: EN "A wave gathers." / FR « Une vague se forme. »
- `_log`: EN "The wave breaks on {name}: {n} damage." / FR « La vague s’abat sur {name}\u00a0: {n} dégâts. »
- `_log_nature`: EN "Nature answers: {sky effect}." / FR « La nature répond\u00a0: {effet du ciel}. » (one short line per sky: rain "you heal {x}" / « vous récupérez {x} »; fog "the foe is weakened" / « l’ennemi est affaibli »; dust "its guard breaks" / « sa garde se brise »; ash "it burns" / « il brûle »; snow "it chills" / « il se glace »; storm "a second foe is struck" / « un second ennemi est touché »)

### Human: "I will strike" / « Je frapperai »
- `_line`: EN "Vow: attack next turn for +{n}." / FR « Vœu\u00a0: attaquez au prochain tour pour +{n}. »
- `_detail`: EN "Play an Attack face on your next turn and the vow is kept: it hits +{n}. If you do not, the vow is broken and you lose {h} health, never your last point. A turn lost to a stun does not count, and a foe that has fallen does not break it." / FR « Jouez une face d’attaque au prochain tour et le vœu est tenu\u00a0: elle frappe de +{n}. Sinon, le vœu est brisé et vous perdez {h} de santé, jamais jusqu’à votre dernier point. Un tour perdu à cause d’un étourdissement ne compte pas, et un ennemi tombé ne le brise pas. »
- `_log_kept`: EN "Vow kept: +{n}." / FR « Vœu tenu\u00a0: +{n}. » — `_log_broken`: EN "Vow broken: you lose {h} health." / FR « Vœu brisé\u00a0: vous perdez {h} de santé. »

### Voidkin: Unfinished Blow / Coup inachevé
- `_line`: EN "A strong blow that costs you health." / FR « Un coup puissant qui vous coûte de la santé. »
- `_detail`: EN "Hits for {n} and ignores guard. It costs you {h} health. If a foe falls before your next turn, the health comes back." / FR « Frappe pour {n} et ignore la garde. Elle vous coûte {h} de santé. Si un ennemi tombe avant votre prochain tour, la santé revient. »
- `_log`: EN "Unfinished Blow: {n} damage, you lose {h} health." / FR « Coup inachevé\u00a0: {n} dégâts, vous perdez {h} de santé. » — `_log_back`: EN "The health comes back." / FR « La santé revient. »

## 2. One line per people, for the character choice page

(Voidkin: rumours only.)
- Human: EN "They swear vows on banners and learn every people’s craft." / FR « Ils jurent sur des bannières et apprennent l’art de tous les peuples. »
- Troll: EN "Tattooed seers: wise by day, wild by night." / FR « Devins tatoués\u00a0: sages le jour, sauvages la nuit. »
- Goblin: EN "Tireless inventors: bold ideas, loud failures." / FR « Inventeurs infatigables\u00a0: idées audacieuses, échecs bruyants. »
- Naga: EN "Calm sea folk who draw on water, ground and trees." / FR « Peuple calme de la mer, qui puise dans l’eau, la terre et les arbres. »
- Voidkin: EN "They say they are born of grudges." / FR « On dit qu’ils naissent de rancunes. »

Keys: `people_<id>_line` (existing keys, if any, are Core's: say).

## 3. The three new peoples' names

| id (data) | EN | FR (singular / plural) |
|---|---|---|
| troll (was orc) | Troll / Trolls | Troll / Trolls |
| goblin (was dwarf) | Goblin / Goblins | Gobelin / Gobelins |
| naga (was elf) | Naga / Nagas | Naga / Nagas |

The story's own race names (`races.json`, the narration) are not touched now.

## 4. The short rule words

| key | EN | FR |
|---|---|---|
| `heritage_word_day` | Day | Jour |
| `heritage_word_night` | Night | Nuit |
| `heritage_word_version` | Version {v} | Version {v} |
| `heritage_word_explosion` | Explosion! | Explosion\u00a0! |
| `heritage_word_vow_kept` | Vow kept | Vœu tenu |
| `heritage_word_vow_broken` | Vow broken | Vœu brisé |
| `heritage_word_nature` | Nature answers | La nature répond |

## 5. Core's answers (applied)

Troll: night is one blow on one foe, day a block; the turns alternate by themselves (a fight opens by day), no skill moves you (so that sentence is out). Goblin: only version 3 may explode (the hero's last point is never taken); after version 3 it goes back to version 1. Naga: the sky's extras are listed in the detail; clear or cloudy adds nothing. Human: a broken vow costs {h} health (never the last point), a stun does not break it. Voidkin: the health comes back if a foe falls before your next turn, from the blow or later that turn.

## 6. Check of UX-3's draft signs (claude/ux-3-565): final text

Changes only; the others are kept as written. `\u00a0` before `: ; ! ?`.
- **One word for a broken vow: « brisé », not « rompu »** (the glossary and the rule words say « Vœu brisé »): `people_vow_broken_log` FR « Vœu brisé\u00a0: vous perdez {n} de santé. » (« santé », not « PV », in a sentence); `heritage_vow_broken` FR « Vœu brisé »; `heritage_vow_price` FR « Brisé, vous perdez {p} de santé. »
- `heritage_vow_made_line` EN "Keep it next turn for +{b}. Break it and you lose {p} health." / FR « Tenez-le au prochain tour\u00a0: +{b}. Brisé, vous perdez {p} de santé. »
- `people_paid_log` FR « Le coup vous coûte {n} de santé. »; `people_refund_log` FR « Un ennemi est tombé\u00a0: {n} de santé rendue. » (EN fine).
- **No tunable figure typed:** `heritage_goblin_line3` EN "Next time, but it may explode: {n} to everyone, you too." / FR « La prochaine fois, mais elle peut exploser\u00a0: {n} à tous, à vous aussi. » (not "1 chance in 3": slot it as {c} if you want the odds).
- `heritage_goblin_line` EN "The version your next use plays." / FR « La version que jouera votre prochain usage. »
- `heritage_naga_line` EN "The wave hits next turn." / FR « La vague frappe au prochain tour. » ("Hits it" is unclear).
- **NBSP:** the French strings `heritage_day_line`, `heritage_night_line`, `heritage_goblin_line3`, `heritage_vow_made_line`, `heritage_vow_act_*` use a plain space before the colon: use `\u00a0`.
- `heritage_vow_act_ranger` EN/FR as written. `heritage_lent` "Lent health" / « Santé prêtée »: fine.
- Not changed: Day/Night, rolls, the vow names, the rain lines, the explosion log.

## 7. Third round (user's yes for the warriors)

- **Troll:** see its section: the face turns the sky (day or night), the sky stays between fights and turns by itself after {t} turns; figures are slots.
- **Goblin's hammer** (8, 12, 19 in Core's build) and **Naga's drawing** (4 at once, the wave 6): the texts use `{n}`, `{v}`, `{d}` and need no change; only Core's figures move.
