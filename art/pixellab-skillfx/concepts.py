"""Step 1 (0 gens): every skill the hero can use in a fight, grouped in tiers, with a one-line lore-rooted effect concept. Writes docs/art/skill-effects-plan.md"""
import json
S=json.load(open('/tmp/main/assets/gamedata/skills.json'));SP=json.load(open('/tmp/main/assets/gamedata/spells.json'))
ENEMY="archon_eclipse disorienting_pulse edict_of_silence frigid_grip glass_reflection golem_meltdown heavy_windup hex_of_ill_luck manifestation_many_faces matriarch_brood_call molten_backlash pack_howl plague_bite radiant_judgment rallying_cry rotting_mark shroud_reflection sovereign_unmaking stalker_ambush void_drain void_gathering warden_bone_storm zealot_martyrdom".split()
C={
# tier 0
'basic_strike':'a blade or fist lunges and a plain white crescent bites the foe (the everyday cut, no ornament)',
'basic_guard':'a faint disc of grey light snaps up at the hero\'s arm and flashes where the blow lands',
'basic_mend':'a few pale green motes knit over the wound',
'basic_focus':'a thin ring of blue mana is drawn in from the floor into the chest',
'mage_channel':'ley-lines of pale blue light rise from the flagstones into the mage\'s hands',
'cleric_prayer':'a single candle-flame of the Lantern Dominion lights above the cleric\'s clasped hands',
'bind_wounds':'a strip of cloth winds itself around the arm, a drop of red turning to a knot',
'brace':'both boots dig in, a ring of dust bursts and a plate of grey light stands in front',
'improvised_strike':'a thrown chair, bottle or stone shatters on the foe',
'heavy_attack':'the hero rears back and a big overhead stroke leaves a long grey afterimage',
# tier 1 uncommon
'bulwark_stance':'a short wall of stone knuckles rises out of the floor in front of the hero',
'celestial_ward':'a ring of pale fire turns round the hero, burning whatever it touches',
'dwarf_stoneskin':'a cut mark on the dwarf\'s skin glows first and grey stone plates grow out from it',
'elf_moonlight_step':'the painted sigil on the elf\'s skin flares and the after-image streaks past in that sigil\'s colour',
'focus_mind':'concentric thin rings tighten on the foe\'s weak point',
'human_diplomacy':'a white flag-cloth snaps open over the hero, and the foe\'s own blow stalls mid-air',
'human_resolve':'an amber outline of the hero re-forms around them, un-hurt',
'infernal_pact':'a red sigil burns itself into the hero\'s palm and flames lick up the arm',
'iron_will':'chains of white light snap around the hero\'s chest and hold',
'lucky_strike':'a die rolls into the frame, lands on six and the blow follows',
'mending_touch':'two hands of warm light close over the wound',
'power_strike':'the blade glows white-hot and cleaves a heavy crescent',
'quick_heal':'a quick green sparkle runs up the hero\'s arm',
'rallying_shout':'a ring of sound-lines flares from the hero\'s mouth, banners of grey cloth stand up',
'second_wind':'a deep breath: wind lines swirl in and out of the hero\'s chest',
'steady_aim':'a thin crosshair of light settles on the foe',
'stone_resolve':'roots of stone push through the floor around the hero\'s feet',
'cleric_holy_light':'a column of cleansing light falls on the hero from a crack in the ceiling',
'cleric_lantern_ward':'the Dominion\'s lantern swings out of nowhere and throws a gold shield of light',
'cleric_purify':'clear water pours over the cleric and washes the grey from the air',
'cleric_tidal_wash':'a small Tide-Kin wave curls over the party and washes the poison away',
'mage_arcane_missile':'three small violet missiles curve out of the mage\'s fingers and hit',
'mage_glacial_ward':'a crystal of ice grows round the hero and frosts the foe that strikes it',
'mage_mana_shield':'a faceted blue shell flickers into place around the hero',
'mage_static_charge':'blue sparks crawl over the mage\'s hands and jump to the foe',
'ranger_aimed_shot':'time slows; an arrow trails a straight silver line to its mark',
'ranger_beast_bond':'the silhouette of a wolf or hawk glows over the ranger\'s shoulder',
'ranger_camouflage':'the ranger blurs into leaves and shadow, then a hard strike steps out',
'ranger_hawk_mark':'a golden hawk dives and brands the foe with a bright mark',
'rogue_dust_devil':'a whirl of grit spins up round the foe\'s head',
'rogue_quick_pockets':'a coin purse flips in the hero\'s fingers and a small item sparkles out',
'rogue_smoke_bomb':'a black cloud puffs up and the hero\'s outline vanishes inside it',
'warrior_bastion_slam':'the hero slams a shoulder: a ripple of stone dust and a crater ring',
'warrior_iron_stance':'a column of grey iron plates drops around the hero',
'warrior_shield_bash':'a big round shield flashes forward, a white shock ring on the foe\'s guard',
'warrior_thornwall':'a wall of stone and thorn-vines grows up, thorns flick out at the attacker',
# tier 2 rare
'adrenaline_surge':'a red-white bolt arcs down the hero\'s spine and out through the weapon',
'battle_trance':'the hero\'s edges blur into a slow drumming rhythm, ghost afterimages sway behind',
'cauterize_wound':'a bar of white-orange fire seals the wound in a hiss of steam',
'dwarf_forgeheart':'the dwarf\'s chest cracks open with forge-light, sparks spray out',
'dwarf_hammer_blow':'a ghost of a Compact forge-hammer, huge, drops once on the foe, anvil ring shaking the floor',
'elf_arcane_focus':'currents of wind spiral into the blade and sharpen it',
'elf_keen_eye':'a bright thin line shows the one gap in the foe\'s guard, the strike goes down it',
'guard_break':'the foe\'s shield-aura cracks like glass and falls in pieces',
'human_quick_study':'a ghost page of notes flips; a sudden precise stroke',
'inner_fire':'a column of red-orange flame wells up out of the hero',
'orc_berserk_rage':'the ash-ink under the orc\'s scars glows red through the skin, then the roar-shockwave pushes the screen edge',
'orc_savage_cleave':'a wide red crescent from a huge axe-swing',
'precision_thrust':'a single white needle of light stabs through the gap',
'ruthless_edge':'a cold flat line cuts through, no flourish, the foe\'s shadow splits after',
'second_chance':'a stopped heartbeat line restarts and a gold pulse rings out',
'shadow_step':'the hero dissolves into black streaks and appears at the foe\'s back',
'voidkin_starless_gaze':'two white pinpoint eyes open in black, the foe\'s light drains toward them',
'voidkin_umbral_veil':'the Shroud pours over the voidkin like black cloth and covers them',
'warcry':'a red shout-ring rolls across the whole stage',
'zealous_conviction':'a pale sacred flame mantle wraps the hero, eyes blank white',
'cleric_candle_vigil':'a line of candles lights up one by one along the floor, the party warmed',
'cleric_dawn_lance':'a long spear of dawn-gold light thrown from the top-right, through the armour',
'cleric_sanctuary':'arches drawn in chalk or blood-ink close round the hero (the Open Hand draws what holds; never gold)',
'cleric_scorched_hymn':'ash rises in the shape of notes, then ignites',
'cleric_smite':'a hammer of white fire comes straight down on the foe',
'cleric_undertow':'a Tide-Kin wave strikes and then drags the foe backwards',
'fireball':'a big painted fireball lobbed in an arc, a blast of embers on arrival (upgrade of the lob in v2.10.263)',
'mage_chain_lightning':'a blue-white bolt jumps from foe to foe in a zigzag',
'mage_emberwife_coal':'a glowing coal from the Charbonnières\' forge, thrown by tongs, bursts in a fountain of sparks',
'mage_frost_nova':'a ring of frost explodes out of the mage, ice thorns rise on the floor',
'mage_rime_lance':'a long ice spear flies in, then spreads hoarfrost across the foe',
'mage_teleport_strike':'the mage\'s outline tears like paper and the same figure strikes from behind',
'mage_whispered_ledger':'a ledger page of ghost numbers hangs over the foe and the sum pushes it down',
'ranger_moss_dirge':'green marsh-mist crawls up from the floor, reeds sway in time (Mire Courts)',
'ranger_trap_set':'a hidden jaw-trap snaps shut on the foe\'s ankle, leaves scatter',
'ranger_wayside_ward':'a chalk circle draws itself on the floor, glows pale',
'rogue_backstab':'a thin silver dagger-line stabs from behind the foe, a blink of red',
'rogue_gale_cut':'two quick curved wind-slashes in an X',
'rogue_heron_step':'a pale heron silhouette with a lantern (the Heron\'s Wake guides) strides slowly across, the hero is suddenly everywhere',
'rogue_poison_blade':'a green drop crawls down the blade and drips with a hiss',
'rogue_tar_snare':'black Tar-Hands pitch spreads across the floor, hands of tar grab the foe',
'warrior_last_watch_stand':'a line of Grey Vigil spears with an open eye painted on each shield and a hawk-pale lamp at the end of the line',
'warrior_quarry_break':'a Quarrymen\'s chisel-and-maul strikes, a seam of light runs through the foe\'s guard',
'warrior_rally_cry':'the same war-cry ring, in gold, banners rising on both sides',
'warrior_rockfall':'rocks and gravel fall from the top of the screen onto the foe',
# tier 3 epic
'final_stand':'the hero, on one knee, rises in a pillar of white light; every scar glows and the screen edge dims',
'orc_bloodlust':'a red tide rises up from the floor and pulls into the orc\'s weapon',
'void_blast':'a black sphere unfolds into a shockwave that sweeps the whole stage, stars blink out',
'voidkin_entropy_touch':'a black hand-print spreads across the foe\'s chest and the flesh frays into ash',
'cleric_absolution':'the guilt rises off the wound as grey ash into an emptied Penitent lantern (the Ashen Penitents burnt the flame out of theirs, as a confession)',
'cleric_absolved_penance':'Sister Maren\'s silhouette kneels at the hero\'s side, her old litany written in pale script across the floor, heavy as a weight',
'cleric_hallowed_sanctuary':'a ghost chapel of arches and pews builds around the party, each prayer a point of light',
'cleric_kept_lantern':'the Dominion lantern swings into the hero\'s hand and throws a gold blaze that answers the foe',
'cleric_revive_prayer':'a rain of gold light on a bowed figure that stands up whole',
'cleric_sentinel_verdict':'an Inquisition gavel of fire comes down from above, the foe stamped with a red seal',
'cleric_unyielding_vigil':'a tower of grey candles and stone with the hero standing at its foot unmoved',
'mage_ash_ledger':'the Ashen Ledger opens in the sky; columns of numbers fall as burning ash',
'mage_ember_aegis':'a sphere of embers circles the hero, burning anything that touches',
'mage_mending_tide':'a warm wave from the left rolls through the party, tide-lines of water glass',
'mage_meteor':'a fragment of burning sky tears down from the top of the screen and craters the foe',
'mage_pyre_heart':'the mage\'s ribcage glows like a furnace and flame flares out through the ribs',
'mage_scalding_tempest':'a frost-vs-fire storm: steam clouds, ice spikes and flames fighting on the stage',
'mage_tear_sight':'a rent of black with no stars opens and the mage\'s own reflection looks back through it (shape and absence, no eye)',
'mage_thunderclap':'a white lightning flash blanks the screen, a shockwave ring on the foe',
'ranger_call_of_the_wilds':'a wolf, a hawk and a stag in glowing outline come in at the ranger\'s sides',
'ranger_deadeye_volley':'seven arrows leave in a fan, each with its own silver streak',
'ranger_followed_trail':'ghost footprints glow across the stage to the foe and an arrow follows them',
'ranger_horn_call':'a great horn blows, a sound-wave ring and a flock of birds scatter upward',
'ranger_multi_shot':'a rapid triple-shot, three tight streaks',
'ranger_pack_ambush':'wolf shapes burst from the edges, tearing at the trapped foe',
'ranger_rain_of_arrows':'arrows fall from the top of the screen in a dense slanting rain, hitting every foe',
'ranger_snared_shot':'a cord-weighted arrow wraps the legs, the second arrow strikes the mark',
'ranger_windwalker':'the ranger rides a streak of wind across the stage and appears with a re-rolled glow',
'rogue_borrowed_face':'the Inquisition\'s white porcelain mask (blank, hairline cracks) slides over the hero\'s face and the silhouette changes under it (Lysa, frost-bound chapel)',
'rogue_borrowed_time':'a pocket-watch rewinds in the air, the blow\'s wound reverses in sparks',
'rogue_deadeye_thrust':'a thin line of light from hero to foe, a single exact point flare',
'rogue_marked_deck':'playing cards fan out and one slides, face up, into the foe',
'rogue_second_skin':'a shadow skin sheaths the hero and the wound closes underneath',
'rogue_shadow_clone':'three black decoys step out of the hero, the foe\'s eyes jump between them',
'rogue_viper_kiss':'a hooded green viper strikes from the dark, two fangs',
'warrior_bastion_charge':'the hero charges, a bow-wave of stone shards; a Highhearth giant\'s foot comes down with a cut sign on its sole',
'warrior_execute':'a huge blade drops in a sunset-red guillotine arc, the foe\'s shadow splits',
'warrior_gate_oath':'a vast iron portcullis lowers at the hero\'s back and the bolts slam shut',
'warrior_matriarch_reckoning':'the brood-matriarch\'s silhouette flashes behind the hero, the blow carries her mark',
'warrior_reaping_whirl':'a whirlwind with crimson edges mowing the whole stage',
'warrior_unbroken_stance':'a ruined stone foot of a Descent relic, moss on the toes, stands still above the hero: its shadow is the strike and a bedrock slab locks round the hero\'s legs',
'warrior_whirlwind':'a bright circular blade-sweep, grey dust ring',
'warrior_writ_banner':'a great banner on a spear drops into the floor, the Dominion\'s seal on its cloth, and the cloth snaps in the wind',
# tier 4 legendary / merges
'arcane_convergence':'an elven wind-spiral and a violet missile swirl into one comet that fills the sky',
'bastion_of_stone':'a Highhearth giant\'s hand lifts a bastion of stone from the ground around the hero',
'blazing_shadow':'the hero turns into smoke, appears inside a fireball and arrives as a burning silhouette',
'unbreakable_will':'a gold heartbeat expands like a sun until the hero stands in its middle, immovable',
'venomous_ambush':'the unseen blade, a tide of green poison runs along the cut, a hiss of spore-smoke',
'wrath_of_dawn':'a column of dawn bursts over the whole stage, the foes\' shadows burned out of the floor',
'cleric_second_dawn':'the First Lantern\'s flame rises over the whole party, warm light, every chain falls away',
'cleric_winter_hush':'snow falls over every foe, sound drops out, ice crystals stop them',
'mage_stormcaller':'three huge lightning bolts walk across the stage, thunder clouds hang above',
}
SPC={
'spell_arcane_bolt':'a violet bolt, crackling, from the mage to the foe',
'spell_frost_bind':'ice chains snap up from the floor and lock the foe\'s legs',
'spell_ember_wave':'a sheet of flame sweeps over every foe from left to right',
'spell_mana_ward':'a shell of blue mana opens round the whole party',
'spell_mending_light':'a soft gold beam falls on one ally',
'spell_sanctified_ground':'the floor lights with a gold ring and soft motes float up',
'spell_smite_the_wicked':'a column of white light on one foe, pillar crack, dust rings',
'spell_purge':'clear water runs down the hero and carries away purple and green smears',
'spell_venom_hex':'a whispered green sigil settles over the foe\'s head',
'spell_hunters_mark':'a red mark on the foe\'s chest, a faint hawk cry',
'spell_war_shout':'a gold war-shout ring crosses the whole party',
'spell_rally_the_line':'the party snaps into a line, ghost shields lock together',
'spell_sundering_roar':'a shatter-line runs through every foe, their nerve cracking like pottery',
'spell_smoke_veil':'a cracked vial and a cloud that covers the party',
'spell_bleeding_cut':'a low horizontal cut leaves a thin red line which opens',
'spell_arrow_volley':'arrows rise and fall onto every foe',
'spell_snare_shot':'an arrow trailing a weighted cord, wrapping the legs',
}
heroes=[k for k in S if k not in ENEMY]
tiers={'Tier 0, the everyday skills':[k for k in heroes if k in('basic_strike','basic_guard','basic_mend','basic_focus','mage_channel','cleric_prayer','bind_wounds','brace','improvised_strike','heavy_attack')],
'Tier 1, uncommon':[k for k in heroes if S[k]['rarity']=='uncommon'],
'Tier 2, rare':[k for k in heroes if S[k]['rarity']=='rare'],
'Tier 3, epic':[k for k in heroes if S[k]['rarity']=='epic'],
'Tier 4, legendary and merges':[k for k in heroes if S[k]['rarity']=='legendary']}
miss=[k for t in tiers.values() for k in t if k not in C];extra=[k for k in C if k not in heroes]
print('missing',miss,'extra',extra,[len(v) for v in tiers.values()],len(heroes))
out=['# Painted skill effects, step 1: the inventory and the concepts (0 gens)\n',
f"User: \"redraw the skills too, more realistic, effects are key, a titan's foot from the top of the screen, a symbol drawn on the player then hitting; every attack from the basic one to the best is a skill\".\n",
f"**Hero skills in a fight: {len(heroes)} skills + {len(SP)} spells = {len(heroes)+len(SP)}** (skills.json has {len(S)}; the other {len(ENEMY)} are enemy-only boss and monster skills: archon, golem, Sovereign, Matriarch, Inquisition...; not covered unless asked). `basic_strike` (the plain attack) is skill number one.\n",
'## Tiers (by rarity, as in skills.json; spells by mana cost)\n','| Tier | Skills | Show size |\n|---|---|---|']
sizes=['small: one local effect on the hero or the foe (~64 px)','medium: effect with a travel or a sigil (~96 px)','large: fills half the stage, one clear lore motif','whole screen: full-stage showpiece, 1.5 s, the camera shakes','the biggest: whole-screen, a titan or a god in it']
for (t,l),z in zip(tiers.items(),sizes):out.append(f'| {t} | {len(l)} | {z} |')
out.append(f'| Spells (17) | cost 2: 6, cost 3: 9, cost 4: 2 | like tiers 1 to 3 by mana cost |\n')
out.append('''## The lore handles used (from the game data)
- **Clans and peoples:** the Lantern Dominion (lanterns, the Inquisition, gold light), the Grey Vigil (the Last Watch, pikes and lanterns in the dark), the Cinder Compact (forge, hammer, anvil, the Charbonnieres), the Mire Courts (reeds, marsh, the Heron's Wake, the Tar-Hands), the Salt Crows (sea and ledgers), the Ashen Penitents (ash, the Ashen Ledger), the Choir, the Pit, the giants of Highhearth (the titans), the oni, the Tide-Kin (waves), the Kindly Ones, the Open Hand (healers, absolution).
- **Void:** the Shroud, the Tear, the Sovereign (starless gaze, entropy).
- **Places:** the Ashen Tower and the Green Descent (roots, the Gardener, the Titan's Hand).
- **Show rules:** the higher the tier the bigger the show; whole-screen effects for tier 3 and 4 (a titan's foot from the top, a clan sigil drawn on the hero that then strikes, a god's hand, roots bursting from the floor); Apollo palette; no outline lines on a hit.
''')
for t,l in tiers.items():
    out.append(f'## {t} ({len(l)})\n\n| Skill | Element | Style today | Concept |\n|---|---|---|---|')
    for k in sorted(l,key=lambda k:(S[k]['restrictedProfessionID'],k)):
        v=S[k];out.append(f"| `{k}` ({v['restrictedProfessionID'] or 'any'}) | {v['element']} | {v['vfx']} | {C[k]} |")
    out.append('')
