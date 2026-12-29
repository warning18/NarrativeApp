# Tower and Descent foes that can get a PixelLab breathing idle (29 Dec, 0 gens, nothing spent)
`animate_character` template `breathing-idle` (4 frames) costs **3 generations per direction** as quoted on 29 Dec (the older hero batch cost 1 each; the tool states the price before it runs and the price may depend on the character). One direction per foe (west for the Tower, south for the Descent figures drawn from the front).
Reachable foes in the Tower and the Descent (from `art/handoff/simple-fights/figures.json`): 50. With a PixelLab character: **32** = 96 generations. Without one: 18 (a `create_character` costs 10 each before they could be animated, or they stay animated in code).
Matched by name against the 257 characters of the account (`list_characters`); a few matches are fuzzy (harbor_rat to "Big rat monster", void_hound to "void_hound_ref", the Descent ones to their short names) and must be checked with `get_character` before a call.

## ordinary floor pool: 9 with a character (27 gens), 7 without
With: bone_sexton, catacomb_ghoul, cultist_acolyte, drowned_pilgrim, harbor_rat, hollow_reflection, unmade_knight, void_hound, void_wisp
Without: angel_sentinel, demon_imp, inquisition_auxiliary, inquisition_soldier, inquisition_warden, slum_thug, street_bandit

## warden pool: 12 with a character (36 gens), 5 without
With: glass_shepherd, hollow_court_inquisitor, hollow_court_zealot, horn_taker, inquisition_penitent, knell_keeper, kroll_the_branded, purifier_vell, smuggler_captain, strand_colossus, void_manifestation, white_admiral
Without: brine_jack, dock_overseer, plague_hound, rat_matriarch, tear_spawn

## boss: 3 with a character (9 gens), 0 without
With: claimant_morrow, inquisition_legate, void_sovereign
Without: 

## Descent: 8 with a character (24 gens), 6 without
With: descent_bone_keeper, descent_crow_expedition, descent_lantern_husk, descent_moss_warden, descent_relic_hunters, descent_stone_sentinel, descent_strangler_fig, descent_thorn_liana
Without: descent_caiman, descent_gardener, descent_howler_pack, descent_jaguar, descent_leafcutters, descent_waking_finger
