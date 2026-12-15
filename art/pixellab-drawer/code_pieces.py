"""Drawer ink pieces drawn by code (tiny UI parts, Tower ink colours, hard alpha). Sizes from UX-2. python3 art/pixellab-drawer/code_pieces.py"""
import os
from PIL import Image,ImageDraw,ImageFont
O='art/handoff/drawer-ink-code/';os.makedirs(O,exist_ok=True)
H=lambda s:tuple(int(s[i:i+2],16) for i in (0,2,4))+(255,)
I0=H('090A14');I1=H('151D28');I2=H('202E37');I3=H('394A50');G1=H('577277');G2=H('819796');G3=H('A8B5B2');G4=H('C7CFCC');CR=H('E7E1CD');PA=H('C9C2A6');RD=H('A53030');RD2=H('752438');DK=H('411D31');BL=H('28283A')
def new(w,h):return Image.new('RGBA',(w,h),(0,0,0,0))
def sv(im,n):im.save(O+n+'.png')
# ink segment tiles 12x10: normal, brim (lit, warm edge), overflow (hot, spilling)
def seg(top,body,edge,hi):
    im=new(12,10);d=ImageDraw.Draw(im);d.rectangle((0,0,11,9),fill=body);d.line((0,0,11,0),fill=top);d.line((0,9,11,9),fill=edge)
    d.line((1,2,1,7),fill=hi);return im
sv(seg(G1,I0,I1,I3),'ink_seg_normal');sv(seg(CR,I0,PA,G2),'ink_seg_brim')
ov=seg(RD,DK,I0,RD);d=ImageDraw.Draw(ov);d.line((9,3,9,8),fill=RD);d.point((9,9),fill=RD);sv(ov,'ink_seg_overflow')
# orientation slot frame 48x16: ink-stroke border, dark paper fill
fr=new(48,16);d=ImageDraw.Draw(fr);d.rectangle((0,0,47,15),fill=I1);d.rectangle((0,0,47,15),outline=G2);d.rectangle((1,1,46,14),outline=I2)
for x,y in((0,0),(47,0),(0,15),(47,15)):fr.putpixel((x,y),(0,0,0,0))
sv(fr,'slot_frame_48x16')
# chip frames 56x14 in 3 states
def chip(border,fill,inner):
    im=new(56,14);d=ImageDraw.Draw(im);d.rectangle((0,0,55,13),fill=fill,outline=border);d.rectangle((1,1,54,12),outline=inner)
    for x,y in((0,0),(55,0),(0,13),(55,13)):im.putpixel((x,y),(0,0,0,0))
    return im
