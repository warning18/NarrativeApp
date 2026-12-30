"""Sword of light planted in the ground + three crosses of light (abstract grave crosses), by hand."""
import numpy as np, os, math
from PIL import Image
O='art/handoff/new-skills/saint_sword/'
def sv(a,p): os.makedirs(os.path.dirname(p),exist_ok=True); Image.fromarray(a.astype(np.uint8)).save(p)
def hsh(a,b,c=0): return (((int(a)*73856093)^(int(b)*19349663)^(int(c)*83492791))%1000003)/1000003.0
WH=(255,246,224);CR=(231,213,179);GL=(232,193,112);BR=(242,193,78)
# ---------- sword planted: the last 14 px of the blade gone below the ground line
sw=np.array(Image.open(O+'holy_sword_light_A.png').convert('RGBA'))
ys=np.nonzero((sw[...,3]>0).any(1))[0]; last=ys.max()
cut=sw[:last+1-14].copy()
H=cut.shape[0]
for k in range(6):                                          # the blade's end dissolves into the ground: dither the last rows
    y=H-1-k
    for x in range(cut.shape[1]):
        if cut[y,x,3] and hsh(x,y,3)<(k+1)/7.0: cut[y,x]=0
sv(cut,O+'holy_sword_planted.png')
# ---------- the entry: a short glowing crack / pool of light, 40x10, 3 frames
def pool(f):
    a=np.zeros((10,40,4),np.uint8); cx=20
    w=[11,13,12][f]
    for y in range(10):
        for x in range(40):
            dx=(x+0.5-cx)/ (w+ (6 if y in (4,5) else 0)); dy=(y+0.5-5)/ (1.5+0.35*(f==1))
            r=dx*dx+dy*dy
            if r<=0.25: a[y,x]=WH+(255,)
            elif r<=0.6: a[y,x]=CR+(255,)
            elif r<=1.0 and hsh(x,y,f)<0.8: a[y,x]=GL+(255,)
            elif r<=1.7 and hsh(x,y,f+5)<0.28: a[y,x]=(BR if hsh(x,y,9)<.5 else GL)+(255,)
    # short cracks along the ground
    for s,(sx,ln) in enumerate(((cx-w-3,6+(f%2)*2),(cx+w+3,6+((f+1)%2)*2))):
        step=-1 if s==0 else 1
        for i in range(ln):
            x=sx+step*i; y=5+(i%3==1)*(1 if s else -1)
            if 0<=x<40: a[y,x]=(GL if i%2 else BR)+(255,)
    for k in range(5):
        x=cx+int((hsh(k,f,7)-.5)*34); y=int(hsh(k,f,8)*4)
        if a[y,x,3]==0: a[y,x]=(BR if k%2 else WH)+(255,)
    return a
sv(np.concatenate([pool(i) for i in range(3)],1),O+'sword_ground_glow_3f.png')
# ---------- crosses of light: slender, upper arm short, foot fading into the ground, a hair of lean on two of them
def cross(w,h,lean=0,seed=0):
    a=np.zeros((h,w,4),np.uint8); cx=w//2
    arm_y=int(h*0.36); arm_half=w//2-2
    def put(x,y,c):
        if 0<=x<w and 0<=y<h: a[y,x]=c+(255,)
    for y in range(h):
        # the foot fades: dither away over the last 28%
        fade=1.0 if y<h*0.66 else max(0.0,1-(y-h*0.66)/(h*0.30))
        off=int(round(lean*(1-y/float(h))))                 # leans by a hair: the top is shifted
        for dx,c in ((-1,CR),(0,WH),(1,WH),(2,CR)):
            if fade>=1 or hsh(cx+dx,y,seed)<fade: put(cx+dx+off-0,y,c if dx not in (0,1) else WH)
        for dx,c in ((-3,GL),(4,GL)):
            if (y>=2) and hsh(cx+dx,y,seed+1)<0.55*fade: put(cx+dx+off,y,c)
    for x in range(cx-arm_half,cx+arm_half+2):               # the cross arm: the same 2 px white as the stem, cream edges, gold glow
        off=int(round(lean*(1-arm_y/float(h))))
        end=abs(x-(cx+0.5))>=arm_half
        put(x+off,arm_y,WH if not end else CR); put(x+off,arm_y+1,WH if not end else CR)
        put(x+off,arm_y-1,CR if not end else GL); put(x+off,arm_y+2,CR if not end else GL)
        if hsh(x,arm_y,seed+4)<0.5: put(x+off,arm_y-2,GL)
        if hsh(x,arm_y,seed+5)<0.5: put(x+off,arm_y+3,GL)
    # the top (upper arm is short): a pointed tip above the arm
    for y in range(0,arm_y-1):
        pass
    for k in range(int(w*h/14)):                             # loose glowing pixels around
        x=int(cx+(hsh(k,1,seed+9)-.5)*w*1.3); y=int(hsh(k,2,seed+9)*h*0.85)
        if 0<=x<w and 0<=y<h and a[y,x,3]==0 and hsh(k,3,seed)<0.6: a[y,x]=(BR if k%2 else GL)+(255,)
    return a
specs=((14,26,0,1),(18,34,1,2),(22,42,-1,3))
crosses=[cross(w,h,l,s) for (w,h,l,s) in specs]
for i,c in enumerate(crosses): sv(c,O+f'light_cross_{i+1}.png')
Wt=sum(c.shape[1]+3 for c in crosses); sheet=np.zeros((42,Wt,4),np.uint8); x=0
for c in crosses: sheet[42-c.shape[0]:,x:x+c.shape[1]]=c; x+=c.shape[1]+3
sv(sheet,O+'light_crosses_3.png')
# ---------- sheet: beside a real foe on the dark street, x2
foe=Image.open('/tmp/fp/assets/visuals/foes_front/inquisition_warden_south.png').convert('RGBA')
ims=[Image.fromarray(a) for a in (cut,)]
S=2; canvas=Image.new('RGBA',(520,330),(24,22,32,255))
ground_y=290
def paste(im,x,y): canvas.alpha_composite(im.resize((im.width*S,im.height*S),Image.NEAREST),(x,y))
paste(foe,20,ground_y-foe.height*S)
paste(Image.fromarray(cut),110,ground_y-cut.shape[0]*S)
paste(Image.fromarray(pool(0)),110-10*S+cut.shape[1]//2*S-20*S+ 10*S,ground_y-8*S)
for i,c in enumerate(crosses): paste(Image.fromarray(c),250+i*60,ground_y-c.shape[0]*S+6)
for i in range(3): paste(Image.fromarray(pool(i)),230+i*85,ground_y+4-8)
canvas.convert('RGB').save(O+'sword_planted_and_crosses_sheet_x2_dark_with_foe.png')
print('ok',cut.shape)
