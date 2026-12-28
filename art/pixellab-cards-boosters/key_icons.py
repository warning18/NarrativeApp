"""Eight element icons (9x9) and one set sign (8x8) for the cards' key line, Apollo, light on the dark ink plate, hand-pixelled. 0 gens."""
import numpy as np
from PIL import Image
H=lambda s:tuple(int(s[i:i+2],16) for i in (0,2,4))+(255,)
C={'.':None,'k':H('090A14'),'w':H('FFF6E0'),'W':H('EBEDE9'),'g':H('C7CFCC'),'G':H('819796'),
   'r':H('A53030'),'o':H('DA863E'),'O':H('CF573C'),'y':H('F2C14E'),'Y':H('E8C170'),
   'b':H('4F8FBA'),'B':H('73BED3'),'a':H('A4DDDB'),'d':H('3C5E8B'),
   'e':H('75A743'),'E':H('468232'),'n':H('AD7757'),'N':H('7A4841'),'t':H('C09473'),'s':H('D7B594'),
   'p':H('A23E8C'),'P':H('7A367B'),'q':H('DF84A5'),'u':H('C65197'),'m':H('E7D5B3'),'x':H('D0DA91')}
ICONS={
'fire':["....y....","...yY....","...oY.y..","..ooYYy..",".roooYyy.",".roOoYyy.",".rrOooYy.","..rrOoo..","...rrr..."],
'wind':["..BBBB...",".B....a..","......a..",".aaaaaa..","......B.a",".BBBBB..a","......a.a",".a.....B.","..aaaa..."],
'ice':["....a....","..a.a.a..","...aBa...",".aaBwBaa.","aBBwwwBBa",".aaBwBaa.","...aBa...","..a.a.a..","....a...."],
'water':["....B....","....B....","...BBb...","..BBBbb..",".BBwBbbb.",".BBBBbbd.",".bBBbbbd.","..bbbbd..","...ddd..."],
'earth':["...sss...","..sttts..",".stttnns.",".tttnnns.","ssstnnNN.","stttnnNNN","sttnnNNN.",".ssnnNN..","..ssNN..."],
'light':["....y....","..y.y.y..",".y.yyy.y.","..yywyy..","yyywwwyyy","..yywyy..",".y.yyy.y.","..y.y.y..","....y...."],
'electricity':["....yy...","...yy....","..yyY....",".yyyyyy..","...yyy...","...yy....","..yY.....",".yy......","y........"],
'void':["..PPPPP..",".PuuuuuP.","Pu.pppu.P","Pu.pwpu.P","Pu.ppp.uP","Puu...uuP",".PuuuuuP.","..PPPPP..","........."],
}
SET=["...yy...","..yYYy..",".yYwwYy.","yYwyyYYy","yYYyyYYy",".yYYYYy.","..yYYy..","...yy..."]
def img(rows):
    h=len(rows); w=max(len(r) for r in rows); a=np.zeros((h,w,4),np.uint8)
    for y,r in enumerate(rows):
        for x,ch in enumerate(r):
            if C.get(ch): a[y,x]=C[ch]
    return a
if __name__=='__main__':
    O='art/handoff/card-key-icons/'
    ims={}
    for k,rows in ICONS.items(): Image.fromarray(img(rows)).save(O+f'element_{k}_9.png'); ims[k]=Image.fromarray(img(rows))
    Image.fromarray(img(SET)).save(O+'set_sign_8.png'); ims['set']=Image.fromarray(img(SET))
    W=Image.new('RGBA',(9*86,230),(21,29,40,255))
    for i,(k,im) in enumerate(ims.items()):
        W.alpha_composite(im.resize((im.width*6,im.height*6),Image.NEAREST),(i*86+10,8)); W.alpha_composite(im.resize((im.width*2,im.height*2),Image.NEAREST),(i*86+10,80)); W.alpha_composite(im,(i*86+10,120))
    W.convert('RGB').save('/tmp/keyicons.png')
