# The blank face of the Tower's starting dice (words only, no PR)

The Tower's starting dice carry two empty faces; the first skills learned fill
them. EN and FR, « vous », no figure in the text (the count is a slot).

## Name (my pick first)

| | EN | FR |
|---|---|---|
| **Pick** | Blank | Vierge |
| Other | Unmarked | Sans marque |

"Blank" suits the Tower's craft voice (the Drawer draws on it, the Carver
cuts it) and reads on a small face. A long form for the die sheet, where there
is room: "Blank face" / « Face vierge ».

## Tip (shown when the face is held or tapped)

| Key (suggested) | EN | FR |
|---|---|---|
| `tower_blank_face_tip` | Nothing happens. Your next skill takes its place. | Il ne se passe rien. Votre prochaine compétence prendra sa place. |

## Line when a skill fills one

| Key (suggested) | EN | FR |
|---|---|---|
| `tower_blank_face_filled` | {skill} takes a blank face. | {skill} prend une face vierge. |

## When a new skill is placed (the existing `tower_place_open` line)

With blanks on the die, the open-face line can say which kind:

| Key | EN | FR |
|---|---|---|
| `tower_place_open` (today) | Face {n} is open: nothing is lost. | La face {n} est libre\u00a0: rien n’est perdu. |
| `tower_place_blank` (new) | Face {n} is blank: nothing is lost. | La face {n} est vierge\u00a0: rien n’est perdu. |

## When none is left (optional)

| Key | EN | FR |
|---|---|---|
| `tower_blank_face_none` | No blank face is left: a new skill takes the place of one you hold. | Plus de face vierge\u00a0: une nouvelle compétence prend la place d’une que vous tenez. |

All words only; Core's numbers (how many blanks, which skills fill them) are
not in the text. Say if the name should follow another face's wording and I
will match it.
