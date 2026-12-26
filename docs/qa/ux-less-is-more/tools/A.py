import json
from boards import *
j={s['f'].split('-')[0]:s for s in json.load(open(S+'/players/story/journal.json'))['shots']}
C=[('002','Choose a people','Dwarf is lit first; five to look through.',0),('003','Choose a calling','The Kindler is lit first.',0),('004','Confirm the hero','Climb, or change one of the two.',0),('005','Practice?','Practise with Vica, or skip. Skipped here.',0),
('006','Floor 1, the fire','Only one thing to do: tap the flag.',1),('007','The flag, tapped once','It asks for a second tap.',1),
('008','Before the fight','Only one button.',1),('009','Fight 1, to roll','Roll, cast a spell or drink.',0),('010','The die is up','Reroll or confirm. This fight took 6 rounds in all, 23 taps.',0),('011','Won: choose a pouch','Gear, potions or coins.',0),('012','A pouch picked','Take it, or pick another.',0),('013','Its two cards','Pick one, change the hand, or 2 coins.',0),
('014','A card in hand','Take it, or look at the other. It is put on at once.',0),('015','Vica: coins','One button: got it.',1),('016','Floor 2','Only one button: fight.',1),('017','Before the fight','Only one button. The foe is now an elite, not said before.',1),('018','Fight 2, an elite','Same page as fight 1. 5 rounds, 15 taps.',0),('019','Won: the fire','No reward on this floor. Only the flag.',1),
('020','The flag, tapped once','It names the next foe, but an event comes instead.',1),('021','Sudden event','Tap to go on.',1),('022','The event','Forced: only one button. 65 % to succeed.',1),('024','Failed: ambush','The die said 2. Tap to go on: floor 2 again.',1),('025','Before the fight','Only one button.',1),('026','Floor 2 again','Same foe, no reward. 3 rounds, 13 taps.',0),
('027','Vica: gear','One button: got it.',1),('028','Floor 3, the fire','Only the flag.',1),('029','The flag, tapped once','It asks for a second tap.',1),('030','Before the fight','Only one button.',1),('031','Fight 3','4 rounds, 14 taps.',0),('032','Level up: a clan','Three banners without a name. Tap one.',0),
('033','A clan, up close','Open it, see the next one, or go back.',0),('034','Its three cards','Two skills or a die.',0),('035','A card in hand','Take it, or look at the others.',0),('036','Sure?','The same choice, asked again.',1),('037','Place it on the die','Choose a face; the best one is already lit.',0),('038','Vica: stats','One button: got it.',1),
('039','Floor 4: three doors','A stall, a shrine or a talk. The third is cut: swipe.',0),('040','A door picked','Go through, or pick another.',0),('041','Sudden event','Tap to go on, though it was just chosen.',1),('042','Talk or fight','Talk: 85 %, no fight and no reward. Or fight.',0),('043','Vica: dice','One button. Under it, the talk worked: floor 5.',1),('044','Floor 5, a guardian','Only one button: fight.',1),
('045','Before the fight','Only one button.',1),('046','Fight 5, the guardian','3 rounds, 12 taps.',0),('047','Floor 5 cleared','Level up again: choose a clan.',0)]
rows=[(i+1,j[c[0]]['f'],c[1],c[2],j[c[0]]['taps']-2,c[3]) for i,c in enumerate(C)]
print(len(rows),'screens',sum(r[5] for r in rows),'nothing',rows[-1][4],'taps')
D=S+'/wt8/docs/qa/journey-1-5'
if __name__=='__main__':
    os.makedirs(D,exist_ok=True); n=(len(rows)+5)//6
    for k in range(n): board(f'{D}/A{k+1}-journey.jpg',f'A{k+1}/{n}   From the hero choice to floor 5',rows[k*6:k*6+6],'story')
