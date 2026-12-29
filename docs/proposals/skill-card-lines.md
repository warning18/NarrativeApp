# One-line effects for skills with no number (reward cards)

Each line is 34 characters or fewer, English and French. French uses a
non-breaking space before `: ; ! ?`. Proposed key: `skill_line_<skill id>`
(the mage variant of the focus line has the suffix `_mage`). Effects checked
against `assets/gamedata/skills.json` descriptions.

| key | EN | FR |
|---|---|---|
| `skill_line_brace` | Raises a guard. | Lève sa garde. |
| `skill_line_rallying_cry` | The pack hits harder all fight. | La meute frappe plus fort. |
| `skill_line_pack_howl` | The pack hits harder all fight. | La meute frappe plus fort. |
| `skill_line_hex_of_ill_luck` | Their best die turns on them. | Leur meilleur dé se retourne. |
| `skill_line_edict_of_silence` | No tricks or prayers for a round. | Ni ruses ni prières, une manche. |
| `skill_line_rotting_mark` | Rots a die face: hits, and hurts. | Face pourrie : frappe et blesse. |
| `skill_line_glass_reflection` | Sends your best blow back. | Renvoie votre meilleur coup. |
| `skill_line_shroud_reflection` | Sends your best blow back. | Renvoie votre meilleur coup. |
| `skill_line_cleric_winter_hush` | Stuns and weakens every foe. | Étourdit, affaiblit les ennemis. |
| `skill_line_basic_strike` | A plain blow. | Un coup simple. |
| `skill_line_basic_guard` | A plain guard. | Une garde simple. |
| `skill_line_basic_mend` | Heals you. | Vous soigne. |
| `skill_line_basic_focus` | Gathers mana. | Rend du mana. |
| `skill_line_basic_focus_mage` | Gathers ink. | Recueille l’encre. |

Notes: `brace`, `rallying_cry`, `pack_howl`, `hex_of_ill_luck`,
`edict_of_silence`, `rotting_mark`, `glass_reflection` and `shroud_reflection`
are foes' skills: the line says what the foe does ("Their best die turns on
them" is the hero's view of `hex_of_ill_luck`). "Round" is « manche » in French.
