"""Slum thug front: recolour by hand (code) with the live side figure's own colours: sandy hair and beard, dull tan-brown quilted coat, brown trousers, a grey steel pauldron on the shoulder, warm skin. 0 gens."""
import numpy as np
from PIL import Image
H=lambda s:np.array([int(s[i:i+2],16) for i in (0,2,4)],np.uint8)
im=Image.open('art/pixellab-foes-redo/raw/thug_12.png').convert('RGBA');a=np.array(im);op=a[...,3]>0;rgb=a[...,:3].copy()
Y,X=np.mgrid[0:64,0:64]
def is_(*hexes):
    m=np.zeros(op.shape,bool)
    for h in hexes:m|=(rgb==H(h)).all(-1)
    return m&op
out=a.copy()
def put(mask,hexv):out[...,:3][mask&op]=H(hexv)
SKIN=is_('E7D5B3','FFF6E0','EBEDE9');SKIN_SH=is_('C09473')
axe=(X<=17)&(Y<=27)
head=(Y<=27)&(X>=24)&(X<=37)
pauld=(X>=36)&(X<=44)&(Y>=22)&(Y<=32)
coat=(Y>=26)&(Y<=44)&~pauld&~axe
trou=(Y>=43)&(Y<=48)
# axe head and haft
put(axe&is_('C7CFCC','EBEDE9'),'AAA9A3');put(axe&is_('819796'),'838682');put(axe&is_('577277'),'696B69');put(axe&is_('394A50','202E37'),'60615D')
haft=is_('7A4841','4D2B32','411D31','341C27','602C2C')&(((X<=30)&(Y>=17)&(Y<=44))|((X<=26)&(Y>=17)))&~head
put(haft&~is_('4D2B32','411D31'),'6F5C49');put(haft&is_('4D2B32','411D31'),'4F4337')
# hair and beard: sandy
hair_cols=is_('7A4841','4D2B32','411D31','341C27','402751','602C2C','AD7757','C09473')&head
put(is_('7A4841','AD7757','C09473')&head&~SKIN,'A58F6D');put(is_('4D2B32','602C2C')&head,'8E725A');put(is_('411D31','341C27','402751')&head,'6F5C49')
# skin: face and hands
put(SKIN,'E39F7E');put(SKIN_SH&((Y<=22)|(X<=24)|(Y>=36)),'CA9B7C')
# pauldron: grey steel
put(pauld&is_('25562E'),'696B69');put(pauld&is_('577277'),'979487');put(pauld&is_('394A50','19332D','202E37'),'60615D');put(pauld&is_('7A4841','AD7757','C09473'),'838682')
# coat: dull tan-brown quilting
put(coat&is_('25562E','19332D'),'6F5C49');put(coat&is_('577277'),'7F6C57');put(coat&is_('394A50','202E37'),'615143')
put(coat&is_('AD7757','C09473','7A4841'),'7F6C57');put(coat&is_('4D2B32','411D31','341C27','402751','602C2C'),'4F4337')
# trousers and boots: brown
put(trou&is_('577277','819796'),'615143');put(trou&is_('394A50','202E37'),'4F4337')
low=(Y>=44)&~SKIN
put(low&is_('7A4841','AD7757','C09473'),'6F5C49');put(low&is_('4D2B32','411D31','402751','341C27','602C2C'),'4F4337')
# outline: the live sprite's near-black
put(is_('090A14'),'030303')
# any left-over bluish pixels outside the axe become brown
left=is_('577277','394A50','819796','202E37','25562E','19332D','402751','411D31','341C27','602C2C')&~axe
put(left,'615143')
Image.fromarray(out).save('art/pixellab-foes-redo/raw/thug_12_live.png')
cols=np.unique(out[...,:3][out[...,3]>0],axis=0);print(len(cols),'colours')
