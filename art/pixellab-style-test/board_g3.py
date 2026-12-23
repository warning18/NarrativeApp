import numpy as np
from PIL import Image,ImageDraw,ImageFont
L=lambda p:Image.open(p).convert('RGBA')
G='art/pixellab-style-test/raw/ghoul_pro/Idle/rotations/';K='art/pixellab-style-test/raw/knight_pro/Idle/rotations/'
cols=[('Ghoul TODAY ~33%',{'front':'art/handoff/foes-six/catacomb_ghoul_south.png','side':'art/handoff/foes-six/catacomb_ghoul_west.png'}),
('Ghoul NEW 46% (front) 41% (side)',{'front':G+'south.png','side':G+'west.png'}),
('Knight TODAY ~33%',{'front':'art/handoff/foes-six/unmade_knight_south.png','side':'art/handoff/foes-six/unmade_knight_west.png'}),
('Knight NEW 41% (front) 38% (side)',{'front':K+'south.png','side':K+'west.png'}),
('Ronin 43%',{'front':'art/pixellab-enemies2/style/ronin_main_south.png','side':'assets/visuals/walker/ronin_idle_west.png'}),
('Street bandit 43%',{'front':'art/proposals/foes-south/street_bandit_south.png','side':'assets/visuals/fighters/street_bandit_idle_west.png'}),
('Inquisition soldier 48%',{'front':'art/proposals/foes-south/inquisition_soldier_south.png','side':'assets/visuals/fighters/inquisition_soldier_02_idle_west.png'}),
('Sexton 43%',{'front':'art/handoff/foes-six/bone_sexton_south.png','side':'art/handoff/foes-six/bone_sexton_west.png'})]
F=ImageFont.truetype('assets/fonts/PixelifySans-Regular.ttf',11);S=3;cell=48*S+6
B=Image.new('RGB',(len(cols)*cell+8,2*cell+30+270),(20,22,26));d=ImageDraw.Draw(B)
for i,(n,v) in enumerate(cols):
    d.text((i*cell+4,6),n,font=F,fill=(231,213,179))
    for r,k in enumerate(['front','side']):
        im=L(v[k]);t=Image.new('RGBA',(48*S,48*S),(45,55,50,255));o=((48-im.width)//2*S if im.width<48 else 0,(48-im.height)*S if im.height<48 else 0)
        t.alpha_composite(im.resize((im.width*S,im.height*S),Image.NEAREST),(o[0],o[1]));B.paste(t.convert('RGB'),(i*cell+4,26+r*cell))
d.text((8,26+2*cell+2),'rows: front (the new fight page), side (west, today\'s fight)',font=F,fill=(150,150,150))
plate=Image.open('art/handoff/tower-full/plate_h1.png').convert('RGBA')
def bb(im):
    a=np.array(im)[...,3];ys=np.where(a.any(1))[0];xs=np.where(a.any(0))[0];return im.crop((xs.min(),ys.min(),xs.max()+1,ys.max()+1))
y=26+2*cell+22
c=plate.copy()
for im,x in [(L(cols[1][1]['front']),38),(L(cols[3][1]['front']),82),(L(cols[7][1]['front']),122),(L(cols[6][1]['front']),158)]:
    fb=bb(im);c.alpha_composite(fb,(x-fb.width//2,301-fb.height))
B.paste(c.crop((0,205,180,320)).resize((360,230),Image.NEAREST).convert('RGB'),(6,y));d.text((6,y+232),'foes panel (x2): NEW ghoul, NEW knight, sexton, Inquisition soldier, facing us',font=F,fill=(231,213,179))
c=plate.copy()
for im,x in [(L(cols[0][1]['front']),38),(L(cols[2][1]['front']),82),(L(cols[7][1]['front']),122),(L(cols[6][1]['front']),158)]:
    fb=bb(im);c.alpha_composite(fb,(x-fb.width//2,301-fb.height))
B.paste(c.crop((0,205,180,320)).resize((360,230),Image.NEAREST).convert('RGB'),(380,y));d.text((380,y+232),'same panel with the TODAY ghoul and knight',font=F,fill=(231,213,179))
B.save('docs/art/boards/foe-pro-ghoul-knight.png');print(B.size)
