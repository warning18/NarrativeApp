import json,sys,textwrap,os
from PIL import Image,ImageDraw,ImageFont
S='/tmp/claude-0/s/878267362588/scratchpad'
F='/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf'; B='/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf'
def board(out,title,items,sess):
    # items: (n, file, head, text, note)
    W,H=480,929; G=24; CAP=176; cols=3; rows=(len(items)+2)//3
    im=Image.new('RGB',(cols*W+(cols+1)*G, 84+rows*(H+CAP+G)),(24,24,30)); d=ImageDraw.Draw(im)
    d.text((G,24),title,font=ImageFont.truetype(B,34),fill='white')
    for k,(n,f,head,text,taps,nothing) in enumerate(items):
        x=G+(k%3)*(W+G); y=84+(k//3)*(H+CAP+G)
        s=Image.open(f'{S}/players/{sess}/{f}.png').convert('RGBA'); bg=Image.new('RGBA',s.size,'black'); bg.alpha_composite(s)
        s=bg.convert('RGB').crop((0,82,768,1568)).resize((W,H),Image.LANCZOS); im.paste(s,(x,y))
        d.ellipse((x,y+H+6,x+40,y+H+46),fill=(255,205,60)); d.text((x+20,y+H+26),str(n),font=ImageFont.truetype(B,20),fill='black',anchor='mm')
        d.text((x+50,y+H+12),head,font=ImageFont.truetype(B,24),fill=(255,205,60))
        yy=y+H+54
        for l in textwrap.wrap(text,38): d.text((x,yy),l,font=ImageFont.truetype(F,21),fill='white'); yy+=27
        d.text((x,y+H+CAP-30),f'taps so far: {taps}'+('   ·   nothing to decide' if nothing else ''),font=ImageFont.truetype(B,20),fill=(255,130,110) if nothing else (150,210,150))
    im.save(out,quality=86,optimize=True,progressive=True)
