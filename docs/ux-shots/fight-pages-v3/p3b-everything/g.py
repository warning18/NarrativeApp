import os, sys
from q4 import *
T=('740' if S740 else '640'); os.makedirs('/tmp/r3/g',exist_ok=True)
def save(name,cfg):
    build(cfg).save(f'/tmp/r3/g/{name}_{T}.png')
def F(sprite,name,hp,num,sh,**k):
    k.setdefault('blow','> 6'); return dict(sprite=sprite,name=name,hp=hp,num=num,sh=sh,**k)
B=lambda **k: F('street_bandit',k.pop('name','Bandit des rues'),k.pop('hp',.76),k.pop('num','42 / 55'),k.pop('sh',2),**k)
S=lambda **k: F('inquisition_soldier',k.pop('name','Soldat de l’Inquisition'),k.pop('hp',.9),k.pop('num','50 / 55'),k.pop('sh',0),**k)
R=lambda **k: F('harbor_rat',k.pop('name','Rat du port'),k.pop('hp',.55),k.pop('num','27 / 49'),k.pop('sh',1),**{'blow':'> 4',**k})
HERO=lambda **k: {**dict(who='hero',name='Vous',hp=1.0,num='29 / 29',sh=0),**k}
ALLY=lambda **k: {**dict(who='ally',name='Pénitent cendré',hp=.8,num='22 / 28',sh=1),**k}
DICE1=lambda state='held',face=3: dict(mode='dice',dice=[dict(face=face,state=state)],label='Frappe 8' if state=='held' else 'Dé d’acier',sub='face %d'%face if state=='held' else 'à lancer',kept=[],hint=HINT['held'] if state=='held' else HINT['before'])
def sheet(**k):
    d=DICE1(); d.update(k); return d
POISON3=('poison',3)
# ---- G1 afflictions
save('g1a_one_each',dict(foes=[B(aimed=True,loss=8,chips=[('poison',3)]),S(chips=[('burn',2)]),R(chips=[('chill','2/3')])],party=[HERO(),ALLY()],sheet=sheet(**{'class':'fury'})))
heavy=dict(foes=[B(aimed=True,loss=8,chips=[('poison',3),('burn',2),('weaken',2),('stun',1)]),S(chips=[('chill','3/3'),('shock','2/3'),('frozen',1),('target',None)],flags=('frozen',)),R(chips=[('burn',2),('poison',4),('weaken',3),('windUp',None)],blow='h 12',flags=('windup',))],
 party=[HERO(chips=[('block',4),('poison',2),('burn',1),('weaken',2),('stun',1)]),ALLY(chips=[('stun',1),('shocked',1),('chill','1/3')])],sheet=sheet(**{'class':'fury'}))
save('g1b_worst',heavy)
h2=dict(heavy); h2['chips_at']='feet'; pass
save('g1d_tap_one',dict(heavy,popin=dict(kind='one',eff='poison',badge=3,title='Poison',sub='Bandit des rues · encore 3 tours',col=TINT['poison'],h=360,body=['Au prochain tour : −4 PV · encore 3 tours.','Le poison ronge sa cible à chaque tour.','Un Antidote le guérit.'])))
save('g1e_tap_list',dict(heavy,popin=dict(kind='list',title='Bandit des rues · 4 effets',h=560,badges={'poison':3,'burn':2,'weaken':2,'stun':1},rows=[('poison','Poison','−4 PV au prochain tour · encore 3 tours'),('burn','Brûlure','−3 PV (feu) · encore 2 tours'),('weaken','Affaiblissement','Ses coups font −2 · encore 2 tours'),('stun','Étourdissement','Passe son prochain tour · encore 1 tour')])))
# ---- G2 boons and marks
strip_hex=[('mount',(190,160,110),None),('cloud',(130,190,230),None),('fog',(110,158,122),'2'),('hex',(160,140,230),None),('up',PAPER,'2/3'),('flag',PAPER,None)]
save('g2a_marks',dict(foes=[B(name='Bandit des rues d’élite',aimed=True,chips=[],marks=[('weak','Feu ×3'),('aff','Venimeux')],sh=3,flags=()),S(name='Soldat de l’Inquisition cuirassé',chips=[],marks=[('res','Glace ×½'),('aff','Cuirassé')],sh=5),R(name='Rat du port enragé',chips=[('flee',None)],marks=[('aff','Enragé')])],party=[HERO(chips=[('block',4)],marks=[('hex','Maléfice')]),ALLY()],strip=strip_hex,sheet=sheet(**{'class':'fury'})))
save('g2b_windup_hidden',dict(foes=[B(chips=[],blow='? '),S(chips=[('windUp',None)],blow='h 12',flags=('windup',)),R(chips=[('guard',3)],blow='> 4')],party=[HERO(),ALLY()],gutter='Coup chargé imminent !',sheet=sheet(**{'class':'fury'})))
save('g2c_stunned_frozen',dict(foes=[B(chips=[('stun',1),('staggered',None)],flags=('stunned',),blow='x 0'),S(chips=[('frozen',2)],flags=('frozen',),blow='x 0'),R()],party=[HERO(),ALLY()],sheet=sheet(**{'class':'fury'})))
# ---- G3 class bars
for k in ['fury','edge','aim','fire','drawer']:
    kw={}
    if k=='fire': kw=dict(hero_chips=[('watchfire',30)])
    save('g3_'+k,dict(foes=[B(aimed=True,loss=8),S(),R()],party=[HERO(chips=kw.get('hero_chips',[])),ALLY()],sheet=sheet(**{'class':k})))
