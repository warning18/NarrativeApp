"""Crop back to the still's size, snap to its own palette, frame 0 = the still; 8-frame strips, board and GIFs. python3 art/pixellab-descent-foes/anim_assemble.py <foe> [idle=<take>] [attack=<take>]"""
import sys,os,json,numpy as np
from PIL import Image,ImageDraw,ImageFont
foe=sys.argv[1];takes={'idle':0,'attack':0};keys={}
for a in sys.argv[2:]:
    k,v=a.split('=')
    if ':' in v:v,kk=v.split(':')[1],v.split(':')[0];keys[k]=kk
    takes[k]=int(v)
src=Image.open(f'art/proposals/descent-foes/descent_{foe}_south.png').convert('RGBA');w,h=src.size
a=np.array(src);cols=np.unique(a[a[...,3]>=128][:,:3],axis=0).astype(int)
O='art/proposals/descent-foes/anim/';os.makedirs(O,exist_ok=True);N=8
J=json.load(open('art/pixellab-descent-foes/anim/jobs.json'))
from scipy import ndimage as ndi
def despeck(im):
    x=np.array(im);m=x[...,3]>0;lab,n=ndi.label(m,structure=np.ones((3,3)));sz=ndi.sum(m,lab,range(1,n+1));big=max(sz) if n else 0
    for i,sz_i in enumerate(sz,1):
        if sz_i<=8 and big>200:x[lab==i]=0
    return Image.fromarray(x)
def snap(im):
    x=np.array(im.convert('RGBA'));rgb=x[...,:3].astype(int).reshape(-1,3)
    d=((rgb[:,None,:]-cols[None])**2).sum(2);x[...,:3]=cols[d.argmin(1)].reshape(x.shape[0],x.shape[1],3)
    x[...,3]=np.where(x[...,3]>=128,255,0);x[x[...,3]==0,:3]=0;return Image.fromarray(x)
foot=lambda im:int(np.where(np.array(im)[...,3]>0)[0].max())
f=ImageFont.truetype('assets/fonts/PixelifySans-Regular.ttf',12)
S=3;B=Image.new('RGB',(N*(w*S+8)+10,2*(h*S+30)+10),(40,60,70));d=ImageDraw.Draw(B)
for r,clip in enumerate(['idle','attack']):
    t=takes[clip];kk=keys.get(clip,foe);e=J[f'{kk}_{clip}'][t];ox,oy=e['off']
    MIR=foe in ('moss_warden','bone_keeper')
    fl=lambda x:x.transpose(Image.FLIP_LEFT_RIGHT) if MIR else x
    fr=[despeck(snap(fl(Image.open(f'art/pixellab-descent-foes/anim/raw/{kk}_{clip}_{t}/f{i}.png').convert('RGBA').crop((ox,oy,ox+w,oy+h))))) for i in range(N)]
    fr[0]=src.copy();print(foe,clip,'feet',[foot(x) for x in fr],'still',foot(src),'opaque px',[int((np.array(x)[...,3]>0).sum()) for x in fr])
    st=Image.new('RGBA',(w*N,h),(0,0,0,0))
    for i,x in enumerate(fr):st.paste(x,(i*w,0))
    st.save(f'{O}{foe}_{clip}_8f.png')
    for i,x in enumerate(fr):
        b=x.resize((w*S,h*S),Image.NEAREST);B.paste(b,(i*(w*S+8)+5,r*(h*S+30)+22),b);d.text((i*(w*S+8)+5,r*(h*S+30)+5),f'{clip} {i}',font=f,fill='white')
    seq=fr+fr[-2:0:-1] if clip=='idle' else fr
    g=[]
    for x in seq:
        c=Image.new('RGBA',(w*4,h*4),(40,60,70,255));c.alpha_composite(x.resize((w*4,h*4),Image.NEAREST));g.append(c.convert('RGB'))
    g[0].save(f'docs/art/boards/descent-anim-{foe}-{clip}.gif',save_all=True,append_images=g[1:],duration=160 if clip=='idle' else 100,loop=0)
B.save(f'docs/art/boards/descent-anim-{foe}.png')
json.dump({"foe":foe,"facing":"south","frame_size":[w,h],"destination":"assets/visuals/descent/","clips":{"idle":{"file":f"{foe}_idle_8f.png","frames":8,"fps":6,"loop":"ping-pong (0..7 then 6..1)","frame0":"the south still"},"attack":{"file":f"{foe}_attack_8f.png","frames":8,"fps":10,"loop":False,"note":"frame 0 is the still; back to idle after frame 7"}}},open(f'{O}{foe}_south.json','w'),indent=1)
