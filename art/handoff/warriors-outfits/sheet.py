from PIL import Image
W='art/handoff/warriors-outfits/'
ST={'goblin':'art/handoff/warriors-stills/goblin8/native64/goblin_olive_64_south.png','naga':'art/handoff/warriors-8views/naga_mix4_final/naga_south.png','troll':'art/handoff/warriors-8views/troll_blue_horns_final2/troll_south.png'}
def tile(c,k): return Image.open(ST[c] if k=='carver' else W+f'{c}_{k}.png').convert('RGBA')
cols=['carver','drawer','inker','kindler','tracker']
def sheet(S,bg):
    im=Image.new('RGBA',(5*64*S,3*64*S),bg+(255,))
    for r,c in enumerate(['goblin','naga','troll']):
        for j,k in enumerate(cols): im.alpha_composite(tile(c,k).resize((64*S,64*S),Image.NEAREST),(j*64*S,r*64*S))
    return im
big=sheet(5,(28,38,66))
g1=sheet(1,(24,22,32));g2=sheet(1,(28,38,66))
g1=g1.resize((g1.width*2,g1.height*2),Image.NEAREST);g2=g2.resize((g2.width*2,g2.height*2),Image.NEAREST)
out=Image.new('RGB',(big.width,big.height+g1.height+10),(24,22,32));out.paste(big.convert('RGB'),(0,0));out.paste(g1.convert('RGB'),(0,big.height+10));out.paste(g2.convert('RGB'),(g1.width+10,big.height+10))
out.save(W+'outfits_3x5_sheet.png')
big.convert('RGB').crop((640,0,1280,960)).save('/tmp/trs/mid.png')