# ---- G4 states
save('g4a_before',dict(foes=[B(),S(),R()],party=[HERO(),ALLY()],sheet=dict(mode='dice',dice=[dict(face='?',state='ghost')],label='Dé d’acier',sub='à lancer',kept=[],hint=HINT['before'],**{'class':'fury'}),buttons='before'))
save('g4b_aimed',dict(foes=[B(),S(aimed=True,loss=8),R()],party=[HERO(),ALLY()],sheet=sheet(**{'class':'fury'})))
save('g4c_dice3',dict(foes=[B(),S(),R(aimed=True,loss=5)],party=[HERO(),ALLY()],sheet=dict(mode='dice',dice=[dict(face=3,state='held',who='Vous'),dict(face=5,who='Vous'),dict(face=4,who='Pénitent')],label='Frappe 5',sub='dé du héros',kept=[],keepmax=3,hint='Glissez un dé sur un ennemi.',**{'class':'fury'})))
save('g4d_kept_reroll',dict(foes=[B(),S(),R()],party=[HERO(),ALLY()],sheet=dict(mode='dice',dice=[dict(face=2,state='held',who='Vous'),dict(face=6,who='Vous'),dict(face=4,who='Pénitent')],label='Relancez ?',sub='2 relances',kept=[6,4],keepmax=3,hint='Touchez deux fois un dé gardé pour le remettre.',**{'class':'fury'}),buttons='held'))
save('g4e_foes_turn',dict(foes=[B(die=4,dieblow=6),S(die=3,dieblow=6),R(die=2,dieblow=4)],party=[HERO(),ALLY()],sheet=dict(mode='foes'),buttons='foes',aimline=False))
save('g4f_numbers',dict(foes=[B(float=('−8',(230,60,60))),S(),R()],party=[HERO(float=('−6',(230,60,60))),ALLY(float=('+4',(90,200,110)))],sheet=sheet(**{'class':'fury'})))
save('g4g_downs',dict(foes=[B(flags=('down',),hp=0,num='0 / 55',blow=None),S(aimed=True,loss=8),R()],party=[HERO(),ALLY(down=True,hp=0,num='0 / 28')],sheet=sheet(**{'class':'fury'})))
save('g4h_boss',dict(foes=[dict(sprite='rat_matriarch',name='Matriarche des rats',hp=.6,num='120 / 200',sh=3,blow='h 20',boss=True,aimed=True,loss=8,chips=[('windUp',None),('info','2/3')],marks=[('aff','Phase 2/3')],flags=('windup',))],party=[HERO(),ALLY()],sheet=sheet(**{'class':'fury'})))
save('g4i_spells',dict(foes=[B(),S(),R()],party=[HERO(),ALLY()],sheet=dict(mode='spells',cls='mage'),buttons='held',aimline=False))
save('g4j_items',dict(foes=[B(),S(),R()],party=[HERO(chips=[('poison',2)]),ALLY()],sheet=dict(mode='items'),buttons='held',aimline=False))
strip_full=[('mount',(190,160,110),None),('cloud',(130,190,230),None),('fog',(110,158,122),'2'),('flame',(230,120,50),'!'),('up',PAPER,'2/3'),('hex',(160,140,230),None),('wave',(70,200,220),'3'),('flag',PAPER,None),('round',PAPER,'3')]
save('g4k_strip',dict(foes=[B(),S(),R()],party=[HERO(),ALLY()],strip=strip_full,sheet=sheet(**{'class':'fury'})))
save('g4l_long_names',dict(foes=[F('street_bandit','Halvard, lancier de la Dernière Veille',.76,'42 / 55',2),F('inquisition_soldier','Cassian Oriel, Régent de la Lanterne',.9,'50 / 55',0),F('harbor_rat','Haute Porte-Lanterne Orsolya Keld',.55,'27 / 49',1,blow='> 4')],party=[HERO(),ALLY()],sheet=sheet(**{'class':'fury'})))
# ---- G5 descent header
save('g5_descent',dict(header='descent',foes=[B(),S(aimed=True,loss=8),R()],party=[HERO(),ALLY()],sheet=sheet(**{'class':'fury'})))

save('g4m_lone',dict(foes=[B(aimed=True,loss=8,chips=[('poison',3),('burn',2)])],party=[HERO(),ALLY()],sheet=sheet(**{'class':'fury'})))
