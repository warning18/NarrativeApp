import numpy as np
from PIL import Image,ImageDraw,ImageFont
P='art/pixellab-popups/'
FT=lambda s:ImageFont.truetype('assets/fonts/PixelifySans-Regular.ttf',s)
def nine(src,w,h,sl=8):
    s=Image.open(src).convert('RGBA'); o=Image.new('RGBA',(w,h),(0,0,0,0)); sw,sh=s.size; m=sw-2*sl
    xs=[(0,sl,0,sl),(sl,w-sl,sl,sw-sl),(w-sl,w,sw-sl,sw)]; ys=[(0,sl,0,sl),(sl,h-sl,sl,sh-sl),(h-sl,h,sh-sl,sh)]
    for dy0,dy1,sy0,sy1 in ys:
        for dx0,dx1,sx0,sx1 in xs:
            tile=s.crop((sx0,sy0,sx1,sy1))
            for yy in range(dy0,dy1,tile.height):
                for xx in range(dx0,dx1,tile.width):
                    t=tile.crop((0,0,min(tile.width,dx1-xx),min(tile.height,dy1-yy))); o.alpha_composite(t,(xx,yy))
    return o
def button(src,w,h,label,fnt,col,sl=4):
    b=nine(src,w,h,sl); d=ImageDraw.Draw(b); d.fontmode='1'; tw=d.textlength(label,font=fnt)
    d.text(((w-tw)/2,(h-fnt.size)/2-1),label,font=fnt,fill=col); return b
def popup(fam,w,h,title,body,scale,two=True):
    f=nine(P+fam+'/frame_9slice_24.png',w,h); d=ImageDraw.Draw(f); d.fontmode='1'
    d.text((12,11),title,font=FT(11),fill=(235,237,233,255))
    y=26
    for ln in body: d.text((12,y),ln,font=FT(9),fill=(199,207,204,255)); y+=12
    bw=(w-40)//2; by=h-30
    f.alpha_composite(button(P+fam+'/btn_take.png',bw,16,'Take',FT(10),(235,237,233,255)),(12,by))
    f.alpha_composite(button(P+fam+'/btn_second.png',bw,16,'Leave',FT(10),(235,237,233,255)),(12+bw+12,by))
    c=Image.open(P+fam+'/close.png').convert('RGBA'); off=7 if fam=='C' else 5; f.alpha_composite(c,(w-c.width-off,off))
    return f.resize((w*scale,h*scale),Image.NEAREST)
def states(fam,scale):
    out=Image.new('RGBA',(4*(60+6),22),(0,0,0,0)); x=0
    for n,l,col in [('btn_take','Take',(235,237,233,255)),('btn_take_pressed','Take',(235,237,233,255)),('btn_second','Leave',(235,237,233,255)),('btn_disabled','Take',(87,114,119,255))]:
        out.alpha_composite(button(P+fam+'/'+n+'.png',60,18,l,FT(10),col),(x,2)); x+=66
    return out.resize((out.width*scale,out.height*scale),Image.NEAREST)
if __name__=='__main__':
    names={'A':'A  plain dark frame, pale line','B':'B  dark iron, corner plates','C':'C  stone blocks, ember thread'}
    bgc=(30,40,52)
    Wd=3*470; Hd=860; sheet=Image.new('RGB',(Wd,Hd),bgc); d=ImageDraw.Draw(sheet)
    for i,fam in enumerate('ABC'):
        x=i*470+10; d.text((x,6),names[fam],font=FT(16),fill=(231,213,179))
        sm=popup(fam,112,80,'A stair in the wall',['A shortcut, but','a guard holds it.'],2)    # x2
        lg=popup(fam,112,80,'A stair in the wall',['A shortcut, but','a guard holds it.'],3)   # x3
        big=popup(fam,136,112,'Equip the lance?',['Worn: empty slot.','New: Bronze-tipped Lance','ATK 2 (+2)'],3)
        sheet.paste(sm,(x,34),sm); sheet.paste(lg,(x,34+sm.height+10),lg); sheet.paste(big,(x,34+sm.height+lg.height+20),big)
        st=states(fam,1); sheet.paste(st,(x,Hd-st.height-6),st)
    sheet.save('docs/art/boards/popup-frames-ABC.png')
