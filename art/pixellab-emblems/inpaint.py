"""PixelLab inpaint (10 gens a picture): python3 art/pixellab-emblems/inpaint.py <upgrade|spell>"""
import sys,json,io,base64,os,subprocess
from PIL import Image
def b64(im):
    b=io.BytesIO();im.save(b,'PNG');return base64.b64encode(b.getvalue()).decode()
k=sys.argv[1]
CFG={'upgrade':('art/pixellab-emblems/raw/up3_0.png',dict(mask_x=40,mask_y=6,mask_width=17,mask_height=33,description="one single clean red upward pointing arrow made of a thin straight red shaft and one solid red triangular head on top, flat pixel art, drawn over the pale paper of an open book, no feathers, no chevrons"),77),
'spell':('art/pixellab-emblems/raw/spell5_0.png',dict(mask_x=39,mask_y=22,mask_width=16,mask_height=16,description="plain khaki parchment paper with a few rows of red and black writing lines and tiny runes, no shield, no seal, no emblem"),78)}
src,args,seed=CFG[k]
im=Image.open(src).convert('RGB')
a=dict(args);a['image_base64']=b64(im);a['seed']=seed
r=subprocess.run(['python3','tool/pixellab_client.py','call','inpaint_image',json.dumps(a)],capture_output=True,text=True)
print(r.stdout[:600])
import re
m=re.search(r'^job_id: (\S+)',r.stdout,re.M)
jf='art/pixellab-emblems/jobs.json';J=json.load(open(jf));J.setdefault('inpaint_'+k,[]).append(m.group(1) if m else None);json.dump(J,open(jf,'w'))
