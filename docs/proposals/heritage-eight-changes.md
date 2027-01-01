# The user's changes to the 25 powers: the final lines (EN and FR)

For PR #2002 (2.10.565). Seven changes were listed; the manager says eight:
the eighth is missing from the message, tell me and I add it. Same words as
before (promise, enemy, swell, debt). NBSP (`\u00a0`) before `: ; ! ? %`.

## 1. Human warrior: the promise is worth +4, +6, +8
- **Card** ("I will strike" / « Je frapperai »): EN "Promise to strike next turn: kept, +4, then +6, then +8 in a row." / FR « Promettez de frapper au prochain tour\u00a0: tenue, +4, puis +6, puis +8 à la suite. »
- **Panel:** "Kept: +4, then +6, then +8 in a row." / « Tenue\u00a0: +4, puis +6, puis +8 à la suite. » (the rest as before; broken: lose 2 health and start again).

## 2. Troll ranger (Sun-Moon Bow): night 7 to every enemy, 11 alone
- **Card:** EN "It turns the sky: day readies your next shot, night strikes every enemy for 7." / FR « Il tourne le ciel\u00a0: le jour prépare votre prochain tir, la nuit frappe chaque ennemi pour 7. »
- **Panel:** EN "By night, a volley falls on every enemy for 7, or 11 if it stands alone." / FR « La nuit, une volée s’abat sur chaque ennemi pour 7, ou 11 s’il est seul. » (the day line as before).

## 3. Naga rogue (Quicksand): the hit +2
- **Card:** EN "Your hit +2, and every enemy’s next attack is 30, 45, 60 or 75% weaker by the swell." / FR « Votre coup +2, et la prochaine attaque de chaque ennemi est affaiblie de 30, 45, 60 ou 75\u00a0% selon la houle. »
- **Panel:** EN "Your hit lands for +2, then the sand holds every enemy: its next attack is 30, 45, 60 or 75% weaker, by the swell." / FR « Votre coup porte +2, puis le sable retient chaque ennemi\u00a0: sa prochaine attaque est affaiblie de 30, 45, 60 ou 75\u00a0%, selon la houle. »

## 4. Troll cleric (Ancestor’s Song): the night burn is 3
- **Card:** EN "By day heals 6 and hits; by night, a fire hit that burns 3 for two turns." / FR « Le jour, soigne 6 et frappe\u00a0; la nuit, un coup de feu qui brûle 3 pendant deux tours. »
- **Panel:** "By night it strikes with fire, and the burn of 3 lasts two turns." / « La nuit, il frappe par le feu, et la brûlure de 3 dure deux tours. »

## 5. Voidkin cleric (Shared Wound): a won fight repays the whole debt
- **Card:** EN "Borrow 3 health: what you lose, the marked enemy loses too, up to 6, 9, 12 or 15." (unchanged)
- **Panel, last line:** EN "Winning a fight repays your whole debt." / FR « Gagner un combat rembourse toute votre dette. » (instead of "pays back 3").
- **The debt line** (`heritage_debt_line_cleric`): EN "You borrowed {d} health: the enemy you mark shares your wounds. Win the fight and the whole debt is repaid." / FR « Vous avez emprunté {d} de santé\u00a0: l’ennemi que vous marquez partage vos blessures. Gagnez le combat et toute la dette est remboursée. » The Voidkin's power text says "3 per fight won" for the others; it says "a won fight repays your whole debt" for the cleric only. If the rule applies to every Voidkin calling, say so and I change the power's own panel.

## 6. Naga mage (Deep Spring): ink 0, 1, 2, 3 by the swell
At swell level 1 the line must not promise ink.
- **Card:** EN "When the swell breaks, the hit gives 1, 2 or 3 ink from level 2 on." / FR « Quand la houle déferle, le coup donne 1, 2 ou 3 d’encre à partir du niveau 2. »
- **Panel:** EN "The swell rises each turn. Keep this face: it breaks and you hit, gaining 1, 2 or 3 ink by its level." / FR « La houle monte à chaque tour. Gardez cette face\u00a0: elle déferle et vous frappez, gagnant 1, 2 ou 3 d’encre selon son niveau. » then EN "At level 1, no ink yet." / FR « Au niveau 1, pas encore d’encre. »

## 7. Goblin mage: "Ink Pump" becomes **Flame Pump / Pompe à flammes** everywhere
Name, cards, panels, the power's lines, the changelog, the lore line:
- **Card:** EN "A fire hit that grows: ×1, ×1.5, ×2. The last may blow up on everyone and cost you 2 ink." (unchanged) — name only.
- **Lore line** (mage-goblin): EN "A pump for flames: the goblin wanted sparks and built a pump. The third setting has no safety valve." / FR « Une pompe à flammes\u00a0: le gobelin voulait des étincelles et a construit une pompe. Le troisième réglage n’a pas de soupape. »
- Searched my docs for "Ink Pump" / « Pompe à encre »: `heritage-ranger-rogue-figures.md`, `skill-names-25.md`, `peoples-release-read.md` still have it; this list replaces it, and the data's `skill_names_fr.dart` must say « Pompe à flammes ».

## Changelog (2.10.565), the changes folded in
- **The peoples.** In the Tower and the Descent, the dwarf, the orc and the elf become the Goblin, the Troll and the Naga. Each people has a lasting power (the Sky, the Machine, the Swell, the Word, the Debt) and its own sixth face for each calling. The human’s promise grows +4, +6, +8 for the warrior; the Troll ranger’s night volley hits 7 to all, 11 alone; the Naga rogue’s hit gains +2; the Troll cleric’s night burns 3; a won fight repays the Voidkin cleric’s whole debt; the Goblin mage’s pump is now the Flame Pump.
