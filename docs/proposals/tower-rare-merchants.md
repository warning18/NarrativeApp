# Three rare Tower merchants: names, card lines, looks (a table for the user)

The user's request (21 December 2026): three more rare chance merchants like the Hooded Stranger, Tower only.
Core designs when they appear and what they sell (`session_01SvKNRUXCd9N2tmDchxyumQ`, who confirmed the three fit
his stock one-to-one); this is Narrative's part: a name (EN and FR), the card's one-line text, a greeting, and a
look brief for Art. No stock is named in the text: the stall shows the wares. The voice is the Stranger's
(`tower-hooded-stranger.md`): strange and quiet, not comic, a little sorrowful; no figure, no joke.

## The three

| | Name EN / FR | Core's stock and when | Card line EN / FR | Greeting EN / FR |
|---|---|---|---|---|
| 1 | **The Die-Filer** / **La Limeuse de dés** | **Dice.** The calling's mastery die early, the die of a clan not sworn to, two hones on one face. Floors 6 to 24, about 1 climb in 22. | A bench of bone shavings and a file that does not rest. She has your die’s measure already. / Un établi couvert de copeaux d’os, et une lime qui ne se repose pas. Elle connaît déjà la taille de votre dé. | “Show me the faces. I will tell you what they want.” / « Montrez-moi les faces. Je vous dirai ce qu’elles veulent. » |
| 2 | **The Pawnbroker of the Stair** / **Le Prêteur sur gages de l’escalier** | **Relics, late.** One relic face up, the Phoenix Sigil, a full heal for coin. Floors 21 to 29 only, about 1 climb in 40, the rarest. | A long violet coat hung with pockets, and in each pocket the last thing that was someone’s. He does not haggle. / Un long manteau violet couvert de poches, et dans chaque poche la dernière chose de quelqu’un. Il ne marchande pas. | “Everything here was kept for someone. Perhaps you.” / « Tout ici a été gardé pour quelqu’un. Peut-être pour vous. » |
| 3 | **The Scribe in the Margin** / **Le Scribe de la marge** | **Skills.** Fuse two held skills, a chosen rank-up, give up one skill for a choice of three. Floors 6 to 18, about 1 climb in 25. | A thin figure at a slanted desk, writing small in the margin of what you are. The nib does not stop. / Une silhouette maigre à un pupitre incliné, qui écrit en petit dans la marge de ce que vous êtes. La plume ne s’arrête pas. | “Hold still. I am only correcting.” / « Ne bougez pas. Je ne fais que corriger. » |

The Stranger's own line, for comparison: *A cloak spread on the stone, and on it things from no stair you know.
He does not look up.* Like him, each is met at the bonfire and none looks at the hero first. The Die-Filer and
the Scribe are at work; the Pawnbroker stands still. No line names a price (a hint is fine, and the Scribe's
"correcting" is one); none sells salve, potions or a boon.

French: no gendered participle depends on the hero. « La Limeuse » (a woman who files) and « Le Prêteur sur gages »
(a pawnbroker) are the trade's own words.

## The looks, for Art (a caped figure holding a banner, like the Stranger)

The Stranger is a **black cloak with neon green** accents and a banner. The three keep the pose (a caped figure, a banner
on a pole in the other hand) but each reads apart by **silhouette, one signature colour for the robe accents and the
banner's emblem, and the emblem's motif**. The four colours sit apart: black and neon green (the Stranger), amber, violet,
vermilion.

| | Silhouette | Signature colour | Banner emblem |
|---|---|---|---|
| **The Die-Filer** | Small and bent over a low bench, a bone-coloured leather apron over a dark cloak pinned back; a file in one hand, a half-cut die on the bench; bone shavings at her feet; the banner stands against the bench | **Amber** (honey-dark) on the apron trim, the file's grip and the banner; the cloak dark brown | A **die cut in half**, the two halves with a gap between |
| **The Pawnbroker of the Stair** | Tall, in a long **violet** coat hung with many pockets that hang open, a key on a chain at the belt; he stands very straight and still; the banner is carried upright | **Violet** (deep plum) on the lining, the hem and the banner; the outside of the coat near-black | A **key** whose bit is a small door |
| **The Scribe in the Margin** | Thin and tall, bent at a slanted desk; an ash-grey robe with long sleeves ink-stained to the elbow; a quill in one hand; the banner is a tall page on a pole | **Vermilion** (a bright ink red) on the sleeves' ink, the quill and the banner; the robe ash grey | A **quill crossing an open eye** |

## What Core folds in

Each merchant needs `tower_<id>_name`, `tower_<id>_body` (the card line) and `tower_<id>_greeting`; ids are Core's. If a
ware card or a "bought" / "leave" line is wanted once the stock is final, I write them (the Stranger has `tower_stranger_bought`
and `tower_stranger_leave`). All of it waits for the user's go on the manager's table.
