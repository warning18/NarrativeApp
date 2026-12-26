import json
S='players/'
def load(p):
    d={}
    for l in open(p): c=json.loads(l); d[c['name']]=c
    return d
fr=load(S+'ux_fr/census.jsonl'); en=load(S+'ux_en/census.jsonl'); m=load(S+'mfr/census.jsonl'); l2=load(S+'late2/census.jsonl'); w25=load(S+'late_warrior_tower_boss25/census.jsonl')
pr=load(S+'pr/census.jsonl')
e1=load(S+'e1/census.jsonl');e2=load(S+'e2/census.jsonl');e3=load(S+'e3/census.jsonl');e4=load(S+'e4/census.jsonl')
sm={}
for n in ['screens','story','character','camp','world','ch1']: sm.update(load(f'cz/story_{n}/census.jsonl'))
R=[ # label, fr, en, where, main button seen
('Settings (six screens long)',m['settings'],en['settings'],'menu','none on this page'),
('Main menu',m['back1'],en['menu'],'menu','yes'),
('Tower door, first visit',fr['door'],en['door'],'tower','yes'),
('Tower door, climb under way',m['door2'],e1['door2'],'tower','yes'),
('Hero choice 1: people',fr['start1'],en['start1'],'tower','yes'),
('Hero choice 2: calling',fr['start2'],en['start2'],'tower','yes; the calling\'s own text is cut'),
('Hero choice 3: confirm',fr['start3'],en['start3'],'tower','yes'),
('Heat (chosen before the hero)',m['heat_start'],None,'tower','yes'),
('Marks: unlocks',m['marks'],e1['marks'],'tower','yes'),
('Marks: perks',m['marks_perks'],e1['marks_perks'],'tower','locked'),
('Marks: looks',m['marks_looks'],e1['marks_looks'],'tower','locked'),
('Marks: clans',m['marks_clans'],e1['marks_clans'],'tower','none'),
('Fire page, floor 1',fr['s7_herotap'],en['K_tower_foe_banner_1'],'tower','a flag, no button'),
('Fire page, floor 11',fr['E_1'],None,'tower','a flag, no button'),
('Floor page, one die',fr['r6'],en['K_tower_fight_11'],'tower','yes'),
('Floor page, four dice (floor 25)',w25['late_open'],e3['floor25'],'tower','NO'),
('Arrival window',fr['L5_end'],None,'tower','tap anywhere'),
('Before the fight, one foe',fr['s8'],en['K_fight_enter_battle_3'],'fight','yes'),
('Before the fight, two foes',fr['E_3'],None,'fight','yes'),
('Fight, one foe, to roll',fr['f1_open'],en['fight_open_4'],'fight','yes'),
('Fight, one foe, die up',fr['f3_rolled'],en['fight_die_4'],'fight','yes'),
('Fight, two foes',fr['E_4_fight'],None,'fight','yes'),
('Fight, giant, to roll',fr['boss10_open'],None,'fight','NO BUTTON: tap the die'),
('Fight, giant, die up',fr['boss10_die'],None,'fight','yes'),
('Fight: foe sheet',fr['f4_foesheet'],None,'fight','-'),
('Fight: hero sheet',fr['f6_herosheet'],None,'fight','-'),
('Reward: pouches',fr['r1_pouches'],en['K_tower_pouch_5'],'tower','yes'),
('Reward: cards',fr['r2_cards'],en['K_tower_card_7'],'tower','yes'),
('Reward: a card lifted',fr['r3_cardpicked'],en['K_tower_take_8'],'tower','yes'),
('Equip it?',fr['r4'],en['K_tower_confirm_9'] if 0 else None,'tower','yes'),
('Clan temple',fr['clan1'],en['K_tower_pouch_20'],'tower','no button: tap a banner'),
('Clan temple, a clan open',fr['clan2'],en['K_tower_pantheon_open_21'],'tower','yes'),
('Level up: cards',fr['skillcards'],en['K_tower_card_22'],'tower','yes'),
('Level up: a card lifted',fr['D_9'],en['K_tower_take_23'],'tower','yes'),
('Level up: confirm',fr['after_skill'],e1['K_tower_confirm_12'],'tower','yes'),
('Level up: place on the die',fr['place1'],e1['K_tower_place_confirm_13'],'tower','yes'),
('Three doors',fr['doors'],en['K_tower_door_4'],'tower','NO: third door cut, button after a choice'),
('Floor won, nothing to choose',fr['r7_empty'],en['K_tower_refuse_14'],'tower','yes'),
('Event: test',fr['ck1'],en['K_tower_event_face_16'],'tower','yes'),
('Event: parley',fr['ev2'],None,'tower','yes'),
('Event: result on the next floor',fr['ev3'],None,'tower','yes'),
('Event: bargain',fr['A_bargain'],None,'tower','yes'),
('Event: shortcut',fr['fl6b'],None,'tower','yes; the second choice is cut'),
('Market',fr['market'],e4['market'],'tower','yes'),
('Market: a stall',fr['stall'],e4['stall'],'tower','yes'),
('Oath',m['oath'],e1['oath'],'tower','yes'),
('Tab: stats',fr['tab_stats'],e1['tab_stats'],'tower','-'),
('Tab: gear',fr['tab_gear'],e1['tab_gear'],'tower','-'),
('Tab: dice',fr['tab_dice'],e1['tab_dice'],'tower','-'),
('Tab: spells',fr['tab_spells'],e1['tab_spells'],'tower','-'),
('End of the climb (three screens long)',fr['recap1'],en['recap'],'tower','NO: last thing on the page'),
('Descent: fire page',m['desc3'],None,'descent','a flag, no button'),
('Descent: map',m['desc_map'],None,'descent','no button'),
('Descent: choose the way',m['K_descent_go_2'],None,'descent','yes'),
('Descent: a stop',m['K_tower_descent_stop_choice_8'],None,'descent','yes'),
('Descent: merchant',m['merchant'],None,'descent','yes'),
('Descent: floor page, three foes, four dice',l2['a'],e2['floor3'],'descent','NO: only its top edge'),
('Descent: before the fight, three foes',l2['late_setup'],e2['setup3'],'fight','yes'),
('Descent: fight, three foes, die up',l2['late_die'],e2['die3'],'fight','yes'),
('Practice: a lesson step',pr['q5'],None,'fight','yes'),
('Story: reading',fr['st_read'],None,'story','-'),
('Story: character',fr['st_char'],None,'story','-'),
('Story: camp (built)',sm['camp_fr'],sm['camp_en'],'story','NO'),
('Story: camp town',sm['camp_town_rich_fr'],sm['camp_town_rich_en'],'story','-'),
('Story: skill tree',sm['skill_tree_warrior_fr'],sm['skill_tree_warrior_en'],'story','-'),
('Story: clan card',sm['clan_card_crows_fr'],sm['clan_card_crows_en'],'story','-'),
('Story: quest journal',sm['journal_fr'],sm['journal_en'],'story','-'),
('Story: achievements',sm['achievements_fr'],sm['achievements_en'],'story','-'),
('Story: a shop',sm['shop_detail_fr'],sm['shop_detail_en'],'story','-'),
('Story: harbour',sm['harbor_fr'],sm['harbor_en'],'story','-'),
('Story: ship',sm['ship_fr'],sm['ship_en'],'story','-'),
('Story: a person',sm['npc_detail_fr'],sm['npc_detail_en'],'story','-'),
('Story: a choice',sm['choice_cards_fr'],sm['choice_cards_en'],'story','yes'),
]
t=lambda c:c['words']+c['numbers']+c['icons']+c['buttons']
R.sort(key=lambda r:-t(r[1]))
out=['| # | Screen | Total | Words FR / EN | Numbers | Icons | Buttons | Text sizes | Main button without scrolling |','|---|---|---|---|---|---|---|---|---|']
for i,r in enumerate(R,1):
    c=r[1];e=r[2]
    out.append(f"| {i} | {r[0]} | **{t(c)}** | {c['words']} / {e['words'] if e else '–'} | {c['numbers']} | {c['icons']} | {c['buttons']} | {len(c['sizes'])} | {r[4]} |")
open('rank.md','w').write('\n'.join(out)); print('\n'.join(out))
game=[r for r in R if r[3]!='story' and r[0]!='Settings (six screens long)']
print(len(R)); 