out.append('## Spells (17)\n\n| Spell | Calling | Element | Mana | Concept |\n|---|---|---|---|---|')
for k,v in SP.items():out.append(f"| `{k}` | {v['professionID']} | {v['element']} | {v['manaCost']} | {SPC[k]} |")
out.append('')
out.append('''## Four showpieces, corrected by Narrative's lore check (`docs/proposals/skill-effects-lore-check.md` on claude/narrative-effects-lore)
1. **A giant's foot** (not a Titan: in the lore a Titan is a sleeping continent that never walks): a Highhearth giant's foot stamps from the top with a cut sign on its sole (`warrior_bastion_charge`), or, for `warrior_unbroken_stance`, a **ruined stone foot** that does not move, moss on the toes, its shadow the strike. Not `mage_meteor` (that stays sky).
2. **A clan sigil drawn on the hero**, of the hero's own people (human banner, elf painted sigil, dwarf cut mark, orc ash-ink under scars; voidkin none), then the strike (`cleric_sentinel_verdict`, `cleric_kept_lantern`: Dominion gold and white).
3. **The Choir's hand, or the Open Hand's hand drawn in old blood-ink on the air** (never gold: gold is the Dominion's): `cleric_absolution`, `cleric_second_dawn`. No gods in the game.
4. **Roots from the floor**, the Gardener's roots (never a Titan): `ranger_call_of_the_wilds`.

## Lore rules for the other effects (Narrative)
1. Clan colours: Dominion gold and white; Vigil grey, open eyes and spears; Compact cinder-orange and iron; Mire green-brown, reeds, the heron; Crows salt-white and black pitch; Penitents ash-grey and dead lanterns; Open Hand blood-ink on air, never gold.
2. Peoples carry their power on a support: human banner, elf painted sigil, dwarf cut mark, orc ash-ink under scars, voidkin none.
3. No gods, no living Titans: use the Choir, the First Lantern, the Pit, giants, ruins.
4. The Void and the Tear stay unexplained: shapes, light, absence, never a face, an eye that speaks or a throne.

Nothing here is generated or handed to UX. Next: the test of 3 effects (basic, mid, top), see the cost note in the Manager message.
''')
open('docs/art/skill-effects-plan.md','w').write('\n'.join(out))
