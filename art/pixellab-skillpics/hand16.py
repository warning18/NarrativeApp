"""16x16 skill pictures by hand (pixel strings), no generation. Five ordinary skills INSIDE the diamond plate of their kind (purple for Void, tan for Light:
the existing plates of void_gathering and radiant_judgment, symbol blanked), basic_focus and basic_mend free-standing like basic_strike and basic_guard."""
import numpy as np
from PIL import Image
H=lambda s:tuple(int(s[i:i+2],16) for i in (0,2,4))+(255,)
SK='/tmp/sk/assets/icons/skills/'
COL={'k':H('090A14'),'W':H('FFF6E0'),'w':H('C7CFCC'),'g':H('A8B5B2'),'B':H('73BED3'),'b':H('4F8FBA'),'d':H('3C5E8B'),'R':H('CF573C'),'r':H('A53030'),
     'G':H('75A743'),'h':H('468232'),'Y':H('F2C14E'),'P':H('A23E8C'),'p':H('7A367B'),'T':H('E7D5B3'),'t':H('C09473'),'a':H('A4DDDB'),'s':H('D7B594'),'o':H('AD7757'),'n':H('7A4841')}
def plate(src,blank):
    a=np.array(Image.open(SK+src).convert('RGBA'))
    for y in range(16):
        for x in range(16):
            if blank(a[y,x]): a[y,x]=a[7,3] if abs(x-7.5)+abs(y-7.5)>3.6 else a[7,7]
    return a
def purple():  # void_gathering with its sparkle blanked: body 402751, core A23E8C
    a=np.array(Image.open(SK+'void_gathering.png').convert('RGBA'))
    for y in range(16):
        for x in range(16):
            if tuple(a[y,x])==H('FFF6E0'): a[y,x]=H('A23E8C') if abs(x-7.5)+abs(y-7.5)<=4.6 else H('402751')
    return a
def tan(): return np.array(Image.open(SK+'radiant_judgment.png').convert('RGBA'))
def stamp(a,rows,x0,y0):
    for dy,row in enumerate(rows):
        for dx,c in enumerate(row):
            if c!='.': a[y0+dy,x0+dx]=COL[c]
    return a
SYM={
'glass_reflection':(purple,["..WW..",".WBBW.","WBWBBW","WBBBBW",".WBBW.","..WW.."],5,5),
'hex_of_ill_luck':(purple,["WWWWWk","WWWWkW","WkkWWk","WkkWWW","WWWWWW","wwwwww"],5,5),
'rotting_mark':(purple,[".WWWW.","GGWWWW","WkWWkW","WWkkWW",".WkWkW",".GWWW."],5,5),
'shroud_reflection':(purple,["..WWW.",".WWw..","WWw...","WWw...",".WWw.W","..WWW."],5,5),
'edict_of_silence':(tan,[".kkkkkkkkk.","onWWWWWWWno","onWWWRWWWno","onWWWWWWWno",".kkkkkkkkk."],3,6),
}
FREE={
'basic_focus':[
"................","................","......kk........",".......kk.......","......kBBk......","......kBBk......",".....kBWBbk.....",".....kBBBbk.....","....kBWBBBbk....","....kBBBBBbk....","....kBBBBbbk....","....kbBBBbdk....",".....kbbbbk.....","......kddk......","................","................"],
'basic_mend':[
"................","................","................","...kkkkkkkkk....","..kWWWWWWWWTk...",".kWTkkWWGWWTTk..",".kTkTTkWGGWTtk..",".kTkTTkGGWWttk..",".kTTkkWGWWTtnk..","..kTTTTTTttnnk..","...kkkkkkkkWTk..",".........kWTTk..","..........kTtk..","...........kk...","................","................"],
}
def free(rows):
    a=np.zeros((16,16,4),np.uint8)
    for y,row in enumerate(rows):
        for x,c in enumerate(row[:16]):
            if c!='.': a[y,x]=COL[c]
    return a
def build():
    out={}
    for k,(plt,rows,x0,y0) in SYM.items(): out[k]=stamp(plt(),rows,x0,y0)
    for k,rows in FREE.items(): out[k]=free(rows)
    return out
if __name__=='__main__':
    import os; os.makedirs('art/handoff/skill-pictures',exist_ok=True)
    for k,a in build().items(): Image.fromarray(a).save(f'art/handoff/skill-pictures/{k}.png')
    W=Image.new('RGBA',(7*80,100),(40,50,64,255))
    for i,(k,a) in enumerate(build().items()): W.alpha_composite(Image.fromarray(a).resize((64,64),Image.NEAREST),(i*80+8,18))
    W.convert('RGB').save('/tmp/h16.png')
