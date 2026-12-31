# The rogue's five skills: card line, detail, log lines (EN and FR)

Fitted to `claude/core-people-rogue` @0fed19abf. Every face also lands the
rogue's plain two-hit strike, except the troll's night side. Slots: `{n}` figure,
`{m}`, `{h}` health, `{v}` version, `{name}` the foe. NBSP (`\u00a0`) before
`: ; ! ?`; no gendered participle depending on the hero; no tunable figure typed.

## Card lines (skills.json `description`, replacing Core's placeholders)

| skill | EN | FR |
|---|---|---|
| Two Faces / Deux visages | It turns the sky: day softens a blow, night throws blades. | Il tourne le ciel\u00a0: le jour amortit un coup, la nuit lance des lames. |
| Stink Bomb / Bombe puante | Poisons every foe, stronger each version. The last may blow up. | Empoisonne tous les ennemis, plus fort à chaque version. La dernière peut exploser. |
| Quicksand / Sable mouvant | Catches a foe: its next attack is halved, and the sky adds its own. | Piège un ennemi\u00a0: sa prochaine attaque est réduite de moitié, et le ciel y ajoute le sien. |
| "No one will touch me" / « Nul ne me touchera » | A vow: take no damage before your next turn, and your next hit counts double. | Un vœu\u00a0: ne subissez aucun dégât avant votre prochain tour, et votre prochain coup compte double. |
| Stolen Memory / Souvenir volé | Throws back the blow a foe was about to strike. It costs you health. | Renvoie le coup qu’un ennemi s’apprêtait à porter. Cela vous coûte de la santé. |

## Details on tap

- **Two Faces** `heritage_rogue_troll_detail`: EN "As soon as this face appears it turns the sky. By day, you land your normal hit, and the next blow that lands on you, whenever it comes, is halved, once. By night, blades fall on foes drawn at random, each through guard, for {n} each." / FR « Dès que cette face apparaît, elle tourne le ciel. Le jour, vous portez votre coup normal, et le prochain coup qui vous touche, quand qu’il vienne, est réduit de moitié, une seule fois. La nuit, des lames tombent sur des ennemis tirés au hasard, chacune à travers la garde, pour {n} chacune. »
- **Stink Bomb** `heritage_rogue_goblin_detail`: EN "You land your normal hit, then every foe is poisoned for {n}. A stronger poison is never lowered, and poisons do not add up. Each use raises the version, which carries from one fight to the next in a climb. The last version may explode and hurt everyone, you too, but never to your last point. Then it starts again at version 1." / FR « Vous portez votre coup normal, puis chaque ennemi est empoisonné pour {n}. Un poison plus fort n’est jamais abaissé, et les poisons ne s’additionnent pas. Chaque usage augmente la version, qui se conserve d’un combat à l’autre durant une ascension. La dernière version peut exploser et blesser tout le monde, vous aussi, mais jamais jusqu’à votre dernier point. Ensuite, elle repart de la version 1. »
- **Quicksand** `heritage_rogue_naga_detail`: EN "You land your normal hit, and the foe you aim at is caught. As your next turn opens, its attack is halved for that turn. Nature answers to the sky: rain heals you, dust strips its guard, ash burns it, snow chills it." / FR « Vous portez votre coup normal, et l’ennemi que vous visez est piégé. À l’ouverture de votre prochain tour, son attaque est réduite de moitié pour ce tour. La nature répond au ciel\u00a0: la pluie vous soigne, la poussière brise sa garde, la cendre le brûle, la neige le glace. » (The card must show which foe is caught.)
- **No one will touch me** `heritage_rogue_human_detail`: EN "You land your normal hit, and the vow guards you for {n}. Take no damage at all, from blows or poison, before your next turn, and your next hit counts double. If you do, the vow is kept. If not, it is broken and you lose {h} health, never your last point." / FR « Vous portez votre coup normal, et le vœu vous protège de {n}. Ne subissez aucun dégât, ni coup ni poison, avant votre prochain tour, et votre prochain coup compte double. Sinon, le vœu est brisé et vous perdez {h} de santé, jamais jusqu’à votre dernier point. »
- **Stolen Memory** `heritage_rogue_voidkin_detail`: EN "You land your normal hit, then strike back as hard as the attack the foe you aim at has announced: {n} if it is not attacking, never more than {m}. It costs you {h} health. If a foe falls before your next turn, the health comes back." / FR « Vous portez votre coup normal, puis frappez aussi fort que l’attaque annoncée par l’ennemi que vous visez\u00a0: {n} s’il n’attaque pas, jamais plus de {m}. Cela vous coûte {h} de santé. Si un ennemi tombe avant votre prochain tour, la santé revient. »

## Log lines (Core's keys): checked

- `people_hits_log`, `people_poison_log`, `people_quicksand_log`, `people_memory_log`: fine as written.
- `people_vow_double_log` FR « Intouché\u00a0: votre prochain coup compte double. » depends on the hero (gendered participle): use « Vœu tenu\u00a0: votre prochain coup compte double. » (EN "Untouched: your next hit counts double." is fine; or "Vow kept: your next hit counts double.").
- The die's short form for the human vow: « Intouché » is gendered too: use « Nul contact » (EN "No touch").

## For Core

- The goblin rogue keeps Stoneskin: the manager's Patch-Up (Rafistolage) stands.
- Fine: the card says which foe is caught.
