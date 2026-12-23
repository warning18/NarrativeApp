from PIL import Image, ImageDraw, ImageFont
A='/home/user/NarrativeApp/assets/'
f=ImageFont.truetype(A+'fonts/Spectral-Regular.ttf',22); fb=ImageFont.truetype(A+'fonts/IMFellEnglishSC-Regular.ttf',28)
G='/tmp/r3/g/'; O='/tmp/r3/out/'
def wrapt(d,t,w,f):
    out=[];cur=''
    for wd in t.split(' '):
        u=(cur+' '+wd).strip()
        if d.textlength(u,font=f)<=w: cur=u
        else: out.append(cur); cur=wd
    out.append(cur); return out
def sheet(title,items,out,cols,sc=.5):
    # items: (file stem, size tag, caption)
    ims=[(Image.open(G+f'{n}_{t}.png').convert('RGB'),c) for n,t,c in items]
    w=int(720*sc); cell_h=max(int(im.height*sc) for im,_ in ims)+110
    rows=(len(ims)+cols-1)//cols
    S=Image.new('RGB',(cols*(w+16)+16,rows*cell_h+60),(24,24,30)); d=ImageDraw.Draw(S)
    d.text((16,12),title,font=fb,fill=(240,232,214))
    for i,(im,c) in enumerate(ims):
        r,cc=divmod(i,cols); x=16+cc*(w+16); y=60+r*cell_h
        S.paste(im.resize((w,int(im.height*sc)),Image.LANCZOS),(x,y+84))
        yy=y+2
        for ln in wrapt(d,c[0],w,f)[:3]: d.text((x,yy),ln,font=f,fill=(240,232,214)); yy+=26
        if len(c)>1 and c[1]:
            fi=ImageFont.truetype(A+'fonts/Spectral-Italic.ttf',18)
            for ln in wrapt(d,c[1],w,fi)[:1]: d.text((x,yy),ln,font=fi,fill=(150,150,160))
    S.save(out)
sheet('G1 · Afflictions : Poison, Brûlure, Étourdissement, Électrisé, Affaiblissement, Froid, Charge, Gel',[
 ('g1a_one_each','740',('740 · une affliction par ennemi','Poison, Brûlure, Froid 2/3 · aucune sur vous')),
 ('g1b_worst','740',('740 · pire cas : 3 ennemis à 3-4 chacun','+ vous 5 pastilles, l’allié 3 · piles et tours visibles')),
 ('g1c_worst_feet','740',('740 · proposition : pastilles sous les pieds','la fiche reste courte, les ennemis gardent leur taille')),
 ('g1b_worst','640',('640 · pire cas (pastilles dans la fiche)','ennemis ~100 px : ça tient mais serré')),
 ('g1c_worst_feet','640',('640 · pire cas, pastilles sous les pieds','')),
 ('g1d_tap_one','740',('Un toucher sur une pastille : la fenêtre du vrai jeu','')),
 ('g1e_tap_list','740',('Une fiche avec 2+ effets : la liste (un toucher)','')),
 ],O+'G1_afflictions.png',4)
sheet('G2 · Bonus et marques',[
 ('g2a_marks','740',('740 · bouclier, faiblesse ×3, résistance ×½, affixes (Venimeux, Cuirassé, Enragé), Maléfice (en-tête)','')),
 ('g2b_windup_hidden','740',('740 · coup préparé (sablier, contour rouge, « Coup chargé imminent ! ») · intention cachée « ? » · Garde','')),
 ('g2c_stunned_frozen','740',('740 · étourdi (étoiles, cadre bleu) · gelé (teinte glace)','')),
 ('g2a_marks','640',('640 · marques','')),
 ('g2b_windup_hidden','640',('640 · coup préparé + « ? »','')),
 ('g2c_stunned_frozen','640',('640 · étourdi / gelé','')),
 ],O+'G2_boons_marks.png',3)
sheet('G3 · Barres de classe : Fureur, Fil, Visée, Feu (état le plus grand : 30/30), Encre (Traits)',[
 ('g3_fury','740',('Fureur · 5 crans, Prix du sang / Arc-boutement / Coup d’épaule / Bélier','')),
 ('g3_edge','740',('Fil · 5 lames + 3 gestes','')),
 ('g3_aim','740',('Visée · 5 réticules + 3 gestes','')),
 ('g3_fire','740',('Feu 30/30 : une jauge segmentée, pas 30 losanges','')),
 ('g3_drawer','740',('Encre : 10 pastilles, Traits, 4 passifs','')),
 ('g3_fire','640',('640 · Feu','')),
 ('g3_drawer','640',('640 · Encre (le plus haut)','')),
 ('g3_fury','640',('640 · Fureur','')),
 ],O+'G3_class_bars.png',4)
sheet('G4 · États du combat',[
 ('g4a_before','740',('Votre tour avant le lancer','')),
 ('g4b_aimed','740',('Un dé visé','')),
 ('g4c_dice3','740',('Plusieurs dés (héros 2 + allié)','')),
 ('g4d_kept_reroll','740',('Dés gardés, relance','')),
 ('g4e_foes_turn','740',('Tour des adversaires','')),
 ('g4f_numbers','740',('Dégâts et soin','')),
 ('g4g_downs','740',('Ennemi à terre · allié hors combat','')),
 ('g4h_boss','740',('Un boss seul, phases','')),
 ('g4i_spells','740',('Sorts ouverts','')),
 ('g4j_items','740',('Objets ouverts','')),
 ('g4k_strip','740',('Météo, terrain, règle du lieu, Maléfice, marée…','')),
 ('g4l_long_names','740',('Les noms français les plus longs','')),
 ('g4a_before','640',('640 · avant le lancer','')),
 ('g4c_dice3','640',('640 · plusieurs dés','')),
 ('g4e_foes_turn','640',('640 · tour des adversaires','')),
 ('g4h_boss','640',('640 · boss','')),
 ('g4i_spells','640',('640 · sorts','')),
 ('g4l_long_names','640',('640 · noms longs','')),
 ],O+'G4_states.png',6,.42)
sheet('G5 · En-tête de la Descente verte',[
 ('g5_descent','740',('740','« La Descente verte · profondeur 7 · Pluie »')),
 ('g5_descent','640',('640','')),
 ],O+'G5_descent_header.png',2)
