import sys; sys.path.insert(0,'art/pixellab-cardart'); sys.path.insert(0,'art/pixellab-skillpics')
import board_a2 as A2, board as B, hand16
from board import S,W as CW,H as CH
from PIL import Image,ImageDraw,ImageFont
import numpy as np, json
SK='/tmp/sk/assets/icons/skills/'
A2.IC=SK; B.IC=SK
NEW=hand16.build()
NAMES={'glass_reflection':'Glass Reflection','hex_of_ill_luck':'Hex of Ill Luck','rotting_mark':'Rotting Mark','shroud_reflection':'Shroud Reflection','edict_of_silence':'Edict of Silence','basic_focus':'Focus','basic_mend':'Mend',
 'void_gathering':'Void Gathering','archon_eclipse':'Archon Eclipse','void_drain':'Void Drain','radiant_judgment':'Radiant Judgment','cleric_prayer':'Prayer','mage_channel':'Channel','focus_mind':'Clear Mind','quick_heal':'Quick Heal','mending_touch':'Mending Touch','second_wind':'Second Wind'}
NEIGH={'glass_reflection':('void_gathering','archon_eclipse'),'hex_of_ill_luck':('void_drain','void_gathering'),'rotting_mark':('archon_eclipse','void_drain'),'shroud_reflection':('void_gathering','void_drain'),'edict_of_silence':('radiant_judgment','cleric_prayer'),'basic_focus':('mage_channel','focus_mind'),'basic_mend':('quick_heal','mending_touch')}
LINE={'void':('Damage 6 · void','Void'),'plain':('Block 5 · steady','Guard')}
def icon_of(k): return Image.fromarray(NEW[k]) if k in NEW else Image.open(SK+k+'.png').convert('RGBA')
def card(k):
    return A2.card2(NAMES[k],'Damage 7 · one foe','Skill',2,'+1 INT',icon_of(k),k,'ink')
F=ImageFont.truetype('assets/fonts/PixelifySans-Regular.ttf',18)
rows=list(NEIGH.items()); RH=CH+40
Wd=3*CW+60+4*200+60
board=Image.new('RGB',(Wd,len(rows)*RH+20),(14,19,28)); d=ImageDraw.Draw(board)
for i,(new,(n1,n2)) in enumerate(rows):
    y=10+i*RH; d.text((8,y),f'{new}: neighbour | NEW | neighbour   (card, ink A2)        fight row (x3)',font=F,fill=(231,213,179))
    for j,k in enumerate((n1,new,n2)):
        c=card(k).convert('RGBA'); board.paste(c,(10+j*(CW+10),y+28),c)
    # a fight row: three real neighbours and the new one at the size the game shows, x3 on dark ink
    row=Image.new('RGBA',(4*(48+10)+10,64),(21,29,40,255))
    for j,k in enumerate((n1,new,n2,'mage_channel' if new!='basic_focus' else 'cleric_prayer')):
        row.alpha_composite(icon_of(k).resize((48,48),Image.NEAREST),(10+j*58,8))
    board.paste(row.convert('RGB'),(3*CW+60,y+60))
    r2=Image.new('RGBA',(4*(32+8)+8,40),(21,29,40,255))
    for j,k in enumerate((n1,new,n2,'mage_channel' if new!='basic_focus' else 'cleric_prayer')): r2.alpha_composite(icon_of(k).resize((32,32),Image.NEAREST),(8+j*40,4))
    board.paste(r2.convert('RGB'),(3*CW+60,y+140)); d.text((3*CW+60,y+185),'same four at x2',font=F,fill=(170,180,190))
board.save('docs/art/boards/skill-pictures-16-in-use.png'); print(board.size)
