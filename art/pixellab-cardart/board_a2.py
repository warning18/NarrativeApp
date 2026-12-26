"""A2: the skill's picture on a quiet ground (card paper, or dark ink), only a thin edge and a small wash in the fight's own element colour. 0 gens."""
import sys; sys.path.insert(0,'art/pixellab-cardart')
import board as B
from board import *
import json
SK=json.load(open('assets/gamedata/skills.json')); SK=SK if isinstance(SK,dict) else {x['id']:x for x in SK}
H=lambda v:((v>>16)&255,(v>>8)&255,v&255)
RAMP={'Fire':(H(0xF08A2A),H(0xC4421C)),'Water':(H(0x5AA6E0),H(0x2A62A8)),'Ice':(H(0x5A8AB0),H(0xA8D8F0)),'Electricity':(H(0x8AB4FF),H(0x3A5ADC)),'Earth':(H(0x8A7A4A),H(0x5A4A2A)),'Wind':(H(0xA8D8B0),H(0x5A8A6A)),'Light':(H(0xF4D870),H(0xC8A030)),'Void':(H(0x7A3AA8),H(0x3A1A5A)),'Poison':(H(0x4F9A3A),H(0x2D5E22)),'None':(H(0x819796),H(0x577277))}
KIND_OF={'rogue_poison_blade':'Poison'}
def elem(sid): return KIND_OF.get(sid) or SK[sid].get('element') or 'None'
def card2(name,l1,l2,rank,stat,icon,sid,ground):
    c=B.card(name,l1,l2,rank,stat,icon,'attack','today')            # the base card (paper, band, text)
    wx,wy=13*S,9*S; mid,deep=RAMP[elem(sid)]
    if ground=='paper':
        win=B.GROUND.copy()
    else:
        win=Image.new('RGBA',(96*S,64*S),(21,29,40,255))
    ov=Image.new('RGBA',win.size,(0,0,0,0)); od=ImageDraw.Draw(ov)
    for y in range(32*S,64*S,4):                                      # a small wash at the foot of the window
        od.rectangle((0,y,96*S,y+3),fill=mid+(int(95*(y-32*S)/(32*S)),))
    win.alpha_composite(ov)
    wd=ImageDraw.Draw(win); wd.rectangle((0,0,96*S-1,64*S-1),outline=mid+(255,),width=3)   # the thin edge
    k=64//icon.height; pic=icon.resize((icon.width*k*S,icon.height*k*S),Image.NEAREST)
    win.alpha_composite(pic,((96*S-pic.width)//2,(64*S-pic.height)//2))
    c.alpha_composite(win,(wx,wy)); return c
def hand2(skills,ground):
    h=Image.new('RGBA',(384*S,214*S),(21,29,40,255))
    for (n,l1,l2,r,st,sid,cls),x in zip(skills,[2,131,260]):
        cd=card2(n,l1,l2,r,st,img(IC+sid+'.png'),sid,ground); h.alpha_composite(cd.crop((0,0,W,210*S)),(x*S,2*S))
    return h
def hand0(skills):
    h=Image.new('RGBA',(384*S,214*S),(21,29,40,255))
    for (n,l1,l2,r,st,sid,cls),x in zip(skills,[2,131,260]):
        cd=B.card(n,l1,l2,r,st,img(IC+sid+'.png'),cls,'today'); h.alpha_composite(cd.crop((0,0,W,210*S)),(x*S,2*S))
    return h
if __name__=='__main__':
    LBL=FONT('PixelifySans-Regular.ttf',26)
    heads=['today: the one book','A2 paper: picture on the card\'s paper, thin element edge, small wash','A2 ink: picture on dark ink, thin element edge, small wash']
    cw=384*S; ch=214*S; gap=24; lab=70
    Wt=3*cw+4*gap+140; Ht=lab+2*(ch+gap)+gap
    img_=Image.new('RGB',(Wt,Ht),(14,19,28)); d=ImageDraw.Draw(img_)
    for j,t in enumerate(heads): d.text((140+gap+j*(cw+gap),20),t,font=FONT('PixelifySans-Regular.ttf',20),fill=(231,213,179))
    for i,cal in enumerate(['Warrior','Mage']):
        sk=B.HANDS[cal]; y=lab+gap+i*(ch+gap); d.text((20,y+ch//2-14),cal,font=LBL,fill=(231,213,179))
        for j,hh in enumerate((hand0(sk),hand2(sk,'paper'),hand2(sk,'ink'))): img_.paste(hh.convert('RGB'),(140+gap+j*(cw+gap),y))
    img_.save('docs/art/boards/skill-card-pictures-a2.png'); print(img_.size)
