"""Before/after board: each skill's own picture on its card (composition from the card's own assets, 0 gens).
today = the one open book; A = the skill's icon large in the window on its colour (attack red, defence blue, magic violet); B = the book kept, the skill's emblem on its cover."""
import json,hashlib
from PIL import Image,ImageDraw,ImageFont
C='/tmp/c519/assets/visuals/tower_cards/'; IC='assets/icons/skills/'
FONT=lambda n,s:ImageFont.truetype(f'assets/fonts/{n}',s)
SC=lambda s:FONT('IMFellEnglishSC-Regular.ttf',s); SP=lambda s:FONT('Spectral-Regular.ttf',s); PX=lambda s:FONT('PixelifySans-Regular.ttf',s)
INK=(9,10,20,255); CREAM=(255,246,224,255); PAPER=(231,213,179,255); DARK=(32,46,55,255)
KIND={'attack':((165,48,48),(207,87,60),(65,29,49)),'defence':((60,94,139),(79,143,186),(23,32,56)),'magic':((122,54,123),(162,62,140),(30,29,57))}
S=2   # all drawing at x2 of the card's own 122 x 201
W,H=122*S,201*S
def img(p): return Image.open(p).convert('RGBA')
def up(im,k=S): return im.resize((im.width*k,im.height*k),Image.NEAREST)
BOOK=up(img(C+'skill_book.png')); GROUND=up(img(C+'card_bg_skill.png'))
def card(name,line1,line2,rank,stat,icon,cls,variant):
    c=Image.new('RGBA',(W,H),(0,0,0,0)); d=ImageDraw.Draw(c)
    d.rounded_rectangle((0,0,W-1,H-1),radius=8,fill=CREAM,outline=INK,width=3)
    wx,wy=13*S,9*S                                   # the picture's window, 96 x 64
    if variant=='A':
        dark,mid,deep=KIND[cls]
        win=Image.new('RGBA',(96*S,64*S),mid+(255,)); wd=ImageDraw.Draw(win)
        wd.rectangle((0,0,96*S-1,64*S-1),outline=dark+(255,),width=4)
        ov=Image.new('RGBA',win.size,(0,0,0,0)); od=ImageDraw.Draw(ov)
        for y in range(0,64*S,6):                    # a soft vertical shade, in steps
            a=int(190*y/(64*S)); od.rectangle((0,y,96*S,y+5),fill=deep+(a,))
        win.alpha_composite(ov); wd=ImageDraw.Draw(win); wd.rectangle((0,0,96*S-1,64*S-1),outline=dark+(255,),width=4)
        # a pale disc behind the picture
        k=64//icon.height; pic=up(icon,k*S//S) if False else icon.resize((icon.width*k*S//1,icon.height*k*S//1),Image.NEAREST) if k*icon.height*S<=64*S else icon
        # icon: drawn so its height is 64 px of the card's 201 (x S)
        pic=icon.resize((icon.width*(64//icon.height)*S//1,icon.height*(64//icon.height)*S//1),Image.NEAREST)
        sh=Image.new('RGBA',pic.size,(0,0,0,0)); 
        win.alpha_composite(pic,((96*S-pic.width)//2,(64*S-pic.height)//2))
        c.alpha_composite(win,(wx,wy))
    else:
        win=GROUND.copy(); book=BOOK.copy()
        win.alpha_composite(book,(0,0)) if False else None
        c.alpha_composite(book,(wx,wy))
        if variant=='B':
            # the skill's emblem on the cover: an ink plate on the lower cover, the 16 px icon x2 on it
            e=icon.resize((icon.width*S*1,icon.height*S*1),Image.NEAREST)
            plate=Image.new('RGBA',(e.width+8,e.height+8),(0,0,0,0)); pd=ImageDraw.Draw(plate)
            pd.rounded_rectangle((0,0,plate.width-1,plate.height-1),radius=6,fill=(21,29,40,255),outline=(231,213,179,255),width=2)
            plate.alpha_composite(e,(4,4)); c.alpha_composite(plate,(wx+(96*S-plate.width)//2,wy+64*S-plate.height-3*S))
    d.rectangle((6*S,78*S,116*S,96*S),fill=INK)
    d.text((61*S,87*S),name,font=SC(9*S),fill=CREAM,anchor='mm')
    d.text((61*S,108*S),line1,font=SP(8*S),fill=DARK,anchor='mm'); d.text((61*S,121*S),line2,font=SP(7*S),fill=(87,114,119,255),anchor='mm')
    d.text((10*S,142*S),'Rank',font=SP(6*S),fill=DARK); 
    for i in range(6): d.rectangle(((38+i*9)*S,(143)*S,(44+i*9)*S,(149)*S),fill=INK if i<rank else CREAM,outline=INK,width=2)
    d.rounded_rectangle((38*S,166*S,84*S,184*S),radius=9*S,outline=INK,width=3,fill=CREAM)
    d.text((61*S,175*S),stat,font=PX(8*S),fill=INK,anchor='mm')
    return c
HANDS={
 'Warrior':[('Shield Bash','Damage 9 · stuns 1 turn','Impact',2,'+1 STR','warrior_shield_bash','attack'),('Iron Stance','Block 6 · +2 armour','Defence',1,'+1 CON','warrior_iron_stance','defence'),('Whirlwind','Damage 8 to all foes','Blade',3,'+1 STR','warrior_whirlwind','attack')],
 'Mage':[('Cinnabar Blot','Damage 11 · burns','Fire',2,'+1 INT','fireball','magic'),('Mana Shield','Block 7 · wet ink','Ward',1,'+1 INT','mage_mana_shield','defence'),('Frost Nova','Damage 6 · chills all','Ice',2,'+1 INT','mage_frost_nova','magic')],
 'Rogue':[('Backstab','Damage 10 · from behind','Pierce',2,'+1 DEX','rogue_backstab','attack'),('Smoke Bomb','Block 5 · hide a turn','Smoke',1,'+1 DEX','rogue_smoke_bomb','defence'),('Poison Blade','Damage 5 · poisons','Poison',2,'+1 DEX','rogue_poison_blade','magic')],
 'Cleric':[('Holy Light','Damage 8 · cleansing beam','Radiance',2,'+1 WIS','cleric_holy_light','magic'),('Sanctuary','Block 6 · ward the next blow','Ward',1,'+1 WIS','cleric_sanctuary','defence'),('Smite','Damage 12 · righteous','Radiance',3,'+1 WIS','cleric_smite','attack')],
 'Ranger':[('Aimed Shot','Damage 11 · one foe','Arrows',2,'+1 DEX','ranger_aimed_shot','attack'),('Camouflage','Block 5 · hard to hit','Guile',1,'+1 WIS','ranger_camouflage','defence'),('Multi Shot','Damage 5 · three foes','Volley',2,'+1 DEX','ranger_multi_shot','attack')],
}
def hand(skills,variant):
    h=Image.new('RGBA',(384*S,214*S),(21,29,40,255))
    xs=[2,131,260]
    for (n,l1,l2,r,st,sid,cls),x in zip(skills,xs):
        cd=card(n,l1,l2,r,st,img(IC+sid+'.png'),cls,variant); h.alpha_composite(cd,(x*S,16*S)) if False else h.alpha_composite(cd.crop((0,0,W,min(H,210*S))),(x*S,2*S))
    return h
if __name__=='__main__':
    LBL=FONT('PixelifySans-Regular.ttf',26); cap=FONT('Spectral-Regular.ttf',22)
    heads=['today: the one book','A: the skill’s own picture, on its colour','B: the book kept, the skill’s emblem on its cover']
    cw=384*S; ch=214*S; gap=24; lab=70
    Wt=3*cw+4*gap+140; Ht=lab+5*(ch+gap)+gap
    B=Image.new('RGB',(Wt,Ht),(14,19,28)); d=ImageDraw.Draw(B)
    for j,t in enumerate(heads): d.text((140+gap+j*(cw+gap),20),t,font=LBL,fill=(231,213,179))
    for i,(cal,sk) in enumerate(HANDS.items()):
        y=lab+gap+i*(ch+gap); d.text((20,y+ch//2-14),cal,font=LBL,fill=(231,213,179))
        for j,v in enumerate(('today','A','B')):
            B.paste(hand(sk,v).convert('RGB'),(140+gap+j*(cw+gap),y))
    B.save('docs/art/boards/skill-card-pictures-before-after.png'); print(B.size)
