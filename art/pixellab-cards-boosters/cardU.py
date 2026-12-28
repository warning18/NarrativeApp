"""Ink: four new gestures (v1 is the circle), v2: bigger than the item, seen around it on two sides. python3 cardU.py"""
import sys; sys.path.insert(0,'art/pixellab-cards-boosters')
import numpy as np
from PIL import Image
import cardT as T
H=T.H
def thick_fall():
    a=np.array(Image.open(T.R+'K_strokes_0_s1.png').convert('RGBA')); l=T.lumv(a); m=(l<110)&(a[...,3]>0)
    from scipy import ndimage as ndi
    lab,n=ndi.label(ndi.binary_dilation(m,iterations=2)); sz=ndi.sum(m,lab,range(1,n+1)); mm=(lab==1+int(np.argmax(sz)))&m       # the thickest stroke of the sheet
    s=T.crop_mask(a,mm); return np.rot90(s,-1)                                 # recut: one thick stroke falling from the top
G=[(thick_fall,(92,52),'boots_worn_leather.png','Bottes de cuir usées','1','BOTTES','ARM',4),
   (lambda:T.flat(T.gest('K_i_cross3_0_s3'),'090A14'),(18,58),'armor_leather.png','Pourpoint de cuir bouilli','1','ARMURE','ARM',4),
   (lambda:T.flat(T.gest('K_i_sweep2_0_s3'),'090A14'),(20,118),'charm_lucky_coin.png','Pièce porte-bonheur','+1','CHARME','CHANCE',4),
   (lambda:T.flat(T.gest('K_i_drop_0_s1',biggest=False),'090A14'),(70,56),'potion_minor.png','Petite potion de soin','+5','POTION','PV',4)]
def build():
    out=[]
    for (gf,pos,item,name,num,slot,stat,sc) in G:
        g=gf(); a=T.card(g,pos); out.append((a,T.mock(a,item,name,num,slot,stat,sc)))
    return out
if __name__=='__main__':
    import os; O='art/handoff/card-ink-more/'; os.makedirs(O,exist_ok=True); out=build()
    for (a,m),k in zip(out,['split','cross','sweep','drop']): Image.fromarray(a).save(O+f'card_ink_{k}_216x400.png'); Image.fromarray(m).save(O+f'card_ink_{k}_mock_216x400.png')
    v1=np.array(Image.open('art/handoff/card-abstract/card_ink_common_cutlass_mock_216x400.png').convert('RGBA')); row=[v1]+[m for a,m in out]
    T.board('docs/art/boards/card-ink-versions.png',row); T.board('/tmp/u1.png',row[:3]); T.board('/tmp/u2.png',row[3:])
