# Painted skill effects, step 1: the inventory and the concepts (0 gens)

User: "redraw the skills too, more realistic, effects are key, a titan's foot from the top of the screen, a symbol drawn on the player then hitting; every attack from the basic one to the best is a skill".

**Hero skills in a fight: 143 skills + 17 spells = 160** (skills.json has 166; the other 23 are enemy-only boss and monster skills: archon, golem, Sovereign, Matriarch, Inquisition...; not covered unless asked). `basic_strike` (the plain attack) is skill number one.

## Tiers (by rarity, as in skills.json; spells by mana cost)

| Tier | Skills | Show size |
|---|---|---|
| Tier 0, the everyday skills | 10 | small: one local effect on the hero or the foe (~64 px) |
| Tier 1, uncommon | 36 | medium: effect with a travel or a sigil (~96 px) |
| Tier 2, rare | 45 | large: fills half the stage, one clear lore motif |
| Tier 3, epic | 43 | whole screen: full-stage showpiece, 1.5 s, the camera shakes |
| Tier 4, legendary and merges | 9 | the biggest: whole-screen, a titan or a god in it |
| Spells (17) | cost 2: 6, cost 3: 9, cost 4: 2 | like tiers 1 to 3 by mana cost |

## The lore handles used (from the game data)
- **Clans and peoples:** the Lantern Dominion (lanterns, the Inquisition, gold light), the Grey Vigil (the Last Watch, pikes and lanterns in the dark), the Cinder Compact (forge, hammer, anvil, the Charbonnieres), the Mire Courts (reeds, marsh, the Heron's Wake, the Tar-Hands), the Salt Crows (sea and ledgers), the Ashen Penitents (ash, the Ashen Ledger), the Choir, the Pit, the giants of Highhearth (the titans), the oni, the Tide-Kin (waves), the Kindly Ones, the Open Hand (healers, absolution).
- **Void:** the Shroud, the Tear, the Sovereign (starless gaze, entropy).
- **Places:** the Ashen Tower and the Green Descent (roots, the Gardener, the Titan's Hand).
- **Show rules:** the higher the tier the bigger the show; whole-screen effects for tier 3 and 4 (a titan's foot from the top, a clan sigil drawn on the hero that then strikes, a god's hand, roots bursting from the floor); Apollo palette; no outline lines on a hit.

## Tier 0, the everyday skills (10)

| Skill | Element | Style today | Concept |
|---|---|---|---|
| `bind_wounds` (any) | None | heal | a strip of cloth winds itself around the arm, a drop of red turning to a knot |
| `brace` (any) | None | shield | both boots dig in, a ring of dust bursts and a plate of grey light stands in front |
| `heavy_attack` (any) | None | heavy_slash | the hero rears back and a big overhead stroke leaves a long grey afterimage |
| `improvised_strike` (any) | None | impact | a thrown chair, bottle or stone shatters on the foe |
| `basic_focus` (basic) | None | mana | a thin ring of blue mana is drawn in from the floor into the chest |
| `basic_guard` (basic) | None | shield | a faint disc of grey light snaps up at the hero's arm and flashes where the blow lands |
| `basic_mend` (basic) | None | heal | a few pale green motes knit over the wound |
| `basic_strike` (basic) | None | slash | a blade or fist lunges and a plain white crescent bites the foe (the everyday cut, no ornament) |
| `cleric_prayer` (cleric) | Light | mana | a single candle-flame of the Lantern Dominion lights above the cleric's clasped hands |
| `mage_channel` (mage) | None | mana | ley-lines of pale blue light rise from the flagstones into the mage's hands |

## Tier 1, uncommon (36)

| Skill | Element | Style today | Concept |
|---|---|---|---|
| `bulwark_stance` (any) | Earth | stone_shield | a short wall of stone knuckles rises out of the floor in front of the hero |
| `celestial_ward` (any) | Light | shield | a ring of pale fire turns round the hero, burning whatever it touches |
| `dwarf_stoneskin` (any) | Earth | stone_shield | a cut mark on the dwarf's skin glows first and grey stone plates grow out from it |
| `elf_moonlight_step` (any) | Water | shadow | the painted sigil on the elf's skin flares and the after-image streaks past in that sigil's colour |
| `focus_mind` (any) | None | pierce | concentric thin rings tighten on the foe's weak point |
| `human_diplomacy` (any) | None | shout | a white flag-cloth snaps open over the hero, and the foe's own blow stalls mid-air |
| `human_resolve` (any) | None | heal | an amber outline of the hero re-forms around them, un-hurt |
| `infernal_pact` (any) | Fire | flame | a red sigil burns itself into the hero's palm and flames lick up the arm |
| `iron_will` (any) | None | shield | chains of white light snap around the hero's chest and hold |
| `lucky_strike` (any) | None | slash | a die rolls into the frame, lands on six and the blow follows |
| `mending_touch` (any) | Water | heal | two hands of warm light close over the wound |
| `power_strike` (any) | None | heavy_slash | the blade glows white-hot and cleaves a heavy crescent |
| `quick_heal` (any) | Water | heal | a quick green sparkle runs up the hero's arm |
| `rallying_shout` (any) | None | shout | a ring of sound-lines flares from the hero's mouth, banners of grey cloth stand up |
| `second_wind` (any) | None | heal | a deep breath: wind lines swirl in and out of the hero's chest |
| `steady_aim` (any) | Wind | arrow | a thin crosshair of light settles on the foe |
| `stone_resolve` (any) | Earth | stone_shield | roots of stone push through the floor around the hero's feet |
| `cleric_holy_light` (cleric) | Water | radiance | a column of cleansing light falls on the hero from a crack in the ceiling |
| `cleric_lantern_ward` (cleric) | Light | radiance | the Dominion's lantern swings out of nowhere and throws a gold shield of light |
| `cleric_purify` (cleric) | Water | splash | clear water pours over the cleric and washes the grey from the air |
| `cleric_tidal_wash` (cleric) | Water | splash | a small Tide-Kin wave curls over the party and washes the poison away |
| `mage_arcane_missile` (mage) | Electricity | bolt | three small violet missiles curve out of the mage's fingers and hit |
| `mage_glacial_ward` (mage) | Ice | shield | a crystal of ice grows round the hero and frosts the foe that strikes it |
| `mage_mana_shield` (mage) | None | shield | a faceted blue shell flickers into place around the hero |
| `mage_static_charge` (mage) | Electricity | bolt | blue sparks crawl over the mage's hands and jump to the foe |
| `ranger_aimed_shot` (ranger) | Wind | arrow | time slows; an arrow trails a straight silver line to its mark |
| `ranger_beast_bond` (ranger) | Earth | heal | the silhouette of a wolf or hawk glows over the ranger's shoulder |
| `ranger_camouflage` (ranger) | Earth | pierce | the ranger blurs into leaves and shadow, then a hard strike steps out |
| `ranger_hawk_mark` (ranger) | Wind | arrow | a golden hawk dives and brands the foe with a bright mark |
| `rogue_dust_devil` (rogue) | Wind | smoke | a whirl of grit spins up round the foe's head |
| `rogue_quick_pockets` (rogue) | None | heal | a coin purse flips in the hero's fingers and a small item sparkles out |
| `rogue_smoke_bomb` (rogue) | Wind | smoke | a black cloud puffs up and the hero's outline vanishes inside it |
| `warrior_bastion_slam` (warrior) | Earth | impact | the hero slams a shoulder: a ripple of stone dust and a crater ring |
| `warrior_iron_stance` (warrior) | Earth | stone_shield | a column of grey iron plates drops around the hero |
| `warrior_shield_bash` (warrior) | None | impact | a big round shield flashes forward, a white shock ring on the foe's guard |
| `warrior_thornwall` (warrior) | Earth | stone_shield | a wall of stone and thorn-vines grows up, thorns flick out at the attacker |

## Tier 2, rare (45)

| Skill | Element | Style today | Concept |
|---|---|---|---|
| `adrenaline_surge` (any) | Electricity | lightning | a red-white bolt arcs down the hero's spine and out through the weapon |
| `battle_trance` (any) | None | whirl | the hero's edges blur into a slow drumming rhythm, ghost afterimages sway behind |
| `cauterize_wound` (any) | Fire | flame | a bar of white-orange fire seals the wound in a hiss of steam |
| `dwarf_forgeheart` (any) | Fire | flame | the dwarf's chest cracks open with forge-light, sparks spray out |
| `dwarf_hammer_blow` (any) | Earth | quake | a ghost of a Compact forge-hammer, huge, drops once on the foe, anvil ring shaking the floor |
| `elf_arcane_focus` (any) | Wind | wind | currents of wind spiral into the blade and sharpen it |
| `elf_keen_eye` (any) | Wind | arrow | a bright thin line shows the one gap in the foe's guard, the strike goes down it |
| `guard_break` (any) | None | impact | the foe's shield-aura cracks like glass and falls in pieces |
| `human_quick_study` (any) | None | pierce | a ghost page of notes flips; a sudden precise stroke |
| `inner_fire` (any) | Fire | flame | a column of red-orange flame wells up out of the hero |
| `orc_berserk_rage` (any) | Fire | heavy_slash | the ash-ink under the orc's scars glows red through the skin, then the roar-shockwave pushes the screen edge |
| `orc_savage_cleave` (any) | None | heavy_slash | a wide red crescent from a huge axe-swing |
| `precision_thrust` (any) | None | pierce | a single white needle of light stabs through the gap |
| `ruthless_edge` (any) | None | slash | a cold flat line cuts through, no flourish, the foe's shadow splits after |
| `second_chance` (any) | None | heal | a stopped heartbeat line restarts and a gold pulse rings out |
| `shadow_step` (any) | Wind | shadow | the hero dissolves into black streaks and appears at the foe's back |
| `voidkin_starless_gaze` (any) | Void | void_rift | two white pinpoint eyes open in black, the foe's light drains toward them |
| `voidkin_umbral_veil` (any) | Void | shield | the Shroud pours over the voidkin like black cloth and covers them |
| `warcry` (any) | Fire | shout | a red shout-ring rolls across the whole stage |
| `zealous_conviction` (any) | None | holy_fire | a pale sacred flame mantle wraps the hero, eyes blank white |
| `cleric_candle_vigil` (cleric) | Light | radiance | a line of candles lights up one by one along the floor, the party warmed |
| `cleric_dawn_lance` (cleric) | Light | pierce | a long spear of dawn-gold light thrown from the top-right, through the armour |
| `cleric_sanctuary` (cleric) | None | radiance | arches drawn in chalk or blood-ink close round the hero (the Open Hand draws what holds; never gold) |
| `cleric_scorched_hymn` (cleric) | Fire | holy_fire | ash rises in the shape of notes, then ignites |
| `cleric_smite` (cleric) | Fire | holy_fire | a hammer of white fire comes straight down on the foe |
| `cleric_undertow` (cleric) | Water | splash | a Tide-Kin wave strikes and then drags the foe backwards |
| `fireball` (mage) | Fire | fireball | a big painted fireball lobbed in an arc, a blast of embers on arrival (upgrade of the lob in v2.10.263) |
| `mage_chain_lightning` (mage) | Electricity | lightning | a blue-white bolt jumps from foe to foe in a zigzag |
| `mage_emberwife_coal` (mage) | Fire | fireball | a glowing coal from the Charbonnières' forge, thrown by tongs, bursts in a fountain of sparks |
| `mage_frost_nova` (mage) | Water | frost | a ring of frost explodes out of the mage, ice thorns rise on the floor |
| `mage_rime_lance` (mage) | Ice | frost | a long ice spear flies in, then spreads hoarfrost across the foe |
| `mage_teleport_strike` (mage) | Void | shadow | the mage's outline tears like paper and the same figure strikes from behind |
| `mage_whispered_ledger` (mage) | Void | void_rift | a ledger page of ghost numbers hangs over the foe and the sum pushes it down |
| `ranger_moss_dirge` (ranger) | Earth | poison | green marsh-mist crawls up from the floor, reeds sway in time (Mire Courts) |
| `ranger_trap_set` (ranger) | Earth | claw | a hidden jaw-trap snaps shut on the foe's ankle, leaves scatter |
| `ranger_wayside_ward` (ranger) | Light | radiance | a chalk circle draws itself on the floor, glows pale |
| `rogue_backstab` (rogue) | None | pierce | a thin silver dagger-line stabs from behind the foe, a blink of red |
| `rogue_gale_cut` (rogue) | Wind | slash | two quick curved wind-slashes in an X |
| `rogue_heron_step` (rogue) | Wind | wind | a pale heron silhouette with a lantern (the Heron's Wake guides) strides slowly across, the hero is suddenly everywhere |
| `rogue_poison_blade` (rogue) | Earth | poison | a green drop crawls down the blade and drips with a hiss |
| `rogue_tar_snare` (rogue) | Earth | splash | black Tar-Hands pitch spreads across the floor, hands of tar grab the foe |
| `warrior_last_watch_stand` (warrior) | Earth | stone_shield | a line of Grey Vigil spears with an open eye painted on each shield and a hawk-pale lamp at the end of the line |
| `warrior_quarry_break` (warrior) | Earth | impact | a Quarrymen's chisel-and-maul strikes, a seam of light runs through the foe's guard |
| `warrior_rally_cry` (warrior) | None | shout | the same war-cry ring, in gold, banners rising on both sides |
| `warrior_rockfall` (warrior) | Earth | quake | rocks and gravel fall from the top of the screen onto the foe |

## Tier 3, epic (43)

| Skill | Element | Style today | Concept |
|---|---|---|---|
| `final_stand` (any) | None | heavy_slash | the hero, on one knee, rises in a pillar of white light; every scar glows and the screen edge dims |
| `orc_bloodlust` (any) | Fire | drain | a red tide rises up from the floor and pulls into the orc's weapon |
| `void_blast` (any) | Void | void_rift | a black sphere unfolds into a shockwave that sweeps the whole stage, stars blink out |
| `voidkin_entropy_touch` (any) | Void | drain | a black hand-print spreads across the foe's chest and the flesh frays into ash |
| `cleric_absolution` (cleric) | Light | radiance | the guilt rises off the wound as grey ash into an emptied Penitent lantern (the Ashen Penitents burnt the flame out of theirs, as a confession) |
| `cleric_absolved_penance` (cleric) | Light | radiance | Sister Maren's silhouette kneels at the hero's side, her old litany written in pale script across the floor, heavy as a weight |
| `cleric_hallowed_sanctuary` (cleric) | None | radiance | a ghost chapel of arches and pews builds around the party, each prayer a point of light |
| `cleric_kept_lantern` (cleric) | Fire | holy_fire | the Dominion lantern swings into the hero's hand and throws a gold blaze that answers the foe |
| `cleric_revive_prayer` (cleric) | None | heal | a rain of gold light on a bowed figure that stands up whole |
| `cleric_sentinel_verdict` (cleric) | Fire | holy_fire | an Inquisition gavel of fire comes down from above, the foe stamped with a red seal |
| `cleric_unyielding_vigil` (cleric) | Earth | stone_shield | a tower of grey candles and stone with the hero standing at its foot unmoved |
| `mage_ash_ledger` (mage) | Fire | flame | the Ashen Ledger opens in the sky; columns of numbers fall as burning ash |
| `mage_ember_aegis` (mage) | Fire | flame | a sphere of embers circles the hero, burning anything that touches |
| `mage_mending_tide` (mage) | Water | splash | a warm wave from the left rolls through the party, tide-lines of water glass |
| `mage_meteor` (mage) | Fire | meteor | a fragment of burning sky tears down from the top of the screen and craters the foe |
| `mage_pyre_heart` (mage) | Fire | flame | the mage's ribcage glows like a furnace and flame flares out through the ribs |
| `mage_scalding_tempest` (mage) | Water | splash | a frost-vs-fire storm: steam clouds, ice spikes and flames fighting on the stage |
| `mage_tear_sight` (mage) | Void | void_rift | a rent of black with no stars opens and the mage's own reflection looks back through it (shape and absence, no eye) |
| `mage_thunderclap` (mage) | Electricity | lightning | a white lightning flash blanks the screen, a shockwave ring on the foe |
| `ranger_call_of_the_wilds` (ranger) | Earth | shout | a wolf, a hawk and a stag in glowing outline come in at the ranger's sides |
| `ranger_deadeye_volley` (ranger) | Wind | volley | seven arrows leave in a fan, each with its own silver streak |
| `ranger_followed_trail` (ranger) | Wind | arrow | ghost footprints glow across the stage to the foe and an arrow follows them |
| `ranger_horn_call` (ranger) | Earth | shout | a great horn blows, a sound-wave ring and a flock of birds scatter upward |
| `ranger_multi_shot` (ranger) | Wind | volley | a rapid triple-shot, three tight streaks |
| `ranger_pack_ambush` (ranger) | Earth | claw | wolf shapes burst from the edges, tearing at the trapped foe |
| `ranger_rain_of_arrows` (ranger) | Wind | volley | arrows fall from the top of the screen in a dense slanting rain, hitting every foe |
| `ranger_snared_shot` (ranger) | Wind | arrow | a cord-weighted arrow wraps the legs, the second arrow strikes the mark |
| `ranger_windwalker` (ranger) | Wind | wind | the ranger rides a streak of wind across the stage and appears with a re-rolled glow |
| `rogue_borrowed_face` (rogue) | Wind | smoke | the Inquisition's white porcelain mask (blank, hairline cracks) slides over the hero's face and the silhouette changes under it (Lysa, frost-bound chapel) |
| `rogue_borrowed_time` (rogue) | Wind | shadow | a pocket-watch rewinds in the air, the blow's wound reverses in sparks |
| `rogue_deadeye_thrust` (rogue) | None | pierce | a thin line of light from hero to foe, a single exact point flare |
| `rogue_marked_deck` (rogue) | None | pierce | playing cards fan out and one slides, face up, into the foe |
| `rogue_second_skin` (rogue) | Water | heal | a shadow skin sheaths the hero and the wound closes underneath |
| `rogue_shadow_clone` (rogue) | Wind | shadow | three black decoys step out of the hero, the foe's eyes jump between them |
| `rogue_viper_kiss` (rogue) | Earth | poison | a hooded green viper strikes from the dark, two fangs |
| `warrior_bastion_charge` (warrior) | Earth | impact | the hero charges, a bow-wave of stone shards; a Highhearth giant's foot comes down with a cut sign on its sole |
| `warrior_execute` (warrior) | None | heavy_slash | a huge blade drops in a sunset-red guillotine arc, the foe's shadow splits |
| `warrior_gate_oath` (warrior) | Earth | stone_shield | a vast iron portcullis lowers at the hero's back and the bolts slam shut |
| `warrior_matriarch_reckoning` (warrior) | None | heavy_slash | the brood-matriarch's silhouette flashes behind the hero, the blow carries her mark |
| `warrior_reaping_whirl` (warrior) | None | whirl | a whirlwind with crimson edges mowing the whole stage |
| `warrior_unbroken_stance` (warrior) | Earth | stone_shield | a ruined stone foot of a Descent relic, moss on the toes, stands still above the hero: its shadow is the strike and a bedrock slab locks round the hero's legs |
| `warrior_whirlwind` (warrior) | None | whirl | a bright circular blade-sweep, grey dust ring |
| `warrior_writ_banner` (warrior) | Fire | shout | a great banner on a spear drops into the floor, the Dominion's seal on its cloth, and the cloth snaps in the wind |

## Tier 4, legendary and merges (9)

| Skill | Element | Style today | Concept |
|---|---|---|---|
| `arcane_convergence` (any) | Electricity | lightning | an elven wind-spiral and a violet missile swirl into one comet that fills the sky |
| `bastion_of_stone` (any) | Earth | stone_shield | a Highhearth giant's hand lifts a bastion of stone from the ground around the hero |
| `blazing_shadow` (any) | Fire | fireball | the hero turns into smoke, appears inside a fireball and arrives as a burning silhouette |
| `unbreakable_will` (any) | None | shield | a gold heartbeat expands like a sun until the hero stands in its middle, immovable |
| `venomous_ambush` (any) | Earth | poison | the unseen blade, a tide of green poison runs along the cut, a hiss of spore-smoke |
| `wrath_of_dawn` (any) | Fire | radiance | a column of dawn bursts over the whole stage, the foes' shadows burned out of the floor |
| `cleric_second_dawn` (cleric) | Light | radiance | the First Lantern's flame rises over the whole party, warm light, every chain falls away |
| `cleric_winter_hush` (cleric) | Ice | frost | snow falls over every foe, sound drops out, ice crystals stop them |
| `mage_stormcaller` (mage) | Electricity | lightning | three huge lightning bolts walk across the stage, thunder clouds hang above |

## Spells (17)

| Spell | Calling | Element | Mana | Concept |
|---|---|---|---|---|
| `spell_arcane_bolt` | mage | Electricity | 2 | a violet bolt, crackling, from the mage to the foe |
| `spell_frost_bind` | mage | Ice | 3 | ice chains snap up from the floor and lock the foe's legs |
| `spell_ember_wave` | mage | Fire | 4 | a sheet of flame sweeps over every foe from left to right |
| `spell_mana_ward` | mage | None | 2 | a shell of blue mana opens round the whole party |
| `spell_mending_light` | cleric | Light | 2 | a soft gold beam falls on one ally |
| `spell_sanctified_ground` | cleric | Light | 3 | the floor lights with a gold ring and soft motes float up |
| `spell_smite_the_wicked` | cleric | Light | 3 | a column of white light on one foe, pillar crack, dust rings |
| `spell_purge` | cleric | Water | 2 | clear water runs down the hero and carries away purple and green smears |
| `spell_venom_hex` | rogue | Void | 3 | a whispered green sigil settles over the foe's head |
| `spell_hunters_mark` | ranger | Wind | 2 | a red mark on the foe's chest, a faint hawk cry |
| `spell_war_shout` | warrior | None | 3 | a gold war-shout ring crosses the whole party |
| `spell_rally_the_line` | warrior | None | 3 | the party snaps into a line, ghost shields lock together |
| `spell_sundering_roar` | warrior | None | 3 | a shatter-line runs through every foe, their nerve cracking like pottery |
| `spell_smoke_veil` | rogue | Wind | 2 | a cracked vial and a cloud that covers the party |
| `spell_bleeding_cut` | rogue | None | 3 | a low horizontal cut leaves a thin red line which opens |
| `spell_arrow_volley` | ranger | Wind | 4 | arrows rise and fall onto every foe |
| `spell_snare_shot` | ranger | Earth | 3 | an arrow trailing a weighted cord, wrapping the legs |

## Four showpieces, corrected by Narrative's lore check (`docs/proposals/skill-effects-lore-check.md` on claude/narrative-effects-lore)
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
