"""Apollo-snap the 7 picked pictures, hard alpha, centre; 32x32 and a 16x16 reduction (box average, snapped again)."""
import numpy as np
from PIL import Image,ImageDraw,ImageFont
APOLLO="172038 253A5E 3C5E8B 4F8FBA 73BED3 A4DDDB 19332D 25562E 468232 75A743 A8CA58 D0DA91 4D2B32 7A4841 AD7757 C09473 D7B594 E7D5B3 341C27 602C2C 884B2B BE772B DE9E41 E8C170 241527 411D31 752438 A53030 CF573C DA863E 1E1D39 402751 7A367B A23E8C C65197 DF84A5 090A14 10141F 151D28 202E37 394A50 577277 819796 A8B5B2 C7CFCC EBEDE9 F2C14E FFF6E0".split()
PAL=np.array([[int(h[i:i+2],16) for i in (0,2,4)] for h in APOLLO])
def snap(rgb):
    r=(PAL[:,0]+rgb[...,None,0])/2; d=rgb[...,None,:]-PAL
    dist=(2+r/256)*d[...,0]**2+4*d[...,1]**2+(2+(255-r)/256)*d[...,2]**2
    return PAL[dist.argmin(-1)].astype(np.uint8)
PICK={'basic_focus':'basic_focus_0_s1','basic_mend':'basic_mend_0_s1','edict_of_silence':'edict_of_silence_0_s1','glass_reflection':'glass_reflection_0_s1','hex_of_ill_luck':'hex_of_ill_luck_0_s1','rotting_mark':'rotting_mark_0_s1','shroud_reflection':'shroud_reflection_0_s1'}
def centre(a):
    ys,xs=np.where(a[...,3]>0); y0,y1,x0,x1=ys.min(),ys.max()+1,xs.min(),xs.max()+1
    h,w=a.shape[:2]; out=np.zeros_like(a); cy=(h-(y1-y0))//2; cx=(w-(x1-x0))//2
    out[cy:cy+y1-y0,cx:cx+x1-x0]=a[y0:y1,x0:x1]; return out
def to32(p):
    a=np.array(Image.open(p).convert('RGBA')); a[...,3]=np.where(a[...,3]>127,255,0)
    a[...,:3]=snap(a[...,:3].astype(float)); a[a[...,3]==0]=0; return centre(a)
def to16(a32):
    im=Image.fromarray(a32); pre=np.array(im).astype(float); w=pre[...,3:4]/255
    prem=pre[...,:3]*w; sm=Image.fromarray(np.dstack([prem,pre[...,3:4]]).astype(np.uint8)).resize((16,16),Image.BOX)
    s=np.array(sm).astype(float); al=s[...,3:4]/255; rgb=np.where(al>0,s[...,:3]/np.maximum(al,1e-3),0)
    o=np.zeros((16,16,4),np.uint8); o[...,:3]=snap(rgb); o[...,3]=np.where(s[...,3]>110,255,0); o[o[...,3]==0]=0
    # a 1 px ink outline where the reduction left the edge open
    return o
if __name__=='__main__':
    NB={'basic_focus':'focus_mind','basic_mend':'mending_touch','edict_of_silence':'disorienting_pulse','glass_reflection':'mage_mana_shield','hex_of_ill_luck':'voidkin_entropy_touch','rotting_mark':'plague_bite','shroud_reflection':'celestial_ward'}
    F=ImageFont.truetype('assets/fonts/PixelifySans-Regular.ttf',11)
    W=Image.new('RGBA',(7*140,330),(40,50,64,255)); d=ImageDraw.Draw(W)
    for i,(k,n) in enumerate(PICK.items()):
        a=to32(f'art/pixellab-skillpics/raw/{n}.png'); b=to16(a)
        Image.fromarray(a).save(f'art/handoff/skill-pictures/{k}.png')
        old=Image.open(f'/tmp/sk/assets/icons/skills/{NB[k]}.png').convert('RGBA')
        x=i*140; d.text((x+4,2),k[:18],font=F,fill=(231,213,179,255))
        W.alpha_composite(old.resize((64,64),Image.NEAREST),(x+4,18)); d.text((x+4,84),'today (borrowed)',font=F,fill=(170,180,190,255))
        W.alpha_composite(Image.fromarray(a).resize((96,96),Image.NEAREST),(x+4,100)); d.text((x+4,198),'new 32 px (x3)',font=F,fill=(170,180,190,255))
        W.alpha_composite(Image.fromarray(b).resize((64,64),Image.NEAREST),(x+4,214)); d.text((x+4,280),'new 16 px (x4)',font=F,fill=(170,180,190,255))
        W.alpha_composite(Image.fromarray(b),(x+84,230)); W.alpha_composite(old,(x+84,250))
    W.convert('RGB').save('docs/art/boards/skill-pictures-seven.png')
