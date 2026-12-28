"""Ink: four new gestures (v1 is the circle). python3 cardU.py"""
import sys; sys.path.insert(0,'art/pixellab-cards-boosters')
import numpy as np
from PIL import Image
import cardT as T
H=T.H
G=[('K_i_split2_0_s2',dict(biggest=True),('flat','090A14'),(140,62),'boots_worn_leather.png','Bottes de cuir usées','1','BOTTES','ARM',5),
   ('K_i_cross2_0_s2',dict(biggest=True),('flat','090A14'),(-34,76),'armor_leather.png','Pourpoint de cuir bouilli','1','ARMURE','ARM',5),
   ('K_i_sweep_0_s1',dict(biggest=True),('flat','202E37'),(30,150),'charm_lucky_coin.png','Pièce porte-bonheur','+1','CHARME','CHANCE',5),
   ('K_i_drop_0_s1',dict(biggest=False),('flat','090A14'),(84,56),'potion_minor.png','Petite potion de soin','+5','POTION','PV',5)]
def build():
    out=[]
    for (n,kw,(mode,col),pos,item,name,num,slot,stat,sc) in G:
        g=T.gest(n,**kw); g=T.flat(g,col); a=T.card(g,pos)
        out.append((a,T.mock(a,item,name,num,slot,stat,sc)))
    return out
if __name__=='__main__':
    import os; O='art/handoff/card-ink-more/'; os.makedirs(O,exist_ok=True); out=build()
    names=['split','cross','sweep','drop']
    for (a,m),k in zip(out,names): Image.fromarray(a).save(O+f'card_ink_{k}_216x400.png'); Image.fromarray(m).save(O+f'card_ink_{k}_mock_216x400.png')
    v1=np.array(Image.open('art/handoff/card-abstract/card_ink_common_cutlass_mock_216x400.png').convert('RGBA'))
    row=[v1]+[m for a,m in out]; T.board('docs/art/boards/card-ink-versions.png',row); T.board('/tmp/u1.png',row[:3]); T.board('/tmp/u2.png',row[3:])
