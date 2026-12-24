"""High-floor plates for the new fight view, by code: crop the top, compress the wall part and stretch the floor so the floor starts at ~57% of the plate (y 182).
python3 highfloor.py"""
import json,numpy as np
from PIL import Image,ImageDraw,ImageFont
M='/tmp/mainassets/assets/visuals/'
F=ImageFont.truetype('assets/fonts/PixelifySans-Regular.ttf',11)
Y1=182
SRC={
 'a_descent_1-8_forest':('art/handoff/fight-view-plates/descent_green/descent_woods_green.png',248),
 'b_descent_9-12_roots':(M+'descent/descent_hall.png',254),
 'c_descent_13-18_vaults':('art/handoff/fight-view-plates/descent_green/descent_ruins_green.png',208),
 'd_descent_19-23_flooded':(M+'descent/descent_nave.png',250),
 'e_tower_25_arcade':(M+'tower_plates/plate_h1.png',240),
}
def remap(img,y0,stretch=1.3):
    a=np.array(img.convert('RGB'));H=320
    s=max(0,y0-int(round((H-Y1)/stretch)) - (H-Y1 - int(round((H-Y1)/stretch)))*0)   # rows cropped from the top
    # after the crop the floor starts at y0-s; choose s so that the floor stretch is <= `stretch`
    y0c=H-int(round((H-Y1)/stretch));s=max(0,y0-y0c)
    c=a[s:]; # height H-s
    hc=c.shape[0];fy0=y0-s
    out=np.zeros((H,a.shape[1],3),np.uint8)
    for y in range(H):
        if y<Y1:src=int(y*fy0/Y1)
        else:src=fy0+int((y-Y1)*(hc-fy0)/(H-Y1))
        out[y]=c[min(src,hc-1)]
    return Image.fromarray(out),s
def floor_limits(im,y):
    a=np.array(im.convert('RGB')).astype(int)
    bottom=a[300:320].reshape(-1,3)
    # the floor colours: the 10 most common colours of the last rows
    cols,cnt=np.unique(bottom,axis=0,return_counts=True);top=cols[np.argsort(-cnt)[:12]]
    row=a[y];isf=np.array([ (np.abs(top-p).sum(1)==0).any() for p in row])
    xs=np.where(isf)[0]
    if len(xs)<10:return None
    # largest run
    runs=[];st=xs[0];pv=xs[0]
    for x in xs[1:]:
        if x-pv>6:runs.append((st,pv));st=x
        pv=x
    runs.append((st,pv));r=max(runs,key=lambda t:t[1]-t[0]);return int(r[0]),int(r[1])
if __name__=='__main__':
    hero=Image.open('/tmp/mainassets/assets/visuals/hero_north/warrior.png').convert('RGBA')
    foes=[Image.open(f'art/handoff/foes-front/{n}_south.png').convert('RGBA') for n in ('bone_sexton','inquisition_soldier','street_bandit')]
    out={};tiles=[]
    for n,(p,y0) in SRC.items():
        im,s=remap(Image.open(p),y0)
        im.save(f'art/handoff/fight-view-plates/high_floor/{n}.png')
        slots=[Y1+14,Y1+28,Y1+20]   # three foes' feet lines (left, middle, right), px of the 320 plate
        meas=[]
        for fy in slots:
            lr=floor_limits(im,fy);meas.append(dict(feet_y=fy,floor_left_x=lr[0] if lr else None,floor_right_x=lr[1] if lr else None))
        out[n]=dict(file=f'art/handoff/fight-view-plates/high_floor/{n}.png',source=p.replace(M,'assets/visuals/'),floor_starts_y=Y1,floor_starts_pct=round(100*Y1/320),cropped_top_rows=s,foe_slots=meas)
        # contact tile: the plate at x2 with the hero (bottom left) and three foes at 0.8 scale on their feet lines
        t=im.convert('RGBA').resize((360,640),Image.NEAREST)
        slotx=[62,106,148]
        for f,fy,cx in zip(foes,slots,slotx):
            sc=0.8;g=f.resize((int(f.width*sc),int(f.height*sc)),Image.NEAREST);bb=g.getbbox();g=g.crop(bb)
            t.alpha_composite(g,(cx*2-g.width//2,fy*2-g.height))
        hh=hero.crop(hero.getbbox());hh=hh.resize((hh.width*2,hh.height*2),Image.NEAREST)
        t.alpha_composite(hh,(40,300*2-hh.height+6))
        d=ImageDraw.Draw(t)
        for fy in slots:d.line([(0,fy*2),(10,fy*2)],fill=(255,255,0,255))
        d.line([(0,Y1*2),(20,Y1*2)],fill=(80,230,120,255))
        tiles.append((n,t))
    W=Image.new('RGB',(5*370,640+24),(21,29,40));d=ImageDraw.Draw(W)
    for i,(n,t) in enumerate(tiles):W.paste(t.convert('RGB'),(i*370,24));d.text((i*370+4,4),n,font=F,fill=(231,213,179))
    W.save('docs/art/boards/fight-view-high-floor.png');json.dump(out,open('art/handoff/fight-view-plates/high_floor/high_floor.json','w'),indent=1);print(W.size)
    for n,v in out.items():print(n,v['cropped_top_rows'],[ (m['feet_y'],m['floor_left_x'],m['floor_right_x']) for m in v['foe_slots']])
