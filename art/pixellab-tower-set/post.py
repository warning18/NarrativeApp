"""Snap and build the board. python3 art/pixellab-tower-set/post.py [pick.json]"""
import sys,os,json,numpy as np
sys.path.insert(0,'art/pixellab-cutpaper');sys.path.insert(0,'art/pixellab-icons-v2')
import snap as CPS,darksnap
from simplify import simplify
from PIL import Image,ImageDraw
H=lambda s:tuple(int(s[i:i+2],16) for i in (0,2,4))
APOLLO=[H(c) for c in '172038 253A5E 3C5E8B 4F8FBA 73BED3 A4DDDB 19332D 25562E 468232 75A743 A8CA58 D0DA91 4D2B32 7A4841 AD7757 C09473 D7B594 E7D5B3 341C27 602C2C 884B2B BE772B DE9E41 E8C170 241527 411D31 752438 A53030 CF573C DA863E 1E1D39 402751 7A367B A23E8C C65197 DF84A5 090A14 10141F 151D28 202E37 394A50 577277 819796 A8B5B2 C7CFCC EBEDE9 F2C14E FFF6E0'.split()]
def asnap(im):
    a=np.array(im.convert('RGBA')).astype(float);al=a[...,3]>40;p=np.array(APOLLO,float);d=((a[...,None,:3]-p[None,None])**2*np.array([2,4,3])).sum(3);o=np.zeros_like(a);o[...,:3]=p[d.argmin(2)];o[...,3]=al*255
    pad=np.pad(al,1);ed=al&~(pad[:-2,1:-1]&pad[2:,1:-1]&pad[1:-1,:-2]&pad[1:-1,2:]);o[ed,:3]=H('090A14');return simplify(Image.fromarray(o.astype(np.uint8),'RGBA'),2)
pick=json.load(open(sys.argv[1])) if len(sys.argv)>1 else {}
j=json.load(open('art/pixellab-tower-set/jobs.json'));F='art/pixellab-tower-set/final/';os.makedirs(F,exist_ok=True);PAPER=(231,225,205,255)
def raw(k):
    n=pick.get(k,len(j[k])-1);return Image.open(f'art/pixellab-tower-set/raw/{k}_{n}/get_image_0.png').convert('RGBA')
out={}
RENAME={'glyph_parley2':'glyph_parley','event_shortcut2':'event_shortcut'}   # the retries replace the first tries (kept as *_v1 files)
SKIP=set(RENAME.values())
for k in j:
    if k in SKIP:
        r=raw(k)
        if k.startswith('glyph_'):asnap(r).save(f'{F}{k[6:]}32_v1.png')
        else:CPS.snap(r).save(f'{F}event_{k[6:]}_v1.png')
        continue
    kk=k;r=raw(k)
    if k in RENAME:k=RENAME[k]
    if k.startswith('icon_'):t=darksnap.snap(r);t.save(f'{F}{k[5:]}32.png')
    elif k.startswith('glyph_'):
        t=asnap(r);t.save(f'{F}{k[6:]}32.png');s=asnap(t.resize((24,24),Image.BOX));s.save(f'{F}{k[6:]}24.png');out[k]=(t,s);continue
    else:
        lv={'event_shortcut':(15,35,60)}.get(k);t=CPS.snap(r,levels=lv) if lv else CPS.snap(r);t.save(f'{F}event_{k[6:]}.png')
    out[k]=(t,None)
W=Image.new('RGBA',(8*130+10,3*150+200),(26,28,38,255));g=ImageDraw.Draw(W)
g.text((4,2),'foe icons (32 px, dark) | pictorial glyphs (32 and 24 px) | code glyphs (24 px) | event pictures (96 x 64)',fill=(235,235,235))
x=y=0
def cell(i,t,lab,sc=3,row=0):
    X=8+(i%8)*130;Y=16+row*150;b=Image.new('RGBA',t.size,PAPER);b.alpha_composite(t);W.alpha_composite(b.resize((t.width*sc,t.height*sc),Image.NEAREST),(X,Y));g.text((X,Y+t.height*sc+2),lab,fill=(200,200,200));return X,Y
ic=[k for k in out if k.startswith('icon_')]
for i,k in enumerate(ic):cell(i,out[k][0],k[5:][:15])
gl=[k for k in out if k.startswith('glyph_')]
for i,k in enumerate(gl):
    X,Y=cell(i,out[k][0],k[6:],3,1);b=Image.new('RGBA',(24,24),PAPER);b.alpha_composite(out[k][1]);W.alpha_composite(b,(X+98,Y+2) if False else (X+100,Y+70))
cg=['timer','history','leave','warning','dice_fallback']
for i,n in enumerate(cg):
    t=Image.open(f'{F}{n}24.png').convert('RGBA');cell(i,t,n,3,2)
for i,k in enumerate([k for k in out if k.startswith('event_')]):
    t=out[k][0];b=Image.new('RGBA',t.size,PAPER);b.alpha_composite(t);W.alpha_composite(b.resize((192,128),Image.NEAREST),(8+i*210,16+3*150));g.text((8+i*210,16+3*150+132),k[6:],fill=(200,200,200))
W.save('docs/art/boards/tower-set.png');print(W.size)
