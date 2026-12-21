# Three rare Tower merchants: names, card lines, looks (a table for the user)

The user's request (21 December 2026): three more rare chance merchants like the Hooded Stranger, Tower only.
Core designs when they appear and what they sell (`session_01SvKNRUXCd9N2tmDchxyumQ`); this is Narrative's part: a
name (EN and FR), the card's one-line text, a greeting, and a look brief for Art. Core's working names and
stock are in the first column. No stock is named in the text: the stall shows the wares. The voice is the
Stranger's (`tower-hooded-stranger.md`): strange and quiet, not comic, a little sorrowful; no figure, no joke.

## The three

| Core's working name and stock | Name EN / FR | Card line EN / FR | Greeting EN / FR |
|---|---|---|---|
| **The Binder**: skills (fuse two held skills, a chosen rank-up, give up one for a choice of three). Floors 6 to 18, about 1 climb in 25. | **The Knot-Mender** / **La Raccommodeuse** | A woman on a low stool, a lap of thread, tying and untying. She knows what you carry before you speak. / Une femme sur un tabouret bas, un fil sur les genoux, qui noue et dénoue. Elle sait ce que vous portez avant que vous parliez. | “Hold still. Something of yours has come loose.” / « Ne bougez pas. Quelque chose de vous s’est défait. » |
| **The Die-cutter**: dice (the calling's mastery die early, the die of a clan not sworn to, two hones on one face). Floors 6 to 24, about 1 climb in 22. | **The Die-Cutter** / **Le Tailleur de dés** | A bench of bone shavings and a chisel that does not stop. He has your die’s measure already. / Un établi couvert de copeaux d’os, et un ciseau qui ne s’arrête pas. Il connaît déjà la taille de votre dé. | “Show me the faces. I will tell you what they want.” / « Montrez-moi les faces. Je vous dirai ce qu’elles veulent. » |
| **The Reliquarist**: relics (one face up, the Phoenix Sigil, a full heal for coin). Floors 21 to 29 only, about 1 climb in 40, the rarest. | **The Reliquarist** / **Le Gardien de reliquaire** | Candles in a ring on the stone, and in the ring, things that were once someone’s. He counts them without moving. / Des bougies en cercle sur la pierre, et dans le cercle, des choses qui furent à quelqu’un. Il les compte sans bouger. | “Everything here was kept for someone. Perhaps you.” / « Tout ici a été gardé pour quelqu’un. Peut-être pour vous. » |

The Stranger's own line, for comparison: *A cloak spread on the stone, and on it things from no stair you know.
He does not look up.* Like him, each is met at the bonfire and never looks at the hero first; the Knot-Mender and
the Die-Cutter are at work, the Reliquarist is still.

Notes on the words: no gendered participle depends on the hero in the French; « Le Gardien de reliquaire » is
chosen over « Le Reliquaire » (the box itself) and « Le Reliquariste » (rare); the Binder is a *mender* (« raccommodeuse »),
not a binder, because her wares mend what the hero already holds.

## The looks, for Art (a caped figure holding a banner, like the Stranger)

The Stranger is a **black cloak with neon green** accents and a banner. The three keep the same pose (a caped figure,
a banner on a pole in the other hand) but each reads apart by **silhouette, one signature colour for the robe accents
and the banner's emblem, and the emblem's motif**. The signature colours are four apart: black and neon green (the
Stranger), madder red, bone white with slate blue, old gold.

| | Silhouette | Signature colour | Banner emblem |
|---|---|---|---|
| **The Knot-Mender** | Seated or kneeling, small and round-shouldered; the cloak pools in a wide hem on the stone; the hood is tied under the chin with a thread; a long thread trails from one hand | **Madder red** (a deep rust red) on the thread, the hem and the banner; the cloak itself a dark undyed wool | A **knot**, a reef knot drawn in one line |
| **The Die-Cutter** | Broad and stooped over a bench; a short cape pinned back over a leather apron; one arm raised with a chisel; the banner stands against the bench | **Bone white with slate blue**: bone shavings at the feet, slate-blue trim and banner | A **die split in half by a chisel**, the two halves shown with a gap |
| **The Reliquarist** | Very tall and thin, straight as a candle; a high collar like a halo; the cloak falls to the ground in long folds; he does not move | **Old gold** on the collar, the hem and the banner; the cloak itself near-black | A **flame in a pointed arch**, the shape of a reliquary window |

Core's suggested colours were moss green, ochre and old gold. I changed two: moss green is too close to the
Stranger's neon green, and ochre too close to the Reliquarist's gold, so the Binder takes madder red and the
Die-Cutter bone white with slate blue.

**Final set (Core, 21 December):** these three names, colours and emblems are the final ones; the earlier names (Die-Filer, Pawnbroker, Scribe) are dropped.

## What Core folds in

Each merchant needs: `tower_<id>_name`, `tower_<id>_body` (the card line), `tower_<id>_greeting`, and Core's own ware cards.
Ids are Core's; I send the words as above. If a ware card or a "bought" / "leave" line is wanted, I write them when the stock
is final (the Stranger has `tower_stranger_bought` and `tower_stranger_leave`).
