# The Hooded Stranger: his words

A new Tower trader (v2.10.272): hooded and cloaked, he appears by chance in about half the climbs
and sells strange wares, not heals. The voice is **strange and quiet, not comic**, against the
bearded Stair-Chandler's warm candlelight ("Salves, potions, the odd boon: by candlelight, for
coins"): he says little, never names his price in a joke, and is gone when you look back. No
figure is written: the percent and the floor count are the slots `{n}`. The French has no
participle that depends on the hero's gender. Keys are Core's (`tower_stranger_name`, `_greeting`, `tower_ware_<rare|sealed|charm|map|blood>` and `_desc`); the four extra lines keep `tower_stranger_*` names.

| Key | EN | FR | Use |
|---|---|---|---|
| `tower_stranger_name` | The Hooded Stranger | L’Inconnu encapuchonné | Stall card: name. |
| `tower_stranger_body` | A cloak spread on the stone, and on it things from no stair you know. He does not look up. | Une cape étalée sur la pierre, et dessus des choses d’aucun escalier que vous connaissiez. Il ne lève pas les yeux. | Stall card: scene (1-2 lines). |
| `tower_stranger_greeting` | “Look. Nothing here is lying.” | « Regardez. Rien ici ne ment. » | His greeting. |
| `tower_ware_rare` | A rule, held back | Une règle mise de côté | Ware 1: a rare rule card. |
| `tower_ware_rare_desc` | A rare card, the kind the Tower keeps for itself. | Une carte rare, de celles que la Tour garde pour elle. | Ware 1 text. |
| `tower_ware_sealed` | The sealed bundle | Le ballot scellé | Ware 2: gear bought unseen. |
| `tower_ware_sealed_desc` | Gear tied in black thread. You will not see it until it is yours. | Un équipement noué de fil noir. Vous ne le verrez qu’une fois à vous. | Ware 2 text. |
| `tower_ware_charm` | A charm for the air | Un charme pour l’air | Ware 3: a weather charm. |
| `tower_ware_charm_desc` | Tied to the wrist, it asks the next sky for a favour. The sky listens, sometimes. | Noué au poignet, il demande une faveur au prochain ciel. Le ciel écoute, parfois. | Ware 3 text. |
| `tower_ware_map` | A scrap of map | Un bout de carte | Ware 4: a map scrap. |
| `tower_ware_map_desc` | The next {n} floors, drawn by someone who went. | Les {n} prochains étages, dessinés par quelqu’un qui y est allé. | Ware 4 text ({n} floors, Core fills). |
| `tower_ware_blood` | The blood price | Le prix du sang | Ware 5: hone a die face for health. |
| `tower_ware_blood_desc` | {n}% of your health, and one face of your die is sharpened. | {n} % de votre santé, et une face de votre dé est affûtée. | Ware 5 text ({n} percent, Core fills). |
| `tower_stranger_blood_line` | He names the price quietly: a little of what keeps you standing. | Il annonce le prix à voix basse : un peu de ce qui vous tient debout. | When you take the blood price. |
| `tower_stranger_bought` | He closes your hand over it. Neither of you speaks. | Il referme votre main dessus. Ni l’un ni l’autre ne parle. | When you buy. |
| `tower_stranger_leave` | He folds the cloak without a sound. When you look back, there is only stone. | Il replie sa cape sans un bruit. Quand vous regardez derrière vous, il n’y a que la pierre. | When you leave without buying. |

**Extra lines Core should add (not in its list):** `tower_stranger_body` (the scene), `tower_stranger_blood_line` (said when the blood price is taken), `tower_stranger_bought` (when you buy), `tower_stranger_leave` (when you leave without buying).

**Notes for Core.** (1) The five wares map as: rare rule card, sealed gear bundle (bought unseen),
weather charm, map scrap, blood price. (2) The blood price has a ware card (name and text with
`{n}%`) and a line said when it is taken. (3) "Back to the stair" (`tower_merchant_leave`) can
stay as the button; `tower_stranger_leave` is the scene line when the player leaves without buying.
(4) The wares' buy button can reuse `tower_merchant_buy` / `tower_merchant_bought`.

## Dart (not pasted; checked with analyze and the three French tests)

```dart
  'tower_stranger_name': {
    AppLanguage.en: 'The Hooded Stranger',
    AppLanguage.fr:
        'L’Inconnu encapuchonné',
  },
  'tower_stranger_body': {
    AppLanguage.en: 'A cloak spread on the stone, and on it things from no stair you know. He does not look up.',
    AppLanguage.fr:
        'Une cape étalée sur la pierre, et dessus des choses d’aucun escalier que vous connaissiez. Il ne lève pas les yeux.',
  },
  'tower_stranger_greeting': {
    AppLanguage.en: '“Look. Nothing here is lying.”',
    AppLanguage.fr:
        '«\u00a0Regardez. Rien ici ne ment.\u00a0»',
  },
  'tower_ware_rare': {
    AppLanguage.en: 'A rule, held back',
    AppLanguage.fr:
        'Une règle mise de côté',
  },
  'tower_ware_rare_desc': {
    AppLanguage.en: 'A rare card, the kind the Tower keeps for itself.',
    AppLanguage.fr:
        'Une carte rare, de celles que la Tour garde pour elle.',
  },
  'tower_ware_sealed': {
    AppLanguage.en: 'The sealed bundle',
    AppLanguage.fr:
        'Le ballot scellé',
  },
  'tower_ware_sealed_desc': {
    AppLanguage.en: 'Gear tied in black thread. You will not see it until it is yours.',
    AppLanguage.fr:
        'Un équipement noué de fil noir. Vous ne le verrez qu’une fois à vous.',
  },
  'tower_ware_charm': {
    AppLanguage.en: 'A charm for the air',
    AppLanguage.fr:
        'Un charme pour l’air',
  },
  'tower_ware_charm_desc': {
    AppLanguage.en: 'Tied to the wrist, it asks the next sky for a favour. The sky listens, sometimes.',
    AppLanguage.fr:
        'Noué au poignet, il demande une faveur au prochain ciel. Le ciel écoute, parfois.',
  },
  'tower_ware_map': {
    AppLanguage.en: 'A scrap of map',
    AppLanguage.fr:
        'Un bout de carte',
  },
  'tower_ware_map_desc': {
    AppLanguage.en: 'The next {n} floors, drawn by someone who went.',
    AppLanguage.fr:
        'Les {n} prochains étages, dessinés par quelqu’un qui y est allé.',
  },
  'tower_ware_blood': {
    AppLanguage.en: 'The blood price',
    AppLanguage.fr:
        'Le prix du sang',
  },
  'tower_ware_blood_desc': {
    AppLanguage.en: '{n}% of your health, and one face of your die is sharpened.',
    AppLanguage.fr:
        '{n}\u00a0% de votre santé, et une face de votre dé est affûtée.',
  },
  'tower_stranger_blood_line': {
    AppLanguage.en: 'He names the price quietly: a little of what keeps you standing.',
    AppLanguage.fr:
        'Il annonce le prix à voix basse\u00a0: un peu de ce qui vous tient debout.',
  },
  'tower_stranger_bought': {
    AppLanguage.en: 'He closes your hand over it. Neither of you speaks.',
    AppLanguage.fr:
        'Il referme votre main dessus. Ni l’un ni l’autre ne parle.',
  },
  'tower_stranger_leave': {
    AppLanguage.en: 'He folds the cloak without a sound. When you look back, there is only stone.',
    AppLanguage.fr:
        'Il replie sa cape sans un bruit. Quand vous regardez derrière vous, il n’y a que la pierre.',
  },
```
