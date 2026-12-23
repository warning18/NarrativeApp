import json
from pl import *
BM=json.load(open('/tmp/r3/bitmaps.json'))
LABEL={'poison':'Poison','burn':'Brûlure','stun':'Étourdissement','shocked':'Électrisé','weaken':'Affaiblissement','chill':'Froid','shock':'Charge','frozen':'Gel','block':'Blocage','guard':'Garde','windUp':'Coup préparé','staggered':'Déséquilibre','rally':'Ardeur','flee':'Vacille','target':'Visé','fury':'Fureur','watchfire':'Feu de veille','info':'Détails'}
TINT={'poison':(76,175,80),'burn':(255,140,50),'stun':(201,162,75),'shocked':(115,190,211),'weaken':(160,112,224),'chill':(164,221,219),'shock':(115,190,211),'frozen':(79,143,186),'block':(90,130,200),'guard':(150,150,160),'windUp':(255,150,60),'staggered':(63,181,168),'rally':(214,74,74),'flee':(255,150,60),'target':(224,69,59),'fury':(255,120,50),'watchfire':(242,209,78),'info':(154,148,168)}
def icon(d,x,y,eff,badge=None,s=30):
    d.rectangle((x,y,x+s,y+s),fill=(22,24,32),outline=TINT.get(eff,GREY),width=2)
    bm=BM[eff]; k=3 if s>=40 else 2; ox=x+(s-9*k)//2; oy=y+(s-9*k)//2
    for r,row in enumerate(bm):
        for c,ch in enumerate(row):
            if ch=='#': d.rectangle((ox+c*k,oy+r*k,ox+c*k+k-1,oy+r*k+k-1),fill=TINT.get(eff,PAPER))
    if badge is not None:
        t=str(badge); w=max(14,8*len(t)+6)
        d.rectangle((x+s-w+4,y+s-12,x+s+4,y+s+5),fill=(0,0,0)); d.text((x+s-w//2+4,y+s-3),t,font=fp(14),fill=PAPER,anchor='mm')
def mark_w(text): return 14+9*len(text)
def mark_tile(d,x,y,kind,text,s=30):
    col={'weak':(224,69,59),'res':GREY,'hex':(160,140,230),'aff':GOLD}[kind]
    w=mark_w(text)
    d.rectangle((x,y,x+w,y+s),fill=(22,24,32),outline=col,width=2)
    d.text((x+w//2,y+s//2),text,font=fp(15),fill=col,anchor='mm')
    return w
def wrap(d,text,w,sz):
    f=fd(sz); words=text.split(' '); lines=[]; cur=''
    for wd in words:
        t=(cur+' '+wd).strip()
        if d.textlength(t,font=f)<=w: cur=t
        else: lines.append(cur); cur=wd
    lines.append(cur)
    if len(lines)>2:
        l2=' '.join(lines[1:])
        while d.textlength(l2+'…',font=f)>w and len(l2)>1: l2=l2[:-1]
        lines=[lines[0],l2.rstrip(' ,')+'…']
    return lines,f
def plate2(d,cx,top,w,sp,sz=24,rows_h=None,dimmed=False):
    """name (wraps to two lines, one size), health line with its number, shield and blow with a gap, then one or two rows of marks and afflictions"""
    items=tile_items(sp); rows=1 if items else 0
    ts=tile_size(items); h=58+40+40+(rows_h if rows_h is not None else (ts+14 if items else 0))+8
    x0=cx-w//2; on=sp.get('aimed')
    edge=GOLDB if on else ((120,150,200) if sp.get('stunned') else ((90,90,100)))
    d.rectangle((x0,top,x0+w,top+h),fill=(8,8,12),outline=edge,width=4 if on else 2)
    lines,f=wrap(d,sp['name'],w-16,sz)
    y=top+(29 if len(lines)==1 else 18)
    for ln in lines: d.text((cx,y),ln,font=f,fill=PAPER if not sp.get('down') else GREY,anchor='mm'); y+=27
    loss=sp.get('loss'); bw=w-24-(60 if loss else 0)
    bar(d,x0+12,top+58,bw,34,sp['hp'],sp['num'],prev=(.16 if loss else None),fsz=26)
    if loss:
        d.rectangle((x0+12+bw+6,top+58,x0+w-12,top+92),fill=INK,outline=GOLDB,width=3); d.text((x0+12+bw+6+(w-12-(x0+12+bw+6))//2+x0*0,top+75),'−%d'%loss,font=fp(24),fill=GOLDB,anchor='mm') if False else d.text(((x0+12+bw+6+x0+w-12)//2,top+75),'−%d'%loss,font=fp(24),fill=GOLDB,anchor='mm')
    ry=top+100
    if sp.get('sh') is not None: shield(d,x0+14,ry+2,sp['sh'],s=28)
    bl=sp.get('blow')
    if bl:
        kind=bl[0]; txt_=bl[1:].strip(); wb=int(d.textlength(txt_,font=fp(24)))+54
        col=RED if kind=='>' else ((255,150,60) if kind=='h' else GREY)
        d.rectangle((x0+w-wb-12,ry-4,x0+w-12,ry+34),fill=INK,outline=col,width=3)
        gx=x0+w-wb-12+22; gy_=ry+15
        if kind=='>': d.polygon([(gx-9,gy_-8),(gx+9,gy_-8),(gx,gy_+9)],fill=col)
        elif kind=='h': d.polygon([(gx-8,gy_-10),(gx+8,gy_-10),(gx,gy_),(gx+8,gy_+10),(gx-8,gy_+10),(gx,gy_)],outline=col,width=2)
        else: d.text((gx,gy_),'?',font=fp(24),fill=col,anchor='mm')
        d.text((x0+w-12-(wb-40)//2-4,ry+15),txt_,font=fp(24),fill=PAPER,anchor='mm')
    iy=ry+44; x=x0+12
    for kind,a,b in items:
        if kind=='i': icon(d,x,iy,a,b,s=ts); wi=ts+8
        else: mark_tile(d,x,iy,a,b,s=ts); wi=mark_w(b)+8
        x+=wi
    return h
def tile_items(sp):
    items=[('i',e,b) for e,b in sp.get('chips',[])]+[('m',k,t) for k,t in sp.get('marks',[])]
    if len(items)>4: items=items[:4]+[('i','info','+%d'%(len(items)-4))]
    return items
def tile_size(items): return 44 if 0<len(items)<=2 else 30
def plate_h(sp,w):
    items=tile_items(sp); return 58+40+40+((tile_size(items)+14) if items else 0)+8
