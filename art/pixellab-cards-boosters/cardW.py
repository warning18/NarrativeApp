"""Version 1 of ink, Hokusai and Tonga rebuilt on the same spacing as the new ones (4x item, stat word at 369), Tonga flattened like the others. python3 cardW.py"""
import sys; sys.path.insert(0,'art/pixellab-cards-boosters')
import numpy as np
from PIL import Image
import cardT as T, cardR as R
H=T.H
def v1():
    out={}
    out['ink']=(R.gesture('K_g_ink_0_s1'),(30,60),'394A50')
    out['wave']=(R.gesture('K_g_wave_0_s1',R.clean_wave),(-34,56),'3C5E8B')
    g=R.gesture('K_g_tonga_0_s1'); g=T.flat2(g); out['tonga']=(g,(86,56),'7A4841')
    return out
if __name__=='__main__':
    for k,(g,pos,hair) in v1().items():
        a=T.card(g,pos,hair); m=T.mock(a,'sword_t2.png','Coutelas de bronze','2','ARME','ATQ',4)
        Image.fromarray(a).save(f'art/handoff/card-abstract/card_{k}_common_216x400.png'); Image.fromarray(m).save(f'art/handoff/card-abstract/card_{k}_common_cutlass_mock_216x400.png')
