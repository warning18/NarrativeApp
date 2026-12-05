# The Green Descent: the foes and the five Fever names

Words only; Core sets every number. EN and FR for each foe: an id suggestion, the name, one
line, and its Tower kind (`kind` in `enemies.json`: beast, construct, person, giant). Names in
**bold** are the seven Art has already drawn, kept as they are. The line is the foe's
`description`; where Core wants an `encounterText` I will write it separately.

One change from the roster in `descent-lore.md`: the **Glass Shepherd** is **left out**. It is
"out of the Tear", and the Descent must not touch the Void or the tear, so it stays in the
Tower. The roster below has 14 foes (13 plus the boss).

## The foes

| Id | EN | FR | Kind | One line (EN) | One line (FR) |
|---|---|---|---|---|---|
| `descent_howler_pack` | **Howler Pack** | **Bande de hurleurs** | beast | They wake the roof before you do, and tell it where you are. | Ils réveillent la canopée avant vous et lui disent où vous êtes. |
| `descent_jaguar` | **Jaguar** | **Jaguar** | beast | You see it last. | On le voit en dernier. |
| `descent_caiman` | River Caiman | Caïman du fleuve | beast | It has been a log for an hour, and a patient one. | Il fait la bûche depuis une heure, et avec patience. |
| `descent_leafcutters` | Leaf-cutter Swarm | Essaim de coupe-feuilles | beast | A green flag, then another, then no hall. | Un drapeau vert, puis un autre, puis plus de salle. |
| `descent_strangler_fig` | **Strangler Fig** | **Figuier étrangleur** | beast | A seed in a crack, and centuries to think it over. | Une graine dans une fissure, et des siècles pour y réfléchir. |
| `descent_thorn_liana` | Thorn Liana | Liane épineuse | beast | It only wants to hold on. So do you. | Elle ne veut que s’accrocher. Vous aussi. |
| `descent_moss_warden` | **Moss Warden** | **Gardien de mousse** | construct | Stone that forgot its orders and still keeps them. | Une pierre qui a oublié ses ordres et les suit encore. |
| `descent_stone_sentinel` | **Stone Sentinel** | **Sentinelle de pierre** | construct | It guards a door that is no longer there. | Elle garde une porte qui n’existe plus. |
| `descent_waking_finger` | **Waking Finger** | **Doigt qui s’éveille** | giant | Part of something very large, only now remembering it. | Un morceau de quelque chose de très grand, qui commence à s’en souvenir. |
| `descent_lantern_husk` | Lantern Husk | Coque de lanterne | construct | A lamp of the old age, burnt dry, still lit by habit. | Une lampe d’avant, vidée, qui brûle encore par habitude. |
| `descent_relic_hunters` | Relic-hunters | Chasseurs de reliques | person | Inquisition scavengers: they collect, and you are in the way. | Des fouilleurs de l’Inquisition : ils collectent, et vous gênez. |
| `descent_crow_expedition` | Crow Expedition | Expédition des Corneilles | person | A price on every stone, and a rope to sell you. | Un prix sur chaque pierre, et une corde à vous vendre. |
| `descent_bone_keeper` | The Bone Terrace’s Keeper | Le Gardien de la Terrasse d’os | giant | It keeps a shelf of Titan bone, and counts its visitors. | Il garde une terrasse d’os de Titan, et compte ses visiteurs. |
| `descent_gardener` | **The Gardener** (bottom boss) | **Le Jardinier** | person | The last Dissident. He tends the stillness, and does not want to be relieved. | Le dernier Dissident. Il veille sur l’immobilité, et ne veut pas qu’on le relève. |

**Notes for Core.**

- **Kinds.** The two plants (Strangler Fig, Thorn Liana) are marked `beast` because it is the
  closest existing kind (a living thing that attacks); if Core would rather add a `plant` kind,
  the death lines (`tower_death_beast_*`) read as a beast's, so a new kind would need its own
  line or fall back to the generic pool.
- **The Gardener** is `person`, not `giant`: he is a man grown into roots. The bottom boss's
  line for the landing, in the Tower's voice: "He waits in the root chamber, and asks only that
  you do not wake what he has watered." / « Il attend dans la chambre des racines, et ne vous
  demande qu’une chose : ne pas réveiller ce qu’il a arrosé. »
- **Clan flavour.** The Relic-hunters belong to the Dominion's side (the Inquisition) and the
  Crow Expedition to the Salt Crows, if Core wants either to appear as a clan's foes.
- All 14 lines are under 80 characters, carry no figure, and use no agreement with the hero's
  gender.

## The five Fever names

The Descent's name for Heat: the same five levels, the same numbers, other words. The Tower's
are Embers / Smoke / Flame / Pyre / Ash (`Braises, Fumée, Flamme, Bûcher, Cendre`).

| Level | EN | FR |
|---|---|---|
| (the setting) | The Fever | La Fièvre |
| 1 | Itch | Démangeaison |
| 2 | Sweat | Sueur |
| 3 | Shiver | Frisson |
| 4 | Delirium | Délire |
| 5 | White Sweats | Sueurs blanches |

Suggested keys: `descent_fever`, `descent_fever_1` to `_5`. The description line of each level
("Every foe hits a little harder." and the like) can stay the Tower's, since the numbers do.
