from PIL import Image
H=lambda s:tuple(int(s[i:i+2],16) for i in (0,2,4))
im=Image.open('/home/user/NarrativeApp/art/pixellab-warriors/raw/troll2_B.png').convert('RGBA'); px=im.load(); W,Hh=im.size
def P(x,y,c):
    if 0<=x<W and 0<=y<Hh: px[x,y]=(H(c) if isinstance(c,str) else c)+(255,)
INK=(10,8,7)
# 1) skin: darker, greyer
for y in range(Hh):
    for x in range(W):
        r,g,b,a=px[x,y]
        if a and g>r+4 and g>b+4 and g>50:
            px[x,y]=(int(r*0.86),int(g*0.86),int(b*0.88),255)
# 2) eyes: red -> pale gold, whites -> gold shade
for y in range(Hh):
    for x in range(W):
        r,g,b,a=px[x,y]
        if a and r>200 and g<120 and b<90: px[x,y]=H('E8C170')+(255,)
        elif a and y<24 and r>235 and g>235 and b>235: px[x,y]=H('DE9E41')+(255,)
# 3) tunic
B1,B2,B3,B4=H('4D2B32'),H('7A4841'),H('AD7757'),H('C09473')
for y in range(32,44):
    sc={32:3,33:3,34:2,35:1,36:0}.get(y,-1)
    for x in range(28,37):
        if sc>=0 and abs(x-32)<=sc and not (y==32): continue
        if y==32 and 31<=x<=33: continue
        if y==32 and not (28<=x<=30 or 34<=x<=36): continue
        c=B2
        if x==28: c=B3 if y%2==0 else B2
        if x==36 or y==43: c=B1
        if x==32 and 38<=y<=42: c=B1
        P(x,y,c)
for x in range(29,36,2): P(x,43,B3)
# patch
for yy in range(37,40):
    for xx in range(33,36): P(xx,yy,B3)
for xx in range(33,36): P(xx,37,B4)
# belt buckle
for y in range(40,50):
    for x in range(W):
        if px[x,y][:3]==(248,230,10) or (px[x,y][0]>200 and px[x,y][1]>200 and px[x,y][2]<60): px[x,y]=H('D7B594')+(255,)
# 4) tattoos
PALE='C7CFCC'
for (x,y) in [(26,24),(27,24),(27,25),(26,26),(27,26)]: P(x,y,PALE)
for (x,y) in [(30,33),(31,34),(32,35),(33,34),(34,33),(31,32),(33,32)]:
    if px[x,y][:3]!=INK: P(x,y,PALE)
def band(y,x1,x2,dot=False):
    for x in range(x1,x2+1):
        if dot and (x-x1)%2: continue
        r,g,b,a=px[x,y]
        if a and not (r+g+b<110): P(x,y,PALE)
for (x1,x2) in ((22,26),(38,42)):
    band(36,x1,x2); band(38,x1,x2,True); band(42,x1,x2); band(44,x1,x2,True)
im.save('/tmp/t2/troll_hand.png')
bb=im.getbbox(); print(bb)
b=Image.new('RGBA',(64,64),(48,46,60,255));b.alpha_composite(im);b.resize((512,512),Image.NEAREST).save('/tmp/t2/v.png')
