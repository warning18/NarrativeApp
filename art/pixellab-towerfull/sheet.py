"""Contact sheet of plates: python3 art/pixellab-towerfull/sheet.py out.png key_n ... """
import sys
from PIL import Image,ImageDraw,ImageFont
f=ImageFont.truetype('assets/fonts/PixelifySans-Regular.ttf',12)
ks=sys.argv[2:];cols=min(len(ks),10);rows=(len(ks)+cols-1)//cols
B=Image.new('RGB',(cols*190,rows*350),(21,29,40));d=ImageDraw.Draw(B)
for i,k in enumerate(ks):
    B.paste(Image.open(f'art/pixellab-towerfull/raw/{k}.png').convert('RGB'),((i%cols)*190+5,(i//cols)*350+22));d.text(((i%cols)*190+5,(i//cols)*350+4),k,font=f,fill=(231,225,205))
B.save(sys.argv[1])
