import json,sys
from PIL import Image,ImageDraw,ImageFont
F=ImageFont.truetype('assets/fonts/PixelifySans-Regular.ttf',14)
O='art/handoff/fight-view-generated/'
LIM=json.load(open(O+'fight_view_generated.json'))
FOES=['bone_sexton','cultist_acolyte','catacomb_ghoul']
def fig(p,s):
    im=Image.open(p).convert('RGBA'); return im.resize((round(im.width*s),round(im.height*s)),Image.NEAREST)
hero=lambda: fig('assets/visuals/hero_north/warrior.png',2.33/2)
def scene(plate,k,lines):
    pl=Image.open(plate).convert('RGBA').resize((180,320),Image.NEAREST)
    if k is not None:
        h=hero(); pl.alpha_composite(h,(34-h.width//2+10,262-h.height+4))
        for i,(f,x) in enumerate(zip(FOES,(50,90,130))):
            fy=LIM[k]['foe_slots'][i]['feet_y']; im=fig(f'art/handoff/foes-front/{f}_south.png',1.67/2)
            pl.alpha_composite(im,(x-im.width//2,fy-int(im.height*44/48)))
    pl=pl.resize((360,640),Image.NEAREST)
    if lines:
        d=ImageDraw.Draw(pl)
        for s in LIM[k]['foe_slots']:
            d.line([(0,s['feet_y']*2),(360,s['feet_y']*2)],fill=(255,220,0,255))
            d.line([(s['floor_left_x']*2,s['feet_y']*2-6),(s['floor_left_x']*2,s['feet_y']*2+6)],fill=(255,0,0,255)); d.line([(s['floor_right_x']*2,s['feet_y']*2-6),(s['floor_right_x']*2,s['feet_y']*2+6)],fill=(255,0,0,255))
    return pl.convert('RGB')
def sheet(lines,out):
    rows=[(k,v['file'].split('/')[-1],v['today']) for k,v in LIM.items()]
    S=.75; cw,ch=int(360*S),int(640*S); cols=3
    nrows=(len(rows)+cols-1)//cols
    W=Image.new('RGB',(cols*(2*cw+30)+10,nrows*(ch+30)+10),(21,29,40)); d=ImageDraw.Draw(W)
    for i,(k,f,t) in enumerate(rows):
        x=10+(i%cols)*(2*cw+30); y=10+(i//cols)*(ch+30)
        a=scene(t,None,False).resize((cw,ch),Image.NEAREST); b=scene(O+f,k,lines).resize((cw,ch),Image.NEAREST)
        W.paste(a,(x,y+18)); W.paste(b,(x+cw+8,y+18)); d.text((x,y),f'{k}  today | new',font=F,fill=(231,213,179))
    W.save(out)
if __name__=='__main__':
    sheet(False,'docs/art/boards/fight-view-generated-ten.png'); sheet(True,'docs/art/boards/fight-view-generated-ten-measures.png')
