from PIL import Image
import numpy as np, sys
sys.path.insert(0,'/tmp/t2')
R='/home/user/NarrativeApp/art/handoff/warriors-stills/troll_lean/'
base=Image.open(R+'finished_C_4.png').convert('RGBA'); a=np.array(base); H,W=a.shape[:2]
def isivory(c): r,g,b=[int(v) for v in c]; return r>=110 and g>=95 and b>=70 and r>=g>=b and 25<=(r-b)<=75
# clear the old ears (skin and ink bits) beside the head, outside the horn pixels
for (x0,x1) in ((16,24),(39,48)):
    for y in range(11,19):
        for x in range(x0,x1):
            if a[y,x,3] and not isivory(a[y,x,:3]): a[y,x]=0
Image.fromarray(a).save('/tmp/t2/C_noears.png')
