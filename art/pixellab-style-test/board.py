import numpy as np
from PIL import Image,ImageDraw,ImageFont
L=lambda p:Image.open(p).convert('RGBA')
N='art/pixellab-style-test/raw/cinder_pro/Idle/rotations/'
cols=[('Cinder blade TODAY (v3)  head 31%',{'side':'art/proposals/clan-fighters/cinder_blade_east.png','front':'art/pixellab-clan-fighters/raw/cinder_blade/Idle/rotations/south.png','back':'art/proposals/clan-fighters/cinder_blade_north.png'}),
('Cinder blade NEW (pro + ronin)  head 43%',{'side':N+'east.png','front':N+'south.png','back':N+'north.png'}),
('Ronin (the original)  head 43%',{'side':'assets/visuals/walker/ronin_idle_east.png','front':'art/pixellab-enemies2/style/ronin_main_south.png','back':'assets/visuals/hero_north/warrior.png'}),
('Street bandit  head 43%',{'side':'art/pixellab/desert_bandit/Pit_wretch_no_hood/rotations/east.png','front':'art/proposals/foes-south/street_bandit_south.png','back':'art/pixellab/desert_bandit/Pit_wretch_no_hood/rotations/north.png'}),
('Inquisition soldier  head 48%',{'side':'art/pixellab/dominion/inquisition_soldier_02/rotations/east.png','front':'art/proposals/foes-south/inquisition_soldier_south.png','back':'art/pixellab/dominion/inquisition_soldier_02/rotations/north.png'})]
F=ImageFont.truetype('assets/fonts/PixelifySans-Regular.ttf',12);S=4;cell=48*S+8
B=Image.new('RGB',(len(cols)*cell+8,3*cell+30+270),(20,22,26));d=ImageDraw.Draw(B)
for i,(n,v) in enumerate(cols):
    d.text((i*cell+6,6),n,font=F,fill=(231,213,179))
    for r,k in enumerate(['side','front','back']):
        im=L(v[k]);t=Image.new('RGBA',(48*S,48*S),(45,55,50,255));o=((48-im.width)//2*S if im.width<48 else 0,(48-im.height)*S if im.height<48 else 0)
        t.alpha_composite(im.resize((im.width*S,im.height*S),Image.NEAREST),(o[0],o[1]));B.paste(t.convert('RGB'),(i*cell+4,26+r*cell))
d.text((cell*5-60,2),'rows: side, front, back',font=F,fill=(150,150,150))
plate=L('art/handoff/tower-full/plate_h1.png');hero=L('assets/visuals/hero_north/warrior.png')
def bb(im):
    a=np.array(im)[...,3];ys=np.where(a.any(1))[0];xs=np.where(a.any(0))[0];return im.crop((xs.min(),ys.min(),xs.max()+1,ys.max()+1))
y=26+3*cell+8
# panel 1: the foe side (foes facing the player)
c=plate.copy()
for im,x in [(L(cols[1][1]['front']),50),(L(cols[3][1]['front']),94),(L(cols[4][1]['front']),138)]:
    fb=bb(im);c.alpha_composite(fb,(x-fb.width//2,301-fb.height))
B.paste(c.crop((0,205,180,320)).resize((360,230),Image.NEAREST).convert('RGB'),(6,y));d.text((6,y+232),'foe side (x2): NEW Cinder blade, street bandit, Inquisition soldier, facing us',font=F,fill=(231,213,179))
# panel 2: the party from behind
c=plate.copy();hb=bb(hero)
for im,x in [(hb,46),(L(cols[1][1]['back']),92),(L(cols[0][1]['back']),138)]:
    fb=bb(im);c.alpha_composite(fb,(x-fb.width//2,301-fb.height))
B.paste(c.crop((0,205,180,320)).resize((360,230),Image.NEAREST).convert('RGB'),(380,y));d.text((380,y+232),'party from behind (x2): warrior, NEW Cinder blade, Cinder blade today',font=F,fill=(231,213,179))
B.save('docs/art/boards/style-test-cinder-pro.png');print(B.size)
