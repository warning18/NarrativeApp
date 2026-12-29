"""The nine chosen gestures as clean files: the bare card (vellum, edge, hairline, the gesture; no item, no text) and the gesture alone on a transparent 216x400 canvas (clipped to y52..240 and to the card shape). 0 gens. python3 cardX.py"""
import sys,json; sys.path.insert(0,'art/pixellab-cards-boosters')
import numpy as np
from PIL import Image
import cardT as T, cardR as R, cardU as U, cardV as V
H=T.H
def layer(sprite,pos):
    a=np.zeros((400,216,4),np.uint8); card=R.rr(400,216,6,6,210,394,14); pic=np.zeros((400,216),bool); pic[52:241]=True; x0,y0=pos; s=sprite
    for j in range(s.shape[0]):
        for i in range(s.shape[1]):
            if s[j,i,3]:
                x,y=i+x0,j+y0
                if 0<=x<216 and 0<=y<400 and card[y,x] and pic[y,x]: a[y,x]=s[j,i]
    return a
def gestures():
    G={}
    G['ink_circle']=(R.gesture('K_g_ink_0_s1'),(30,60),'394A50')
    G['ink_sweep']=(T.flat(T.gest('K_i_sweep2_0_s3'),'090A14'),(20,118),'394A50')
    G['ink_drop']=(T.flat(T.gest('K_i_drop_0_s1',biggest=False),'090A14'),(70,56),'394A50')
    G['wave_arc']=(R.gesture('K_g_wave_0_s1',R.clean_wave),(-34,56),'3C5E8B')
    G['wave_curl']=(V.WAVE[0][0](),V.WAVE[0][1],'3C5E8B')
    G['wave_moon']=(V.WAVE[2][0](),V.WAVE[2][1],'3C5E8B')
    G['wave_spray']=(V.WAVE[3][0](),V.WAVE[3][1],'3C5E8B')
    G['tonga_planes']=(T.flat2(R.gesture('K_g_tonga_0_s1')),(86,56),'7A4841')
    G['tonga_band']=(V.TONGA[2][0](),V.TONGA[2][1],'7A4841')
    return G
if __name__=='__main__':
    import os; O='art/handoff/card-gestures-chosen/'; os.makedirs(O,exist_ok=True); meta={}
    for k,(g,pos,hair) in gestures().items():
        Image.fromarray(T.card(g,pos,hair)).save(O+f'card_{k}_bare_216x400.png')
        Image.fromarray(layer(g,pos)).save(O+f'gesture_{k}_layer_216x400.png')
        Image.fromarray(g).save(O+f'gesture_{k}_sprite.png'); meta[k]=dict(sprite_size=[int(g.shape[1]),int(g.shape[0])],position=list(pos),hairline='#'+hair,clip='y52..240 and the rounded card shape')
    json.dump(meta,open(O+'gestures.json','w'),indent=1)
    stone=(36,44,52,255); B=Image.new('RGBA',(9*236+20,430),stone)
    for i,k in enumerate(meta): B.alpha_composite(Image.open(O+f'card_{k}_bare_216x400.png').convert('RGBA').resize((112,207),Image.LANCZOS).resize((224,414),Image.NEAREST),(i*236+6,8))
    B.convert('RGB').save('docs/art/boards/card-gestures-chosen-9.png')
