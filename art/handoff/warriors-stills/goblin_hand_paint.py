from PIL import Image
H=lambda s:tuple(int(s[i:i+2],16)+() for i in (0,2,4)) if False else tuple(int(s[i:i+2],16) for i in (0,2,4))
im=Image.open('/tmp/gh/base.png').convert('RGBA'); px=im.load()
INK=H('090A14');B1=H('4D2B32');B2=H('7A4841');B3=H('AD7757');B4=H('C09473')
def put(x,y,c): px[x,y]=c+(255,)
# --- vest: x 23..37, y 29..38 ; open neck V in the middle
for y in range(29,39):
    for x in range(22,39):
        if px[x,y][3]==0: continue
        # skip arms (outside torso): torso is x>=24..36 below y 31; shoulders wider at y29-31
        lo,hi=(23,37) if y<=31 else (24,36)
        if not(lo<=x<=hi): continue
        # neck opening
        gap=max(0,4-(y-29)) if y<=32 else 0
        half={29:3,30:3,31:2,32:1,33:1,34:0,35:0}.get(y,-1)
        if half>=0 and abs(x-30)<=half: continue
        c=B2
        if x in(lo,hi) or y==38: c=B1
        put(x,y,c)
# shoulder straps already included; centre seam
for y in range(34,38): put(30,y,B1)
# highlight edge on lit left, one clean patch, few stitches
for y in range(30,37): put(25,y,B3)
for y in range(32,36):
    for x in range(32,36): put(x,y,B3)
for x in range(32,36): put(x,32,B4)
for (x,y) in [(32,32),(35,35)]: put(x,y,B1)
for x in range(26,36,3): put(x,37,B3)
# --- goggles pushed up on forehead
STR=B1; RIM=H('DE9E41'); RIMD=H('BE772B'); LENS=H('73BED3'); LENSD=H('4F8FBA')
for x in range(23,38): put(x,15,STR)
for x in range(24,37): put(x,16,B2) if px[x,16][3] and x not in(29,30,31) else None
for cx in (26,34):
    for y in range(13,18):
        for x in range(cx-2,cx+3):
            edge=(y in(13,17)) or x in(cx-2,cx+2)
            if (x in(cx-2,cx+2)) and y in(13,17): continue
            put(x,y,RIM if edge else LENS)
    put(cx-1,14,LENSD); put(cx,14,LENSD) ; put(cx+1,15,LENSD)
    put(cx-1,15,H('A4DDDB')) if False else None
    put(cx-1,13,RIMD); put(cx-1,17,RIMD); put(cx+1,17,RIMD); put(cx+2,16,RIMD)
for x in (29,30,31): put(x,15,RIMD)
im.save('/tmp/gh/goblin_hand.png')
S=10
s=Image.new('RGBA',(330*2+330,320),(60,58,72,255))
b=Image.open('/tmp/np/docs/feedback/goblin-ref/south.png').convert('RGBA')
for i,f in enumerate([b,Image.open('/tmp/gh/base.png'),im]):
    s.alpha_composite(f.convert('RGBA').resize((320,320),Image.NEAREST),(i*330,0))
s.convert('RGB').save('/tmp/gh/cmp.png')
