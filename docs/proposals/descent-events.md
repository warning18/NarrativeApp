# The Green Descent: the ten events' text

For Core's PR 5. Each event has a title, a scene (two short sentences, no figure) and two or
three choices, each with a result line, EN and FR. The last column says the intended effect in
words only; Core sets every number and decides the odds. For a check, the result cell holds
the pass line then the fail line (« réussi : … raté : … »): Core splits them. French has no
participle that depends on the hero's gender. The Void and the tear are never named.

Ids are suggestions (`descent_<name>`).

### `descent_lost_path`: Lost path / Chemin perdu

**EN.** The way you took is not the way you chose. The stair has bent, or you have.

**FR.** Le chemin que vous avez pris n’est pas celui que vous aviez choisi. L’escalier a tourné, ou vous.

| Choice (EN / FR) | Result (EN) | Result (FR) | Effect for Core |
|---|---|---|---|
| Go on / Continuer | You come out on a branch you did not mean to take. It is, at least, a way down. | Vous débouchez sur une branche que vous ne visiez pas. C’est, au moins, un chemin vers le bas. | moves to another branch of the same depth |
| Go back / Revenir sur vos pas | You retrace it, and lose time. The stair is patient; you are not. | Vous refaites le trajet et perdez du temps. L’escalier est patient. Pas vous. | stays on the chosen branch; a small cost (Core's) |

### `descent_collapse`: Collapsing floor / Plancher qui cède

**EN.** The floor remembers it was only ever a ceiling. It gives.

**FR.** Le plancher se souvient qu’il n’a jamais été qu’un plafond. Il cède.

| Choice (EN / FR) | Result (EN) | Result (FR) | Effect for Core |
|---|---|---|---|
| Leap for the edge / Bondir vers le bord | pass: You catch the lip and haul yourself out. fail: You fall to the next depth, bruised. | réussi : Vous agrippez le rebord et vous hissez dehors. raté : Vous tombez d’un cran, et le choc se paie. | a check; fail drops one depth and hurts |
| Let it fall / Vous laisser tomber | You drop a depth, hurt but quicker. | Vous chutez d’un cran : un choc, mais un chemin plus court. | drops one depth, small damage |

### `descent_inscription`: Titan inscription / Inscription titanesque

**EN.** A wall of letters taller than a house, cut by something that never needed a ladder.

**FR.** Un mur de lettres plus haut qu’une maison, gravé par quelque chose qui n’a jamais eu besoin d’échelle.

| Choice (EN / FR) | Result (EN) | Result (FR) | Effect for Core |
|---|---|---|---|
| Read it / La lire | pass: One line comes clear and stays with you. fail: It reads you back. | réussi : Une ligne se fait claire et reste avec vous. raté : C’est elle qui vous lit. | a check; pass a blessing, fail a Hex |
| Leave it / La laisser | Some walls are not for reading. | Certains murs ne sont pas faits pour être lus. | nothing |

### `descent_fig_fruit`: Strangler-fig fruit / Fruit du figuier

**EN.** The fig bears fruit, heavy and bright. Nothing else down here looks so well fed.

**FR.** Le figuier porte un fruit lourd et luisant. Rien d’autre, ici-bas, n’a l’air si bien nourri.

| Choice (EN / FR) | Result (EN) | Result (FR) | Effect for Core |
|---|---|---|---|
| Eat it / Le manger | It feeds you, or it does not. The fig keeps its own counsel. | Il vous nourrit, ou non. Le figuier garde ses idées pour lui. | heal, or a Hex (Core's odds) |
| Wrap it in a leaf / L’envelopper dans une feuille | You carry it for later. It is warm. | Vous le gardez pour plus tard. Il est tiède. | a fruit item, eaten later |
| Pass / Passer | Fed things are not always friends. | Ce qui est bien nourri n’est pas toujours un ami. | nothing |

### `descent_bridge`: Rope bridge / Pont de cordes

**EN.** A bridge of rope and root across a hollow. Someone mended it recently, or cut it recently.

**FR.** Un pont de cordes et de racines au-dessus d’un vide. Quelqu’un l’a réparé récemment, ou coupé récemment.

| Choice (EN / FR) | Result (EN) | Result (FR) | Effect for Core |
|---|---|---|---|
| Cross / Traverser | pass: It holds, and swings. fail: It does not. | réussi : Il tient, en se balançant. raté : Il ne tient pas. | a check; fail hurts or drops a depth |
| Take another branch / Prendre une autre branche | You turn back to a different way down. | Vous retournez vers un autre chemin. | switches branch, no cost |

### `descent_den`: Beast’s den / Tanière

**EN.** A den among old bones, and a cub in it, asleep. The hoard lies in plain sight.

**FR.** Une tanière parmi de vieux os, et un petit qui y dort. Le butin est à la vue de tous.

| Choice (EN / FR) | Result (EN) | Result (FR) | Effect for Core |
|---|---|---|---|
| Spare it / L’épargner | You leave the den as you found it. Something outside notices. | Vous laissez la tanière telle que vous l’avez trouvée. Quelque chose, dehors, le remarque. | a small favour later |
| Take the hoard / Prendre le butin | Coins, and the mother comes back. | Des pièces, et la mère qui revient. | coins, then a beast fight |

### `descent_camp`: Hunters’ camp / Camp de chasseurs

**EN.** A camp with the fire still warm and nobody at it. Their crates stand open.

**FR.** Un camp au feu encore tiède, et personne devant. Leurs caisses sont ouvertes.

| Choice (EN / FR) | Result (EN) | Result (FR) | Effect for Core |
|---|---|---|---|
| Trade / Faire affaire | Whoever left their prices chalked on the crates will not mind. | Celui qui a laissé ses prix à la craie sur les caisses n’y verra pas d’inconvénient. | a small shop |
| Take what you can / Prendre ce que vous pouvez | Their owners come back sooner than you hoped. | Leurs propriétaires reviennent plus tôt que prévu. | items, then the relic-hunters fight |

### `descent_pool`: Mirror pool / Bassin-miroir

**EN.** A pool lit from below. Your reflection looks up a moment after you do.

**FR.** Un bassin éclairé d’en dessous. Votre reflet lève les yeux un instant après vous.

| Choice (EN / FR) | Result (EN) | Result (FR) | Effect for Core |
|---|---|---|---|
| Drink / Boire | The water is cold and means well. | L’eau est froide et ne vous veut pas de mal. | heal |
| Speak to it / Lui parler | It does not say what it is. It offers a trade. | Il ne dit pas ce qu’il est. Il propose un marché. | a Bargain-like offer |
| Walk away / S’éloigner | It watches you go, and is courteous about it. | Il vous regarde partir, avec courtoisie. | nothing |

### `descent_seed`: A seed falls / Une graine tombe

**EN.** Something small falls from the canopy into your hand. It is warm.

**FR.** Quelque chose de petit tombe de la canopée dans votre main. C’est tiède.

| Choice (EN / FR) | Result (EN) | Result (FR) | Effect for Core |
|---|---|---|---|
| Plant it here / La planter ici | You press it into a crack. Later, something is there. | Vous l’enfoncez dans une fissure. Plus tard, quelque chose y est. | a gift on a later depth |
| Keep it / La garder | It beats very slightly, like a second pulse. | Elle bat à peine, comme un second pouls. | a seed item |

### `descent_diary`: The last diary / Le dernier journal

**EN.** A diary under a stone, its pages swollen with damp. The last entry stops mid-word.

**FR.** Un journal sous une pierre, aux pages gonflées d’humidité. La dernière entrée s’arrête au milieu d’un mot.

| Choice (EN / FR) | Result (EN) | Result (FR) | Effect for Core |
|---|---|---|---|
| Read the last page / Lire la dernière page | A map, a warning, and a debt in someone else’s hand. | Une carte, un avertissement, et une dette de la main d’un autre. | reveals the next depth's branches |
| Take the book / Prendre le livre | The Vigil would count the dead in it. The Crows would price it. | La Veille y compterait ses morts. Les Corneilles le chiffreraient. | a diary item to hand to a clan (favour) |

**A note on the Vigil and the Crows in the last event.** The diary line is the only place the
events name a clan; it can drop as a clan-favour item (the Vigil counts the dead; the Crows price
what they find), or stay flavour if Core prefers no item.
