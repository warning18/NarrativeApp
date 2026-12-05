"""Full set of die face plates by families: 12 base textures (PixelLab, fur by code), a gradient map per die (muted ink ramp), calm middle, Apollo snap, cream double-line frame. 0 gens. python3 art/pixellab-dice/fam_mix.py"""
import json,os,random,numpy as np
from PIL import Image,ImageFilter
H=lambda s:tuple(int(s[i:i+2],16) for i in (0,2,4))
PAL=[H(c) for c in '172038 253A5E 3C5E8B 4F8FBA 73BED3 A4DDDB 19332D 25562E 468232 75A743 A8CA58 D0DA91 4D2B32 7A4841 AD7757 C09473 D7B594 E7D5B3 341C27 602C2C 884B2B BE772B DE9E41 E8C170 241527 411D31 752438 A53030 CF573C DA863E 1E1D39 402751 7A367B A23E8C C65197 DF84A5 090A14 10141F 151D28 202E37 394A50 577277 819796 A8B5B2 C7CFCC EBEDE9 F2C14E FFF6E0'.split()]
PA=np.array(PAL,float)
INSET={'stone':4,'iron':3,'wood':4,'bone':6,'glass':3,'bronze':7,'wax':7,'lacquer':3,'fur':0,'silver':6,'mud':7,'bamboo':3}
# die id: (family, dark, mid, light, accent colour or None)
D={
'starter_die':('bone','2e2a24','746a58','b4a88c',None),'tally_die':('bone','2e2a24','746a58','b4a88c',None),
'iron_die':('iron','151d28','394a50','819796',None),
'tide_die':('glass','10282c','2c5a5c','6f9c98',None),
'storm_die':('glass','1c2026','46505e','96a0aa',None),
'stone_die':('stone','1c1a18','48423a','7a7060',None),
'shadow_die':('lacquer','090a14','1e2230','4a4f66',None),
'holy_die':('bone','3a3020','a89868','dccfae','C9A24A'),
'berserker_die':('iron','1a0d10','5a2024','9a4a40',None),
'arcane_die':('glass','1a1040','4a3a90','8a7ad0',None),
'huntsman_die':('wood','1e1810','4a3a28','8a7050',None),
'vess_die':('glass','0a1a2a','1e4660','5a90a8',None),
'grosh_die':('bone','3a3018','8a7840','c8b478',None),
'hound_die':('fur','0e0e12','6a6a70','dcdcd6',None),
'apprentice_die':('stone','3a3c40','9a9c9a','dcdcd2',None),
'sage_die':('glass','141a38','3a5688','9ab4dc',None),
'tobin_die':('bronze','241a0e','5c4527','a07840',None),
'malrik_die':('iron','241410','6a3a24','8a5230',None),
'gambler_die':('bone','342a28','8a7e70','c8bca4','752438'),
'twinfang_die':('bone','22221f','6e6a5a','a09a84',None),
'bulwark_die':('stone','15181f','3c424c','7a828c',None),
'pilgrim_die':('wood','2a241c','6a5a44','b09a78',None),
'tempest_die':('iron','0e1220','262e46','4a5878','DE9E41'),
'ossuary_die':('stone','1e1a16','5e5444','a09474',None),
'vigil_die':('wax','3a2a14','8a6a30','c8a460',None),
'tearglass_die':('glass','08201e','1c4a48','4c8a84',None),
'headsman_die':('iron','0a0a0c','24242a','4a4a52','A53030'),
'greenwood_die':('wood','121e14','2c4a2c','5a7a46',None),
'chorus_die':('silver','1e242a','6a747a','b4bcc0',None),
'lantern_die':('bronze','2a2010','6a5424','b49a52',None),
'cinder_die':('lacquer','0e0a0a','2a1c1a','6a3022','752438'),
'court_die':('mud','1a2214','3c4a28','6a7a44',None),
'bamboo_tex':('bamboo','141e10','3c5428','84a05a',None),
}
J=json.load(open('art/pixellab-dice/jobs_fam.json'))
def base(f):
    if f=='fur':
        r=random.Random(7);L=np.full((40,40),0.25)
        for _ in range(110):
            x=r.randint(0,39);y=r.randint(0,39);v=r.choice([0.05,0.95,0.6])
            for k in range(r.randint(3,6)):
                if 0<=x+k<40 and 0<=y+k//2<40:L[y+k//2,x+k]=v
        return L
    n=INSET[f];im=Image.open(f'art/pixellab-dice/raw/fam_{f}_{len(J[f])-1}/get_image_0.png').convert('RGB')
    im=im.crop((n,n,48-n,48-n)).resize((40,40),Image.NEAREST)
    if f in('lacquer','glass','wax','mud','silver'):im=im.filter(ImageFilter.MedianFilter(3))  # removes isolated round specks
    a=np.array(im,float)/255;return a@np.array([.3,.55,.15])
def centre_lum(im):
    a=np.array(im.convert('RGB'),float)[16:32,16:32];return float((a@np.array([.299,.587,.114])).mean()/255)
PALE=('bamboo_tex','holy_die','apprentice_die','gambler_die','grosh_die','chorus_die','starter_die','tally_die','vigil_die','twinfang_die')
def render(f,dk,md,lt,acc,gain=1.0):
    g=lambda c:'%02x%02x%02x'%tuple(int(v*gain) for v in H(c))
    md,lt=g(md),g(lt)
    L=base(f);L=(L-L.min())/(np.ptp(L)+1e-6)
    yy,xx=np.mgrid[0:40,0:40];r=np.minimum(1,np.hypot(xx-19.5,yy-19.5)/19.5)
    L=0.5+(L-0.5)*((0.12 if f=='fur' else 0.35)+(0.88 if f=='fur' else 0.65)*r**1.5)            # calm middle, detail toward the edges
    ramp=np.array([H(dk),H(md),H(lt)],float);t=np.round(np.clip(L,0,1)*5)/5*2      # six tones per die
    lo=np.floor(np.minimum(t,1.999)).astype(int);fr=(t-lo)[...,None]
    col=ramp[lo]*(1-fr)+ramp[lo+1]*fr
    out=Image.new('RGB',(48,48));px=out.load()
    for y in range(48):
        for x in range(48):
            e=min(x,y,47-x,47-y)
            if e<2:px[x,y]=H('EBEDE9')
            elif e==2:px[x,y]=H('151D28')
            elif e==3:px[x,y]=H('A8B5B2')
            elif e==4 and acc:px[x,y]=H(acc)
            else:
                px[x,y]=tuple(int(v) for v in col[y-4,x-4])
    return out
if __name__=='__main__':
    os.makedirs('art/pixellab-dice/handoff_mix',exist_ok=True)
    for k,v in D.items():
        gain=1.0;im=render(*v)
        while (k in PALE or k=='hound_die') and centre_lum(im)>0.37 and gain>0.3:
            gain-=0.03;im=render(*v,gain=gain)
        im.save(f'art/pixellab-dice/handoff_mix/{k}_face48_mix.png');print(k,round(centre_lum(im),2),round(gain,2))
