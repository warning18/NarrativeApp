from PIL import Image
im=Image.open('/home/user/NarrativeApp/art/pixellab-warriors/raw/troll2_B.png').convert('RGBA'); px=im.load(); W,H=im.size
def kind(p):
    r,g,b,a=p
    if a==0:return '.'
    if r+g+b<90:return '#'
    return 'g'
out=Image.new('RGBA',(W,H),(0,0,0,0)); o=out.load()
def runs(y):
    s=''.join(kind(px[x,y]) for x in range(W)); res=[];x=0
    while x<W:
        if s[x]=='g':
            x0=x
            while x<W and s[x]=='g': x+=1
            res.append((x0,x-1))
        else: x+=1
    return res
for y in range(H):
    if not(31<=y<=49):
        for x in range(W): o[x,y]=px[x,y]
        continue
    rs=runs(y)
    dup={}  # column -> extra copies
    if y<=32:
        # shoulders merged: duplicate near each outer end
        a=rs[0][0]+2; b=rs[-1][1]-2
        dup[a]=dup.get(a,0)+2; dup[b]=dup.get(b,0)+2; dup[32]=dup.get(32,0)+2
    else:
        left=rs[0]; right=rs[-1]
        if len(rs)>=3 or (len(rs)==2):
            lc=(left[0]+left[1])//2; rc=(right[0]+right[1])//2
        dup[lc]=dup.get(lc,0)+2; dup[rc]=dup.get(rc,0)+2
        # torso: widest middle run
        mid=max(rs,key=lambda r:r[1]-r[0]) if len(rs)>2 else None
        dup[32]=dup.get(32,0)+2
    cols=[]
    for x in range(W):
        cols.append(x)
        for _ in range(dup.get(x,0)): cols.append(x)
    shift=-(len(cols)-W)//2 if False else -3
    # place
    for i,x in enumerate(cols):
        nx=i+shift
        if 0<=nx<W and px[x,y][3]: o[nx,y]=px[x,y]
out.save('/tmp/t2/widened.png')
def ch(p):
    r,g,b,a=p
    if a==0:return '.'
    if r+g+b<90:return '#'
    if g>r+4 and g>b+4:return 'g'
    if r>g: return 'b'
    return 'd'
for y in range(28,63): print(f'{y:2d}',''.join(ch(o[x,y]) for x in range(10,54)))
