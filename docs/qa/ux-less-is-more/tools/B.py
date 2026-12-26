import json
from boards import *
j={s['f'].split('-')[0]:s for s in json.load(open(S+'/players/e/journal.json'))['shots']}
C=[('001','Before the roll','Roll, open the spells, or drink. The bandit prepares a heavy blow (8).'),('002','The die is up','Mana +1, though the mana is full. The armour goes to 5 instead: not explained. Reroll.'),('003','Rerolled: a skill','Its loss shows on the bandit: 32 to 24, and a "?".'),('004','Aim at the other foe','A tap on the rat moves the loss to it.'),('005','The blow','16 lost, where the bar had said 8 and "?".'),('006','The foes\' turn','Nothing to do: watch. A tap hurries it.'),
('007','A spell from the list','The heavy blow lands this round: 22 to 11. Two spells, by name only.'),('008','The healing spell','+6, before the roll: it does not use the die.'),('009x','',''),('011','The potion, one tap','It says +8 and asks for a second tap.'),('012','The potion, drunk','36. The heavy blow can now be taken.'),('023','The last blow','5 to KO: the page says the die wins the fight.'),('032','Won','"Victoire !" passes by itself.')]
C=[c for c in C if c[1]]
rows=[(i+1,j[c[0]]['f'],c[1],c[2],j[c[0]]['taps']+(c[0]>='005'),0) for i,c in enumerate(C)]
import re
t=[re.search(r'KO|x',c[2]) for c in C]
D=S+'/wt8/docs/qa/journey-1-5'
for k in range(2): board(f'{D}/B{k+1}-one-fight.jpg',f'B{k+1}/2   One fight, moment by moment',rows[k*6:k*6+6],'e')
