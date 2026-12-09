# Foe-only skills (23) mapped to the existing painted effects (0 gens)

Same strips as the hero effects (`strips/`, `skill_map.json` for the hero side); a tint per element as in `BRIEF.md`; played on the hero (target `hero`) when the foe hits. Boss showpieces to paint later are marked.

| Foe skill | Effect | Element | Note |
|---|---|---|---|
| `archon_eclipse` | void | Void | tint Void; a boss showpiece candidate: the eclipse (a black disc over a pale ring) |
| `disorienting_pulse` | void | Void |  |
| `edict_of_silence` | radiance | Light | tint Light; Inquisition: gold and white rays, then a hush |
| `frigid_grip` | frost | Ice |  |
| `glass_reflection` | shadow | Void | tint Void; mirror flash (a white streak) |
| `golem_meltdown` | fireball_burst | Fire | slag: Fire tint, the burst only |
| `heavy_windup` | heavy_slash | None | played slowly (frames 0-3 held) as a telegraph |
| `hex_of_ill_luck` | void | Void | a die-shaped sigil if time allows |
| `manifestation_many_faces` | shadow | Void | tint Void; several shadow streaks (play the strip 3 times offset) |
| `matriarch_brood_call` | poison | Earth | tint Earth; swarm (play twice, offset); the Rat Matriarch; boss showpiece candidate: rats from the edges |
| `molten_backlash` | fireball_burst | Fire | Fire tint |
| `pack_howl` | shout | None | a beast howl: the shout rings in brown |
| `plague_bite` | claw | None | tint Earth-green |
| `radiant_judgment` | radiance | Light | the Inquisition: gold; boss showpiece candidate: a sigil then a beam (use sigil_strike) |
| `rallying_cry` | shout | None |  |
| `rotting_mark` | drain | Void | tint Void; a mark on a die |
| `shroud_reflection` | void | Void | the Shroud; Void tint |
| `sovereign_unmaking` | quake | Void | boss showpiece candidate: the Sovereign unmaking: a rent of black (use void on the whole stage) |
| `stalker_ambush` | shadow | Wind | tint Wind; then a claw |
| `void_drain` | drain | Void | Void tint |
| `void_gathering` | void | Void | a telegraph: the void strip held on frames 0-3 |
| `warden_bone_storm` | quake | Earth | tint Earth; bones: the impact strip in bone-white; boss showpiece candidate: a storm of bone |
| `zealot_martyrdom` | fireball_burst | Fire | a martyr: Fire tint, with radiance behind |

Boss showpiece candidates (3 to 5 to paint, cap 10 gens): archon_eclipse, matriarch_brood_call (the Rat Matriarch), radiant_judgment (the Inquisition), sovereign_unmaking (the Sovereign), warden_bone_storm.

## Painted (9 gens)
`fx_eclipse.png` (archon_eclipse: a black disc, a gold corona flaring), `fx_brood.png` (matriarch_brood_call: a swarm of rats, 9 frames of 96x96, the rush-in motion by code over the painted still), `fx_bonestorm.png` (warden_bone_storm: a whirl of bones, the spin by code). The Sovereign's unmaking keeps `void` and the Inquisition's judgment `sigil_strike`.
