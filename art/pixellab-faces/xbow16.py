"""Auto-Crossbow v2 (2 bolts) and v3 (4 bolts) at 16/32/64/192 px. python3 xbow16.py (after xbow2.py wrote /tmp/trs/x2_64.png and x3 was cut by hand)"""
import sys
sys.path.insert(0,'art/pixellab-faces');sys.path.insert(0,'tool')
from PIL import Image
import numpy as np
from build import resample
PAL={'A':(9,10,20),'B':(87,114,119),'C':(190,119,43),'D':(222,158,65),'E':(242,193,78),'F':(207,87,60),'G':(136,75,43),'H':(168,181,178),'I':(255,246,224)}
B='EFGGGGGGGGGGGHIA'
O9='AAAAAAABAAAACDAA';O11='AAAAAAABAAACDAAA'
E3='......ABAACDDA..';E4='......ABA.ACDA..';E5='......ABA..ACDA.'
V2=['................','......AAAAAAA...','......ABACDDAA..',E3,E4,E5,O9,B[:7]+'G'+B[8:],O9,B,O9,
    '......ABA.ACDA..','......ABAACDDA..','......ABACDAAA..','......AAAAAA....','................']
# bolt rows: E F G... with bow column (7) = G as in the old picture
V3=['................','......AAAAAAA...','......ABACDDAA..',E3,'AAAAAAABAAACDAAA',B,O9,B,O9,B,O9,B,'AAAAAAABAAACDAAA','......ABACDAAA..','......AAAAAA....','................']
def img(rows):
    a=np.zeros((16,16,4),np.uint8)
    for y,r in enumerate(rows):
        assert len(r)==16,(y,r)
        for x,ch in enumerate(r):
            if ch!='.': a[y,x]=(*PAL[ch],255)
    return Image.fromarray(a)
P='art/handoff/people-faces/'
out={}
out[2]={'16':img(V2),'64':Image.open('/tmp/trs/x2_64.png').convert('RGBA')}
out[3]={'16':img(V3),'64':Image.open('/tmp/trs/x3_64.png').convert('RGBA')}
old={v:np.array(Image.open(P+f'ranger_goblin_arrows_{v}.png').convert('RGBA')) for v in (2,3)}
for v in (2,3):
    for s in (2,3): pass
if __name__=='__main__':
    c=Image.new('RGBA',(4*20,18),(40,40,40,255))
    for k,(v,key) in enumerate([(2,'old'),(2,'16'),(3,'old'),(3,'16')]):
        im=Image.fromarray(old[v]) if key=='old' else out[v]['16'];c.paste(im,(k*20+1,1),im)
    c.resize((c.width*10,c.height*10),Image.NEAREST).save('/tmp/trs/x16_cmp.png')
