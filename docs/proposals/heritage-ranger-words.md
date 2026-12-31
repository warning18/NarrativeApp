# The ranger's five skills: card line, detail, log lines (EN and FR)

Fitted to `claude/core-people-ranger`. Slots: `{n}` figure, `{m}` figure when
alone, `{b}` bonus, `{v}` version, `{h}` health, `{name}` the foe. NBSP
(`\u00a0`) before `: ; ! ?`; no gendered participle depending on the hero;
no tunable figure typed.

## Card lines (the skills.json `description`)

Core's branch already has a line for each; two changes:

| skill | EN | FR | change |
|---|---|---|---|
| Sun-Moon Bow / Arc soleil-lune | It turns the sky: day readies your next shot, night strikes every foe. | Il tourne le ciel\u00a0: le jour prépare votre prochain tir, la nuit frappe chaque ennemi. | "rains on every foe" reads as the Rain sky: "strikes" |
| Auto-Crossbow / Arbalète auto | Each use is the next version: more arrows each time, and the last may blow up on everyone. | Chaque usage est la version suivante\u00a0: plus de flèches à chaque fois, et la dernière peut exploser sur tout le monde. | no typed "one, two, four" |
| Root Burst / Racines jaillies | You call the roots; as your next turn opens they strike every foe, and the sky adds its own. | (as written by Core) | none |
| "It will be you" / « Ce sera toi » | A vow on your banner: hit the same foe next turn, and it is hit twice. | Un vœu sur votre bannière\u00a0: frappez le même ennemi au prochain tour, et il est touché deux fois. | new, no figure |
| Memory Arrow / Flèche-souvenir | (as written by Core) | (as written by Core) | none |

## Details on tap

- **Sun-Moon Bow** `heritage_ranger_troll_detail`: EN "Both sides land your normal hit. As soon as this face appears it turns the sky. By day, your next shot ignores guard and hits {b} harder, once, then it is gone. By night, a volley falls on every foe for {n}, or {m} if it stands alone." / FR « Les deux versants portent votre coup normal. Dès que cette face apparaît, elle tourne le ciel. Le jour, votre prochain tir ignore la garde et frappe de {b} de plus, une seule fois. La nuit, une volée s’abat sur chaque ennemi pour {n}, ou {m} s’il est seul. »
- **Auto-Crossbow** `heritage_ranger_goblin_detail`: EN "Each use raises its version, and it carries from one fight to the next in a climb. Each version shoots more arrows, each for {n}. The last version may explode and hurt everyone, you too, but never to your last point. Then it starts again at version 1." / FR « Chaque usage augmente sa version, qui se conserve d’un combat à l’autre durant une ascension. Chaque version tire plus de flèches, chacune pour {n}. La dernière version peut exploser et blesser tout le monde, vous aussi, mais jamais jusqu’à votre dernier point. Ensuite, elle repart de la version 1. »
- **Root Burst** `heritage_ranger_naga_detail`: EN "You land your normal hit. As your next turn opens, roots burst under every foe for {n}, or {m} if it stands alone. Nature answers to the sky: rain heals you, fog weakens the foe, dust strips its guard, ash burns it, snow chills it." / FR « Vous portez votre coup normal. À l’ouverture de votre prochain tour, des racines jaillissent sous chaque ennemi pour {n}, ou {m} s’il est seul. La nature répond au ciel\u00a0: la pluie vous soigne, le brouillard affaiblit l’ennemi, la poussière brise sa garde, la cendre le brûle, la neige le glace. »
- **"It will be you"** `heritage_ranger_human_detail`: EN "Name a foe. Hit the same foe on your next turn and the vow is kept: it is hit twice. If you do not, the vow is broken and you lose {h} health, never your last point. A stun does not break it, and a target that has fallen is replaced by the next foe." / FR « Nommez un ennemi. Frappez le même ennemi au prochain tour et le vœu est tenu\u00a0: il est touché deux fois. Sinon, le vœu est brisé et vous perdez {h} de santé, jamais jusqu’à votre dernier point. Un étourdissement ne le brise pas, et une cible tombée est remplacée par l’ennemi suivant. »
- **Memory Arrow** `heritage_ranger_voidkin_detail`: EN "A shot that costs you {h} health and strikes again as your next turn opens. If a foe falls before then, the health comes back." / FR « Un tir qui vous coûte {h} de santé et frappe encore à l’ouverture de votre prochain tour. Si un ennemi tombe avant, la santé revient. »

## The three log lines (Core's keys): checked

- `people_roots_log` "The roots strike {name} for {n}." / « Les racines frappent {name} de {n}. » : fine.
- `people_volley_log` "The volley strikes {name} for {n}." / « La volée frappe {name} de {n}. » : fine.
- `people_again_log` "The shot strikes {name} again for {n}." / « Le tir frappe encore {name} de {n}. » : fine.

## The troll's colour (the troll becomes blue, with dreadlocks, a long nose and tusks)

Searched our texts for "grey-green", "stone skin" and similar for the troll: none. The only "stone-skin" is the dwarf's old standard skill (replaced by "Patch-Up", pending Core) and an old duo technique, "Stone-Skin" / « La Peau de pierre », which is the dwarf's story technique and not the troll's. Nothing to change for the troll's colour; the lore page has no skin colour, so nothing there either.

## Questions for Core

1. Does the Auto-Crossbow's version carry from fight to fight like the Boom Hammer, or restart each fight (the card says "each use in a fight" today)? I wrote "each use" without saying.
2. Sun-Moon Bow day: "ignores guard and hits {b} harder" on the next shot only (until it is shot)?

Core's answers applied: the crossbow's version carries from fight to fight like the hammer; the bow's day bonus rides the next shot that lands on a later turn, once.
