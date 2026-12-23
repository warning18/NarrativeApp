"""Pro-style idles: crop back, snap to the still's own palette, hard alpha, clip outside the still's silhouette (+2 px), feet rows forced to the still, frame 0 = the still. python3 art/pixellab-style-test/idle_pro_assemble.py <east|north> [fix]"""
import sys,json,numpy as np
from PIL import Image,ImageDraw,ImageFont
from scipy import ndimage as ndi
VIEW=sys.argv[1];FIX=len(sys.argv)>2
BOX={'east':{'lantern_warden':[(8,22,22,42),(32,30,42,42)],'vigil_watcher':[(8,20,24,42)],'mire_courtier':[(9,21,24,43)],'salt_crow':[(10,8,24,32),(13,26,27,42)],'cinder_blade':[(8,16,22,32)],'ashen_penitent':[(10,24,24,42),(33,22,40,32)]},
'north':{'lantern_warden':[(12,20,34,41)],'vigil_watcher':[(7,20,33,42)],'mire_courtier':[(10,31,33,41)],'salt_crow':[(12,8,31,24),(17,34,30,41)],'cinder_blade':[(8,17,33,24)],'ashen_penitent':[(8,22,32,41),(34,12,42,26)]}}
ks=['lantern_warden','vigil_watcher','mire_courtier','salt_crow','cinder_blade','ashen_penitent'];J=json.load(open('art/pixellab-style-test/idle_jobs.json'))
F=ImageFont.truetype('assets/fonts/PixelifySans-Regular.ttf',12);N=8;S=3
B=Image.new('RGB',(N*(48*S+6)+8,len(ks)*(48*S+22)+4),(40,60,70));d=ImageDraw.Draw(B)
def despeck(im):
    x=np.array(im);m=x[...,3]>0;lab,n=ndi.label(m,structure=np.ones((3,3)));sz=ndi.sum(m,lab,range(1,n+1));big=max(sz) if n else 0
    for i,s in enumerate(sz,1):
        if s<=6 and big>200:x[lab==i]=0
    return Image.fromarray(x)
res={}
Y,X=np.mgrid[0:48,0:48]
for r,k in enumerate(ks):
    e=J[f'{k}_{VIEW}'][0];ox,oy=e['off'];w,h=e['size'];src=Image.open(f'art/proposals/clan-pro/{k}_{VIEW}.png').convert('RGBA')
    sa=np.array(src);sm=sa[...,3]>0;cols=np.unique(sa[sm][:,:3],axis=0).astype(int);ys=np.where(sm.any(1))[0];feet=ys.max()
    keep=ndi.binary_dilation(sm,iterations=2)
    def snap(im):
        x=np.array(im.convert('RGBA'));rgb=x[...,:3].astype(int).reshape(-1,3);dd=((rgb[:,None,:]-cols[None])**2).sum(2);x[...,:3]=cols[dd.argmin(1)].reshape(x.shape[0],x.shape[1],3)
        x[...,3]=np.where(x[...,3]>=128,255,0);x[x[...,3]==0,:3]=0;return Image.fromarray(x)
    fr=[]
    for i in range(N):
        f=despeck(snap(Image.open(f'art/pixellab-style-test/idle_raw/{k}_{VIEW}_0/f{i}.png').convert('RGBA').crop((ox,oy,ox+w,oy+h))));x=np.array(f);x[~keep]=0
        allow=np.zeros((48,48),bool)
        for (x0,y0,x1,y1) in BOX[VIEW][k]:allow[y0:y1,x0:x1]=True
        out=sa.copy()                                   # everything outside the cloth/flame boxes is the still, exactly
        # colours allowed inside a cloth box: the still's own colours there (no skin, red or orange patches that the model invents)
        near=ndi.binary_dilation(sm&allow,iterations=3)&allow;okc=set(map(tuple,sa[...,:3][near&sm].tolist()))
        okmask=np.array([[tuple(x[yy,xx,:3].tolist()) in okc for xx in range(48)] for yy in range(48)])
        sel=allow&(x[...,3]>0)&keep&okmask;out[sel]=x[sel]      # inside the boxes the frame may move (cloth never shrinks below the still)
        out[allow&(sa[...,3]>0)&(x[...,3]==0)]=sa[allow&(sa[...,3]>0)&(x[...,3]==0)]
        out[feet-4:]=np.where(sm[feet-4:,:,None],sa[feet-4:],0)       # the feet stay put
        if k=='lantern_warden' and VIEW=='north' and i in (2,3,6):     # the lantern keeps its shape; only the glow dims
            g=(Y>=30)&(X<=12)&(out[...,3]>0);lum=out[...,:3].astype(int).sum(-1);hi=g&(lum>560)
            out[...,:3][hi]=np.array([0x73,0xBE,0xD3],np.uint8)
        fr.append(Image.fromarray(out))
    fr[0]=src.copy();res[k]=fr
    print(k,VIEW,'px',[int((np.array(x)[...,3]>0).sum()) for x in fr],'still',int(sm.sum()))
    d.text((6,r*(48*S+22)+2),k,font=F,fill='white')
    for i,x in enumerate(fr):
        b=x.resize((48*S,48*S),Image.NEAREST);B.paste(b,(i*(48*S+6)+4,r*(48*S+22)+18),b)
B.save(f'/tmp/idle_{VIEW}_raw.png' if not FIX else f'docs/art/boards/clan-idles-pro-{VIEW}.png')
if FIX:
    import os;os.makedirs('art/proposals/clan-pro/idle',exist_ok=True)
    for k,fr in res.items():
        w,h=fr[0].size;st=Image.new('RGBA',(w*N,h),(0,0,0,0))
        for i,x in enumerate(fr):st.paste(x,(i*w,0))
        st.save(f'art/proposals/clan-pro/idle/{k}_idle_{VIEW}_8f.png')
        seq=fr+fr[-2:0:-1];g=[]
        for x in seq:
            c=Image.new('RGBA',(w*4,h*4),(40,60,70,255));c.alpha_composite(x.resize((w*4,h*4),Image.NEAREST));g.append(c.convert('RGB'))
        g[0].save(f'docs/art/boards/clan-idle-pro-{VIEW}-{k}.gif',save_all=True,append_images=g[1:],duration=160,loop=0)
import pickle;pickle.dump({k:[np.array(x) for x in v] for k,v in res.items()},open(f'/tmp/idle_{VIEW}.pkl','wb'))
