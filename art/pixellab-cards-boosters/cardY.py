"""The nine chosen shapes in the five rarity colours (the type is the shape, the rarity is the colour), by hand from the clean layers, 0 gens. Two shades of one colour; the red dab takes the body colour. python3 cardY.py"""
import sys,json; sys.path.insert(0,'art/pixellab-cards-boosters')
import numpy as np
from PIL import Image
from scipy import ndimage as ndi
import cardT as T, cardR as R, cardX as X
H=T.H
# body (the brighter tone), the darker plane, the lighter plane / streaks / line
PAIR={'common':('090A14','090A14','394A50'),'uncommon':('468232','25562E','A8CA58'),'rare':('4F8FBA','253A5E','73BED3'),'epic':('7A367B','402751','C65197'),'legendary':('DE9E41','BE772B','F2C14E')}
HAIR={'common':'394A50','uncommon':'468232','rare':'3C5E8B','epic':'7A367B','legendary':'DE9E41'}
def lv(a): return 0.3*a[...,0]+0.59*a[...,1]+0.11*a[...,2]
def recolour(name,s,rar):
    body,dark,light=[H(c)[:3] for c in PAIR[rar]]; o=s.copy(); m=o[...,3]>0; l=lv(o)
    if name in ('tonga_planes','tonga_band'):          # two planes: the brown one takes the body tone (the lighter grey for the common), the black one the darker
        warm=(o[...,0].astype(int)>o[...,2].astype(int)+25)&(l>70); lighter=light if rar=='common' else body
        o[m,:3]=np.where(warm[m][:,None],lighter,dark)
    elif name=='wave_moon':                            # the disc the body tone, the thin line and the lower band the lighter
        o[m,:3]=np.where((l>150)[m][:,None],light,body)
    else:                                              # one colour: the body tone, the lightest dry streaks the lighter tone
        thr=np.percentile(l[m],90) if m.any() else 0; sel=l>=thr+1
        if name=='ink_circle': sel=sel&~((o[...,0]>150)&(o[...,1]<120))
        o[m,:3]=np.where(sel[m][:,None],light,body)
    return o
if __name__=='__main__':
    import os; O='art/handoff/card-shapes-colours/'; G=X.gestures(); names=list(G)
    for rar in PAIR: os.makedirs(O+rar,exist_ok=True)
    for k,(g,pos,_) in G.items():
        for rar in PAIR:
            s=recolour(k,g,rar); Image.fromarray(T.card(s,pos,HAIR[rar])).save(O+f'{rar}/card_{k}_{rar}_bare_216x400.png'); Image.fromarray(X.layer(s,pos)).save(O+f'{rar}/gesture_{k}_{rar}_layer_216x400.png')
    stone=(36,44,52,255); B=Image.new('RGBA',(9*118+10,5*215+10),stone)
    for r,rar in enumerate(PAIR):
        for i,k in enumerate(names):
            B.alpha_composite(Image.open(O+f'{rar}/card_{k}_{rar}_bare_216x400.png').convert('RGBA').resize((112,207),Image.LANCZOS),(i*118+6,r*215+6))
    B.convert('RGB').save('docs/art/boards/card-shapes-colours-45.png'); B.convert('RGB').save('/tmp/c45.png')
