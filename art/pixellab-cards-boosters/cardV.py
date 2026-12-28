"""Hokusai and Tonga: four new gestures each (version 1 stays). python3 cardV.py <wave|tonga>"""
import sys; sys.path.insert(0,'art/pixellab-cards-boosters')
import numpy as np
from PIL import Image
import cardT as T
H=T.H; SK='/tmp/sk/assets/icons/skills/basic_strike.png'
def blue(name):
    a=np.array(Image.open(T.R+name+'.png').convert('RGBA')); r=a[...,0].astype(int); b=a[...,2].astype(int); m=(b>r+25)&(a[...,3]>0)
    return T.crop_mask(a,m)
def brownblack(name,all_brown=False):
    a=np.array(Image.open(T.R+name+'.png').convert('RGBA')); m=(T.lumv(a)<175)&(a[...,3]>0); g=T.flat2(T.crop_mask(a,m))
    if all_brown: mm=g[...,3]>0; g[mm,:3]=H('AD7757')[:3]          # no dark underside: flat bars
    return g
WAVE=[(lambda:blue('K_w_curl_0_s1'),(30,52),'shield_t2.png','Bouclier rond en bois','2','BOUCLIER','ARM',4),
      (lambda:blue('K_w_currents_0_s1'),(46,56),'greaves_hide.png','Jambières de cuir brut','1','JAMBIÈRES','ARM',4),
      (lambda:blue('K_w_moon2_0_s3'),(14,52),'circlet_radiance.png','Diadème radieux','+2','DIADÈME','LUMIÈRE',4),
      (lambda:blue('K_w_spray2_0_s2'),(8,52),'potion_major.png','Grande potion de soin','+10','POTION','PV',4)]
TONGA=[(lambda:brownblack('K_t_tri_0_s1'),(14,76),'helm_iron_cap.png','Calotte de fer','1','CASQUE','ARM',4),
       (lambda:brownblack('K_t_step_0_s1'),(70,66),'dagger_t2.png','Surin d’os','1','ARME','ATQ',3),
       (lambda:brownblack('K_t_band_0_s1'),(-6,100),'harborwatch_lantern.png','Lanterne de la Garde du port','1','ARTEFACT','ARM',3),
       (lambda:brownblack('K_t_bars_0_s1',True),(60,96),SK,'Frappe de base','+1','COMPÉTENCE','RANG',7)]
def build(style):
    L=WAVE if style=='wave' else TONGA; hair='3C5E8B' if style=='wave' else '7A4841'; out=[]
    for (gf,pos,item,name,num,slot,stat,sc) in L:
        g=gf(); a=T.card(g,pos,hair); out.append((a,T.mock(a,item,name,num,slot,stat,sc)))
    return out
if __name__=='__main__':
    import os; st=sys.argv[1]; O=f'art/handoff/card-{st}-more/'; os.makedirs(O,exist_ok=True); out=build(st)
    names=['curl','currents','moon','spray'] if st=='wave' else ['triangles','steps','band','bars']
    for (a,m),k in zip(out,names): Image.fromarray(a).save(O+f'card_{st}_{k}_216x400.png'); Image.fromarray(m).save(O+f'card_{st}_{k}_mock_216x400.png')
    v1=np.array(Image.open(f'art/handoff/card-abstract/card_{st}_common_cutlass_mock_216x400.png').convert('RGBA'))
    row=[v1]+[m for a,m in out]; T.board(f'docs/art/boards/card-{st}-versions.png',row); T.board(f'/tmp/v_{st}1.png',row[:3]); T.board(f'/tmp/v_{st}2.png',row[3:])