sv(chip(G4,I1,G1),'chip_frame_castable');sv(chip(I3,I1,I2),'chip_frame_dry');sv(chip(PA,I1,CR),'chip_frame_cast')
# mana-cost badge 12x12 (ink drop), lit and empty
def drop(w,h,col,hi,edge):
    im=new(w,h);d=ImageDraw.Draw(im);cx=w//2
    for y in range(h):
        half=int(round((y/(h-1))*(w/2-0.5))) if y<h*0.55 else int(round((w/2-0.5)*(1-((y-h*0.55)/(h*0.45))**2)**0.5))
        for x in range(cx-half,cx+half+(0 if w%2 else 1)):
            if 0<=x<w:im.putpixel((x,y),col)
    im.putpixel((max(1,cx-2),max(2,h//2)),hi);return im
bd=new(12,12);d=ImageDraw.Draw(bd);d.ellipse((0,0,11,11),fill=I1,outline=G2);bd.alpha_composite(drop(6,8,I0,G2,I2).transform((6,8),Image.AFFINE,(1,0,0,0,1,0)),(3,2));sv(bd,'cost_badge_12')
# icons lit/empty
def pair(name,lit,empty):sv(lit,name+'_lit');sv(empty,name+'_empty')
# Blood drop 8x8 + track 30x5
b=drop(8,8,RD,CR,I0);be=drop(8,8,I3,I3,I0);pair('blood_drop_8',b,be)
tr=new(30,5);d=ImageDraw.Draw(tr);d.rectangle((0,0,29,4),fill=I0,outline=RD2);sv(tr,'blood_track_30x5')
# frost pip 8x8 diamond
def diamond(n,col,edge,hi):
    im=new(n,n);d=ImageDraw.Draw(im);c=(n-1)/2
    for y in range(n):
        for x in range(n):
            if abs(x-c)+abs(y-c)<=c+0.5:im.putpixel((x,y),col)
    for y in range(n):
        for x in range(n):
            if abs(x-c)+abs(y-c)>c-0.5 and abs(x-c)+abs(y-c)<=c+0.5:im.putpixel((x,y),edge)
    if hi:im.putpixel((int(c)-1,int(c)-1),hi)
    return im
pair('frost_pip_8',diamond(8,G4,G1,CR),diamond(8,I1,I3,None))
# FROZEN tag 30x8 (shape only; the word is UX's) 
tg=new(30,8);d=ImageDraw.Draw(tg);d.rectangle((0,0,29,7),fill=I1,outline=G4);d.line((1,1,28,1),fill=G2);sv(tg,'frozen_tag_30x8')
# Tempest spark orb 10x10 (code fallback)
def orb(lit):
    im=new(10,10);d=ImageDraw.Draw(im);d.ellipse((0,0,9,9),fill=I1 if not lit else BL,outline=I3 if not lit else G2)
    if lit:
        for x,y in((5,2),(4,4),(5,4),(5,5),(4,5),(4,7)):im.putpixel((x,y),CR)
        im.putpixel((5,3),PA)
    return im
pair('spark_orb_10',orb(True),orb(False))
# Confluence heat pip 6x9 + element dots 5x5 (Fire, Ice, Storm, Blood)
def flame(lit):
    im=new(6,9);p=[(2,0),(2,1),(3,2),(2,3),(3,3),(1,4),(2,4),(3,4),(4,4),(0,5),(1,5),(2,5),(3,5),(4,5),(5,5),(0,6),(1,6),(2,6),(3,6),(4,6),(5,6),(1,7),(2,7),(3,7),(4,7),(2,8),(3,8)]
    for x,y in p:im.putpixel((x,y),(H('A53030') if y>=5 else H('C9C2A6')) if lit else I3)
    return im
pair('heat_flame_6x9',flame(True),flame(False))
def dot(col,hi):
    im=new(5,5);d=ImageDraw.Draw(im)
    for x,y in ((1,0),(2,0),(3,0),(0,1),(1,1),(2,1),(3,1),(4,1),(0,2),(1,2),(2,2),(3,2),(4,2),(0,3),(1,3),(2,3),(3,3),(4,3),(1,4),(2,4),(3,4)):im.putpixel((x,y),col)
    im.putpixel((1,1),hi);return im
for n,c,h in(('fire',RD,PA),('ice',G4,CR),('storm',PA,CR),('blood',RD2,RD)):sv(dot(c,h),'el_dot_'+n)
# Echo chain cell 8x8 + x glyph 5x7
def link(lit):
    im=new(8,8);d=ImageDraw.Draw(im);d.rectangle((0,1,7,6),outline=G4 if lit else I3);d.rectangle((2,3,5,4),fill=G2 if lit else I2);return im
pair('echo_cell_8',link(True),link(False))
x=new(5,7);d=ImageDraw.Draw(x)
for a,b in((0,1),(1,2),(2,3),(3,2),(4,1),(0,5),(1,4),(3,4),(4,5)):x.putpixel((a,b),CR)
x.putpixel((2,3),CR);sv(x,'x_glyph_5x7')
# droplet in flight 8x8 + 4-frame tail (8x8 each, 32x8 strip)
sv(drop(8,8,I0,G2,I2).transpose(Image.FLIP_TOP_BOTTOM).transpose(Image.FLIP_TOP_BOTTOM),'droplet_8')
ts=new(32,8)
for i in range(4):
    t=new(8,8);dd=ImageDraw.Draw(t)
    for k in range(4-i):dd.point((3,7-k*2-(i%2)),fill=I0)
    for k in range(3):dd.point((4,6-k*2),fill=G1) if i<3 else None
    ts.alpha_composite(t,(i*8,0))
sv(ts,'droplet_tail_strip_32x8')
# board
files=sorted(f for f in os.listdir(O) if f.endswith('.png'))
f=ImageFont.truetype('assets/fonts/PixelifySans-Regular.ttf',12)
B=Image.new('RGB',(1000,420),(32,40,52));dd=ImageDraw.Draw(B);x0,y0=10,10;rowh=0
for n in files:
    im=Image.open(O+n).convert('RGBA');s=6 if im.width<=14 else 4 if im.width<=32 else 3
    big=im.resize((im.width*s,im.height*s),Image.NEAREST)
    if x0+max(big.width,100)>990:x0=10;y0+=rowh+30;rowh=0
    B.paste(big,(x0,y0+14),big);dd.text((x0,y0),n[:-4],font=f,fill=(168,181,178));x0+=max(big.width,90)+12;rowh=max(rowh,big.height+14)
B=B.crop((0,0,1000,y0+rowh+30));B.save('docs/art/boards/drawer-ink-code-pieces.png');print(len(files),B.size)
