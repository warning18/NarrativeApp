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

### Troll: Elder’s Rite / Rite de l’ancien (die: Rite)
- `heritage_warrior_troll_line`: EN "By day it guards you, by night it strikes." / FR « Le jour, il vous protège\u00a0; la nuit, il frappe. »
- `_detail`: EN "Day and night swap each turn. By day this face adds {n} block. By night it hits for {m}. A skill can move you from one to the other." / FR « Le jour et la nuit alternent à chaque tour. Le jour, cette face ajoute {n} de blocage. La nuit, elle frappe pour {m}. Une compétence peut vous faire passer de l’un à l’autre. »
- `_log_day`: EN "Day: the Elder’s Rite guards you for {n}." / FR « Jour\u00a0: le rite de l’ancien vous protège de {n}. »
- `_log_night`: EN "Night: the Elder’s Rite strikes {name} for {m}." / FR « Nuit\u00a0: le rite de l’ancien frappe {name} de {m}. »

### Goblin: Boom Hammer / Marteau boum
- `_line`: EN "It hits harder every time you use it. It may explode." / FR « Il frappe plus fort à chaque usage. Il peut exploser. »
- `_detail`: EN "Each use raises its version, up to version 3: version {v} hits for {n}. It may explode and hurt everyone, you too." / FR « Chaque usage augmente sa version, jusqu’à la version 3\u00a0: la version {v} frappe pour {n}. Il peut exploser et blesser tout le monde, vous aussi. »
- `_log`: EN "Boom Hammer, version {v}: {n} damage." / FR « Marteau boum, version {v}\u00a0: {n} dégâts. »
- `_log_boom`: EN "It exploded! Everyone takes {n}." / FR « Ça a explosé\u00a0! Tout le monde subit {n}. »

### Naga: Rising Wave / Vague montante
- `_line`: EN "A wave breaks as your next turn opens." / FR « Une vague déferle à l’ouverture de votre prochain tour. »
- `_detail`: EN "The wave hits for {n} as your next turn opens. When the sky helps, nature answers and it hits harder." / FR « La vague frappe pour {n} à l’ouverture de votre prochain tour. Quand le ciel s’y prête, la nature répond et elle frappe plus fort. »
- `_log_set`: EN "A wave gathers." / FR « Une vague se forme. »
- `_log`: EN "The wave breaks on {name}: {n} damage." / FR « La vague s’abat sur {name}\u00a0: {n} dégâts. »
- `_log_nature`: EN "Nature answers: +{x}." / FR « La nature répond\u00a0: +{x}. »

### Human: "I will strike" / « Je frapperai »
- `_line`: EN "Vow: attack next turn for +{n}." / FR « Vœu\u00a0: attaquez au prochain tour pour +{n}. »
- `_detail`: EN "Play an Attack face on your next turn and the vow is kept: it hits +{n}. If you do not, the vow is broken. A turn lost to a stun does not count, and a foe that has fallen does not break it." / FR « Jouez une face d’attaque au prochain tour et le vœu est tenu\u00a0: elle frappe de +{n}. Sinon, le vœu est brisé. Un tour perdu à cause d’un étourdissement ne compte pas, et un ennemi tombé ne le brise pas. »
- `_log_kept`: EN "Vow kept: +{n}." / FR « Vœu tenu\u00a0: +{n}. » — `_log_broken`: EN "Vow broken." / FR « Vœu brisé. »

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

## 5. Questions for Core (the lines are true only if…)

1. **Troll:** is the night blow hitting one foe (`{m}`, 11 today) and the day block `{n}` (4)? "A skill can move you" is only said if a skill really does.
2. **Goblin:** from which version can it explode, and how often? I wrote "it may explode" without a figure; say if the card should say "from version 2".
3. **Naga:** which skies add to the wave ("when the sky helps")? If it is the storm only, the detail says "in a storm, nature answers".
4. **Human:** what does a broken vow cost the warrior (nothing, as I wrote)? The rogue's costs 2.
5. **Voidkin:** the health comes back "if a foe falls before your next turn", as in your one rule for all five.
