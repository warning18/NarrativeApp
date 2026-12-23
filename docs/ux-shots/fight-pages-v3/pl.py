from w import *
def common_sz(names,w,start=28,lo=20):
    d=ImageDraw.Draw(Image.new('RGB',(10,10)))
    sz=start
    while sz>lo and any(d.textlength(n,font=fd(sz))>w for n in names): sz-=1
    return sz
def plate(d,cx,top,w,name,hp,num,sh,atk,aimed=False,prev=False,sz=26,big=False):
    """name, health line with its number, shield, and the blow prepared; every plate the same height and size"""
    h=140 if not big else 156
    x0=cx-w//2
    d.rectangle((x0,top,x0+w,top+h),fill=(8,8,12),outline=GOLDB if aimed else (90,90,100),width=4 if aimed else 2)
    d.text((cx,top+24),name,font=fd(sz+(4 if big else 0)),fill=PAPER,anchor='mm')
    bar(d,x0+12,top+46,w-24,36 if not big else 42,hp,num+('  −8' if prev else ''),prev=.16 if prev else None,fsz=26)
    y=top+h-30
    shield(d,x0+16 if atk is not None else cx-34,y-14,sh,s=30)
    if atk is not None:
        t='Frappe %d'%atk; w2=int(d.textlength(t,font=fp(24)))+52
        d.rectangle((x0+w-w2-12,y-20,x0+w-12,y+18),fill=INK,outline=RED,width=3)
        d.polygon([(x0+w-w2,y-8),(x0+w-w2+20,y-8),(x0+w-w2+10,y+8)],fill=RED)
        d.text((x0+w-w2+30,y),t,font=fp(24),fill=PAPER,anchor='lm')
    return h
