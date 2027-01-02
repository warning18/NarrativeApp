import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/player_session_provider.dart' show playerSessionProvider;
import '../data/tower/tower_tables.dart'
    show towerSeeThroughDark, towerSeeThroughFog;
import 'app_locale.dart';

/// A small hand-maintained UI string table. Covers navigation chrome, the
/// story reader, and a handful of the most common action labels — not an
/// exhaustive translation of every screen (see the language toggle's
/// tooltip in Settings for the current coverage note).
const Map<String, Map<AppLanguage, String>> _strings = {
  'nav_story': {AppLanguage.en: 'Story', AppLanguage.fr: 'Histoire'},
  'nav_play': {AppLanguage.en: 'Play', AppLanguage.fr: 'Jouer'},
  'nav_character': {AppLanguage.en: 'Character', AppLanguage.fr: 'Personnage'},
  'nav_camp': {AppLanguage.en: 'Camp', AppLanguage.fr: 'Campement'},
  'nav_other': {AppLanguage.en: 'Other', AppLanguage.fr: 'Autres'},
  'nav_ship': {AppLanguage.en: 'Ship', AppLanguage.fr: 'Navire'},
  'nav_journey': {AppLanguage.en: 'Journey', AppLanguage.fr: 'Parcours'},
  'journey_pick_hint': {
    AppLanguage.en:
        'Tap a step on the map to see where it leads; tap it again or press Go to take it.',
    AppLanguage.fr:
        'Touchez une étape de la carte pour voir où elle mène\u00a0; touchez-la encore ou appuyez sur Partir pour la prendre.',
  },
  'journey_go': {AppLanguage.en: 'Go', AppLanguage.fr: 'Partir'},
  'journey_move_lost': {
    AppLanguage.en: 'The fight is lost: you are taken to {place}.',
    AppLanguage.fr: 'Le combat est perdu\u00a0: on vous mène à {place}.',
  },
  'journey_move_failed': {
    AppLanguage.en: 'It goes wrong, and you end up at {place}.',
    AppLanguage.fr: 'Tout tourne mal, et vous voilà à {place}.',
  },
  'journey_move_carried': {
    AppLanguage.en: 'You make your way to {place}.',
    AppLanguage.fr: 'Vous gagnez {place}.',
  },
  'journey_pass_stop': {
    AppLanguage.en: 'You pass {stop}.',
    AppLanguage.fr: 'Vous passez {stop}.',
  },
  'journey_walk_to': {
    AppLanguage.en: 'You walk to {place}…',
    AppLanguage.fr: 'Vous marchez vers {place}…',
  },
  'journey_step_in': {
    AppLanguage.en: 'You step inside {place}…',
    AppLanguage.fr: 'Vous entrez dans {place}…',
  },
  'journey_step_out': {
    AppLanguage.en: 'You step back out into the streets…',
    AppLanguage.fr: 'Vous ressortez dans les rues…',
  },
  'journey_you_are_here': {
    AppLanguage.en: 'You are here',
    AppLanguage.fr: 'Vous êtes ici',
  },
  'journey_still_in': {
    AppLanguage.en: 'Still at {place}',
    AppLanguage.fr: 'Toujours ici\u00a0: {place}',
  },
  'journey_leads_to': {
    AppLanguage.en: 'To {place}',
    AppLanguage.fr: 'Vers {place}',
  },
  'choice_group_fight': {AppLanguage.en: 'Fight', AppLanguage.fr: 'Combat'},
  'choice_group_talkDecide': {
    AppLanguage.en: 'Talk & decide',
    AppLanguage.fr: 'Parler & décider',
  },
  'choice_group_checksPay': {
    AppLanguage.en: 'Checks & pay',
    AppLanguage.fr: 'Épreuves & paiements',
  },
  'choice_ways_chip': {AppLanguage.en: 'Ways', AppLanguage.fr: 'Voies'},
  'choice_hub_hint': {
    AppLanguage.en: 'Tap a chip to open its list.',
    AppLanguage.fr: 'Touchez une pastille pour ouvrir sa liste.',
  },
  'journey_choices_here': {
    AppLanguage.en: 'Choices · {n}',
    AppLanguage.fr: 'Choix · {n}',
  },
  'journey_by_road': {
    AppLanguage.en: 'Road: {stops}',
    AppLanguage.fr: 'Route\u00a0: {stops}',
  },
  'journey_read': {AppLanguage.en: 'Read', AppLanguage.fr: 'Lire'},
  'journey_level_place': {AppLanguage.en: 'Here', AppLanguage.fr: 'Ici'},
  'journey_level_hint': {
    AppLanguage.en:
        'Pinch to zoom, drag to look about; tap a place you have reached to read of it. Zoom in on your own place, or tap it, to come back to its streets.',
    AppLanguage.fr:
        'Pincez pour zoomer, glissez pour regarder\u00a0; touchez un lieu atteint pour le lire. Zoomez sur votre lieu, ou touchez-le, pour revenir à ses rues.',
  },
  'journey_city_places_here': {
    AppLanguage.en: 'Places here · tap one',
    AppLanguage.fr: 'Lieux ici · touchez-en un',
  },
  'journey_go_inside': {
    AppLanguage.en: 'Go back inside',
    AppLanguage.fr: 'Rentrer',
  },
  // The district as places (v1.586, docs/proposals/district-places.md).
  'district_places_title': {
    AppLanguage.en: 'Places · tap one to go there',
    AppLanguage.fr: 'Lieux · touchez-en un pour y aller',
  },
  'places_ways_out': {
    AppLanguage.en: 'Ways out',
    AppLanguage.fr: 'Sorties',
  },
  'places_handle': {
    AppLanguage.en: 'Places · {n}',
    AppLanguage.fr: 'Lieux · {n}',
  },
  'places_handle_map': {
    AppLanguage.en: 'Map',
    AppLanguage.fr: 'Carte',
  },
  'place_here': {
    AppLanguage.en: 'Here',
    AppLanguage.fr: 'Ici',
  },
  'place_no_name': {
    AppLanguage.en: '(no name yet)',
    AppLanguage.fr: '(pas encore de nom)',
  },
  'place_story_goes_on': {
    AppLanguage.en: 'The story goes on here',
    AppLanguage.fr: 'L’histoire continue ici',
  },
  'place_things_one': {
    AppLanguage.en: '1 thing to do',
    AppLanguage.fr: '1 chose à faire',
  },
  'place_things_many': {
    AppLanguage.en: '{n} things to do',
    AppLanguage.fr: '{n} choses à faire',
  },
  'place_go': {
    AppLanguage.en: 'Go',
    AppLanguage.fr: 'Y aller',
  },
  'place_back': {
    AppLanguage.en: 'Back to the places',
    AppLanguage.fr: 'Retour aux lieux',
  },
  'journey_city_walk_to': {
    AppLanguage.en: 'Walk to {district}',
    AppLanguage.fr: 'Marcher vers {district}',
  },
  'town_ruled_by': {
    AppLanguage.en: 'Held by {clan}',
    AppLanguage.fr: 'Tenu par {clan}',
  },
  'town_ruled_none': {
    AppLanguage.en: 'No clan holds it',
    AppLanguage.fr: 'Aucun clan ne le tient',
  },
  'town_ruled_mixed': {
    AppLanguage.en: 'its districts differ',
    AppLanguage.fr: 'ses quartiers diffèrent',
  },
  'town_handover_to': {
    AppLanguage.en: '{clan} now holds {town}.',
    AppLanguage.fr: '{clan} tient désormais {town}.',
  },
  'town_handover_none': {
    AppLanguage.en: 'No clan holds {town} now.',
    AppLanguage.fr: 'Plus aucun clan ne tient {town}.',
  },
  'town_handover_many': {
    AppLanguage.en: '{n} towns changed hands.',
    AppLanguage.fr: '{n} villes ont changé de mains.',
  },
  'town_handover_title': {
    AppLanguage.en: 'Changed hands',
    AppLanguage.fr: 'Passées de main',
  },
  'town_handover_no_one': {
    AppLanguage.en: 'no one',
    AppLanguage.fr: 'personne',
  },
  'service_notice_board': {
    AppLanguage.en: 'Notice board',
    AppLanguage.fr: 'Panneau d’affichage',
  },
  'service_market': {AppLanguage.en: 'Market', AppLanguage.fr: 'Marché'},
  'service_tavern': {AppLanguage.en: 'Tavern', AppLanguage.fr: 'Taverne'},
  'service_temple': {AppLanguage.en: 'Temple', AppLanguage.fr: 'Temple'},
  'service_forge': {AppLanguage.en: 'Forge', AppLanguage.fr: 'Forge'},
  'service_harbour': {AppLanguage.en: 'Harbour', AppLanguage.fr: 'Port'},
  'service_nothing_yet': {
    AppLanguage.en: 'Nothing to do here yet.',
    AppLanguage.fr: 'Rien à faire ici pour l’instant.',
  },
  'service_shop_locked': {
    AppLanguage.en: 'Not found yet',
    AppLanguage.fr: 'Pas encore trouvée',
  },
  'service_bounty_board': {
    AppLanguage.en: 'Bounties of the town',
    AppLanguage.fr: 'Primes de la ville',
  },
  // The temple (temple.dart, docs/proposals/temple-service.md): Narrative's
  // texts (docs/proposals/temple-service-texts.json).
  'temple_mend_name': {
    AppLanguage.en: 'Mending',
    AppLanguage.fr: 'Guérison',
  },
  'temple_mend_desc': {
    AppLanguage.en:
        'Heals the whole party to full health, for gold. No day passes.',
    AppLanguage.fr:
        'Rend toute sa santé au groupe entier, contre de l’or. Aucun jour ne passe.',
  },
  'temple_blessing_name': {
    AppLanguage.en: 'Blessing',
    AppLanguage.fr: 'Bénédiction',
  },
  'temple_blessing_desc': {
    AppLanguage.en:
        'Lasts 3 fights: the ruling clan’s favour, and a block of 1 at the start.',
    AppLanguage.fr:
        'Dure 3 combats : la faveur du clan qui gouverne, et un blocage de 1 au départ.',
  },
  'temple_price': {
    AppLanguage.en: '{gold} gold',
    AppLanguage.fr: '{gold} or',
  },
  'temple_blessed_already': {
    AppLanguage.en: 'You already carry a blessing. A new one replaces it.',
    AppLanguage.fr:
        'Vous portez déjà une bénédiction. Une nouvelle la remplace.',
  },
  'temple_mended_today': {
    AppLanguage.en: 'Already mended today. A night’s rest opens it again.',
    AppLanguage.fr: 'Déjà guéri aujourd’hui. Une nuit de repos la rouvre.',
  },
  'temple_refused_hunted': {
    AppLanguage.en:
        'The keeper will not take your coin: the clan that rules here hunts you.',
    AppLanguage.fr:
        'Le gardien refuse votre argent : le clan qui gouverne ici vous traque.',
  },
  'temple_mend_result': {
    AppLanguage.en: 'Everyone stands whole again, and no time has passed.',
    AppLanguage.fr: 'Chacun se relève entier, et le temps n’a pas passé.',
  },
  'temple_blessing_result': {
    AppLanguage.en: 'The blessing settles on you: 3 fights.',
    AppLanguage.fr: 'La bénédiction vous enveloppe : 3 combats.',
  },
  'temple_neutral_blessing_line': {
    AppLanguage.en:
        'No clan rules here, so the blessing is small and plain: +3% party max health, and a block of 1 at the start, for 3 fights.',
    AppLanguage.fr:
        'Aucun clan ne gouverne ici, la bénédiction est donc simple et modeste : +3\u00a0% de santé maximale du groupe, et un blocage de 1 au départ, pendant 3 combats.',
  },
  'temple_blessing_standing': {
    AppLanguage.en: '+1 standing, once a chapter',
    AppLanguage.fr: '+1 de réputation, une fois par chapitre',
  },
  'temple_neutral_name': {
    AppLanguage.en: 'The town shrine',
    AppLanguage.fr: 'Le sanctuaire de la ville',
  },
  'temple_too_poor': {
    AppLanguage.en: 'Not enough gold.',
    AppLanguage.fr: 'Pas assez d’or.',
  },
  'journey_city_districts': {
    AppLanguage.en: 'The districts · tap one to go in',
    AppLanguage.fr: 'Les quartiers · touchez-en un pour y entrer',
  },
  'journey_city_not_now': {
    AppLanguage.en: 'Not now',
    AppLanguage.fr: 'Pas maintenant',
  },
  'journey_tab_district': {
    AppLanguage.en: 'District',
    AppLanguage.fr: 'Quartier',
  },
  'journey_tab_town': {AppLanguage.en: 'Town', AppLanguage.fr: 'Ville'},
  'journey_tab_world': {AppLanguage.en: 'World', AppLanguage.fr: 'Monde'},
  'journey_tab_room': {AppLanguage.en: 'Room', AppLanguage.fr: 'Salle'},
  // A scene the story brought the party to holds it on its page (v1.553).
  'journey_choose_first': {
    AppLanguage.en: 'Choose first',
    AppLanguage.fr: 'Choisissez d’abord',
  },
  'journey_look_out': {
    AppLanguage.en: 'Look out at the land',
    AppLanguage.fr: 'Regarder le pays',
  },
  'journey_legend_title': {
    AppLanguage.en: 'What the banners mean',
    AppLanguage.fr: 'Ce que disent les bannières',
  },
  'journey_legend_tip': {
    AppLanguage.en: 'What the banners mean',
    AppLanguage.fr: 'Ce que disent les bannières',
  },
  'journey_legend_note': {
    AppLanguage.en:
        'A fight or a roll is not a banner: it is played where you stand.',
    AppLanguage.fr:
        'Un combat ou un jet n’est pas une bannière\u00a0: il se joue là où vous êtes.',
  },
  'journey_returned': {
    AppLanguage.en: 'You came back to {place}',
    AppLanguage.fr: 'Vous voici de retour à {place}',
  },
  'journey_returned_bare': {
    AppLanguage.en: 'You came back',
    AppLanguage.fr: 'Vous voici de retour',
  },
  'journey_pin_main': {
    AppLanguage.en: 'Main quest',
    AppLanguage.fr: 'Quête principale',
  },
  'journey_pin_main_line': {
    AppLanguage.en: 'The chapter’s way on.',
    AppLanguage.fr: 'La suite de l’histoire du chapitre.',
  },
  'journey_pin_side': {
    AppLanguage.en: 'Side quest',
    AppLanguage.fr: 'Quête secondaire',
  },
  'journey_pin_side_line': {
    AppLanguage.en: 'A job offered or under way.',
    AppLanguage.fr: 'Un travail offert ou en cours.',
  },
  'journey_pin_detour': {
    AppLanguage.en: 'Detour',
    AppLanguage.fr: 'Détour',
  },
  'journey_pin_detour_line': {
    AppLanguage.en: 'An expedition: a place to search.',
    AppLanguage.fr: 'Une expédition\u00a0: un lieu à fouiller.',
  },
  'journey_pin_shop': {
    AppLanguage.en: 'Shop and service',
    AppLanguage.fr: 'Boutique et service',
  },
  'journey_pin_shop_line': {
    AppLanguage.en: 'Buy, heal, equip.',
    AppLanguage.fr: 'Acheter, se soigner, s’équiper.',
  },
  'journey_pin_travel': {
    AppLanguage.en: 'Travel',
    AppLanguage.fr: 'Voyage',
  },
  'journey_pin_travel_line': {
    AppLanguage.en: 'A trip to another place.',
    AppLanguage.fr: 'Un voyage vers un autre lieu.',
  },
  'journey_pin_rest': {
    AppLanguage.en: 'Rest',
    AppLanguage.fr: 'Repos',
  },
  'journey_pin_rest_line': {
    AppLanguage.en: 'A fire or a bed: you recover.',
    AppLanguage.fr: 'Un feu ou un lit\u00a0: on récupère.',
  },
  'journey_pin_way': {
    AppLanguage.en: 'Plain way',
    AppLanguage.fr: 'Chemin',
  },
  'journey_pin_way_line': {
    AppLanguage.en: 'A road, nothing more said.',
    AppLanguage.fr: 'Un chemin, sans rien de plus.',
  },
  'journey_recentre': {
    AppLanguage.en: 'Back to the party',
    AppLanguage.fr: 'Revenir à la compagnie',
  },
  'journey_calques': {AppLanguage.en: 'Layers', AppLanguage.fr: 'Calques'},
  'journey_calques_hint': {
    AppLanguage.en:
        'One layer at a time keeps the map readable; the choice is kept.',
    AppLanguage.fr:
        'Un seul calque à la fois garde la carte lisible\u00a0; le choix est conservé.',
  },
  'calque_none': {AppLanguage.en: 'No layer', AppLanguage.fr: 'Aucun calque'},
  'calque_none_sub': {
    AppLanguage.en: 'the chart as it is',
    AppLanguage.fr: 'la carte telle quelle',
  },
  'calque_clans': {
    AppLanguage.en: 'Clans — zones of influence',
    AppLanguage.fr: 'Clans — zones d’influence',
  },
  'calque_clans_sub': {
    AppLanguage.en: 'who rules each land; stripes where two contest it',
    AppLanguage.fr:
        'qui tient chaque pays\u00a0; des rayures où deux se le disputent',
  },
  'calque_standing': {
    AppLanguage.en: 'Your standing',
    AppLanguage.fr: 'Votre réputation'
  },
  'calque_standing_sub': {
    AppLanguage.en: 'each land tinted hunted → sworn',
    AppLanguage.fr: 'chaque pays teinté de traqué → juré',
  },
  'calque_lands': {AppLanguage.en: 'Lands', AppLanguage.fr: 'Pays'},
  'calque_lands_sub': {
    AppLanguage.en: 'the biomes in their colours',
    AppLanguage.fr: 'les biomes dans leurs couleurs',
  },
  'calque_chapters': {
    AppLanguage.en: 'The road by chapter',
    AppLanguage.fr: 'La route par chapitre',
  },
  'calque_chapters_sub': {
    AppLanguage.en: 'each chapter’s colour on the way walked',
    AppLanguage.fr: 'la couleur de chaque chapitre sur le chemin parcouru',
  },
  'calque_shops': {
    AppLanguage.en: 'Shops & camps',
    AppLanguage.fr: 'Échoppes et camps'
  },
  'calque_shops_sub': {
    AppLanguage.en: 'where to trade, where to rest',
    AppLanguage.fr: 'où commercer, où se reposer',
  },
  'calque_contested': {AppLanguage.en: 'contested', AppLanguage.fr: 'disputé'},
  'calque_height': {AppLanguage.en: 'Height', AppLanguage.fr: 'Relief'},
  'calque_height_sub': {
    AppLanguage.en: 'the land tinted low to high, with its contour lines',
    AppLanguage.fr:
        'le pays teinté du bas vers le haut, avec ses courbes de niveau',
  },
  'calque_humidity': {AppLanguage.en: 'Humidity', AppLanguage.fr: 'Humidité'},
  'calque_humidity_sub': {
    AppLanguage.en: 'dry ochre to sodden blue: where the rain falls',
    AppLanguage.fr: 'de l’ocre sec au bleu détrempé\u00a0: où tombe la pluie',
  },
  'calque_warmth': {AppLanguage.en: 'Warmth', AppLanguage.fr: 'Chaleur'},
  'calque_warmth_sub': {
    AppLanguage.en: 'frost blue to noon red, as the season stands today',
    AppLanguage.fr: 'du bleu du gel au rouge de midi, selon la saison du jour',
  },
  'chart_legend_low': {AppLanguage.en: 'low', AppLanguage.fr: 'bas'},
  'chart_legend_high': {AppLanguage.en: 'high', AppLanguage.fr: 'haut'},
  'chart_legend_dry': {AppLanguage.en: 'dry', AppLanguage.fr: 'sec'},
  'chart_legend_wet': {AppLanguage.en: 'wet', AppLanguage.fr: 'humide'},
  'chart_legend_cold': {AppLanguage.en: 'cold', AppLanguage.fr: 'froid'},
  'chart_legend_warm': {AppLanguage.en: 'warm', AppLanguage.fr: 'chaud'},
  'journey_weather': {AppLanguage.en: 'Weather', AppLanguage.fr: 'Météo'},
  'journey_weather_sub': {
    AppLanguage.en: 'clouds, rain, snow and dust moving on the wind',
    AppLanguage.fr: 'nuages, pluie, neige et poussière portés par le vent',
  },
  'journey_weather_world_only': {
    AppLanguage.en: 'Weather only at the world zoom',
    AppLanguage.fr: 'Météo seulement au zoom monde',
  },
  'journey_weather_world_only_sub': {
    AppLanguage.en:
        'a clear land view; the sky shows when you look at the whole world',
    AppLanguage.fr:
        'un pays dégagé\u00a0; le ciel se montre quand vous regardez le monde entier',
  },
  'weather_effect_rain': {
    AppLanguage.en:
        'the rain dampens the flames (Fire −30%), water and lightning bite harder (+20%), and the enemy is a little harder to read',
    AppLanguage.fr:
        'la pluie étouffe les flammes (Feu −30\u00a0%), l’eau et la foudre mordent plus fort (+20\u00a0%), et l’ennemi se lit un peu moins bien',
  },
  'weather_effect_snow': {
    AppLanguage.en:
        'the snow smothers the flames (Fire −25%) and sharpens the cold (Ice +25%); the enemy is harder to read',
    AppLanguage.fr:
        'la neige étouffe les flammes (Feu −25\u00a0%) et aiguise le froid (Glace +25\u00a0%)\u00a0; l’ennemi se lit moins bien',
  },
  'weather_effect_fog': {
    AppLanguage.en:
        'the fog hides what the enemy is about to do, and damps the flames a little (Fire −10%)',
    AppLanguage.fr:
        'le brouillard cache ce que l’ennemi s’apprête à faire, et ternit un peu les flammes (Feu −10\u00a0%)',
  },
  'weather_effect_dust': {
    AppLanguage.en:
        'the dry wind feeds the flames (Fire +15%) and the gusts (Wind +15%), water does less (−15%), and the dust hides the enemy’s intent',
    AppLanguage.fr:
        'le vent sec nourrit les flammes (Feu +15\u00a0%) et les rafales (Vent +15\u00a0%), l’eau fait moins (−15\u00a0%), et la poussière cache les intentions de l’ennemi',
  },
  'weather_effect_ash': {
    AppLanguage.en:
        'the ash and embers feed the flames (Fire +20%) and the wind (+10%), and hide the enemy’s intent',
    AppLanguage.fr:
        'la cendre et les braises nourrissent les flammes (Feu +20\u00a0%) et le vent (+10\u00a0%), et cachent les intentions de l’ennemi',
  },
  // The Tower's skies from rules 29 (weather_effects.dart's towerSkyPairs):
  // the slots are the percentages of what it gives and takes. Narrative's words.
  'tower_weather_rain': {
    AppLanguage.en:
        'your healing is worth {good}% more; Fire and Burn do {bad}% less, for everyone',
    AppLanguage.fr:
        'vos soins valent {good}\u00a0% de plus\u00a0; le Feu et la Brûlure font {bad}\u00a0% de moins, pour tous',
  },
  'tower_weather_fog': {
    AppLanguage.en:
        'the foes hit {good}% softer, but their next move is hidden',
    AppLanguage.fr:
        'les ennemis frappent {good}\u00a0% moins fort, mais leur prochain coup est caché',
  },
  'tower_weather_dust': {
    AppLanguage.en:
        'your Attack and Skill faces hit {good}% harder; so do the foes, by {bad}%',
    AppLanguage.fr:
        'vos faces Attaque et Compétence frappent {good}\u00a0% plus fort\u00a0; les ennemis aussi, de {bad}\u00a0%',
  },
  'tower_weather_ash': {
    AppLanguage.en:
        'your Attack and Skill faces hit {good}% harder; your healing is worth {bad}% less',
    AppLanguage.fr:
        'vos faces Attaque et Compétence frappent {good}\u00a0% plus fort\u00a0; vos soins valent {bad}\u00a0% de moins',
  },
  'tower_weather_snow': {
    AppLanguage.en:
        'the foes hit {good}% softer; your Attack and Skill faces hit {bad}% softer',
    AppLanguage.fr:
        'les ennemis frappent {good}\u00a0% moins fort\u00a0; vos faces Attaque et Compétence aussi, de {bad}\u00a0%',
  },
  // The sky as the floor's sheet foretells it (rules 29, Maps' mock-up;
  // Narrative's words, docs/proposals/tower-weather-words.md): the line, then
  // one row of what each sky gives and takes, good first.
  // The weather chip on the fire page (2.10.521), read out by screen
  // readers; a tap opens the forecast.
  // The fire's weather chip: the floor a sky or a storm comes on.
  'tower_sky_chip_floor': {
    AppLanguage.en: 'fl. {n}',
    AppLanguage.fr: 'ét.\u00a0{n}',
  },
  'tower_fire_sky': {
    AppLanguage.en: 'Weather ahead',
    AppLanguage.fr: 'Le temps à venir',
  },
  'tower_forecast_until': {
    AppLanguage.en: '{sky} until floor {n}, then {next}',
    AppLanguage.fr: '{sky} jusqu’à l’étage {n}, puis {next}',
  },
  // The Descent's forecast (rules 32): the same box, in depths, with its four
  // stretches (one sky each, a guardian closing it).
  'descent_forecast_until': {
    AppLanguage.en: '{sky} until depth {n}, then {next}',
    AppLanguage.fr: '{sky} jusqu’à la profondeur {n}, puis {next}',
  },
  'descent_forecast_last': {
    AppLanguage.en: '{sky} to the last depth',
    AppLanguage.fr: '{sky} jusqu’à la dernière profondeur',
  },
  'descent_forecast_storm': {
    AppLanguage.en: '{name} at depth {n}, from round 2',
    AppLanguage.fr: '{name} à la profondeur {n}, dès la 2e manche',
  },
  'descent_forecast_legend': {
    AppLanguage.en: 'Outlined square: a guardian',
    AppLanguage.fr: 'Case cerclée\u00a0: un gardien',
  },
  'descent_stretch_1': {AppLanguage.en: 'canopy', AppLanguage.fr: 'canopée'},
  'descent_stretch_2': {AppLanguage.en: 'groves', AppLanguage.fr: 'bosquets'},
  'descent_stretch_3': {AppLanguage.en: 'ruins', AppLanguage.fr: 'ruines'},
  'descent_stretch_4': {AppLanguage.en: 'cistern', AppLanguage.fr: 'citerne'},
  'tower_forecast_last': {
    AppLanguage.en: '{sky} to the top',
    AppLanguage.fr: '{sky} jusqu’au sommet',
  },
  // A guardian's storm, told ahead of time (thunderstorm on floor 5 or 10,
  // sandstorm on 15 or 20); its name is the anomaly's own. One line for the
  // present stretch and the next alike, as it names the floor.
  'tower_forecast_storm': {
    AppLanguage.en: '{name} on floor {n}, from round 2',
    AppLanguage.fr: '{name} à l\u2019étage {n}, dès la 2e manche',
  },
  // The long press: what each storm does (n: the share of health).
  'tower_storm_thunderstorm': {
    AppLanguage.en:
        'From round 2 to round 4, a bolt takes {n}% of one fighter\u2019s health each round, on a side drawn for the whole storm. Lightning hits harder, Fire weaker. It never kills.',
    AppLanguage.fr:
        'Du 2e au 4e tour, un éclair retire {n}\u00a0% de la santé d\u2019un combattant à chaque tour, dans un camp tiré au sort pour tout l\u2019orage. La foudre frappe plus fort, le Feu moins. Il ne tue jamais.',
  },
  'tower_storm_sandstorm': {
    AppLanguage.en:
        'From round 2 to round 4, the sand takes {n}% of everyone\u2019s health each round, on both sides. Wind and Fire hit harder, Water less, and the foes are harder to read. It never kills.',
    AppLanguage.fr:
        'Du 2e au 4e tour, le sable retire {n}\u00a0% de la santé de chacun à chaque tour, des deux côtés. Le Vent et le Feu frappent plus fort, l\u2019Eau moins, et les ennemis se lisent moins bien. Il ne tue jamais.',
  },
  'tower_forecast_rain_effect': {
    AppLanguage.en: 'Healing +{n}% · Fire and Burn −{n}%',
    AppLanguage.fr: 'Soins +{n}\u00a0% · Feu et Brûlure −{n}\u00a0%',
  },
  'tower_forecast_fog_effect': {
    AppLanguage.en: 'Foes’ blows −{n}% · their next move hidden',
    AppLanguage.fr: 'Coups ennemis −{n}\u00a0% · leur prochain coup caché',
  },
  'tower_forecast_dust_effect': {
    AppLanguage.en: 'Your blows +{n}% · foes’ blows +{n}%',
    AppLanguage.fr: 'Vos coups +{n}\u00a0% · coups ennemis +{n}\u00a0%',
  },
  'tower_forecast_ash_effect': {
    AppLanguage.en: 'Your blows +{n}% · Healing −{n}%',
    AppLanguage.fr: 'Vos coups +{n}\u00a0% · Soins −{n}\u00a0%',
  },
  'tower_forecast_snow_effect': {
    AppLanguage.en: 'Foes’ blows −{n}% · your blows −{n}%',
    AppLanguage.fr: 'Coups ennemis −{n}\u00a0% · vos coups −{n}\u00a0%',
  },
  // Vica by the fire, when the next sky is a hard one (fog, ash, snow).
  'vica_weather_fog': {
    AppLanguage.en:
        'Woof! Fog ahead: neither of us will see their next move. Come in with health to spare.',
    AppLanguage.fr:
        'Wouf\u00a0! Du brouillard devant\u00a0: ni vous ni moi ne verrons leur prochain coup. Entrez avec de la santé en réserve.',
  },
  'vica_weather_ash': {
    AppLanguage.en:
        'Woof! Ash ahead: healing is weaker there. Mend before it falls, not in it.',
    AppLanguage.fr:
        'Wouf\u00a0! De la cendre devant\u00a0: on y soigne moins. Soignez-vous avant qu’elle tombe, pas dedans.',
  },
  'vica_weather_snow': {
    AppLanguage.en:
        'Woof! Snow ahead: your blows are weaker in it, so the fights run long. Bring your health and your patience.',
    AppLanguage.fr:
        'Wouf\u00a0! De la neige devant\u00a0: vos coups y sont plus faibles, les combats s’allongent. Gardez votre santé, et votre patience.',
  },
  'weather_clear': {AppLanguage.en: 'Clear', AppLanguage.fr: 'Ciel dégagé'},
  'weather_cloud': {AppLanguage.en: 'Overcast', AppLanguage.fr: 'Couvert'},
  'weather_fog': {AppLanguage.en: 'Fog', AppLanguage.fr: 'Brouillard'},
  'weather_rain': {AppLanguage.en: 'Rain', AppLanguage.fr: 'Pluie'},
  'weather_snow': {AppLanguage.en: 'Snow', AppLanguage.fr: 'Neige'},
  'weather_dust': {
    AppLanguage.en: 'Dusty air',
    AppLanguage.fr: 'Air poussiéreux'
  },
  'weather_ash': {
    AppLanguage.en: 'Ash fall',
    AppLanguage.fr: 'Pluie de cendres'
  },
  'weather_wind_from': {
    AppLanguage.en: 'wind from the {d}',
    AppLanguage.fr: 'vent {d}',
  },
  'weather_calm': {AppLanguage.en: 'calm', AppLanguage.fr: 'calme'},
  'weather_height': {AppLanguage.en: '{m} m', AppLanguage.fr: '{m} m'},
  'compass_N': {AppLanguage.en: 'north', AppLanguage.fr: 'du nord'},
  'compass_NE': {AppLanguage.en: 'north-east', AppLanguage.fr: 'du nord-est'},
  'compass_E': {AppLanguage.en: 'east', AppLanguage.fr: 'd’est'},
  'compass_SE': {AppLanguage.en: 'south-east', AppLanguage.fr: 'du sud-est'},
  'compass_S': {AppLanguage.en: 'south', AppLanguage.fr: 'du sud'},
  'compass_SW': {AppLanguage.en: 'south-west', AppLanguage.fr: 'du sud-ouest'},
  'compass_W': {AppLanguage.en: 'west', AppLanguage.fr: 'd’ouest'},
  'compass_NW': {AppLanguage.en: 'north-west', AppLanguage.fr: 'du nord-ouest'},
  'sofar_where': {
    AppLanguage.en: 'Where you stand',
    AppLanguage.fr: 'Où vous êtes'
  },
  'sofar_now': {AppLanguage.en: 'Now', AppLanguage.fr: 'Maintenant'},
  'sofar_threads': {
    AppLanguage.en: 'Open threads',
    AppLanguage.fr: 'Fils ouverts'
  },
  'sofar_threads_none': {
    AppLanguage.en: 'Nothing asked of you yet.',
    AppLanguage.fr: 'Rien ne vous est encore demandé.',
  },
  'sofar_company': {
    AppLanguage.en: 'With you · standing',
    AppLanguage.fr: 'Avec vous · réputation',
  },
  'sofar_alone': {
    AppLanguage.en: 'You travel alone.',
    AppLanguage.fr: 'Vous voyagez seul.'
  },
  'sofar_matters': {
    AppLanguage.en: 'What still matters',
    AppLanguage.fr: 'Ce qui compte encore',
  },
  'sofar_main': {AppLanguage.en: 'Main', AppLanguage.fr: 'Principale'},
  'sofar_followed': {AppLanguage.en: 'Followed', AppLanguage.fr: 'Suivie'},
  'sofar_day_chapter': {
    AppLanguage.en: 'Day {day} · Chapter {chapter}',
    AppLanguage.fr: 'Jour {day} · Chapitre {chapter}',
  },
  'sofar_now_came': {
    AppLanguage.en: 'You came by {from} to {place}',
    AppLanguage.fr: 'Vous êtes venu par {from} jusqu’à {place}',
  },
  'sofar_now_at': {
    AppLanguage.en: 'You are at {place}',
    AppLanguage.fr: 'Vous êtes à {place}'
  },
  'sofar_now_with': {
    AppLanguage.en: ' with {party}',
    AppLanguage.fr: ' avec {party}'
  },
  'sofar_now_last': {
    AppLanguage.en: 'Last you chose: {choice}.',
    AppLanguage.fr: 'Votre dernier choix\u00a0: {choice}.',
  },
  'sofar_now_land': {
    AppLanguage.en: '{land} land',
    AppLanguage.fr: 'terre {land}'
  },
  'journey_ended': {
    AppLanguage.en: 'The road ends here. Open the story for what comes next.',
    AppLanguage.fr:
        'La route s’arrête ici. Ouvrez l’histoire pour voir la suite.',
  },
  'journey_open_story': {
    AppLanguage.en: 'Open the story',
    AppLanguage.fr: 'Ouvrir l’histoire',
  },
  'journey_continue': {AppLanguage.en: 'Continue', AppLanguage.fr: 'Continuer'},
  'journey_reading_exit': {
    AppLanguage.en: 'Back to the map',
    AppLanguage.fr: 'Revenir à la carte',
  },
  'journey_kind_ending': {AppLanguage.en: 'Ending', AppLanguage.fr: 'Fin'},
  'journey_kind_mainQuest': {
    AppLanguage.en: 'Main quest',
    AppLanguage.fr: 'Quête principale',
  },
  'journey_kind_expedition': {
    AppLanguage.en: 'Expedition',
    AppLanguage.fr: 'Expédition',
  },
  'journey_kind_fight': {AppLanguage.en: 'Fight', AppLanguage.fr: 'Combat'},
  'journey_kind_challenge': {
    AppLanguage.en: 'Challenge',
    AppLanguage.fr: 'Épreuve',
  },
  'journey_kind_check': {AppLanguage.en: 'Roll', AppLanguage.fr: 'Jet'},
  'journey_kind_shop': {AppLanguage.en: 'Shop', AppLanguage.fr: 'Boutique'},
  'journey_kind_quest': {AppLanguage.en: 'Work', AppLanguage.fr: 'Travail'},
  'journey_kind_travel': {AppLanguage.en: 'Voyage', AppLanguage.fr: 'Voyage'},
  'journey_kind_rest': {AppLanguage.en: 'Rest', AppLanguage.fr: 'Repos'},
  'journey_kind_road': {AppLanguage.en: 'Road', AppLanguage.fr: 'Route'},
  'echo_because': {
    AppLanguage.en: 'Because you chose “{choice}”',
    AppLanguage.fr: 'Parce que vous avez choisi «\u00a0{choice}\u00a0»',
  },
  'journal_story_tab': {AppLanguage.en: 'Scenes', AppLanguage.fr: 'Scènes'},
  'journal_changed_title': {
    AppLanguage.en: 'What changed',
    AppLanguage.fr: 'Ce qui a changé',
  },
  'journal_changed_empty': {
    AppLanguage.en:
        'Nothing yet. What you choose comes back in later scenes, and is noted here.',
    AppLanguage.fr:
        'Rien encore. Vos choix reviennent dans des scènes plus loin, et sont notés ici.',
  },
  'journey_event_champion': {
    AppLanguage.en:
        'A champion holds this road: an Elite fight, a better chest.',
    AppLanguage.fr:
        'Un champion tient cette route\u00a0: un combat d’Élite, un meilleur coffre.',
  },
  'journey_event_shrine': {
    AppLanguage.en: 'A wayside shrine on this road: a place to heal.',
    AppLanguage.fr:
        'Un sanctuaire sur cette route\u00a0: de quoi vous soigner.',
  },
  'journey_event_caravan': {
    AppLanguage.en: 'The Wayfarer’s Caravan is on this road: rare goods.',
    AppLanguage.fr:
        'La Caravane du Voyageur est sur cette route\u00a0: des marchandises rares.',
  },
  // The world's places (v1.197): the Journey map's breadcrumb, This land,
  // the codex's Lands and the road's hazards.
  'journey_event_hazard': {
    AppLanguage.en: 'On this road: {hazard}. Push on, or wait it out.',
    AppLanguage.fr:
        'Sur cette route\u00a0: {hazard}. Forcer le passage, ou attendre.',
  },
  'clan_peek_orientation': {
    AppLanguage.en: 'Orientation',
    AppLanguage.fr: 'Orientation',
  },
  'clan_peek_backstory': {
    AppLanguage.en: 'Their story',
    AppLanguage.fr: 'Leur histoire',
  },
  'clan_peek_ruling': {
    AppLanguage.en: 'How it is ruled',
    AppLanguage.fr: 'Comment il est gouverné',
  },
  'clan_peek_says': {
    AppLanguage.en: 'What they say to you',
    AppLanguage.fr: 'Ce qu\u2019ils vous disent',
  },
  'power_label': {
    AppLanguage.en: 'Power',
    AppLanguage.fr: 'Puissance',
  },
  'rank_plate_label': {
    AppLanguage.en: 'Rank {rank}, {arrow}',
    AppLanguage.fr: 'Rang {rank}, {arrow}',
  },
  'rank_arrow_up': {
    AppLanguage.en: 'climbing since the last chapter',
    AppLanguage.fr: 'en hausse depuis le dernier chapitre',
  },
  'rank_arrow_down': {
    AppLanguage.en: 'falling since the last chapter',
    AppLanguage.fr: 'en baisse depuis le dernier chapitre',
  },
  'rank_arrow_steady': {
    AppLanguage.en: 'steady since the last chapter',
    AppLanguage.fr: 'stable depuis le dernier chapitre',
  },
  'rank_of_total': {
    AppLanguage.en: 'Rank {rank} of {total} in power',
    AppLanguage.fr: 'Rang {rank} sur {total} en puissance',
  },
  'rank_power_change': {
    AppLanguage.en: '{delta} power since the last chapter',
    AppLanguage.fr: '{delta} de puissance depuis le dernier chapitre',
  },

  'power_tier_minor': {
    AppLanguage.en: 'Minor',
    AppLanguage.fr: 'Mineure',
  },
  'power_tier_rising': {
    AppLanguage.en: 'Rising',
    AppLanguage.fr: 'Montante',
  },
  'power_tier_dominant': {
    AppLanguage.en: 'Dominant',
    AppLanguage.fr: 'Dominante',
  },
  'power_tier_ascendant': {
    AppLanguage.en: 'Ascendant',
    AppLanguage.fr: 'Ascendante',
  },
  'holds_places_none': {
    AppLanguage.en: 'Holds no place',
    AppLanguage.fr: 'Ne tient aucun lieu',
  },
  'holds_places_one': {
    AppLanguage.en: 'Holds 1 place',
    AppLanguage.fr: 'Tient 1 lieu',
  },
  'holds_places_n': {
    AppLanguage.en: 'Holds {n} places',
    AppLanguage.fr: 'Tient {n} lieux',
  },
  'holds_more': {
    AppLanguage.en: '+{n} more',
    AppLanguage.fr: '+{n} de plus',
  },
  'clan_nemesis_tag': {
    AppLanguage.en: 'Your nemesis',
    AppLanguage.fr: 'Votre némésis',
  },
  'geo_this_land': {
    AppLanguage.en: 'This land',
    AppLanguage.fr: 'Cette contrée',
  },
  'geo_where_you_are': {
    AppLanguage.en: 'Where you are: tap a name for this land',
    AppLanguage.fr: 'Où vous êtes\u00a0: touchez un nom pour cette contrée',
  },
  'geo_lands_section': {
    AppLanguage.en: 'Lands',
    AppLanguage.fr: 'Contrées',
  },
  'geo_level_continent': {
    AppLanguage.en: 'Continent',
    AppLanguage.fr: 'Continent',
  },
  'geo_level_country': {
    AppLanguage.en: 'Country',
    AppLanguage.fr: 'Pays',
  },
  'geo_ruler': {
    AppLanguage.en: 'Ruled by {ruler}',
    AppLanguage.fr: 'Autorité\u00a0: {ruler}',
  },
  'geo_no_ruler': {
    AppLanguage.en: 'Ruled by no one: a free land',
    AppLanguage.fr: 'Aucune autorité\u00a0: une terre libre',
  },
  'geo_fauna': {
    AppLanguage.en: 'Fauna',
    AppLanguage.fr: 'Faune',
  },
  'geo_flora': {
    AppLanguage.en: 'Flora',
    AppLanguage.fr: 'Flore',
  },
  'geo_weather': {
    AppLanguage.en: 'Weather',
    AppLanguage.fr: 'Météo',
  },
  'geo_hazards': {
    AppLanguage.en: 'Hazards on the road',
    AppLanguage.fr: 'Dangers de la route',
  },
  'geo_places_found': {
    AppLanguage.en: 'Places found here',
    AppLanguage.fr: 'Lieux découverts ici',
  },
  'geo_unknown_place': {
    AppLanguage.en: 'A place not found yet',
    AppLanguage.fr: 'Un lieu pas encore découvert',
  },
  'geo_codex_empty': {
    AppLanguage.en:
        'No land known yet. Each one is noted here once you reach it.',
    AppLanguage.fr:
        'Aucune contrée connue pour l’instant. Chacune est notée ici dès que vous l’atteignez.',
  },
  'node_location_label': {
    AppLanguage.en: 'Place (geography id)',
    AppLanguage.fr: 'Lieu (identifiant de géographie)',
  },
  'node_location_hint': {
    AppLanguage.en:
        'A location or district of geography.json; empty for nowhere.',
    AppLanguage.fr:
        'Un lieu ou un quartier de geography.json\u00a0; vide pour nulle part.',
  },
  'node_location_unknown': {
    AppLanguage.en: 'Not a location or district of geography.json',
    AppLanguage.fr: 'Ni un lieu ni un quartier de geography.json',
  },
  'node_location_pick': {
    AppLanguage.en: 'Pick a place',
    AppLanguage.fr: 'Choisir un lieu',
  },
  'timed_choice_hint': {
    AppLanguage.en: 'Choose before time runs out',
    AppLanguage.fr: 'Choisissez avant la fin du temps',
  },
  'road_title': {AppLanguage.en: 'The road', AppLanguage.fr: 'La route'},
  'road_day_line': {
    AppLanguage.en: 'Day {day} · {n} days in this chapter',
    AppLanguage.fr: 'Jour {day} · {n} jours dans ce chapitre',
  },
  'road_threat_on': {
    AppLanguage.en:
        'The longer you linger, the more your enemies gather: they hit harder and last longer (+{p}%).',
    AppLanguage.fr:
        'Plus vous vous attardez, plus vos ennemis se rassemblent\u00a0: ils frappent plus fort et tiennent plus longtemps (+{p}\u00a0%).',
  },
  'road_threat_off': {
    AppLanguage.en:
        'After {n} days in this chapter, its enemies start to gather strength. A night’s rest or a voyage takes days.',
    AppLanguage.fr:
        'Après {n} jours dans ce chapitre, ses ennemis commencent à se renforcer. Une nuit de repos ou un voyage prend des jours.',
  },
  'condition_line': {
    AppLanguage.en: 'This chapter: {name}',
    AppLanguage.fr: 'Ce chapitre\u00a0: {name}',
  },
  'condition_where': {
    AppLanguage.en:
        'It lasts the whole chapter. Tap your stats at the top of the screen to see it again, under The road.',
    AppLanguage.fr:
        'Cela dure tout le chapitre. Touchez vos statistiques en haut de l’écran pour le revoir, sous «\u00a0La route\u00a0».',
  },
  'condition_shop_line': {
    AppLanguage.en: '{name}: prices {p}%',
    AppLanguage.fr: '{name}\u00a0: prix {p}\u00a0%',
  },
  'condition_pay_line': {
    AppLanguage.en: '{name}: {delta} gold on the pay',
    AppLanguage.fr: '{name}\u00a0: {delta} or sur la paie',
  },
  'road_rations_line': {
    AppLanguage.en: 'Rations: {n}/{max}',
    AppLanguage.fr: 'Rations\u00a0: {n}/{max}',
  },
  'road_rations_help': {
    AppLanguage.en:
        'You eat one on every road between two places, and one for every day at sea. With none left, hunger costs health.',
    AppLanguage.fr:
        'Vous en mangez une sur chaque route entre deux lieux, et une par jour en mer. Sans rien à manger, la faim vous coûte de la santé.',
  },
  'road_rations_label': {AppLanguage.en: 'Rations', AppLanguage.fr: 'Rations'},
  'stats_threat': {
    AppLanguage.en: 'Your enemies are gathering (+{p}%)',
    AppLanguage.fr: 'Vos ennemis se rassemblent (+{p}\u00a0%)',
  },
  'road_buy_one': {
    AppLanguage.en: 'Buy 1 ({gold} gold)',
    AppLanguage.fr: 'En acheter 1 ({gold} or)',
  },
  'road_fill_up': {
    AppLanguage.en: 'Fill the pack ({gold} gold)',
    AppLanguage.fr: 'Remplir le sac ({gold} or)',
  },
  'road_sellsword_line': {
    AppLanguage.en: 'A sellsword',
    AppLanguage.fr: 'Un mercenaire',
  },
  'road_sellsword_hired': {
    AppLanguage.en: 'Sellsword under contract: {n} fights left',
    AppLanguage.fr: 'Mercenaire sous contrat\u00a0: encore {n} combats',
  },
  'road_sellsword_help': {
    AppLanguage.en:
        'Fights beside you for {n} fights and strikes the weakest enemy for {dmg} each round.',
    AppLanguage.fr:
        'Se bat à vos côtés pendant {n} combats et frappe l’ennemi le plus faible ({dmg} dégâts) à chaque tour.',
  },
  'road_hire_sellsword': {
    AppLanguage.en: 'Hire ({gold} gold)',
    AppLanguage.fr: 'Engager ({gold} or)',
  },
  'road_market_hint': {
    AppLanguage.en:
        'Rations and sellswords are found in towns, villages and at the camp.',
    AppLanguage.fr:
        'Rations et mercenaires se trouvent dans les villes, les villages et au campement.',
  },
  'road_note_day': {
    AppLanguage.en: 'Night falls on the road. Day {day} begins.',
    AppLanguage.fr: 'La nuit tombe sur la route. Le jour {day} commence.',
  },
  'road_note_hungry': {
    AppLanguage.en: 'Nothing left to eat: hunger costs you {n} health.',
    AppLanguage.fr:
        'Plus rien à manger\u00a0: la faim vous coûte {n} points de santé.',
  },
  'road_note_low': {
    AppLanguage.en: 'Rations are running low ({n} left).',
    AppLanguage.fr: 'Les rations s’épuisent (il en reste {n}).',
  },
  'road_note_last': {
    AppLanguage.en:
        'That was the last ration. More are sold in towns and at the camp.',
    AppLanguage.fr:
        'C’était la dernière ration. Il s’en vend en ville et au campement.',
  },
  'rest_new_day': {
    AppLanguage.en: 'Day {day} begins.',
    AppLanguage.fr: 'Le jour {day} commence.',
  },
  'retreat_potion_part': {
    AppLanguage.en: ' and a potion',
    AppLanguage.fr: ' et une potion',
  },
  'sellsword_strikes': {
    AppLanguage.en: 'Your sellsword strikes {name} for {n}.',
    AppLanguage.fr: 'Votre mercenaire frappe {name}\u00a0: {n} dégâts.',
  },
  'threat_fight_note': {
    AppLanguage.en:
        'Your enemies have gathered strength while you lingered (+{p}%).',
    AppLanguage.fr:
        'Vos ennemis se sont renforcés pendant que vous vous attardiez (+{p}\u00a0%).',
  },
  'camp_party_section': {
    AppLanguage.en: 'Who comes along',
    AppLanguage.fr: 'Qui vous accompagne',
  },
  'camp_scene_title': {
    AppLanguage.en: 'Back at the fire',
    AppLanguage.fr: 'De retour au coin du feu',
  },
  'camp_scene_read_all': {
    AppLanguage.en: 'Read it all',
    AppLanguage.fr: 'Tout lire',
  },
  'camp_expeditions_section': {
    AppLanguage.en: 'Expeditions from the camp',
    AppLanguage.fr: 'Expéditions depuis le camp',
  },
  'camp_return_button': {
    AppLanguage.en: 'Back to the camp',
    AppLanguage.fr: 'Retour au camp',
  },
  'travel_walked_to': {
    AppLanguage.en: 'You walk to {place}.',
    AppLanguage.fr: 'Vous gagnez {place} à pied.',
  },
  'travel_road_to': {
    AppLanguage.en: 'The road to {place}',
    AppLanguage.fr: 'La route de {place}',
  },
  'travel_road_to_camp': {
    AppLanguage.en: 'The road back to the camp',
    AppLanguage.fr: 'La route du camp',
  },
  'travel_on_button': {
    AppLanguage.en: 'Travel on',
    AppLanguage.fr: 'Aller ailleurs',
  },
  'travel_on_title': {
    AppLanguage.en: 'Where to next',
    AppLanguage.fr: 'Et maintenant, où\u00a0?',
  },
  'places_section': {
    AppLanguage.en: 'Places you know',
    AppLanguage.fr: 'Lieux connus',
  },
  'places_empty': {
    AppLanguage.en:
        'No place found yet. Expeditions find them: a town, a village, a ruin worth the walk.',
    AppLanguage.fr:
        'Aucun lieu trouvé pour l’instant. Les expéditions les révèlent\u00a0: une ville, un village, une ruine qui vaut la marche.',
  },
  'place_kind_town': {AppLanguage.en: 'Town', AppLanguage.fr: 'Ville'},
  'place_kind_village': {AppLanguage.en: 'Village', AppLanguage.fr: 'Village'},
  'place_kind_site': {AppLanguage.en: 'Site', AppLanguage.fr: 'Site'},
  'place_kind_camp': {AppLanguage.en: 'Camp', AppLanguage.fr: 'Camp'},
  'place_progress': {
    AppLanguage.en: '{done}/{total} done',
    AppLanguage.fr: '{done}/{total} faits',
  },
  'place_go_button': {AppLanguage.en: 'Go', AppLanguage.fr: 'Y aller'},
  'place_found_line': {
    AppLanguage.en: 'New place: {place}. You can travel there now.',
    AppLanguage.fr:
        'Nouveau lieu\u00a0: {place}. Vous pouvez désormais vous y rendre.',
  },
  'companion_hint': {
    AppLanguage.en: 'Word at the fire: someone in {place} might join you.',
    AppLanguage.fr:
        'Au coin du feu, on parle de quelqu’un qui pourrait vous rejoindre\u00a0: {place}.',
  },
  'place_companion_label': {
    AppLanguage.en: 'someone to meet',
    AppLanguage.fr: 'quelqu’un à rencontrer',
  },
  'chapter_quests_progress': {
    AppLanguage.en: 'Quests completed: {done} of {goal}',
    AppLanguage.fr: 'Quêtes accomplies\u00a0: {done} sur {goal}',
  },
  'main_quest_shut_lock': {
    AppLanguage.en: 'Not yet: the camp shows what this chapter still asks.',
    AppLanguage.fr:
        'Pas encore\u00a0: le camp indique ce que ce chapitre demande.',
  },
  'choice_gold_short_lock': {
    AppLanguage.en: '{choice} · not enough gold ({gold} in the purse)',
    AppLanguage.fr: '{choice} · pas assez d’or ({gold} dans la bourse)',
  },
  'chapter_progress': {
    AppLanguage.en: 'Explored: {done} of {goal}',
    AppLanguage.fr: 'Exploré\u00a0: {done} sur {goal}',
  },
  // Chapter goals and the chapter chest (Narrative wording; keys per docs/narrative/chapter-goals-wording.md).
  'chapter_goal_rounds': {
    AppLanguage.en: 'Win in {n} rounds or fewer',
    AppLanguage.fr: 'Gagner en {n} tours ou moins',
  },
  // v2.6.1: {n} weakness hits in one fight (ch4 and ch5 read this line).
  'chapter_goal_weakness': {
    AppLanguage.en: 'Strike a weakness {n} times in one fight',
    AppLanguage.fr: 'Frapper {n} fois un point faible en un seul combat',
  },
  'chapter_goal_first_try': {
    AppLanguage.en: 'Beat the boss on the first try',
    AppLanguage.fr: 'Vaincre le chef du premier coup',
  },
  'chapter_goal_no_potion': {
    AppLanguage.en: 'Win at under half health, no potion',
    AppLanguage.fr: 'Gagner sous la moitié des PV, sans potion',
  },
  'chapter_goal_rounds_ch4': {
    AppLanguage.en: 'Win in {n} rounds, before the flood',
    AppLanguage.fr: 'Gagner en {n} tours, avant la crue',
  },
  'chapter_goal_rounds_ch5': {
    AppLanguage.en: 'Win in {n} rounds, before the frost sets',
    AppLanguage.fr: 'Gagner en {n} tours, avant que le givre ne prenne',
  },
  'chapter_goal_rounds_ch6': {
    AppLanguage.en: 'Win in {n} rounds, before the glass wakes',
    AppLanguage.fr: 'Gagner en {n} tours, avant l’éveil du verre',
  },
  // v2.6.1: {n} weakness hits in one fight (the plain line; Narrative's).
  'chapter_goal_weakness_ch6': {
    AppLanguage.en: 'Turn a weakness against them {n} times in one fight',
    AppLanguage.fr:
        'Retourner {n} fois un point faible contre eux en un seul combat',
  },
  'chapter_goal_rounds_ch7': {
    AppLanguage.en: 'Win in {n} rounds, before the Hall burns',
    AppLanguage.fr: 'Gagner en {n} tours, avant que la Salle ne brûle',
  },
  'chapter_goal_weakness_ch7': {
    AppLanguage.en: 'Strike a weakness, whoever stands before you',
    AppLanguage.fr: 'Frapper un point faible, quel que soit l’adversaire',
  },
  'chapter_goal_first_try_ch7': {
    AppLanguage.en: 'Beat the rival claimant on the first try',
    AppLanguage.fr: 'Vaincre le prétendant rival du premier coup',
  },
  'chapter_goal_rounds_ch8': {
    AppLanguage.en: 'Win in {n} rounds; the tear is widening',
    AppLanguage.fr: 'Gagner en {n} tours\u00a0: la déchirure s’élargit',
  },
  'chapter_goal_first_try_ch8': {
    AppLanguage.en: 'Beat the Sovereign on the first try',
    AppLanguage.fr: 'Vaincre le Souverain du premier coup',
  },
  'chapter_chest_wooden': {
    AppLanguage.en: 'Wooden Chapter Chest',
    AppLanguage.fr: 'Coffre de chapitre en bois',
  },
  'chapter_chest_iron': {
    AppLanguage.en: 'Iron Chapter Chest',
    AppLanguage.fr: 'Coffre de chapitre en fer',
  },
  'chapter_chest_silver': {
    AppLanguage.en: 'Silver Chapter Chest',
    AppLanguage.fr: 'Coffre de chapitre en argent',
  },
  'chapter_chest_gold': {
    AppLanguage.en: 'Gold Chapter Chest',
    AppLanguage.fr: 'Coffre de chapitre en or',
  },
  'chapter_chest_line': {
    AppLanguage.en: 'A chest for the chapter’s work, whatever it cost you.',
    AppLanguage.fr:
        'Un coffre pour le travail du chapitre, quel qu’en ait été le prix.',
  },
  'chapter_chest_line_ch4': {
    AppLanguage.en: 'The Court’s ledger kept a share for whoever came back.',
    AppLanguage.fr:
        'Le registre de la Cour gardait une part pour qui reviendrait.',
  },
  'chapter_chest_line_ch5': {
    AppLanguage.en: 'The Reliquary’s frost gave one thing back.',
    AppLanguage.fr: 'Le givre du Reliquaire a rendu une chose.',
  },
  'chapter_chest_line_ch6': {
    AppLanguage.en:
        'The sea kept the White Fleet’s dead and returned its coin.',
    AppLanguage.fr:
        'La mer a gardé les morts de la Flotte Blanche et rendu sa monnaie.',
  },
  'chapter_chest_line_ch7': {
    AppLanguage.en: 'The Houses pay their debts, in their own time.',
    AppLanguage.fr: 'Les Maisons paient leurs dettes, à leur heure.',
  },
  'chapter_chest_line_ch8': {
    AppLanguage.en: 'Whatever the tear took, it left a share.',
    AppLanguage.fr: 'Ce que la déchirure a pris, elle en a laissé une part.',
  },
  // The goals' card, its toast, the fight's line and the chest's screen (UX,
  // v2.5.0; Narrative may reword, never rename).
  'chapter_goals_title': {
    AppLanguage.en: 'Chapter {n} · Goals',
    AppLanguage.fr: 'Chapitre {n} · Objectifs',
  },
  'chapter_goals_hint': {
    AppLanguage.en: 'Each goal met makes the chapter chest better.',
    AppLanguage.fr: 'Chaque objectif atteint améliore le coffre du chapitre.',
  },
  'chapter_goal_toast': {
    AppLanguage.en: 'Goal met: {goal} · {n}/3',
    AppLanguage.fr: 'Objectif atteint\u00a0: {goal} · {n}/3',
  },
  'chapter_goal_setup': {
    AppLanguage.en: 'Goal: {goal}',
    AppLanguage.fr: 'Objectif\u00a0: {goal}',
  },
  'chapter_chest_title': {
    AppLanguage.en: 'Chapter {n} · your chest',
    AppLanguage.fr: 'Chapitre {n} · votre coffre',
  },
  'chapter_chest_met': {
    AppLanguage.en: '{m} of 3 goals met',
    AppLanguage.fr: '{m} sur 3 objectifs atteints',
  },
  'chapter_chest_open': {
    AppLanguage.en: 'Open the chest',
    AppLanguage.fr: 'Ouvrir le coffre',
  },
  'main_quest_label': {
    AppLanguage.en: 'Main quest',
    AppLanguage.fr: 'Quête principale',
  },
  'main_quest_needs_place': {
    AppLanguage.en: 'Visit {place} first.',
    AppLanguage.fr: 'Visitez d’abord {place}.',
  },
  'camp_route_walk': {
    AppLanguage.en: 'a day’s walk',
    AppLanguage.fr: 'une journée de marche',
  },
  'camp_route_sail': {
    AppLanguage.en: '{n} days at sea',
    AppLanguage.fr: '{n} jours de mer',
  },
  'camp_walked_back': {
    AppLanguage.en: 'You walk back to the camp.',
    AppLanguage.fr: 'Vous rentrez au camp à pied.',
  },
  'camp_away_title': {
    AppLanguage.en: 'Away from the camp',
    AppLanguage.fr: 'Loin du camp',
  },
  'camp_away_body': {
    AppLanguage.en:
        'The story has taken you away from the camp. You will be back at the fire when this road ends.',
    AppLanguage.fr:
        'Le récit se poursuit loin du camp. Vous retrouverez le feu au bout de cette route.',
  },
  'camp_away_town_body': {
    AppLanguage.en:
        'You are in {place}, {route} from the camp. The camp is your base: your companions’ gear, skills and dice, the works and the Harbour are there. Go back whenever you like.',
    AppLanguage.fr:
        'Vous êtes à {place}, à {route} du camp. Le camp est votre base\u00a0: l’équipement, les compétences et les dés de vos compagnons, les ouvrages et le port s’y trouvent. Revenez-y quand vous voulez.',
  },
  'camp_sail_section': {
    AppLanguage.en: 'Set sail',
    AppLanguage.fr: 'Prendre la mer',
  },
  'camp_sail_hint': {
    AppLanguage.en:
        'Other ports’ expeditions are a voyage away. While the Rusty Eel is out, the Camp tab is the ship until you sail back.',
    AppLanguage.fr:
        'Les expéditions des autres ports sont à une traversée d’ici. Tant que le Rusty Eel est au large, l’onglet Campement devient le navire jusqu’à votre retour.',
  },
  'chart_empty': {
    AppLanguage.en: 'No other port on the chart yet.',
    AppLanguage.fr: 'Aucun autre port sur la carte pour l’instant.',
  },
  'sail_home_title': {
    AppLanguage.en: 'Sail back to camp',
    AppLanguage.fr: 'Rentrer au camp',
  },
  'ship_sailed_out_note': {
    AppLanguage.en:
        'You have sailed out from the camp. Its expeditions, shops and rest are wherever the Eel is moored; sail back to camp to go on with the story.',
    AppLanguage.fr:
        'Vous avez quitté le camp par la mer. Expéditions, boutiques et repos sont là où l’Eel est amarré\u00a0; rentrez au camp pour reprendre le récit.',
  },
  'ship_away_note': {
    AppLanguage.en:
        'The story has taken you away from camp. The Rusty Eel can still sail to the ports on the chart; the camp opens again when the story brings you back.',
    AppLanguage.fr:
        'Le récit se poursuit loin du camp. Le Rusty Eel peut encore gagner les ports de la carte\u00a0; le camp rouvre quand le récit vous y ramène.',
  },
  'ship_ashore_section': {
    AppLanguage.en: 'Ashore at {port}',
    AppLanguage.fr: 'À terre\u00a0: {port}',
  },
  'harbor_title': {AppLanguage.en: 'Harbour', AppLanguage.fr: 'Port'},
  'ally_gear_button': {AppLanguage.en: 'Gear', AppLanguage.fr: 'Équipement'},
  'title_other': {AppLanguage.en: 'Other', AppLanguage.fr: 'Autres'},
  'badge_points_waiting': {
    AppLanguage.en: 'points to spend',
    AppLanguage.fr: 'points à dépenser',
  },
  'badge_house_affordable': {
    AppLanguage.en: 'a house you can build',
    AppLanguage.fr: 'une maison à construire',
  },
  'badge_quest_ready': {
    AppLanguage.en: 'a quest to turn in',
    AppLanguage.fr: 'une quête à rendre',
  },
  'quests_ready_label': {
    AppLanguage.en: 'to turn in',
    AppLanguage.fr: 'à rendre'
  },
  'load_confirm_title': {
    AppLanguage.en: 'Load this save?',
    AppLanguage.fr: 'Charger cette sauvegarde\u00a0?',
  },
  'load_confirm_body': {
    AppLanguage.en:
        'It replaces the game in progress. Anything since your last save will be lost.',
    AppLanguage.fr:
        'Elle remplace la partie en cours. Tout ce qui s’est passé depuis votre dernière sauvegarde sera perdu.',
  },
  'fight_lab_title': {
    AppLanguage.en: 'Fight lab',
    AppLanguage.fr: 'Labo de combat'
  },
  'fight_lab_card_desc': {
    AppLanguage.en: 'Test any fight, pack, die or ship battle',
    AppLanguage.fr:
        'Tester n’importe quel combat, meute, dé ou bataille navale',
  },
  'fight_lab_intro': {
    AppLanguage.en:
        'Test fights never run permadeath. Your game is put back as it was afterwards (health, gold, loot, experience, die and party) unless you keep what happens.',
    AppLanguage.fr:
        'Les combats de test ne déclenchent jamais la mort définitive. Votre partie est remise comme avant ensuite (santé, or, butin, expérience, dé et groupe), sauf si vous gardez le résultat.',
  },
  'fight_lab_keep': {
    AppLanguage.en: 'Keep what happens',
    AppLanguage.fr: 'Garder le résultat',
  },
  'fight_lab_keep_desc': {
    AppLanguage.en:
        'Rewards, wounds and loot stay; your own die and party come back',
    AppLanguage.fr:
        'Récompenses, blessures et butin restent\u00a0; votre dé et votre groupe reviennent',
  },
  'fight_lab_full_health': {
    AppLanguage.en: 'Start at full health',
    AppLanguage.fr: 'Commencer en pleine santé',
  },
  'fight_lab_land_section': {
    AppLanguage.en: 'Land fight',
    AppLanguage.fr: 'Combat à terre',
  },
  'fight_lab_add_enemy': {
    AppLanguage.en: 'Add an enemy (up to 3)',
    AppLanguage.fr: 'Ajouter un ennemi (3 max.)',
  },
  'fight_lab_companions': {
    AppLanguage.en: 'Companions added to the fight',
    AppLanguage.fr: 'Compagnons ajoutés au combat',
  },
  'fight_lab_add_companion': {
    AppLanguage.en: 'Add a companion',
    AppLanguage.fr: 'Ajouter un compagnon',
  },
  'fight_lab_companions_desc': {
    AppLanguage.en:
        'Any companion joins the party for the test, recruited or not, up to the most the camp can field (put back afterwards, unless "Keep what happens" is on and they were already recruited).',
    AppLanguage.fr:
        'Tout compagnon rejoint le groupe pour le test, recruté ou non, dans la limite de ce que le camp peut aligner (remis comme avant ensuite, sauf si «\u00a0Garder le résultat\u00a0» est activé et qu’il était déjà recruté).',
  },
  'fight_lab_search_enemy': {
    AppLanguage.en: 'Search by name or id',
    AppLanguage.fr: 'Chercher par nom ou id',
  },
  'fight_lab_difficulty': {
    AppLanguage.en: 'Enemy strength (health and damage)',
    AppLanguage.fr: 'Force des ennemis (santé et dégâts)',
  },
  'fight_lab_affix': {
    AppLanguage.en: 'Affix on the first enemy',
    AppLanguage.fr: 'Trait du premier ennemi',
  },
  'fight_lab_none': {AppLanguage.en: 'None', AppLanguage.fr: 'Aucun'},
  'fight_lab_die': {
    AppLanguage.en: 'Your die for the test',
    AppLanguage.fr: 'Votre dé pour le test',
  },
  'fight_lab_equipped_die': {
    AppLanguage.en: 'Equipped',
    AppLanguage.fr: 'Équipé',
  },
  'fight_lab_solo': {
    AppLanguage.en: 'Fight alone',
    AppLanguage.fr: 'Combattre seul',
  },
  'fight_lab_party': {
    AppLanguage.en: 'Companions in the party',
    AppLanguage.fr: 'Compagnons dans le groupe',
  },
  'fight_lab_no_party': {
    AppLanguage.en: 'No companion in the party',
    AppLanguage.fr: 'Aucun compagnon dans le groupe',
  },
  'fight_lab_start_fight': {
    AppLanguage.en: 'Start the test fight',
    AppLanguage.fr: 'Lancer le combat de test',
  },
  'fight_lab_ship_section': {
    AppLanguage.en: 'Ship battle',
    AppLanguage.fr: 'Bataille navale',
  },
  'fight_lab_waters': {
    AppLanguage.en: 'Waters',
    AppLanguage.fr: 'Eaux',
  },
  'sea_waters_open': {
    AppLanguage.en: 'Open sea: long swells',
    AppLanguage.fr: 'Haute mer\u00a0: longue houle',
  },
  'sea_waters_shallows': {
    AppLanguage.en: 'Shallows: clear water over sand',
    AppLanguage.fr: 'Hauts-fonds\u00a0: eau claire sur le sable',
  },
  'sea_waters_drowned': {
    AppLanguage.en: 'Drowned waters: murk and kelp',
    AppLanguage.fr: 'Eaux noyées\u00a0: vase et varech',
  },
  'sea_waters_abyss': {
    AppLanguage.en: 'The abyss: black water, void light',
    AppLanguage.fr: 'L’abîme\u00a0: eau noire, lueurs du vide',
  },
  'sea_waters_ashen': {
    AppLanguage.en: 'Ashen chop: grey waves, falling ash',
    AppLanguage.fr: 'Clapot de cendre\u00a0: vagues grises, cendre qui tombe',
  },
  'fight_lab_enemy_ship': {
    AppLanguage.en: 'Enemy ship',
    AppLanguage.fr: 'Navire ennemi',
  },
  'fight_lab_all_parts': {
    AppLanguage.en: 'Pick the ship\'s parts',
    AppLanguage.fr: 'Choisir les pièces du bateau',
  },
  'fight_lab_all_parts_desc': {
    AppLanguage.en: 'Off: your boat as it is now',
    AppLanguage.fr: 'Désactivé\u00a0: votre bateau tel qu’il est',
  },
  'fight_lab_start_ship': {
    AppLanguage.en: 'Start the test battle',
    AppLanguage.fr: 'Lancer la bataille de test',
  },
  'fight_lab_fight_won': {
    AppLanguage.en: 'Test fight won',
    AppLanguage.fr: 'Combat de test gagné',
  },
  'fight_lab_fight_lost': {
    AppLanguage.en: 'Test fight lost or left',
    AppLanguage.fr: 'Combat de test perdu ou quitté',
  },
  'fight_lab_ship_won': {
    AppLanguage.en: 'Test battle won',
    AppLanguage.fr: 'Bataille de test gagnée',
  },
  'fight_lab_ship_lost': {
    AppLanguage.en: 'Test battle lost',
    AppLanguage.fr: 'Bataille de test perdue',
  },
  'fight_lab_ship_fled': {
    AppLanguage.en: 'Test battle over: the Eel got away',
    AppLanguage.fr: 'Combat d’essai terminé\u00a0: l’Eel s’est échappé',
  },
  'fight_lab_ship_escaped': {
    AppLanguage.en: 'The enemy got away',
    AppLanguage.fr: 'L’ennemi s’est échappé',
  },
  'fight_lab_restored': {
    AppLanguage.en: 'game put back as it was',
    AppLanguage.fr: 'partie remise comme avant',
  },
  'fight_lab_kept': {
    AppLanguage.en: 'results kept',
    AppLanguage.fr: 'résultat conservé',
  },
  'menu_title': {
    AppLanguage.en: 'The Grey Shroud',
    AppLanguage.fr: 'Le Linceul gris',
  },
  // The first-launch intro (v1.583): Narrative's four lines (set A).
  'intro_line_1': {
    AppLanguage.en: 'Alster at dusk. The ash had already begun to fall.',
    AppLanguage.fr:
        'Alster au crépuscule. La cendre avait déjà commencé à tomber.',
  },
  'intro_line_2': {
    AppLanguage.en:
        'The bell rang for the Inquisition. Nobody on Tallow Street looked up.',
    AppLanguage.fr:
        'La cloche sonna pour l’Inquisition. Personne, rue du Suif, ne leva les yeux.',
  },
  'intro_line_3': {
    AppLanguage.en:
        'Every clan wanted the city. None of them wanted you in it.',
    AppLanguage.fr:
        'Chaque clan voulait la ville. Aucun ne voulait de vous dedans.',
  },
  'intro_line_4': {
    AppLanguage.en: 'Tonight it burns. First, decide who you are.',
    AppLanguage.fr: 'Ce soir, elle brûle. D’abord, décidez qui vous êtes.',
  },
  'intro_skip': {
    AppLanguage.en: 'Tap to skip',
    AppLanguage.fr: 'Touchez pour passer',
  },
  'intro_replay_title': {
    AppLanguage.en: 'Replay the intro',
    AppLanguage.fr: 'Revoir l’introduction',
  },
  'intro_replay_desc': {
    AppLanguage.en: 'The Shroud burning, the die, the title (15 seconds).',
    AppLanguage.fr: 'Le Linceul qui brûle, le dé, le titre (15 secondes).',
  },
  'menu_subtitle': {
    AppLanguage.en: 'A tale of dice, debts and a shroud that should not exist',
    AppLanguage.fr:
        'Un récit de dés, de dettes et d’un linceul qui ne devrait pas exister',
  },
  'menu_continue': {AppLanguage.en: 'Continue', AppLanguage.fr: 'Continuer'},
  'menu_new_game': {
    AppLanguage.en: 'New Game',
    AppLanguage.fr: 'Nouvelle partie',
  },
  'menu_new_game_confirm_body': {
    AppLanguage.en:
        'Start a new story from character creation? The story in progress is replaced. Games saved in a slot are kept.',
    AppLanguage.fr:
        'Commencer une nouvelle histoire à la création du personnage\u00a0? L’histoire en cours est remplacée. Les parties sauvegardées dans un emplacement sont conservées.',
  },
  'menu_load': {AppLanguage.en: 'Load', AppLanguage.fr: 'Charger'},
  'menu_no_saves': {
    AppLanguage.en: 'No saved game yet',
    AppLanguage.fr: 'Aucune partie sauvegardée',
  },
  'menu_edit_mode': {
    AppLanguage.en: 'Edit Mode',
    AppLanguage.fr: 'Mode édition',
  },
  'menu_edit_mode_desc': {
    AppLanguage.en: 'Story editor, map, data and test tools',
    AppLanguage.fr: 'Éditeur du récit, carte, données et outils de test',
  },
  'tower_menu': {
    AppLanguage.en: 'The Tower',
    AppLanguage.fr: 'La Tour',
  },
  'tower_menu_sub': {
    AppLanguage.en: 'A climb apart from your story.',
    AppLanguage.fr: 'Une ascension à part de votre histoire.',
  },
  'tower_name': {
    AppLanguage.en: 'The Ashen Tower',
    AppLanguage.fr: 'La Tour de Cendre',
  },
  'tower_tagline': {
    AppLanguage.en: 'Thirty floors. One way up.',
    AppLanguage.fr: 'Trente étages. Un seul chemin.',
  },
  // A calling's line on the hero page of a Green Descent, where the Inker and
  // the Tracker play the story's old cores (#1756; Narrative's words).
  'descent_playstyle_rogue': {
    AppLanguage.en: 'Quick and sly: the ink runs thin, one sure blow at a time',
    AppLanguage.fr:
        'Vif et sournois\u00a0: l’encre se fait rare, un coup sûr à la fois',
  },
  'descent_playstyle_ranger': {
    AppLanguage.en:
        'Bow and patience: the trail is cold, each face is read as it falls',
    AppLanguage.fr:
        'Arc et patience\u00a0: la piste est froide, chaque face se lit à mesure qu’elle tombe',
  },
  // The Tower's calling card (2.10.548, the user's choice A3): one plain
  // sentence on how each calling plays, Narrative's everyday words checked
  // by Core; the Descent's own for the Inker and the Tracker, whose cores
  // sleep there. Then how hard it is for a new player, and the paths.
  'tower_calling_line_warrior': {
    AppLanguage.en: 'Take hits, strike, then land one huge blow.',
    AppLanguage.fr: 'Encaissez, frappez, puis placez un coup énorme.',
  },
  'tower_calling_line_mage': {
    AppLanguage.en: 'Gather ink, then cast your spells.',
    AppLanguage.fr: 'Recueillez l’encre, puis lancez vos sorts.',
  },
  'tower_calling_line_rogue': {
    AppLanguage.en: 'Hit twice every time, then land a sure big hit.',
    AppLanguage.fr: 'Frappez deux fois, puis portez un grand coup sûr.',
  },
  'tower_calling_line_cleric': {
    AppLanguage.en: 'Shield and heal yourself while the foe burns.',
    AppLanguage.fr: 'Protégez-vous et soignez-vous pendant que l’ennemi brûle.',
  },
  'tower_calling_line_ranger': {
    AppLanguage.en: 'Know your next move, then shoot true.',
    AppLanguage.fr: 'Prévoyez votre prochain coup, puis tirez juste.',
  },
  'descent_calling_line_rogue': {
    AppLanguage.en: 'Every blow hits twice.',
    AppLanguage.fr: 'Chaque coup frappe deux fois.',
  },
  'descent_calling_line_ranger': {
    AppLanguage.en: 'Know your next move.',
    AppLanguage.fr: 'Prévoyez votre prochain coup.',
  },
  'tower_calling_level_1': {AppLanguage.en: 'Easy', AppLanguage.fr: 'Facile'},
  'tower_calling_level_2': {AppLanguage.en: 'Medium', AppLanguage.fr: 'Moyen'},
  'tower_calling_level_3': {
    AppLanguage.en: 'Hard',
    AppLanguage.fr: 'Difficile'
  },
  'tower_calling_paths': {
    AppLanguage.en: 'Paths and clans',
    AppLanguage.fr: 'Voies et clans',
  },
  // The fight's ground line in the Tower (instead of its stage's name).
  'tower_fight_ground': {
    AppLanguage.en: 'The Ashen Tower · floor {n}',
    AppLanguage.fr: 'La Tour de Cendre · étage {n}',
  },
  // The same line in the Green Descent (2.10.438, QA #1728).
  'descent_fight_ground': {
    AppLanguage.en: 'The Green Descent · Depth {n}',
    AppLanguage.fr: 'La Descente verte · Profondeur {n}',
  },
  // The same, when the full line does not fit.
  'descent_fight_ground_short': {
    AppLanguage.en: 'Green Descent · depth {n}',
    AppLanguage.fr: 'Descente verte · prof. {n}',
  },
  // The Tower's floor events (floor events PR 1): the setback's test, the
  // rival, how an event ended, a floor met again. Narrative words them.
  // The pop-ins of the ambush and the sudden events (UX, 6 December 2026: A for
  // the ambush, B for the events). Words by Narrative (the ambush header is
  // `tower_check_ambush`); `tower_popin_tap` is UX's.
  'tower_popin_ambush_line': {
    AppLanguage.en: 'The foes strike first.',
    AppLanguage.fr: 'Les adversaires frappent d’abord.',
  },
  'tower_popin_sudden_head': {
    AppLanguage.en: 'Sudden event',
    AppLanguage.fr: 'Événement soudain',
  },
  'tower_popin_tap': {
    AppLanguage.en: 'Tap to continue',
    AppLanguage.fr: 'Touchez pour continuer',
  },
  'tower_popin_tease_test': {
    AppLanguage.en: 'The stair sets you a test.',
    AppLanguage.fr: 'L’escalier vous met à l’épreuve.',
  },
  'tower_popin_tease_rival': {
    AppLanguage.en: 'Win fast, and skip ahead.',
    AppLanguage.fr: 'Gagnez vite et sautez des étages.',
  },
  'tower_popin_tease_shortcut': {
    AppLanguage.en: 'A shortcut: a tougher guard holds it.',
    AppLanguage.fr: 'Un raccourci\u00a0: un garde plus coriace.',
  },
  'tower_popin_tease_parley': {
    AppLanguage.en: 'A guardian wants a word, not a blow.',
    AppLanguage.fr: 'Un gardien veut des mots, pas des coups.',
  },
  'tower_popin_tease_merchant': {
    AppLanguage.en: 'A lamp, a table, wares for coin.',
    AppLanguage.fr: 'Une lampe, une table, des marchandises.',
  },
  'tower_popin_tease_bargain': {
    AppLanguage.en: 'Someone names a price, and a prize.',
    AppLanguage.fr: 'Quelqu’un annonce un prix et un gain.',
  },
  // The Trial before its roll: no word of its outcome (#1842).
  'tower_event_trial': {
    AppLanguage.en: 'A test',
    AppLanguage.fr: 'Une épreuve',
  },
  'tower_event_rival': {
    AppLanguage.en: 'Rival',
    AppLanguage.fr: 'Rival',
  },
  'tower_event_test_title': {
    AppLanguage.en: 'A test of {ability}',
    AppLanguage.fr: 'Une épreuve de {ability}',
  },
  'tower_event_test_body_strength': {
    AppLanguage.en: 'The stair is slick with ash. Hold on.',
    AppLanguage.fr: 'L’escalier est glissant de cendre. Tenez bon.',
  },
  'tower_event_test_body_dexterity': {
    AppLanguage.en: 'A tread gives way under your foot. Catch yourself.',
    AppLanguage.fr: 'Une marche cède sous votre pied. Rattrapez-vous.',
  },
  'tower_event_test_body_wisdom': {
    AppLanguage.en:
        'Something about this landing is wrong. See it before it springs.',
    AppLanguage.fr:
        'Quelque chose cloche sur ce palier. Voyez-le avant qu’il ne se referme.',
  },
  'tower_event_pass_text_strength': {
    AppLanguage.en: 'hold on and take a potion.',
    AppLanguage.fr: 'vous tenez bon et gagnez une potion.',
  },
  'tower_event_pass_text_dexterity': {
    AppLanguage.en: 'catch yourself and take a potion.',
    AppLanguage.fr: 'vous vous rattrapez et gagnez une potion.',
  },
  'tower_event_pass_text_wisdom': {
    AppLanguage.en: 'see the trap and take a potion.',
    AppLanguage.fr: 'vous voyez le piège et gagnez une potion.',
  },
  'tower_event_fail_text_strength': {
    AppLanguage.en: 'your grip gives: fall to floor {n}.',
    AppLanguage.fr: 'votre prise cède : vous chutez à l’étage {n}.',
  },
  'tower_event_fail_text_dexterity': {
    AppLanguage.en: 'your foot slips: fall to floor {n}.',
    AppLanguage.fr: 'votre pied glisse : vous chutez à l’étage {n}.',
  },
  'tower_event_fail_text_wisdom': {
    AppLanguage.en: 'the trap springs: fall to floor {n}.',
    AppLanguage.fr: 'le piège se referme : vous chutez à l’étage {n}.',
  },
  'tower_event_held_strength': {
    AppLanguage.en: 'You hold on at floor {from}',
    AppLanguage.fr: 'Vous tenez bon à l’étage {from}',
  },
  'tower_event_held_dexterity': {
    AppLanguage.en: 'You catch yourself at floor {from}',
    AppLanguage.fr: 'Vous vous rattrapez à l’étage {from}',
  },
  'tower_event_held_wisdom': {
    AppLanguage.en: 'You see the trap at floor {from}',
    AppLanguage.fr: 'Vous voyez le piège à l’étage {from}',
  },
  'tower_event_pass_full': {
    AppLanguage.en: 'Your bag is full: you drink it at once.',
    AppLanguage.fr: 'Votre sac est plein : vous la buvez aussitôt.',
  },
  'tower_event_fail_same_text': {
    AppLanguage.en: 'you slip: climb floor {n} again.',
    AppLanguage.fr: 'vous glissez : l’étage {n} est à refaire.',
  },
  'tower_event_fell_same': {
    AppLanguage.en: 'You slip on floor {from}: climb it again',
    AppLanguage.fr: 'Vous glissez à l’étage {from} : à refaire',
  },
  'tower_event_chance': {
    AppLanguage.en: 'chance to pass (d20 {mod} against {dc})',
    AppLanguage.fr: 'chances de réussir (d20 {mod} contre {dc})',
  },
  'tower_event_pass': {
    AppLanguage.en: 'Pass',
    AppLanguage.fr: 'Réussite',
  },
  'tower_event_fail': {
    AppLanguage.en: 'Fail',
    AppLanguage.fr: 'Échec',
  },
  // v2.10.144: what the Trial door says a fail costs.
  'tower_door_fail': {
    AppLanguage.en: 'Fail: fall to floor {n}',
    AppLanguage.fr: 'Échec\u00a0: chute à l’étage {n}',
  },
  'tower_door_setback': {
    AppLanguage.en: 'A setback · {n} left this climb',
    AppLanguage.fr: 'Un revers · il vous en reste {n} pour cette ascension',
  },
  'tower_windup_plate': {
    AppLanguage.en: 'Can wind up: −{n}',
    AppLanguage.fr: 'Peut préparer\u00a0: −{n}',
  },
  'tower_weak_tip_title': {
    AppLanguage.en: 'Weak to {element}',
    AppLanguage.fr: 'Faiblesse\u00a0: {element}',
  },
  'tower_weak_tip_body': {
    AppLanguage.en: '{element} hits deal ×{n} damage to this foe.',
    AppLanguage.fr:
        'Les coups de {element} font ×{n} de dégâts à cet adversaire.',
  },
  'tower_weak_tip_glow': {
    AppLanguage.en: 'The badge glows when your die is {element}.',
    AppLanguage.fr: 'La marque brille quand votre dé est de {element}.',
  },
  'tower_resist_tip': {
    AppLanguage.en: 'A shield mark is the other badge: it resists.',
    AppLanguage.fr: 'Une marque de bouclier est l’autre\u00a0: elle résiste.',
  },
  // v2.10.145: the Tower's hero doll (drafts for Narrative).
  'tower_doll_choose': {
    AppLanguage.en: 'Choose the {name}',
    AppLanguage.fr: 'Choisir\u00a0: {name}',
  },
  'tower_doll_waits': {
    AppLanguage.en: 'The {people} figure waits for your calling',
    AppLanguage.fr: '{people}\u00a0: la figure attend votre vocation',
  },
  'tower_doll_keeps': {
    AppLanguage.en: 'The {people} keeps their own figure',
    AppLanguage.fr: '{people}\u00a0: la figure ne change pas',
  },
  'tower_doll_swipe_hint': {
    AppLanguage.en: 'Swipe, or tap an arrow',
    AppLanguage.fr: 'Glissez, ou touchez une flèche',
  },
  'tower_doll_turn_hint': {
    AppLanguage.en: 'Hold the figure and drag to turn',
    AppLanguage.fr: 'Tenez la figure et glissez pour la tourner',
  },
  'tower_event_left': {
    AppLanguage.en: '{n} setbacks left on this climb',
    AppLanguage.fr: '{n} revers restants sur cette ascension',
  },
  'tower_event_left_one': {
    AppLanguage.en: '1 setback left on this climb',
    AppLanguage.fr: '1 revers restant sur cette ascension',
  },
  'tower_event_rival_title': {
    AppLanguage.en: 'A rival races you up',
    AppLanguage.fr: 'Un rival vous fait la course',
  },
  'tower_event_rival_body': {
    AppLanguage.en:
        'Beat them fast and the stair will not make you climb floor {n}.',
    AppLanguage.fr:
        'Battez-le vite et l’escalier ne vous fera pas gravir l’étage {n}.',
  },
  'tower_rival_reason_clan': {
    AppLanguage.en:
        '{clan}: you took gifts from their enemies, and it was noticed.',
    AppLanguage.fr:
        '{clan}\u00a0: vous avez pris les dons de leurs ennemis, et cela s’est su.',
  },
  'tower_rival_reason_hunter': {
    AppLanguage.en:
        '{enemy}: you have slain so many that the rest come for you.',
    AppLanguage.fr:
        '{enemy}\u00a0: vous en avez abattu tant que les autres viennent vous chercher.',
  },
  'tower_event_rival_win': {
    AppLanguage.en: 'Win within {n} rounds',
    AppLanguage.fr: 'Victoire en {n} tours au plus',
  },
  'tower_event_rival_win_text': {
    AppLanguage.en: 'skip to floor {n}.',
    AppLanguage.fr: 'vous sautez à l’étage {n}.',
  },
  'tower_event_rival_slow': {
    AppLanguage.en: 'Too slow',
    AppLanguage.fr: 'Trop lent',
  },
  'tower_event_rival_slow_text': {
    AppLanguage.en: 'no skip: the climb goes on.',
    AppLanguage.fr: 'pas de saut : l’ascension continue.',
  },
  'tower_event_fell': {
    AppLanguage.en: 'You fall from floor {from} to floor {to}',
    AppLanguage.fr: 'Vous tombez de l’étage {from} à l’étage {to}',
  },
  'tower_event_outran': {
    AppLanguage.en:
        'You outrun your rival: floor {skipped} is skipped, you land on floor {to}',
    AppLanguage.fr:
        'Vous devancez votre rival : l’étage {skipped} est sauté, vous arrivez à l’étage {to}',
  },
  'tower_event_rival_lost': {
    AppLanguage.en: 'Your rival gets away: no skip',
    AppLanguage.fr: 'Votre rival vous échappe : pas de saut',
  },
  'tower_event_shortcut': {
    AppLanguage.en: 'Shortcut',
    AppLanguage.fr: 'Raccourci',
  },
  'tower_event_shortcut_title': {
    AppLanguage.en: 'A stair in the wall',
    AppLanguage.fr: 'Un escalier dans le mur',
  },
  'tower_event_shortcut_body': {
    AppLanguage.en:
        'A narrow stair climbs past the next floors. A tougher guard holds it.',
    AppLanguage.fr:
        'Un étroit escalier monte au-delà des prochains étages. Un garde plus coriace le tient.',
  },
  'tower_event_shortcut_elite': {
    AppLanguage.en: 'An Elite stands in the fight’s place.',
    AppLanguage.fr: 'Un adversaire d’élite prend la place du combat.',
  },
  'tower_event_shortcut_pack': {
    AppLanguage.en: 'The whole pack fights as Elites.',
    AppLanguage.fr: 'Toute la meute combat en élite.',
  },
  'tower_event_shortcut_win': {
    AppLanguage.en: 'Win',
    AppLanguage.fr: 'Victoire',
  },
  'tower_event_shortcut_win_one': {
    AppLanguage.en: 'Floor {a} is skipped, you land on floor {to}',
    AppLanguage.fr: 'L’étage {a} est sauté, vous arrivez à l’étage {to}',
  },
  'tower_event_shortcut_win_many': {
    AppLanguage.en: 'Floors {a} to {b} are skipped, you land on floor {to}',
    AppLanguage.fr:
        'Les étages {a} à {b} sont sautés, vous arrivez à l’étage {to}',
  },
  'tower_event_shortcut_lose': {
    AppLanguage.en: 'Lose',
    AppLanguage.fr: 'Défaite',
  },
  'tower_event_shortcut_lose_text': {
    AppLanguage.en: 'The climb ends here',
    AppLanguage.fr: 'L’ascension s’arrête ici',
  },
  'tower_event_shortcut_take': {
    AppLanguage.en: 'Take the stair',
    AppLanguage.fr: 'Prendre l’escalier',
  },
  'tower_event_shortcut_decline': {
    AppLanguage.en: 'Take the door',
    AppLanguage.fr: 'Prendre la porte',
  },
  'tower_event_shortcut_taken': {
    AppLanguage.en:
        'You take the stair: this is the tougher fight, and a loss ends the climb.',
    AppLanguage.fr:
        'Vous prenez l’escalier : c’est le combat difficile, et une défaite met fin à l’ascension.',
  },
  'tower_event_shortcut_won': {
    AppLanguage.en: 'The stair holds: after this card you climb to floor {to}.',
    AppLanguage.fr:
        'L’escalier tient : après cette carte, vous montez à l’étage {to}.',
  },
  'tower_parley': {
    AppLanguage.en: 'Parley',
    AppLanguage.fr: 'Pourparlers',
  },
  'tower_parley_title': {
    AppLanguage.en: 'A guardian bars the stair',
    AppLanguage.fr: 'Un gardien barre l’escalier',
  },
  'tower_parley_body': {
    AppLanguage.en: 'It wants a word, not a blow. Talk, and it may let you by.',
    AppLanguage.fr:
        'Il veut un mot, pas un coup. Parlez, il vous laissera peut-être passer.',
  },
  'tower_parley_sworn': {
    AppLanguage.en: 'You are sworn to its clan: it lets you pass, no roll.',
    AppLanguage.fr:
        'Vous avez prêté serment à son clan : il vous laisse passer, sans jet.',
  },
  'tower_parley_pass': {
    AppLanguage.en: 'Pass',
    AppLanguage.fr: 'Réussite',
  },
  'tower_parley_pass_text': {
    AppLanguage.en: 'No fight: you go on to floor {n}',
    AppLanguage.fr: 'Pas de combat : vous passez à l’étage {n}',
  },
  'tower_parley_fail': {
    AppLanguage.en: 'Fail',
    AppLanguage.fr: 'Échec',
  },
  'tower_parley_fail_text': {
    AppLanguage.en: 'The fight goes ahead',
    AppLanguage.fr: 'Le combat a lieu',
  },
  'tower_parley_forgo': {
    AppLanguage.en:
        'You give up this floor’s spoils, its card and the healing a win brings.',
    AppLanguage.fr:
        'Vous renoncez au butin de l’étage, à sa carte et aux soins qu’apporte une victoire.',
  },
  // The parley's cost in one short line, under Talk (less is more, round 2;
  // Narrative's words).
  'tower_parley_forgo_short': {
    AppLanguage.en: 'No spoils, no card, no healing.',
    AppLanguage.fr: 'Ni butin, ni carte, ni soins.',
  },
  'tower_parley_talk': {
    AppLanguage.en: 'Talk',
    AppLanguage.fr: 'Parlementer',
  },
  'tower_parley_fight': {
    AppLanguage.en: 'Fight',
    AppLanguage.fr: 'Combattre',
  },
  'tower_merchant': {
    AppLanguage.en: 'Merchant',
    AppLanguage.fr: 'Marchand',
  },
  'tower_merchant_title': {
    AppLanguage.en: 'The Stair-Chandler',
    AppLanguage.fr: 'Le Marchand de lumière',
  },
  'tower_merchant_body': {
    AppLanguage.en:
        'Salves, potions, the odd boon: by candlelight, for coins. Nothing here leaves the Tower.',
    AppLanguage.fr:
        'Onguents, potions, parfois une faveur\u00a0: à la chandelle, contre des pièces. Rien ne quitte la Tour.',
  },
  'tower_merchant_wallet': {
    AppLanguage.en: 'Coins to spend: {n}',
    AppLanguage.fr: 'Pièces à dépenser : {n}',
  },
  'tower_merchant_sworn': {
    AppLanguage.en: 'Half price: you are sworn to its clan',
    AppLanguage.fr: 'Moitié prix : vous avez prêté serment à son clan',
  },
  'tower_merchant_half_price': {
    AppLanguage.en: 'Half price for those sworn to {clan}',
    AppLanguage.fr: 'Moitié prix pour qui a prêté serment\u00a0: {clan}',
  },
  'tower_merchant_salve': {
    AppLanguage.en: 'Salve',
    AppLanguage.fr: 'Onguent',
  },
  'tower_merchant_salve_text': {
    AppLanguage.en: 'Heals {n}% of your health.',
    AppLanguage.fr: 'Rend {n} % de votre santé.',
  },
  'tower_merchant_potions': {
    AppLanguage.en: 'Potion bundle',
    AppLanguage.fr: 'Lot de potions',
  },
  'tower_merchant_potions_text': {
    AppLanguage.en: '{n} potions into the bag.',
    AppLanguage.fr: '{n} potions dans le sac.',
  },
  'tower_merchant_price': {
    AppLanguage.en: '{n} coins',
    AppLanguage.fr: '{n} pièces',
  },
  'tower_merchant_price_one': {
    AppLanguage.en: '{n} coin',
    AppLanguage.fr: '{n} pièce',
  },
  'tower_merchant_buy': {
    AppLanguage.en: 'Buy',
    AppLanguage.fr: 'Acheter',
  },
  'tower_merchant_bought': {
    AppLanguage.en: 'Bought',
    AppLanguage.fr: 'Acheté',
  },
  'tower_merchant_leave': {
    AppLanguage.en: 'Back to the stair',
    AppLanguage.fr: 'Retour à l’escalier',
  },
  'tower_bargain': {
    AppLanguage.en: 'Bargain',
    AppLanguage.fr: 'Marché',
  },
  // Fresher Bargains and doors (Narrative's words, docs/proposals/
  // tower-bargains-doors-text.md, 4 December 2026).
  'tower_bargain_broker_title': {
    AppLanguage.en: 'The Cup-Factor',
    AppLanguage.fr: 'Le Facteur à la coupe',
  },
  'tower_bargain_broker_body': {
    AppLanguage.en:
        'A Crow factor with a ladle and a long ledger. He prices blood by the cup and swears it is the only honest coin on the stair.\nPrice: {cost}. In return: {gain}.',
    AppLanguage.fr:
        'Un facteur des Corneilles de Sel, une louche à la main, un long registre sous le bras. Il compte le sang à la coupe et jure que c’est la seule monnaie honnête de l’escalier.\nPrix\u00a0: {cost}. En échange\u00a0: {gain}.',
  },
  'tower_bargain_broker_gain_text': {
    AppLanguage.en: '+{n} coins',
    AppLanguage.fr: '+{n} pièces',
  },
  'tower_bargain_broker_cost_text': {
    AppLanguage.en: '{n} less maximum health, for the climb',
    AppLanguage.fr: '{n} de santé maximale en moins, pour l’ascension',
  },
  'tower_bargain_broker_accept': {
    AppLanguage.en: 'Sell',
    AppLanguage.fr: 'Vendre',
  },
  'tower_bargain_broker_refuse': {
    AppLanguage.en: 'Keep it',
    AppLanguage.fr: 'Garder',
  },
  'tower_bargain_broker_refuse_text': {
    AppLanguage.en: 'You keep your blood.',
    AppLanguage.fr: 'Vous gardez votre sang.',
  },
  'tower_event_bargain_broker_taken': {
    AppLanguage.en: 'The cup goes in, the coins come up.',
    AppLanguage.fr: 'La coupe plonge, les pièces remontent.',
  },
  'tower_event_bargain_broker_refused': {
    AppLanguage.en: 'You walk past the ladle.',
    AppLanguage.fr: 'Vous passez devant la louche.',
  },
  'tower_bargain_ember_title': {
    AppLanguage.en: 'The Ember Sister',
    AppLanguage.fr: 'La Sœur de braise',
  },
  'tower_bargain_ember_body': {
    AppLanguage.en:
        'A Penitent keeps a brazier on the landing and a basin beside it. She sells warmth, and calls your coins a penance she is collecting on your behalf.\nPrice: {cost}. In return: {gain}.',
    AppLanguage.fr:
        'Une Pénitente garde un brasero sur le palier et un bassin à côté. Elle vend de la chaleur et appelle vos pièces une pénitence qu’elle collecte à votre place.\nPrix\u00a0: {cost}. En échange\u00a0: {gain}.',
  },
  'tower_bargain_ember_gain_text': {
    AppLanguage.en: 'heals {n}% of your health',
    AppLanguage.fr: 'rend {n}\u00a0% de votre santé',
  },
  'tower_bargain_ember_gain_full': {
    AppLanguage.en: 'nothing to heal, your health is full',
    AppLanguage.fr: 'rien à soigner, votre santé est au maximum',
  },
  'tower_bargain_ember_cost_text': {
    AppLanguage.en: '{n} coins',
    AppLanguage.fr: '{n} pièces',
  },
  'tower_bargain_ember_accept': {
    AppLanguage.en: 'Pay',
    AppLanguage.fr: 'Payer',
  },
  'tower_bargain_ember_refuse': {
    AppLanguage.en: 'Walk on',
    AppLanguage.fr: 'Passer',
  },
  'tower_bargain_ember_refuse_text': {
    AppLanguage.en: 'The brazier burns for whoever comes next.',
    AppLanguage.fr: 'Le brasero brûlera pour celui qui suit.',
  },
  'tower_event_bargain_ember_taken': {
    AppLanguage.en: 'The warmth goes in. The coin goes out.',
    AppLanguage.fr: 'La chaleur entre. La pièce sort.',
  },
  'tower_event_bargain_ember_refused': {
    AppLanguage.en: 'You leave her a warm basin and no coin.',
    AppLanguage.fr: 'Vous lui laissez un bassin tiède et pas une pièce.',
  },
  'tower_bargain_croupier_title': {
    AppLanguage.en: 'The Last Croupier',
    AppLanguage.fr: 'Le Dernier Croupier',
  },
  'tower_bargain_croupier_body': {
    AppLanguage.en:
        'A dealer in a good coat, long dead, still keeps a table nobody else can see. He shuffles a worn deck and takes a potion as his stake.\nPrice: {cost}. In return: {gain}.',
    AppLanguage.fr:
        'Un croupier en bel habit, mort depuis longtemps, tient encore une table que personne d’autre ne voit. Il bat un jeu usé et prend une potion pour mise.\nPrix\u00a0: {cost}. En échange\u00a0: {gain}.',
  },
  'tower_bargain_croupier_gain_text': {
    AppLanguage.en: '+1 {stat}, for the climb',
    AppLanguage.fr: '+1 {stat}, pour l’ascension',
  },
  'tower_bargain_croupier_cost_text': {
    AppLanguage.en: 'one potion from your bag',
    AppLanguage.fr: 'une potion de votre sac',
  },
  'tower_bargain_croupier_accept': {
    AppLanguage.en: 'Sit',
    AppLanguage.fr: 'S’asseoir',
  },
  'tower_bargain_croupier_refuse': {
    AppLanguage.en: 'Stand',
    AppLanguage.fr: 'Rester debout',
  },
  'tower_bargain_croupier_refuse_text': {
    AppLanguage.en: 'The cards are gathered. The table is gone.',
    AppLanguage.fr: 'Les cartes sont ramassées. La table a disparu.',
  },
  'tower_event_bargain_croupier_taken': {
    AppLanguage.en: 'He deals. Something turns in your favour.',
    AppLanguage.fr: 'Il distribue. Quelque chose tourne en votre faveur.',
  },
  'tower_event_bargain_croupier_refused': {
    AppLanguage.en: 'He shrugs and deals to no one.',
    AppLanguage.fr: 'Il hausse les épaules et distribue à personne.',
  },
  'tower_bargain_smith_title': {
    AppLanguage.en: 'The Deaf Smith',
    AppLanguage.fr: 'Le Forgeron sourd',
  },
  'tower_bargain_smith_body': {
    AppLanguage.en:
        'A smith of the Anvil-Deaf sits at a cold forge and speaks only in signs. He will wear down your weakest face to cut the strongest one deeper.\nPrice: {cost}. In return: {gain}.',
    AppLanguage.fr:
        'Un forgeron des Sourds de l’Enclume, assis devant une forge froide, ne parle qu’en signes. Il usera votre face la plus faible pour creuser la plus forte.\nPrix\u00a0: {cost}. En échange\u00a0: {gain}.',
  },
  'tower_bargain_smith_gain_text': {
    AppLanguage.en: 'your best Attack face gains {n}',
    AppLanguage.fr: 'votre meilleure face d’Attaque gagne {n}',
  },
  'tower_bargain_smith_cost_text': {
    AppLanguage.en: 'your weakest face loses {n}',
    AppLanguage.fr: 'votre face la plus faible perd {n}',
  },
  'tower_bargain_smith_accept': {
    AppLanguage.en: 'Strike',
    AppLanguage.fr: 'Frapper',
  },
  'tower_bargain_smith_refuse': {
    AppLanguage.en: 'Shake your head',
    AppLanguage.fr: 'Secouer la tête',
  },
  'tower_bargain_smith_refuse_text': {
    AppLanguage.en: 'He nods and goes back to the cold forge.',
    AppLanguage.fr: 'Il hoche la tête et retourne à sa forge froide.',
  },
  'tower_event_bargain_smith_taken': {
    AppLanguage.en: 'The hammer falls once, in silence.',
    AppLanguage.fr: 'Le marteau tombe une fois, dans le silence.',
  },
  'tower_event_bargain_smith_refused': {
    AppLanguage.en: 'He signs a word you do not know.',
    AppLanguage.fr: 'Il signe un mot que vous ne connaissez pas.',
  },
  'tower_bargain_courtier_title': {
    AppLanguage.en: 'The Courtier of the Reeds',
    AppLanguage.fr: 'Le Courtisan des roseaux',
  },
  'tower_bargain_courtier_body': {
    AppLanguage.en:
        'A courtier of the Mire waits on the landing, perfectly polite. He will lend you strength now, and write down, in a very fine hand, what the stair will want back.\nPrice: {cost}. In return: {gain}.',
    AppLanguage.fr:
        'Un courtisan des Cours du Marais attend sur le palier, d’une politesse parfaite. Il vous prête de la force dès maintenant et note, d’une écriture très fine, ce que l’escalier voudra en retour.\nPrix\u00a0: {cost}. En échange\u00a0: {gain}.',
  },
  'tower_bargain_courtier_gain_text': {
    AppLanguage.en: '{n} more maximum health, for the climb',
    AppLanguage.fr: '{n} de santé maximale en plus, pour l’ascension',
  },
  'tower_bargain_courtier_cost_text': {
    AppLanguage.en: 'a Hex on the next floor: its foes grow stronger',
    AppLanguage.fr:
        'un mauvais sort sur l’étage suivant\u00a0: ses adversaires se renforcent',
  },
  'tower_bargain_courtier_accept': {
    AppLanguage.en: 'Promise',
    AppLanguage.fr: 'Promettre',
  },
  'tower_bargain_courtier_refuse': {
    AppLanguage.en: 'Decline',
    AppLanguage.fr: 'Décliner',
  },
  'tower_bargain_courtier_refuse_text': {
    AppLanguage.en: 'He bows. Nothing is owed.',
    AppLanguage.fr: 'Il s’incline. Rien n’est dû.',
  },
  'tower_event_bargain_courtier_taken': {
    AppLanguage.en: 'The promise is written. It will be collected.',
    AppLanguage.fr: 'La promesse est écrite. Elle sera réclamée.',
  },
  'tower_event_bargain_courtier_refused': {
    AppLanguage.en: 'He bows, and writes your refusal down too.',
    AppLanguage.fr: 'Il s’incline et note aussi votre refus.',
  },
  'tower_door_shrine': {
    AppLanguage.en: 'Shrine',
    AppLanguage.fr: 'Oratoire',
  },
  'tower_door_shrine_line': {
    AppLanguage.en: 'A candle someone left lit, and room to kneel.',
    AppLanguage.fr: 'Une bougie laissée allumée, et de quoi s’agenouiller.',
  },
  'tower_door_shrine_taken': {
    AppLanguage.en: 'The candle steadies, and so do you.',
    AppLanguage.fr: 'La flamme se calme, et vous aussi.',
  },
  'tower_door_cache': {
    AppLanguage.en: 'Cache',
    AppLanguage.fr: 'Cachette',
  },
  'tower_door_cache_line': {
    AppLanguage.en: 'A loose stone, and something behind it.',
    AppLanguage.fr: 'Une pierre qui bouge, et quelque chose derrière.',
  },
  'tower_door_cache_taken': {
    AppLanguage.en: 'Coins, left by someone who did not come back for them.',
    AppLanguage.fr:
        'Des pièces, laissées par quelqu’un qui n’est pas revenu les chercher.',
  },
  'tower_clan_end_title': {
    AppLanguage.en: 'Clan favour',
    AppLanguage.fr: 'Faveur des clans',
  },
  'tower_clan_sworn_go': {
    AppLanguage.en: 'Begin the climb',
    AppLanguage.fr: 'Commencer l’ascension',
  },
  'tower_clans_tab': {
    AppLanguage.en: 'Clans',
    AppLanguage.fr: 'Clans',
  },
  'tower_clans_intro': {
    AppLanguage.en: 'Oaths, gifts, Bargains and parleys earn a clan’s favour.',
    AppLanguage.fr:
        'Serments, dons, marchés et pourparlers gagnent la faveur d’un clan.',
  },
  'tower_clan_unknown': {
    AppLanguage.en: 'Unknown',
    AppLanguage.fr: 'Inconnu',
  },
  'tower_clan_to_go': {
    AppLanguage.en: '{n} to go',
    AppLanguage.fr: 'encore {n}',
  },
  'tower_clan_next_at': {
    AppLanguage.en: 'At rank {n}: {what}',
    AppLanguage.fr: 'Au rang {n}\u00a0: {what}',
  },
  'tower_clan_next_1': {
    AppLanguage.en: 'its people greet you.',
    AppLanguage.fr: 'on vous y salue.',
  },
  'tower_clan_next_2': {
    AppLanguage.en: 'its guardian gives your parley more weight.',
    AppLanguage.fr: 'son gardien donne plus de poids à votre parole.',
  },
  'tower_clan_next_3': {
    AppLanguage.en: 'its Bargain costs less.',
    AppLanguage.fr: 'son marché coûte moins cher.',
  },
  'tower_clan_next_4': {
    AppLanguage.en: 'you may begin a climb sworn to it.',
    AppLanguage.fr: 'vous pouvez commencer l’ascension sous son serment.',
  },
  'tower_clan_next_5': {
    AppLanguage.en: 'its title and its emblem.',
    AppLanguage.fr: 'son titre et son emblème.',
  },
  'tower_clan_sworn_title': {
    AppLanguage.en: 'Swear at the start?',
    AppLanguage.fr: 'Prêter serment au départ\u00a0?',
  },
  'tower_clan_sworn_hint': {
    AppLanguage.en:
        'A clan that counts you as its own may take your oath before the climb. Its oath works at once; its die joins your bag after floor {n}\'s guardian.',
    AppLanguage.fr:
        'Un clan qui vous compte parmi les siens peut recevoir votre serment avant l’ascension. Son serment agit tout de suite\u00a0; son dé rejoint votre sac après le gardien de l’étage\u00a0{n}.',
  },
  'descent_clan_sworn_hint': {
    AppLanguage.en:
        'A clan that counts you as its own may take your oath before the descent. Its oath works at once; its die joins your bag after depth {n}\'s guardian.',
    AppLanguage.fr:
        'Un clan qui vous compte parmi les siens peut recevoir votre serment avant la descente. Son serment agit tout de suite\u00a0; son dé rejoint votre sac après le gardien de la profondeur\u00a0{n}.',
  },
  'tower_clan_sworn_none': {
    AppLanguage.en: 'No oath: swear on the way up',
    AppLanguage.fr: 'Aucun serment\u00a0: jurez en chemin',
  },
  'tower_bargain_title': {
    AppLanguage.en: 'The Tally-Clerk',
    AppLanguage.fr: 'Le Greffier des comptes',
  },
  'tower_bargain_body': {
    AppLanguage.en:
        'He enters some of your health in his ledger, and a point where you strike, until the climb ends.',
    AppLanguage.fr:
        'Il inscrit dans son registre un peu de votre santé, et un point là où vous frappez, jusqu’à la fin.',
  },
  'tower_bargain_gain': {
    AppLanguage.en: 'Gain',
    AppLanguage.fr: 'Gain',
  },
  'tower_bargain_gain_text': {
    AppLanguage.en: '+1 {stat}, for the climb',
    AppLanguage.fr: '+1 {stat}, pour l’ascension',
  },
  'tower_bargain_cost': {
    AppLanguage.en: 'Cost',
    AppLanguage.fr: 'Coût',
  },
  'tower_bargain_cost_text': {
    AppLanguage.en: '{n} less maximum health, for the climb',
    AppLanguage.fr: '{n} de santé maximale en moins, pour l’ascension',
  },
  'tower_bargain_accept': {
    AppLanguage.en: 'Sign',
    AppLanguage.fr: 'Signer',
  },
  'tower_bargain_refuse': {
    AppLanguage.en: 'Refuse',
    AppLanguage.fr: 'Refuser',
  },
  'tower_bargain_refuse_text': {
    AppLanguage.en: 'Nothing changes',
    AppLanguage.fr: 'Rien ne change',
  },
  'tower_parley_fight_keep': {
    AppLanguage.en: 'No roll: the fight as it is, its spoils kept',
    AppLanguage.fr: 'Pas de jet\u00a0: le combat tel quel, son butin gardé',
  },
  'tower_event_shortcut_door_text': {
    AppLanguage.en: 'The floor as it is: no risk, no floor skipped',
    AppLanguage.fr: 'L’étage tel quel\u00a0: aucun risque, aucun étage sauté',
  },
  'tower_event_picks_note': {
    AppLanguage.en:
        'May change with your Level Up: {n} picks still to take before this check.',
    AppLanguage.fr:
        'Peut changer avec votre montée de niveau\u00a0: {n} choix à faire avant ce jet.',
  },
  'tower_event_picks_note_one': {
    AppLanguage.en:
        'May change with your Level Up: {n} pick still to take before this check.',
    AppLanguage.fr:
        'Peut changer avec votre montée de niveau\u00a0: {n} choix à faire avant ce jet.',
  },
  'tower_event_face': {
    AppLanguage.en: 'Face it',
    AppLanguage.fr: 'L’affronter',
  },
  'tower_event_modal_forced': {
    AppLanguage.en: 'Forced: this one you cannot refuse.',
    AppLanguage.fr: 'Forcé\u00a0: celui-ci ne se refuse pas.',
  },
  'tower_event_modal_choose': {
    AppLanguage.en: 'Choose your way: you cannot go on without.',
    AppLanguage.fr: 'Choisissez votre voie\u00a0: on ne passe pas sans.',
  },
  'tower_event_recap_test': {
    AppLanguage.en:
        '{ability} test after the fight: d20 {mod} against {dc} ({pct}%)',
    AppLanguage.fr:
        'Épreuve de {ability} après le combat\u00a0: d20 {mod} contre {dc} ({pct}\u00a0%)',
  },
  'tower_event_roll_line': {
    AppLanguage.en: '{roll} {mod} = {total}  ·  DC {dc}',
    AppLanguage.fr: '{roll} {mod} = {total}  ·  DD {dc}',
  },
  'tower_event_passed': {
    AppLanguage.en: 'Passed',
    AppLanguage.fr: 'Réussi',
  },
  'tower_event_failed': {
    AppLanguage.en: 'Failed',
    AppLanguage.fr: 'Échoué',
  },
  'tower_purse_name_one': {
    AppLanguage.en: '{n} coin',
    AppLanguage.fr: '{n} pièce',
  },
  'tower_coins_gained_one': {
    AppLanguage.en: '+{n} coin',
    AppLanguage.fr: '+{n} pièce',
  },
  'tower_confirm_title': {
    AppLanguage.en: 'Your choice',
    AppLanguage.fr: 'Votre choix',
  },
  'tower_confirm_hint': {
    AppLanguage.en: 'Keep this card, or go back and choose again.',
    AppLanguage.fr: 'Gardez cette carte, ou revenez choisir à nouveau.',
  },
  'tower_confirm': {
    AppLanguage.en: 'Confirm',
    AppLanguage.fr: 'Confirmer',
  },
  'tower_change': {
    AppLanguage.en: 'Change',
    AppLanguage.fr: 'Changer',
  },
  'tower_bm_stats': {AppLanguage.en: 'Stats', AppLanguage.fr: 'Carac.'},
  'tower_bm_gear': {AppLanguage.en: 'Gear', AppLanguage.fr: 'Équip.'},
  'tower_bm_dice': {AppLanguage.en: 'Dice', AppLanguage.fr: 'Dés'},
  'tower_bm_title_stats': {
    AppLanguage.en: 'Stats',
    AppLanguage.fr: 'Caractéristiques',
  },
  'tower_bm_title_gear': {
    AppLanguage.en: 'Equipment',
    AppLanguage.fr: 'Équipement',
  },
  'tower_bm_title_dice': {AppLanguage.en: 'Dice', AppLanguage.fr: 'Dés'},
  // The Spells tab (v2.10.333, tower_spells_view.dart).
  'tower_bm_spells': {AppLanguage.en: 'Spells', AppLanguage.fr: 'Sorts'},
  'tower_bm_spells_mage': {AppLanguage.en: 'Spells', AppLanguage.fr: 'Sorts'},
  'tower_bm_title_spells': {AppLanguage.en: 'Spells', AppLanguage.fr: 'Sorts'},
  'tower_bm_title_spells_mage': {
    AppLanguage.en: 'Spells',
    AppLanguage.fr: 'Sorts',
  },
  'tower_spells_empty': {
    AppLanguage.en:
        'No spells known. A spellbook found on the climb teaches one.',
    AppLanguage.fr:
        'Aucun sort connu. Un grimoire trouvé durant l\u2019ascension en enseigne un.'
  },
  'tower_spells_empty_mage': {
    AppLanguage.en: 'No spells known. A folio found on the climb teaches one.',
    AppLanguage.fr:
        'Aucun sort connu. Un folio trouvé durant l’ascension en enseigne un.',
  },
  'tower_bm_hp': {
    AppLanguage.en: 'HP {a} / {b}',
    AppLanguage.fr: 'PV {a} / {b}'
  },
  'tower_bm_level': {AppLanguage.en: 'Level {n}', AppLanguage.fr: 'Niveau {n}'},
  'tower_bm_seal_hp': {AppLanguage.en: 'HP', AppLanguage.fr: 'PV'},
  'tower_bm_seal_level': {AppLanguage.en: 'Level', AppLanguage.fr: 'Niveau'},
  'tower_bm_seal_armour': {AppLanguage.en: 'Armour', AppLanguage.fr: 'Armure'},
  'tower_bm_seal_damage': {AppLanguage.en: 'Damage', AppLanguage.fr: 'Dégâts'},
  'tower_bm_nudges': {
    AppLanguage.en: 'Level Up nudges: +{n} of +{cap} this climb',
    AppLanguage.fr:
        'Bonus de montée de niveau\u00a0: +{n} sur +{cap} cette ascension',
  },
  'tower_bm_empty': {AppLanguage.en: 'empty', AppLanguage.fr: 'vide'},
  'tower_bm_play': {
    AppLanguage.en: 'Play this die',
    AppLanguage.fr: 'Jouer ce dé',
  },
  'tower_bm_armour': {
    AppLanguage.en: 'Armour {n}',
    AppLanguage.fr: 'Armure {n}'
  },
  'tower_bm_damage': {
    AppLanguage.en: 'Damage {n}',
    AppLanguage.fr: 'Dégâts {n}',
  },
  'tower_bm_in_play': {AppLanguage.en: 'In play', AppLanguage.fr: 'En jeu'},
  // The hero's book (2.10.556): a die in the bag taken for the next fight,
  // the bag's title, and the skill page's lines.
  'tower_bm_use': {AppLanguage.en: 'Use', AppLanguage.fr: 'Prendre'},
  'tower_bm_use_note': {
    AppLanguage.en: 'Rolled from the next fight',
    AppLanguage.fr: 'Lancé dès le prochain combat',
  },
  'tower_bm_bag_title': {
    AppLanguage.en: 'In the bag',
    AppLanguage.fr: 'Dans le sac',
  },
  'tower_book_faces': {AppLanguage.en: 'Faces', AppLanguage.fr: 'Faces'},
  'tower_book_next_rank': {
    AppLanguage.en: 'Next rank',
    AppLanguage.fr: 'Rang suivant',
  },
  'tower_die_sheet_faces': {
    AppLanguage.en: '{n} faces',
    AppLanguage.fr: '{n} faces',
  },
  'tower_levelup_hint': {
    AppLanguage.en: 'Choose one card. A skill also raises a stat by 1.',
    AppLanguage.fr:
        'Choisissez une carte. Une compétence augmente aussi une caractéristique de 1.',
  },
  'tower_nudge_line': {
    AppLanguage.en: 'Raises {stat} by 1.',
    AppLanguage.fr: 'Augmente {stat} de 1.',
  },
  'tower_spoils_loot_title': {
    AppLanguage.en: 'Floor {n}: spoils',
    AppLanguage.fr: 'Étage {n}\u00a0: butin',
  },
  'tower_event_shortcut_landed': {
    AppLanguage.en: 'The shortcut holds: you land on floor {to}',
    AppLanguage.fr: 'Le raccourci tient : vous arrivez à l’étage {to}',
  },
  'tower_event_parley_passed': {
    AppLanguage.en: 'Words carry you past: floor {to}, and nothing gained.',
    AppLanguage.fr:
        'Les mots vous font passer\u00a0: étage {to}, sans rien gagner.',
  },
  'tower_event_parley_failed': {
    AppLanguage.en: 'The words fail: the guardian takes up its guard.',
    AppLanguage.fr: 'Les mots échouent\u00a0: le gardien reprend sa garde.',
  },
  'tower_event_parley_sworn': {
    AppLanguage.en: 'It knows your oath: it steps aside, no roll.',
    AppLanguage.fr: 'Il connaît votre serment\u00a0: il s’écarte, sans jet.',
  },
  'tower_event_merchant_paid': {
    AppLanguage.en: 'Bought from the merchant.',
    AppLanguage.fr: 'Acheté au marchand.',
  },
  'tower_event_bargain_taken': {
    AppLanguage.en: 'The bargain is struck.',
    AppLanguage.fr: 'Le marché est conclu.',
  },
  'tower_event_bargain_refused': {
    AppLanguage.en: 'You refuse the bargain.',
    AppLanguage.fr: 'Vous refusez le marché.',
  },
  'tower_event_rolled': {
    AppLanguage.en: 'You roll {roll}, total {total}.',
    AppLanguage.fr: 'Vous obtenez {roll}, total {total}.',
  },
  'tower_event_rolled_against': {
    AppLanguage.en: 'You roll {roll}, total {total} against {dc}.',
    AppLanguage.fr: 'Vous obtenez {roll}, total {total} contre {dc}.',
  },
  'tower_event_nothing_again': {
    AppLanguage.en: 'A floor you climb twice pays nothing the second time.',
    AppLanguage.fr:
        'Un étage gravi deux fois ne rapporte rien la seconde fois.',
  },
  'tower_event_nothing': {
    AppLanguage.en: 'You have been here: this floor pays nothing.',
    AppLanguage.fr: 'Étage déjà franchi : il ne rapporte rien.',
  },
  'tower_floor_of': {
    AppLanguage.en: 'Floor {n} of 30',
    AppLanguage.fr: 'Étage {n} sur 30',
  },
  'tower_climb': {
    AppLanguage.en: 'Climb',
    AppLanguage.fr: 'Gravir',
  },
  'tower_continue': {
    AppLanguage.en: 'Continue the climb',
    AppLanguage.fr: 'Reprendre l’ascension',
  },
  // Climb with a climb saved: asked first (it ends, its marks banked).
  'tower_climb_over_title': {
    AppLanguage.en: 'A new climb?',
    AppLanguage.fr: 'Une nouvelle ascension\u00a0?',
  },
  'tower_climb_over_confirm': {
    AppLanguage.en:
        'A climb is under way on floor {n}. Leave it and start a new one? It ends and earns its marks.',
    AppLanguage.fr:
        'Une ascension est en cours à l’étage\u00a0{n}. La quitter pour en commencer une autre\u00a0? Elle s’arrête et rapporte ses marques.',
  },
  // The same question for a Green Descent: the body when one is saved, the
  // title and the button when one is begun (Narrative, #1842).
  'descent_climb_over_title': {
    AppLanguage.en: 'A new descent?',
    AppLanguage.fr: 'Une nouvelle descente\u00a0?',
  },
  'descent_climb_over_confirm': {
    AppLanguage.en:
        'A descent is under way at depth {n}. Leave it and start a new one? It ends and earns its marks.',
    AppLanguage.fr:
        'Une descente est en cours à la profondeur\u00a0{n}. La quitter pour en commencer une autre\u00a0? Elle s’arrête et rapporte ses marques.',
  },
  'descent_climb_over': {
    AppLanguage.en: 'Start a new descent',
    AppLanguage.fr: 'Nouvelle descente',
  },
  'tower_climb_over': {
    AppLanguage.en: 'Start a new climb',
    AppLanguage.fr: 'Nouvelle ascension',
  },
  'tower_climb_again': {
    AppLanguage.en: 'Climb again, other hero',
    AppLanguage.fr: 'Gravir de nouveau, autre héros',
  },
  'tower_climb_same': {
    AppLanguage.en: 'Climb again, same hero',
    AppLanguage.fr: 'Gravir de nouveau, même héros',
  },
  // The same two buttons for a Green Descent (2.10.435, Narrative's words).
  'descent_again_same': {
    AppLanguage.en: 'Go down again, same hero',
    AppLanguage.fr: 'Redescendre, même héros',
  },
  'descent_continue': {
    AppLanguage.en: 'Continue the descent',
    AppLanguage.fr: 'Reprendre la descente',
  },
  'tower_marks_name': {
    AppLanguage.en: 'Ash Marks',
    AppLanguage.fr: 'Marques de cendre',
  },
  'tower_marks_name_one': {
    AppLanguage.en: 'Ash Mark',
    AppLanguage.fr: 'Marque de cendre',
  },
  'tower_earned': {
    AppLanguage.en: 'You earn {n} Ash Marks.',
    AppLanguage.fr: 'Vous gagnez {n} marques de cendre.',
  },
  'tower_earned_one': {
    AppLanguage.en: 'You earn 1 Ash Mark.',
    AppLanguage.fr: 'Vous gagnez 1 marque de cendre.',
  },
  'tower_marks_title': {
    AppLanguage.en: 'Marks and unlocks',
    AppLanguage.fr: 'Marques et déblocages',
  },
  'tower_marks_cost': {
    AppLanguage.en: '{n} marks',
    AppLanguage.fr: '{n} marques',
  },
  'tower_marks_button': {
    AppLanguage.en: 'Marks',
    AppLanguage.fr: 'Marques',
  },
  'tower_buy': {
    AppLanguage.en: 'Buy',
    AppLanguage.fr: 'Acheter',
  },
  // Said on a tap of an unlock, while the first one's price is on (#1744).
  'tower_unlock_price_note': {
    AppLanguage.en:
        'The first unlock is cheaper. After it, every unlock costs full price.',
    AppLanguage.fr:
        'Le premier déblocage coûte moins. Ensuite, chacun coûte son plein prix.',
  },
  'tower_unlock_first': {
    AppLanguage.en: 'First: ',
    AppLanguage.fr: 'D’abord\u00a0: ',
  },
  'tower_owned': {
    AppLanguage.en: 'Owned',
    AppLanguage.fr: 'Acquis',
  },
  'loading_wait': {
    AppLanguage.en: 'Still gathering the pages…',
    AppLanguage.fr: 'Les pages se rassemblent encore…',
  },
  'loading_map': {
    AppLanguage.en: 'Reading the map…',
    AppLanguage.fr: 'Lecture de la carte…',
  },
  'tower_leave': {
    AppLanguage.en: 'Leave the Tower',
    AppLanguage.fr: 'Quitter la Tour',
  },
  'tower_no_retreat': {
    AppLanguage.en: 'No retreat in the Tower.',
    AppLanguage.fr: 'Pas de retraite dans la Tour.',
  },
  'tower_leave_confirm': {
    AppLanguage.en: 'Leave the Tower? The climb ends and earns its marks.',
    AppLanguage.fr:
        'Quitter la Tour\u00a0? L’ascension s’arrête et rapporte ses marques.',
  },
  // The end screen's folded numbers (UX-2, less-is-more).
  'tower_end_details': {
    AppLanguage.en: 'Details',
    AppLanguage.fr: 'Détails',
  },
  'tower_back': {
    AppLanguage.en: 'Back to the menu',
    AppLanguage.fr: 'Retour au menu',
  },
  'tower_death': {
    AppLanguage.en:
        'The stair keeps what you could not carry. You reached floor {n}.',
    AppLanguage.fr:
        'L’escalier garde ce que vous n’avez pu porter. Vous avez atteint l’étage {n}.',
  },
  // The honest so-close line after a fall (2.10.437; Narrative’s words).
  'tower_close_had': {
    AppLanguage.en: '{enemy} had {n} health left.',
    AppLanguage.fr: '{enemy} avait encore {n} de santé.',
  },
  'tower_close_one_more': {
    AppLanguage.en: 'One more hit, and {enemy} would have fallen: {n} health.',
    AppLanguage.fr:
        'Un coup de plus, et {enemy} tombait\u00a0: il lui restait {n} de santé.',
  },
  'tower_close_boss': {
    AppLanguage.en: '{enemy} stood on {n} health. The Tower keeps its own.',
    AppLanguage.fr: '{enemy} tenait sur {n} de santé. La Tour garde les siens.',
  },
  'descent_close_boss': {
    AppLanguage.en: '{enemy} stood on {n} health. The green keeps its own.',
    AppLanguage.fr:
        '{enemy} tenait sur {n} de santé. La verdure garde les siens.',
  },
  'tower_victory': {
    AppLanguage.en:
        'The top. No door, only sky, and the whole climb behind you.',
    AppLanguage.fr:
        'Le sommet. Pas de porte, seulement le ciel, et toute la montée derrière vous.',
  },
  'tower_old_climb_ended': {
    AppLanguage.en:
        'This climb began under the Tower’s first rules, and they no longer stand. It ends here as a retreat; what it earned is kept.',
    AppLanguage.fr:
        'Cette ascension a commencé sous les premières règles de la Tour, qui ne tiennent plus. Elle s’achève ici comme une retraite\u00a0; ce qu’elle a rapporté est conservé.',
  },
  'tower_fight_left': {
    AppLanguage.en: 'You left the fight: it counts as lost.',
    AppLanguage.fr: 'Vous avez quitté le combat : il compte comme perdu.',
  },
  // v2.10.436 (#1742): the app closed mid-fight; the fight starts over as
  // it began, with the same dice (Narrative's words).
  'tower_fight_resumed': {
    AppLanguage.en:
        'The app was closed mid-fight: it starts over, with the same dice.',
    AppLanguage.fr:
        "L’application a été fermée en plein combat\u00a0: il recommence, avec les mêmes dés.",
  },
  // The last of the two restarts (towerFightRestartsMax): a warning
  // (Narrative's words).
  'tower_fight_resumed_last': {
    AppLanguage.en:
        'The app was closed again: the fight starts over, with the same dice. One more close, and the climb is lost.',
    AppLanguage.fr:
        "L’application a encore été fermée\u00a0: le combat recommence, avec les mêmes dés. Une fermeture de plus, et l’ascension est perdue.",
  },
  // The third close (towerFightRestartsMax used): the end screen, in place
  // of 'tower_fight_left' (Narrative's words).
  'tower_fight_closed_third': {
    AppLanguage.en:
        'The app was closed mid-fight a third time: the fight is lost, and the climb ends.',
    AppLanguage.fr:
        "L’application a été fermée en plein combat une troisième fois\u00a0: le combat est perdu et l’ascension s’achève.",
  },
  'tower_left': {
    AppLanguage.en: 'You left the Tower on floor {n}.',
    AppLanguage.fr: 'Vous avez quitté la Tour à l’étage {n}.',
  },
  'tower_bought_with_marks': {
    AppLanguage.en: 'Bought with marks: {n}',
    AppLanguage.fr: 'S’achète en marques : {n}',
  },
  'tower_save_note': {
    AppLanguage.en: 'Nothing is taken from your story’s saves.',
    AppLanguage.fr: 'Rien n’est pris sur les sauvegardes de votre histoire.',
  },
  'tower_best': {
    AppLanguage.en: 'Best floor {n}',
    AppLanguage.fr: 'Meilleur étage {n}',
  },
  'tower_runs_line': {
    AppLanguage.en: '{r} climbs, {w} won',
    AppLanguage.fr: 'Ascensions\u00a0: {r}, victoires\u00a0: {w}',
  },
  'tower_group_peoples': {
    AppLanguage.en: 'Callings and peoples',
    AppLanguage.fr: 'Vocations et peuples',
  },
  'tower_group_clans': {
    AppLanguage.en: 'Clans',
    AppLanguage.fr: 'Clans',
  },
  'tower_group_kit': {
    AppLanguage.en: 'Starting kit',
    AppLanguage.fr: 'Équipement de départ',
  },
  'tower_unlock_flame_die': {
    AppLanguage.en: 'Begin with a Flame Die.',
    AppLanguage.fr: 'Commencer avec un Dé de flamme.',
  },
  'tower_unlock_crows': {
    AppLanguage.en: 'Can be offered: the Salt Crows.',
    AppLanguage.fr: 'Peut être proposé : les Corneilles de Sel.',
  },
  'tower_unlock_shield_t5': {
    AppLanguage.en: 'Begin with a Knight’s Bulwark.',
    AppLanguage.fr: 'Commencer avec un Rempart du chevalier.',
  },
  'tower_unlock_cleric': {
    AppLanguage.en: 'Begin as a Kindler.',
    AppLanguage.fr: 'Commencer en Attiseur.',
  },
  'tower_unlock_tide_die': {
    AppLanguage.en: 'Begin with a Tide Die.',
    AppLanguage.fr: 'Commencer avec un Dé de marée.',
  },
  'tower_unlock_vigil': {
    AppLanguage.en: 'Can be offered: the Grey Vigil.',
    AppLanguage.fr: 'Peut être proposé : la Veille Grise.',
  },
  'tower_unlock_sword_t4': {
    AppLanguage.en: 'Begin with a Silvered Longsword.',
    AppLanguage.fr: 'Commencer avec une Épée longue argentée.',
  },
  'tower_unlock_ranger': {
    AppLanguage.en: 'Begin as a Tracker.',
    AppLanguage.fr: 'Commencer en Pisteur.',
  },
  'tower_unlock_compact': {
    AppLanguage.en: 'Can be offered: the Cinder Compact.',
    AppLanguage.fr: 'Peut être proposé : le Pacte des Cendres.',
  },
  'tower_unlock_tearglass_die': {
    AppLanguage.en: 'Begin with a Tearglass Die.',
    AppLanguage.fr: 'Commencer avec un Dé de verre-larme.',
  },
  'tower_floor_1': {
    AppLanguage.en: 'The Foot of the Stair',
    AppLanguage.fr: 'Le Pied de l’escalier',
  },
  'tower_floor_2': {
    AppLanguage.en: 'Ash Landing',
    AppLanguage.fr: 'Le Palier de cendre',
  },
  'tower_floor_3': {
    AppLanguage.en: 'The Wet Steps',
    AppLanguage.fr: 'Les Marches mouillées',
  },
  'tower_floor_4': {
    AppLanguage.en: 'Cinder Turn',
    AppLanguage.fr: 'Le Tournant des braises',
  },
  'tower_floor_5': {
    AppLanguage.en: 'The Half-Lit Flight',
    AppLanguage.fr: 'La Volée mi-éclairée',
  },
  'tower_floor_6': {
    AppLanguage.en: 'Rope and Rust',
    AppLanguage.fr: 'Corde et rouille',
  },
  'tower_floor_7': {
    AppLanguage.en: 'The Sallow Landing',
    AppLanguage.fr: 'Le Palier blême',
  },
  'tower_floor_8': {
    AppLanguage.en: 'The Drip Hall',
    AppLanguage.fr: 'La Salle des gouttes',
  },
  'tower_floor_9': {
    AppLanguage.en: 'The Last Low Step',
    AppLanguage.fr: 'La Dernière Marche basse',
  },
  'tower_floor_10': {
    AppLanguage.en: 'The Gatehouse',
    AppLanguage.fr: 'La Loge du portier',
  },
  'tower_floor_11': {
    AppLanguage.en: 'The Long Gallery',
    AppLanguage.fr: 'La Longue Galerie',
  },
  'tower_floor_12': {
    AppLanguage.en: 'Hall of Hooks',
    AppLanguage.fr: 'La Salle des crochets',
  },
  'tower_floor_13': {
    AppLanguage.en: 'The Salt Corridor',
    AppLanguage.fr: 'Le Couloir de sel',
  },
  'tower_floor_14': {
    AppLanguage.en: 'Candle Row',
    AppLanguage.fr: 'La Rangée de chandelles',
  },
  'tower_floor_15': {
    AppLanguage.en: 'The Cold Hearth',
    AppLanguage.fr: 'L’Âtre froid',
  },
  'tower_floor_16': {
    AppLanguage.en: 'The Tally Room',
    AppLanguage.fr: 'La Salle des comptes',
  },
  'tower_floor_17': {
    AppLanguage.en: 'The Flooded Hall',
    AppLanguage.fr: 'La Salle inondée',
  },
  'tower_floor_18': {
    AppLanguage.en: 'The Quiet Chapel',
    AppLanguage.fr: 'La Chapelle muette',
  },
  'tower_floor_19': {
    AppLanguage.en: 'The Narrow Door',
    AppLanguage.fr: 'La Porte étroite',
  },
  'tower_floor_20': {
    AppLanguage.en: 'The Great Hall',
    AppLanguage.fr: 'La Grande Salle',
  },
  'tower_floor_21': {
    AppLanguage.en: 'The Bell Stair',
    AppLanguage.fr: 'L’Escalier des cloches',
  },
  'tower_floor_22': {
    AppLanguage.en: 'The Lamp Ledge',
    AppLanguage.fr: 'La Corniche des lampes',
  },
  'tower_floor_23': {
    AppLanguage.en: 'The Windward Steps',
    AppLanguage.fr: 'Les Marches au vent',
  },
  'tower_floor_24': {
    AppLanguage.en: 'Grey Battlements',
    AppLanguage.fr: 'Les Créneaux gris',
  },
  'tower_floor_25': {
    AppLanguage.en: 'The Open Roof',
    AppLanguage.fr: 'Le Toit ouvert',
  },
  'tower_floor_26': {
    AppLanguage.en: 'The Thin Air',
    AppLanguage.fr: 'L’Air mince',
  },
  'tower_floor_27': {
    AppLanguage.en: 'The Last Rail',
    AppLanguage.fr: 'La Dernière Rampe',
  },
  'tower_floor_28': {
    AppLanguage.en: 'The Lantern Gallery',
    AppLanguage.fr: 'La Galerie de la lanterne',
  },
  'tower_floor_29': {
    AppLanguage.en: 'The Top Stair',
    AppLanguage.fr: 'La Dernière Volée',
  },
  'tower_floor_30': {
    AppLanguage.en: 'The Summit',
    AppLanguage.fr: 'Le Sommet',
  },
  'tower_boss_line_10': {
    AppLanguage.en:
        'He holds the gatehouse in the name of a pact sealed in blood.',
    AppLanguage.fr: 'Il tient la loge au nom d’un pacte scellé dans le sang.',
  },
  'tower_boss_line_20': {
    AppLanguage.en:
        'It keeps the Great Hall under sand, one eye still lit, and asks only that you do not stop.',
    AppLanguage.fr:
        'Il garde la Grande Salle sous le sable, un œil encore allumé, et ne demande qu’une chose\u00a0: que vous ne vous arrêtiez pas.',
  },
  'tower_boss_line_30': {
    AppLanguage.en:
        'The stair climbs through its empty chest, and the sand has not stopped pouring.',
    AppLanguage.fr:
        'L’escalier monte dans sa poitrine vide, et le sable n’a pas cessé de couler.',
  },
  'tower_band_1': {
    AppLanguage.en: 'The Lower Stairs',
    AppLanguage.fr: 'Les Escaliers bas',
  },
  'tower_band_2': {
    AppLanguage.en: 'The Middle Halls',
    AppLanguage.fr: 'Les Salles du milieu',
  },
  'tower_band_3': {
    AppLanguage.en: 'The Crown',
    AppLanguage.fr: 'La Couronne',
  },
  'tower_fight': {
    AppLanguage.en: 'Fight',
    AppLanguage.fr: 'Combattre',
  },
  // The Green Descent's map (Maps).
  'descent_title': {
    AppLanguage.en: 'The Green Descent',
    AppLanguage.fr: 'La Descente verte',
  },
  // The Green Descent's sign on the Tower's door, closed until the first win
  // (#1875; the words are Narrative's).
  'descent_locked_line': {
    AppLanguage.en: 'Opens after your first win of the Tower.',
    AppLanguage.fr: 'S’ouvre après votre première victoire.',
  },
  'descent_locked_tap': {
    AppLanguage.en: 'Win the Tower once, and another way opens.',
    AppLanguage.fr: 'Gagnez la Tour une fois, et une autre voie s’ouvre.',
  },
  // The Green Descent's entry and its run screen (UX-2).
  'armour_meter_setting_title': {
    AppLanguage.en: 'Try the armour meter',
    AppLanguage.fr: 'Essayer la jauge d’armure',
  },
  'armour_meter_setting_desc': {
    AppLanguage.en:
        'Armour becomes a meter that every blow drains first, then your health. Tower and story fights. A climb already under way keeps its rules.',
    AppLanguage.fr:
        'L’armure devient une jauge que chaque coup vide d’abord, puis votre santé. Combats de la Tour et de l’histoire. Une ascension en cours garde ses règles.',
  },
  'armour_meter_tip': {
    AppLanguage.en:
        'Your armour meter: every blow drains it first. The number after the arrow is what is left once the blows read this round have landed.',
    AppLanguage.fr:
        'Votre jauge d’armure\u00a0: chaque coup la vide d’abord. Le nombre après la flèche est ce qu’il en restera une fois les coups lus ce tour portés.',
  },
  'armour_flat_tip': {
    AppLanguage.en: 'Your armour: it cuts every blow by this much.',
    AppLanguage.fr: 'Votre armure\u00a0: elle réduit chaque coup d’autant.',
  },
  'armour_guard_tip': {
    AppLanguage.en: 'The guard it has up: it soaks your next blows first.',
    AppLanguage.fr:
        'La garde qu’il a levée\u00a0: elle absorbe vos prochains coups d’abord.',
  },
  'descent_start_line': {
    AppLanguage.en:
        'No stairs: a map of {max} depths, and a way down chosen at each fork.',
    AppLanguage.fr:
        'Pas d’escalier\u00a0: une carte de {max} profondeurs, et un chemin choisi à chaque embranchement.',
  },
  'descent_start': {
    AppLanguage.en: 'Go down',
    AppLanguage.fr: 'Descendre',
  },
  'descent_depth_short': {
    AppLanguage.en: 'Depth {n} of {max}',
    AppLanguage.fr: 'Profondeur {n} sur {max}',
  },
  // Each choice of a Descent stop: what it does (under its button) and what
  // it did (under the stop's result), with the figures read from
  // descent_stops.dart (2.10.451, #1761, Narrative's words). The Hex lines
  // (inscription, fig fruit) show only with descentHexWordsOn (#1757).
  'descent_rest_effect_0': {
    AppLanguage.en: 'Heals {n}% of your health.',
    AppLanguage.fr: 'Rend {n}\u00a0% de votre santé.',
  },
  'descent_rest_outcome_0': {
    AppLanguage.en: 'You heal {n}%.',
    AppLanguage.fr: 'Vous récupérez {n}\u00a0% de santé.',
  },
  'descent_rest_effect_1': {
    AppLanguage.en: '+1 to a stat of your calling.',
    AppLanguage.fr: '+1 à une caractéristique de votre vocation.',
  },
  'descent_rest_outcome_1': {
    AppLanguage.en: '+1 {stat}.',
    AppLanguage.fr: '+1 {stat}.',
  },
  'descent_shop_effect_0': {
    AppLanguage.en: 'Opens the merchant.',
    AppLanguage.fr: 'Ouvre le marchand.',
  },
  'descent_treasure_effect_0': {
    AppLanguage.en: 'Its spoils, no fight.',
    AppLanguage.fr: 'Son butin, sans combat.',
  },
  'descent_lost_path_effect_0': {
    AppLanguage.en: 'Switches to another branch of this depth.',
    AppLanguage.fr: 'Vous fait changer de branche à cette profondeur.',
  },
  'descent_lost_path_outcome_0': {
    AppLanguage.en: 'You are on another branch.',
    AppLanguage.fr: 'Vous voilà sur une autre branche.',
  },
  'descent_lost_path_effect_1': {
    AppLanguage.en: 'Moves on, and costs {n}% of your health.',
    AppLanguage.fr: 'Vous fait avancer, et coûte {n}\u00a0% de votre santé.',
  },
  'descent_lost_path_outcome_1': {
    AppLanguage.en: 'You lose {n}% health.',
    AppLanguage.fr: 'Vous perdez {n}\u00a0% de santé.',
  },
  'descent_collapse_effect_0': {
    AppLanguage.en:
        'A Dexterity check: pass and you go on; fail and you fall a depth, hurt.',
    AppLanguage.fr:
        'Une épreuve de Dextérité\u00a0: réussie, vous avancez\u00a0; ratée, vous tombez d’une profondeur, blessé.',
  },
  'descent_collapse_outcome_pass_0': {
    AppLanguage.en: 'Nothing lost.',
    AppLanguage.fr: 'Rien de perdu.',
  },
  'descent_collapse_outcome_fail_0': {
    AppLanguage.en: 'You fall a depth and lose {n}% health.',
    AppLanguage.fr:
        'Vous tombez d’une profondeur et perdez {n}\u00a0% de santé.',
  },
  'descent_collapse_effect_1': {
    AppLanguage.en: 'You fall a depth and lose {n}% of your health.',
    AppLanguage.fr:
        'Vous tombez d’une profondeur et perdez {n}\u00a0% de santé.',
  },
  'descent_collapse_outcome_1': {
    AppLanguage.en: 'You lose {n}% health.',
    AppLanguage.fr: 'Vous perdez {n}\u00a0% de santé.',
  },
  'descent_inscription_effect_0': {
    AppLanguage.en: 'A test of Intelligence.',
    AppLanguage.fr: 'Une épreuve d’Intelligence.',
  },
  'descent_inscription_outcome_pass_0': {
    AppLanguage.en: 'You learn something: +1 {stat}.',
    AppLanguage.fr: 'Vous apprenez quelque chose\u00a0: +1 {stat}.',
  },
  'descent_inscription_outcome_fail_0': {
    AppLanguage.en: 'You are Hexed: the next foes are tougher.',
    AppLanguage.fr:
        'Mauvais sort\u00a0: les prochains adversaires sont plus coriaces.',
  },
  'descent_inscription_effect_1': {
    AppLanguage.en: 'Nothing happens.',
    AppLanguage.fr: 'Rien ne se passe.',
  },
  'descent_inscription_outcome_1': {
    AppLanguage.en: 'Nothing changes.',
    AppLanguage.fr: 'Rien ne change.',
  },
  'descent_fig_fruit_effect_0': {
    AppLanguage.en: 'It may feed you.',
    AppLanguage.fr: 'Il peut vous nourrir.',
  },
  'descent_fig_fruit_outcome_fed_0': {
    AppLanguage.en: 'You heal {n}%.',
    AppLanguage.fr: 'Vous récupérez {n}\u00a0% de santé.',
  },
  'descent_fig_fruit_outcome_hexed_0': {
    AppLanguage.en: 'You are Hexed: the next foes are tougher.',
    AppLanguage.fr:
        'Mauvais sort\u00a0: les prochains adversaires sont plus coriaces.',
  },
  'descent_fig_fruit_effect_1': {
    AppLanguage.en: '+1 potion.',
    AppLanguage.fr: '+1 potion.',
  },
  'descent_fig_fruit_outcome_1': {
    AppLanguage.en: 'You keep 1 potion.',
    AppLanguage.fr: 'Vous gardez 1 potion.',
  },
  'descent_fig_fruit_effect_2': {
    AppLanguage.en: 'Nothing happens.',
    AppLanguage.fr: 'Rien ne se passe.',
  },
  'descent_fig_fruit_outcome_2': {
    AppLanguage.en: 'Nothing changes.',
    AppLanguage.fr: 'Rien ne change.',
  },
  'descent_bridge_effect_0': {
    AppLanguage.en:
        'A Dexterity check: pass and nothing is lost; fail and you lose {n}% of your health.',
    AppLanguage.fr:
        'Une épreuve de Dextérité\u00a0: réussie, rien n’est perdu\u00a0; ratée, vous perdez {n}\u00a0% de santé.',
  },
  'descent_bridge_outcome_pass_0': {
    AppLanguage.en: 'Nothing lost.',
    AppLanguage.fr: 'Rien de perdu.',
  },
  'descent_bridge_outcome_fail_0': {
    AppLanguage.en: 'You lose {n}% health.',
    AppLanguage.fr: 'Vous perdez {n}\u00a0% de santé.',
  },
  'descent_bridge_effect_1': {
    AppLanguage.en: 'Back to another way down; no cost.',
    AppLanguage.fr: 'Retour vers un autre chemin\u00a0; sans coût.',
  },
  'descent_bridge_outcome_1': {
    AppLanguage.en: 'You are on another branch.',
    AppLanguage.fr: 'Vous voilà sur une autre branche.',
  },
  'descent_den_effect_0': {
    AppLanguage.en: 'A potion waits on the next depth.',
    AppLanguage.fr: 'Une potion vous attend à la profondeur suivante.',
  },
  'descent_den_outcome_0': {
    AppLanguage.en: 'A potion waits below.',
    AppLanguage.fr: 'Une potion vous attend plus bas.',
  },
  'descent_den_effect_1': {
    AppLanguage.en: '{n} coins, then the mother’s fight.',
    AppLanguage.fr: '{n} pièces, puis le combat contre la mère.',
  },
  'descent_den_outcome_1': {
    AppLanguage.en: 'You take {n} coins; the mother comes.',
    AppLanguage.fr: 'Vous prenez {n} pièces\u00a0; la mère arrive.',
  },
  // The camp's trade and the pool's word wait on the landing below until
  // 452 opens them at once; Narrative's 452 lines are in section E of
  // docs/proposals/green-descent-words.md.
  'descent_camp_effect_0': {
    AppLanguage.en: 'A small shop on the depth below.',
    AppLanguage.fr: 'Une petite échoppe à la profondeur du dessous.',
  },
  'descent_camp_outcome_0': {
    AppLanguage.en: 'A trader waits below.',
    AppLanguage.fr: 'Un marchand vous attend plus bas.',
  },
  'descent_camp_effect_1': {
    AppLanguage.en: '{n} potions, then their owners’ fight.',
    AppLanguage.fr: '{n} potions, puis le combat contre leurs propriétaires.',
  },
  'descent_camp_outcome_1': {
    AppLanguage.en: 'You take {n} potions; their owners come.',
    AppLanguage.fr:
        'Vous prenez {n} potions\u00a0; leurs propriétaires arrivent.',
  },
  'descent_pool_effect_0': {
    AppLanguage.en: 'Heals {n}% of your health.',
    AppLanguage.fr: 'Rend {n}\u00a0% de votre santé.',
  },
  'descent_pool_outcome_0': {
    AppLanguage.en: 'You heal {n}%.',
    AppLanguage.fr: 'Vous récupérez {n}\u00a0% de santé.',
  },
  'descent_pool_effect_1': {
    AppLanguage.en: 'A Bargain on the depth below.',
    AppLanguage.fr: 'Un marché à la profondeur du dessous.',
  },
  'descent_pool_outcome_1': {
    AppLanguage.en: 'A Bargain waits below.',
    AppLanguage.fr: 'Un marché vous attend plus bas.',
  },
  'descent_pool_effect_2': {
    AppLanguage.en: 'Nothing happens.',
    AppLanguage.fr: 'Rien ne se passe.',
  },
  'descent_pool_outcome_2': {
    AppLanguage.en: 'Nothing changes.',
    AppLanguage.fr: 'Rien ne change.',
  },
  'descent_seed_effect_0': {
    AppLanguage.en: '{n} coins, {d} depths below.',
    AppLanguage.fr: '{n} pièces, {d} profondeurs plus bas.',
  },
  'descent_seed_outcome_0': {
    AppLanguage.en: 'You will find {n} coins, {d} depths down.',
    AppLanguage.fr: 'Vous trouverez {n} pièces, {d} profondeurs plus bas.',
  },
  'descent_seed_effect_1': {
    AppLanguage.en: '1 antidote.',
    AppLanguage.fr: '1 antidote.',
  },
  'descent_seed_outcome_1': {
    AppLanguage.en: 'You keep 1 antidote.',
    AppLanguage.fr: 'Vous gardez 1 antidote.',
  },
  'descent_diary_effect_0': {
    AppLanguage.en: 'Heals {n}% of your health.',
    AppLanguage.fr: 'Rend {n}\u00a0% de votre santé.',
  },
  'descent_diary_outcome_0': {
    AppLanguage.en: 'You heal {n}%.',
    AppLanguage.fr: 'Vous récupérez {n}\u00a0% de santé.',
  },
  'descent_diary_effect_1': {
    AppLanguage.en: '{n} coins, sold below.',
    AppLanguage.fr: '{n} pièces, vendu plus bas.',
  },
  'descent_diary_outcome_1': {
    AppLanguage.en: 'You gain {n} coins.',
    AppLanguage.fr: 'Vous gagnez {n} pièces.',
  },
  // The Tower's words a Green Descent says its own way (2.10.451, #1760,
  // Narrative's words; read through descent_words.dart).
  'descent_hint_people': {
    AppLanguage.en: 'Who goes down?',
    AppLanguage.fr: 'Qui descend\u00a0?',
  },
  'descent_heat_plain': {
    AppLanguage.en: 'The plain descent',
    AppLanguage.fr: 'La descente simple',
  },
  'descent_heat_plain_line': {
    AppLanguage.en: 'Today’s descent, as the green made it.',
    AppLanguage.fr: 'La descente du jour, telle que la verdure l’a faite.',
  },
  'descent_heat_locked': {
    AppLanguage.en: 'Reach the bottom ({heat}) to open',
    AppLanguage.fr: 'Atteignez le fond ({heat}) pour ouvrir',
  },
  'descent_carte_locked': {
    AppLanguage.en: 'Win the Descent ({heat}) to open this.',
    AppLanguage.fr: 'Gagnez la Descente ({heat}) pour l’ouvrir.',
  },
  'descent_heat_flame_line': {
    AppLanguage.en:
        'You recover less after a depth, and Elites turn up more often in the lower depths.',
    AppLanguage.fr:
        'Vous récupérez moins après une profondeur, et les Élites se montrent plus souvent dans les profondeurs basses.',
  },
  'descent_heat_pyre_line': {
    AppLanguage.en: 'Some depths give nothing now, and foes are tougher below.',
    AppLanguage.fr:
        'Certaines profondeurs ne donnent plus rien, et les adversaires sont plus coriaces en bas.',
  },
  'descent_heat_ash_line': {
    AppLanguage.en:
        'The lower depths are fiercer still, and a gift turns the rival clans harder against you.',
    AppLanguage.fr:
        'Les profondeurs basses sont plus féroces encore, et un don braque plus fort les clans rivaux contre vous.',
  },
  'descent_best': {
    AppLanguage.en: 'Best depth {n}',
    AppLanguage.fr: 'Meilleure profondeur {n}',
  },
  'descent_runs_line': {
    AppLanguage.en: '{r} descents, {w} won',
    AppLanguage.fr: '{r} descentes, {w} victoires',
  },
  'descent_cleared': {
    AppLanguage.en: 'Depth {n} cleared',
    AppLanguage.fr: 'Profondeur {n} franchie',
  },
  'descent_next_loot': {
    AppLanguage.en: 'Next loot: depth {n}',
    AppLanguage.fr: 'Prochain butin\u00a0: profondeur {n}',
  },
  'descent_place_lost': {
    AppLanguage.en: '{what} is lost for the rest of the descent.',
    AppLanguage.fr: 'Vous perdez {what} pour le reste de la descente.',
  },
  'descent_gift_health': {
    AppLanguage.en: 'More health for the rest of the descent.',
    AppLanguage.fr: 'Plus de santé pour le reste de la descente.',
  },
  'descent_recap_place': {
    AppLanguage.en: 'Depth {floor} · round {round}',
    AppLanguage.fr: 'Profondeur {floor} · manche {round}',
  },
  'descent_recap_floor': {
    AppLanguage.en: 'Depth {floor}',
    AppLanguage.fr: 'Profondeur {floor}',
  },
  'descent_end_depths': {
    AppLanguage.en: 'Depths',
    AppLanguage.fr: 'Profondeurs',
  },
  'descent_death': {
    AppLanguage.en:
        'The green keeps what you could not carry. You reached depth {n}.',
    AppLanguage.fr:
        'La verdure garde ce que vous n’avez pu porter. Vous avez atteint la profondeur {n}.',
  },
  'descent_victory': {
    AppLanguage.en:
        'The Heart. Nothing below it, and the whole way down behind you.',
    AppLanguage.fr:
        'Le Cœur. Rien en dessous, et toute la descente derrière vous.',
  },
  'descent_left': {
    AppLanguage.en: 'You left the Descent at depth {n}.',
    AppLanguage.fr: 'Vous avez quitté la Descente à la profondeur {n}.',
  },
  'descent_again_other': {
    AppLanguage.en: 'Go down again, other hero',
    AppLanguage.fr: 'Redescendre, autre héros',
  },
  'descent_leave': {
    AppLanguage.en: 'Leave the Descent',
    AppLanguage.fr: 'Quitter la Descente',
  },
  'descent_leave_confirm': {
    AppLanguage.en: 'Leave the Descent? It ends and earns its marks.',
    AppLanguage.fr:
        'Quitter la Descente\u00a0? Elle s’arrête et rapporte ses marques.',
  },
  'descent_no_retreat': {
    AppLanguage.en: 'No retreat in the Descent.',
    AppLanguage.fr: 'Pas de retraite dans la Descente.',
  },
  'descent_fight_resumed_last': {
    AppLanguage.en:
        'The app was closed again: the fight starts over, with the same dice. One more close, and the descent is lost.',
    AppLanguage.fr:
        'L’application a encore été fermée\u00a0: le combat recommence, avec les mêmes dés. Une fermeture de plus, et la descente est perdue.',
  },
  'descent_fight_closed_third': {
    AppLanguage.en:
        'The app was closed mid-fight a third time: the fight is lost, and the descent ends.',
    AppLanguage.fr:
        'L’application a été fermée en plein combat une troisième fois\u00a0: le combat est perdu et la descente s’achève.',
  },
  'tower_merchant_title_descent': {
    AppLanguage.en: 'The Root-Chandler',
    AppLanguage.fr: 'Le Marchand de lumière',
  },
  'tower_merchant_body_descent': {
    AppLanguage.en:
        'Salves, potions, the odd boon: by candlelight, for coins. Nothing here leaves the Descent.',
    AppLanguage.fr:
        'Onguents, potions, parfois une faveur\u00a0: à la chandelle, contre des pièces. Rien ne quitte la Descente.',
  },
  'tower_merchant_leave_descent': {
    AppLanguage.en: 'Back to the way down',
    AppLanguage.fr: 'Retour au chemin',
  },
  'tower_market_smith_later_descent': {
    AppLanguage.en: 'Closed until depth {n}',
    AppLanguage.fr: 'Fermé jusqu’à la profondeur {n}',
  },
  'tower_bargain_broker_body_descent': {
    AppLanguage.en:
        'A Crow factor with a ladle and a long ledger. He prices blood by the cup and swears it is the only honest coin on the way down.\nPrice: {cost}. In return: {gain}.',
    AppLanguage.fr:
        'Un facteur des Corneilles de Sel, une louche à la main, un long registre sous le bras. Il compte le sang à la coupe et jure que c’est la seule monnaie honnête du chemin vers le bas.\nPrix\u00a0: {cost}. En échange\u00a0: {gain}.',
  },
  'tower_bargain_broker_cost_text_descent': {
    AppLanguage.en: '{n} less maximum health, for the descent',
    AppLanguage.fr: '{n} de santé maximale en moins, pour la descente',
  },
  'tower_bargain_croupier_gain_text_descent': {
    AppLanguage.en: '+1 {stat}, for the descent',
    AppLanguage.fr: '+1 {stat}, pour la descente',
  },
  'tower_bargain_courtier_body_descent': {
    AppLanguage.en:
        'A courtier of the Mire waits on the landing, perfectly polite. He will lend you strength now, and write down, in a very fine hand, what the way down will want back.\nPrice: {cost}. In return: {gain}.',
    AppLanguage.fr:
        'Un courtisan des Cours du Marais attend sur le palier, d’une politesse parfaite. Il vous prête de la force dès maintenant et note, d’une écriture très fine, ce que le chemin voudra en retour.\nPrix\u00a0: {cost}. En échange\u00a0: {gain}.',
  },
  'tower_bargain_courtier_gain_text_descent': {
    AppLanguage.en: '{n} more maximum health, for the descent',
    AppLanguage.fr: '{n} de santé maximale en plus, pour la descente',
  },
  'tower_bargain_body_descent': {
    AppLanguage.en:
        'He enters some of your health in his ledger, and a point where you strike, until the descent ends.',
    AppLanguage.fr:
        'Il inscrit dans son registre un peu de votre santé, et un point là où vous frappez, jusqu’à la fin de la descente.',
  },
  'tower_bargain_gain_text_descent': {
    AppLanguage.en: '+1 {stat}, for the descent',
    AppLanguage.fr: '+1 {stat}, pour la descente',
  },
  'tower_bargain_cost_text_descent': {
    AppLanguage.en: '{n} less maximum health, for the descent',
    AppLanguage.fr: '{n} de santé maximale en moins, pour la descente',
  },
  'descent_stop_continue': {
    AppLanguage.en: 'Go on down',
    AppLanguage.fr: 'Continuer la descente',
  },
  'descent_fever': {
    AppLanguage.en: 'Fever',
    AppLanguage.fr: 'Fièvre',
  },
  'descent_depth_of': {
    AppLanguage.en: 'DEPTH {n} OF {max}',
    AppLanguage.fr: 'PROFONDEUR {n} SUR {max}',
  },
  'descent_ways': {
    AppLanguage.en: '{n} WAYS DOWN',
    AppLanguage.fr: '{n} CHEMINS VERS LE BAS',
  },
  'descent_one_way': {
    AppLanguage.en: 'ONE WAY DOWN',
    AppLanguage.fr: 'UN SEUL CHEMIN VERS LE BAS',
  },
  'descent_then': {
    AppLanguage.en: 'then',
    AppLanguage.fr: 'puis',
  },
  'descent_go': {
    AppLanguage.en: 'Go down',
    AppLanguage.fr: 'Descendre',
  },
  'descent_open_map': {
    AppLanguage.en: 'Open the whole map',
    AppLanguage.fr: 'Ouvrir toute la carte',
  },
  'descent_route': {
    AppLanguage.en: 'The route down',
    AppLanguage.fr: 'Le chemin de la descente',
  },
  'descent_tap_node': {
    AppLanguage.en: 'Tap a place to see what it holds.',
    AppLanguage.fr: 'Touchez un lieu pour voir ce qu’il renferme.',
  },
  'descent_kind_fight': {
    AppLanguage.en: 'Fight',
    AppLanguage.fr: 'Combat',
  },
  'descent_kind_elite': {
    AppLanguage.en: 'Elite',
    AppLanguage.fr: 'Élite',
  },
  'descent_kind_event': {
    AppLanguage.en: 'Event',
    AppLanguage.fr: 'Événement',
  },
  'descent_kind_rest': {
    AppLanguage.en: 'Rest',
    AppLanguage.fr: 'Repos',
  },
  'descent_kind_shop': {
    AppLanguage.en: 'Market',
    AppLanguage.fr: 'Étal',
  },
  'descent_kind_treasure': {
    AppLanguage.en: 'Treasure',
    AppLanguage.fr: 'Trésor',
  },
  'descent_kind_gate': {
    AppLanguage.en: 'Gate',
    AppLanguage.fr: 'Porte',
  },
  'descent_kind_midBoss': {
    AppLanguage.en: 'The Deep Hall',
    AppLanguage.fr: 'La Salle profonde',
  },
  'descent_kind_heart': {
    AppLanguage.en: 'The Heart',
    AppLanguage.fr: 'Le Cœur',
  },
  // The Green Descent's stops (Descent PR 5, descent_stops.dart): the ten
  // events (Narrative's text, docs/proposals/descent-events.md) and the
  // rest, shop and treasure (Core's drafts, Narrative to word).
  'descent_lost_path_title': {
    AppLanguage.en: 'Lost path',
    AppLanguage.fr: 'Chemin perdu',
  },
  'descent_lost_path_scene': {
    AppLanguage.en:
        'The way you took is not the way you chose. The stair has bent, or you have.',
    AppLanguage.fr:
        'Le chemin que vous avez pris n’est pas celui que vous aviez choisi. L’escalier a tourné, ou vous.',
  },
  'descent_lost_path_choice_0': {
    AppLanguage.en: 'Go on',
    AppLanguage.fr: 'Continuer',
  },
  'descent_lost_path_result_0': {
    AppLanguage.en:
        'You come out on a branch you did not mean to take. It is, at least, a way down.',
    AppLanguage.fr:
        'Vous débouchez sur une branche que vous ne visiez pas. C’est, au moins, un chemin vers le bas.',
  },
  'descent_lost_path_choice_1': {
    AppLanguage.en: 'Go back',
    AppLanguage.fr: 'Revenir sur vos pas',
  },
  'descent_lost_path_result_1': {
    AppLanguage.en:
        'You retrace it, and lose time. The stair is patient; you are not.',
    AppLanguage.fr:
        'Vous refaites le trajet et perdez du temps. L’escalier est patient. Pas vous.',
  },
  'descent_collapse_title': {
    AppLanguage.en: 'Collapsing floor',
    AppLanguage.fr: 'Plancher qui cède',
  },
  'descent_collapse_scene': {
    AppLanguage.en: 'The floor remembers it was only ever a ceiling. It gives.',
    AppLanguage.fr:
        'Le plancher se souvient qu’il n’a jamais été qu’un plafond. Il cède.',
  },
  'descent_collapse_choice_0': {
    AppLanguage.en: 'Leap for the edge',
    AppLanguage.fr: 'Bondir vers le bord',
  },
  'descent_collapse_pass_0': {
    AppLanguage.en: 'You catch the lip and haul yourself out.',
    AppLanguage.fr: 'Vous agrippez le rebord et vous hissez dehors.',
  },
  'descent_collapse_fail_0': {
    AppLanguage.en: 'You fall to the next depth, bruised.',
    AppLanguage.fr: 'Vous tombez d’un cran, et le choc se paie.',
  },
  'descent_collapse_choice_1': {
    AppLanguage.en: 'Let it fall',
    AppLanguage.fr: 'Vous laisser tomber',
  },
  'descent_collapse_result_1': {
    AppLanguage.en: 'You drop a depth, hurt but quicker.',
    AppLanguage.fr:
        'Vous chutez d’un cran : un choc, mais un chemin plus court.',
  },
  'descent_inscription_title': {
    AppLanguage.en: 'Titan inscription',
    AppLanguage.fr: 'Inscription titanesque',
  },
  'descent_inscription_scene': {
    AppLanguage.en:
        'A wall of letters taller than a house, cut by something that never needed a ladder.',
    AppLanguage.fr:
        'Un mur de lettres plus haut qu’une maison, gravé par quelque chose qui n’a jamais eu besoin d’échelle.',
  },
  'descent_inscription_choice_0': {
    AppLanguage.en: 'Read it',
    AppLanguage.fr: 'La lire',
  },
  'descent_inscription_pass_0': {
    AppLanguage.en: 'One line comes clear and stays with you.',
    AppLanguage.fr: 'Une ligne se fait claire et reste avec vous.',
  },
  'descent_inscription_fail_0': {
    AppLanguage.en: 'It reads you back.',
    AppLanguage.fr: 'C’est elle qui vous lit.',
  },
  'descent_inscription_choice_1': {
    AppLanguage.en: 'Leave it',
    AppLanguage.fr: 'La laisser',
  },
  'descent_inscription_result_1': {
    AppLanguage.en: 'Some walls are not for reading.',
    AppLanguage.fr: 'Certains murs ne sont pas faits pour être lus.',
  },
  'descent_fig_fruit_title': {
    AppLanguage.en: 'Strangler-fig fruit',
    AppLanguage.fr: 'Fruit du figuier',
  },
  'descent_fig_fruit_scene': {
    AppLanguage.en:
        'The fig bears fruit, heavy and bright. Nothing else down here looks so well fed.',
    AppLanguage.fr:
        'Le figuier porte un fruit lourd et luisant. Rien d’autre, ici-bas, n’a l’air si bien nourri.',
  },
  'descent_fig_fruit_choice_0': {
    AppLanguage.en: 'Eat it',
    AppLanguage.fr: 'Le manger',
  },
  'descent_fig_fruit_result_0': {
    AppLanguage.en:
        'It feeds you, or it does not. The fig keeps its own counsel.',
    AppLanguage.fr:
        'Il vous nourrit, ou non. Le figuier garde ses idées pour lui.',
  },
  'descent_fig_fruit_choice_1': {
    AppLanguage.en: 'Wrap it in a leaf',
    AppLanguage.fr: 'L’envelopper dans une feuille',
  },
  'descent_fig_fruit_result_1': {
    AppLanguage.en: 'You carry it for later. It is warm.',
    AppLanguage.fr: 'Vous le gardez pour plus tard. Il est tiède.',
  },
  'descent_fig_fruit_choice_2': {
    AppLanguage.en: 'Pass',
    AppLanguage.fr: 'Passer',
  },
  'descent_fig_fruit_result_2': {
    AppLanguage.en: 'Fed things are not always friends.',
    AppLanguage.fr: 'Ce qui est bien nourri n’est pas toujours un ami.',
  },
  'descent_bridge_title': {
    AppLanguage.en: 'Rope bridge',
    AppLanguage.fr: 'Pont de cordes',
  },
  'descent_bridge_scene': {
    AppLanguage.en:
        'A bridge of rope and root across a hollow. Someone mended it recently, or cut it recently.',
    AppLanguage.fr:
        'Un pont de cordes et de racines au-dessus d’un vide. Quelqu’un l’a réparé récemment, ou coupé récemment.',
  },
  'descent_bridge_choice_0': {
    AppLanguage.en: 'Cross',
    AppLanguage.fr: 'Traverser',
  },
  'descent_bridge_pass_0': {
    AppLanguage.en: 'It holds, and swings.',
    AppLanguage.fr: 'Il tient, en se balançant.',
  },
  'descent_bridge_fail_0': {
    AppLanguage.en: 'It does not.',
    AppLanguage.fr: 'Il ne tient pas.',
  },
  'descent_bridge_choice_1': {
    AppLanguage.en: 'Take another branch',
    AppLanguage.fr: 'Prendre une autre branche',
  },
  'descent_bridge_result_1': {
    AppLanguage.en: 'You turn back to a different way down.',
    AppLanguage.fr: 'Vous retournez vers un autre chemin.',
  },
  'descent_den_title': {
    AppLanguage.en: 'Beast’s den',
    AppLanguage.fr: 'Tanière',
  },
  'descent_den_scene': {
    AppLanguage.en:
        'A den among old bones, and a cub in it, asleep. The hoard lies in plain sight.',
    AppLanguage.fr:
        'Une tanière parmi de vieux os, et un petit qui y dort. Le butin est à la vue de tous.',
  },
  'descent_den_choice_0': {
    AppLanguage.en: 'Spare it',
    AppLanguage.fr: 'L’épargner',
  },
  'descent_den_result_0': {
    AppLanguage.en:
        'You leave the den as you found it. Something outside notices.',
    AppLanguage.fr:
        'Vous laissez la tanière telle que vous l’avez trouvée. Quelque chose, dehors, le remarque.',
  },
  'descent_den_choice_1': {
    AppLanguage.en: 'Take the hoard',
    AppLanguage.fr: 'Prendre le butin',
  },
  'descent_den_result_1': {
    AppLanguage.en: 'Coins, and the mother comes back.',
    AppLanguage.fr: 'Des pièces, et la mère qui revient.',
  },
  'descent_camp_title': {
    AppLanguage.en: 'Hunters’ camp',
    AppLanguage.fr: 'Camp de chasseurs',
  },
  'descent_camp_scene': {
    AppLanguage.en:
        'A camp with the fire still warm and nobody at it. Their crates stand open.',
    AppLanguage.fr:
        'Un camp au feu encore tiède, et personne devant. Leurs caisses sont ouvertes.',
  },
  'descent_camp_choice_0': {
    AppLanguage.en: 'Trade',
    AppLanguage.fr: 'Faire affaire',
  },
  'descent_camp_result_0': {
    AppLanguage.en:
        'Whoever left their prices chalked on the crates will not mind.',
    AppLanguage.fr:
        'Celui qui a laissé ses prix à la craie sur les caisses n’y verra pas d’inconvénient.',
  },
  'descent_camp_choice_1': {
    AppLanguage.en: 'Take what you can',
    AppLanguage.fr: 'Prendre ce que vous pouvez',
  },
  'descent_camp_result_1': {
    AppLanguage.en: 'Their owners come back sooner than you hoped.',
    AppLanguage.fr: 'Leurs propriétaires reviennent plus tôt que prévu.',
  },
  'descent_pool_title': {
    AppLanguage.en: 'Mirror pool',
    AppLanguage.fr: 'Bassin-miroir',
  },
  'descent_pool_scene': {
    AppLanguage.en:
        'A pool lit from below. Your reflection looks up a moment after you do.',
    AppLanguage.fr:
        'Un bassin éclairé d’en dessous. Votre reflet lève les yeux un instant après vous.',
  },
  'descent_pool_choice_0': {
    AppLanguage.en: 'Drink',
    AppLanguage.fr: 'Boire',
  },
  'descent_pool_result_0': {
    AppLanguage.en: 'The water is cold and means well.',
    AppLanguage.fr: 'L’eau est froide et ne vous veut pas de mal.',
  },
  'descent_pool_choice_1': {
    AppLanguage.en: 'Speak to it',
    AppLanguage.fr: 'Lui parler',
  },
  'descent_pool_result_1': {
    AppLanguage.en: 'It does not say what it is. It offers a trade.',
    AppLanguage.fr: 'Il ne dit pas ce qu’il est. Il propose un marché.',
  },
  'descent_pool_choice_2': {
    AppLanguage.en: 'Walk away',
    AppLanguage.fr: 'S’éloigner',
  },
  'descent_pool_result_2': {
    AppLanguage.en: 'It watches you go, and is courteous about it.',
    AppLanguage.fr: 'Il vous regarde partir, avec courtoisie.',
  },
  'descent_seed_title': {
    AppLanguage.en: 'A seed falls',
    AppLanguage.fr: 'Une graine tombe',
  },
  'descent_seed_scene': {
    AppLanguage.en:
        'Something small falls from the canopy into your hand. It is warm.',
    AppLanguage.fr:
        'Quelque chose de petit tombe de la canopée dans votre main. C’est tiède.',
  },
  'descent_seed_choice_0': {
    AppLanguage.en: 'Plant it here',
    AppLanguage.fr: 'La planter ici',
  },
  'descent_seed_result_0': {
    AppLanguage.en: 'You press it into a crack. Later, something is there.',
    AppLanguage.fr:
        'Vous l’enfoncez dans une fissure. Plus tard, quelque chose y est.',
  },
  'descent_seed_choice_1': {
    AppLanguage.en: 'Keep it',
    AppLanguage.fr: 'La garder',
  },
  'descent_seed_result_1': {
    AppLanguage.en: 'It beats very slightly, like a second pulse.',
    AppLanguage.fr: 'Elle bat à peine, comme un second pouls.',
  },
  'descent_diary_title': {
    AppLanguage.en: 'The last diary',
    AppLanguage.fr: 'Le dernier journal',
  },
  'descent_diary_scene': {
    AppLanguage.en:
        'A diary under a stone, its pages swollen with damp. The last entry stops mid-word.',
    AppLanguage.fr:
        'Un journal sous une pierre, aux pages gonflées d’humidité. La dernière entrée s’arrête au milieu d’un mot.',
  },
  'descent_diary_choice_0': {
    AppLanguage.en: 'Read the last page',
    AppLanguage.fr: 'Lire la dernière page',
  },
  'descent_diary_result_0': {
    AppLanguage.en:
        'A warning and a debt, in someone else’s hand. By the time you have read them, you have caught your breath.',
    AppLanguage.fr:
        'Un avertissement et une dette, de la main d’un autre. Le temps de les lire, vous avez repris souffle.',
  },
  'descent_diary_choice_1': {
    AppLanguage.en: 'Take the book',
    AppLanguage.fr: 'Prendre le livre',
  },
  'descent_diary_result_1': {
    AppLanguage.en:
        'You sell it on the landing below. The Vigil would have counted the dead in it; the Crows price it by the page.',
    AppLanguage.fr:
        'Vous le vendez sur le palier du dessous. La Veille y aurait compté ses morts\u00a0; les Corneilles le payent à la page.',
  },
  'descent_rest_title': {
    AppLanguage.en: 'A dry hollow',
    AppLanguage.fr: 'Un creux au sec',
  },
  'descent_rest_scene': {
    AppLanguage.en:
        'Roots arch over a patch of dry ground. Nothing here is hunting.',
    AppLanguage.fr:
        'Des racines forment une voûte sur un coin de terre sèche. Rien ici ne chasse.',
  },
  'descent_rest_choice_0': {
    AppLanguage.en: 'Rest',
    AppLanguage.fr: 'Vous reposer',
  },
  'descent_rest_result_0': {
    AppLanguage.en: 'You sleep, and your strength comes back.',
    AppLanguage.fr: 'Vous dormez, et les forces reviennent.',
  },
  'descent_rest_choice_1': {
    AppLanguage.en: 'Train',
    AppLanguage.fr: 'Vous entraîner',
  },
  'descent_rest_result_1': {
    AppLanguage.en: 'You work the stiffness out. Something stays sharper.',
    AppLanguage.fr: 'Vous chassez la raideur. Quelque chose reste plus vif.',
  },
  'descent_shop_title': {
    AppLanguage.en: 'A trader among the roots',
    AppLanguage.fr: 'Un marchand parmi les racines',
  },
  'descent_shop_scene': {
    AppLanguage.en: 'Someone has set out wares on a fallen trunk, and waits.',
    AppLanguage.fr:
        'Quelqu’un a disposé ses marchandises sur un tronc tombé, et attend.',
  },
  'descent_shop_choice_0': {
    AppLanguage.en: 'Go in',
    AppLanguage.fr: 'Approcher',
  },
  'descent_treasure_title': {
    AppLanguage.en: 'A cache',
    AppLanguage.fr: 'Une cache',
  },
  'descent_treasure_scene': {
    AppLanguage.en:
        'A bundle wedged in the roots, left by someone who meant to come back.',
    AppLanguage.fr:
        'Un paquet coincé dans les racines, laissé par quelqu’un qui comptait revenir.',
  },
  'descent_treasure_choice_0': {
    AppLanguage.en: 'Open it',
    AppLanguage.fr: 'L’ouvrir',
  },
  'tower_floor_boss': {
    AppLanguage.en: 'FLOOR {n} · BOSS',
    AppLanguage.fr: 'ÉTAGE {n} · BOSS',
  },
  'tower_floor_warden': {
    AppLanguage.en: 'FLOOR {n} · WARDEN',
    AppLanguage.fr: 'ÉTAGE {n} · GARDIEN',
  },
  // A descent's gates (#1778; Narrative's words).
  'descent_floor_boss': {
    AppLanguage.en: 'DEPTH {n} · BOSS',
    AppLanguage.fr: 'PROFONDEUR {n} · BOSS',
  },
  'descent_floor_warden': {
    AppLanguage.en: 'DEPTH {n} · WARDEN',
    AppLanguage.fr: 'PROFONDEUR {n} · GARDIEN',
  },
  'descent_arrival_warden_line': {
    AppLanguage.en: 'A Warden guards the way down: a long, hard fight.',
    AppLanguage.fr:
        'Un gardien barre la descente\u00a0: un combat long et rude.',
  },
  'descent_boss_line_12': {
    AppLanguage.en:
        'It keeps a shelf of Titan bone, and has counted you since the first step.',
    AppLanguage.fr:
        'Il garde une terrasse d’os de Titan, et vous compte depuis le premier pas.',
  },
  // The depth-18 giant, the Root-Crowned (a gate, so the pop-in may read
  // this line in place of the shared warden line).
  'descent_boss_line_18': {
    AppLanguage.en:
        'Stone under a crown of roots, gold in every crack, only now remembering what it was.',
    AppLanguage.fr:
        'De la pierre sous une couronne de racines, de l’or dans chaque fissure, qui se souvient à peine de ce qu’il fut.',
  },
  'descent_boss_line_24': {
    AppLanguage.en:
        'He tends the roots where the way down ends, and asks only that you do not tread on them.',
    AppLanguage.fr:
        'Il soigne les racines là où le chemin descendant s’arrête, et ne demande qu’une chose\u00a0: que vous ne les piétiniez pas.',
  },
  // A pack whose every foe is an Elite (2.10.522; Narrative rewords).
  'tower_floor_elite_pack': {
    AppLanguage.en: 'Elite pack',
    AppLanguage.fr: 'Meute d’élite',
  },
  'tower_floor_elite': {
    AppLanguage.en: 'Elite',
    AppLanguage.fr: 'Élite',
  },
  'tower_foes': {
    AppLanguage.en: 'Foes',
    AppLanguage.fr: 'Adversaires',
  },
  'tower_your_health': {
    AppLanguage.en: 'Your health',
    AppLanguage.fr: 'Votre santé',
  },
  'tower_cleared': {
    AppLanguage.en: 'Floor {n} cleared',
    AppLanguage.fr: 'Étage {n} vaincu',
  },
  // A Warden beaten: what it paid (tower_warden_word.dart).
  'tower_warden_beaten': {
    AppLanguage.en: 'Warden beaten: +{coins} coins, +{marks} marks',
    AppLanguage.fr: 'Gardien vaincu\u00a0: +{coins} pièces, +{marks} marques',
  },
  'tower_warden_beaten_marks': {
    AppLanguage.en: 'Warden beaten: +{marks} marks',
    AppLanguage.fr: 'Gardien vaincu\u00a0: +{marks} marques',
  },
  'tower_boon_title': {
    AppLanguage.en: 'Your boon',
    AppLanguage.fr: 'Votre faveur',
  },
  'tower_boon_choose': {
    AppLanguage.en: 'Choose one of three',
    AppLanguage.fr: 'Choisissez-en une sur trois',
  },
  'tower_choose_one': {
    AppLanguage.en: 'Choose one reward',
    AppLanguage.fr: 'Choisissez une récompense',
  },
  // The Green Descent's own words for the spoils page and the recap hint
  // (QA's second round, finding 10).
  'descent_spoils_loot_title': {
    AppLanguage.en: 'Depth {n}: spoils',
    AppLanguage.fr: 'Profondeur {n}\u00a0: butin',
  },
  'descent_spoils_title': {
    AppLanguage.en: 'Depth {n} spoils',
    AppLanguage.fr: 'Butin de la profondeur {n}',
  },
  'descent_recap_hint_gear': {
    AppLanguage.en:
        'Your gear lagged the depths. Take and wear what they offer.',
    AppLanguage.fr:
        'Votre équipement a pris du retard sur les profondeurs. Prenez et portez ce qu\u2019elles offrent.',
  },
  'tower_spoils_title': {
    AppLanguage.en: 'Floor {n} spoils',
    AppLanguage.fr: 'Butin de l’étage {n}',
  },
  'tower_spoils_worn': {
    AppLanguage.en: 'Worn at once if it beats what you wear.',
    AppLanguage.fr: 'Porté aussitôt s’il vaut mieux que votre tenue.',
  },
  'tower_spoils_bag': {
    AppLanguage.en: 'Into the bag, for the next fights.',
    AppLanguage.fr: 'Dans le sac, pour les prochains combats.',
  },
  'tower_spoils_none': {
    AppLanguage.en: 'The floor gave nothing this time.',
    AppLanguage.fr: 'L’étage n’a rien donné cette fois.',
  },
  'tower_take': {
    AppLanguage.en: 'Take',
    AppLanguage.fr: 'Prendre',
  },
  'tower_new_stamp': {
    AppLanguage.en: 'NEW',
    AppLanguage.fr: 'NOUVEAU',
  },
  'tower_new_said': {
    AppLanguage.en: 'New',
    AppLanguage.fr: 'Nouveau',
  },
  'tower_swipe_hint': {
    AppLanguage.en: 'Tap a card, or swipe it up to take it.',
    AppLanguage.fr:
        'Touchez une carte, ou glissez-la vers le haut pour la prendre.',
  },
  'tower_refuse': {
    AppLanguage.en: 'Leave them all (+1 mark)',
    AppLanguage.fr: 'Ne rien prendre (+1 marque)',
  },
  'tower_kind_die': {
    AppLanguage.en: 'Die',
    AppLanguage.fr: 'Dé',
  },
  'tower_kind_skill': {
    AppLanguage.en: 'Skill',
    AppLanguage.fr: 'Compétence',
  },
  'tower_kind_spell': {
    AppLanguage.en: 'Spell',
    AppLanguage.fr: 'Sort',
  },
  'tower_kind_spell_mage': {AppLanguage.en: 'Spell', AppLanguage.fr: 'Sort'},
  // A skill card with no face to land on is a rank-up (v2.4.0): a skill
  // already on the die grows a rank (the fights' skill tiers).
  'tower_kind_rank_up': {
    AppLanguage.en: 'Rank up',
    AppLanguage.fr: 'Montée en rang',
  },
  // The step the card gives: the base skill is rank 1, the last rank 4
  // ("to": the pixel font has no arrow).
  'tower_rank_up_name': {
    AppLanguage.en: '{skill}: rank {from} to {to}',
    AppLanguage.fr: '{skill}\u00a0: rang {from} à {to}',
  },
  // The step alone, which leads the rank-up card's words (the name is the
  // skill; a long French name did not fit with the step in the plate).
  'tower_rank_up_step': {
    AppLanguage.en: 'Rank {from} to {to}',
    AppLanguage.fr: 'Rang {from} à {to}',
  },
  'tower_rank_up_text': {
    AppLanguage.en:
        'No free face left on your die: this skill grows a rank stronger.',
    AppLanguage.fr:
        'Plus de face libre sur votre dé\u00a0: cette compétence gagne un rang.',
  },
  // The die under a rank-up card: the faces holding the skill are lit.
  'tower_rank_die_lit': {
    AppLanguage.en: 'Your die \u00b7 the upgraded face is lit',
    AppLanguage.fr:
        'Votre d\u00e9 \u00b7 la face mont\u00e9e est \u00e9clair\u00e9e',
  },
  // A skill card's numbers for this hero (one line in bold over its words):
  // The slot n is a number, or a rank-up's "14 → 18".
  'tower_card_power_damage': {
    AppLanguage.en: 'Damage {n}',
    AppLanguage.fr: 'Dégâts {n}',
  },
  'tower_card_power_damage_all': {
    AppLanguage.en: 'Damage {n} to each foe',
    AppLanguage.fr: 'Dégâts {n} à chaque ennemi',
  },
  'tower_card_power_damage_splash': {
    AppLanguage.en: 'Damage {n}, others {m}',
    AppLanguage.fr: 'Dégâts {n}, autres {m}',
  },
  'tower_card_power_heal': {
    AppLanguage.en: 'Heals {n}',
    AppLanguage.fr: 'Soigne {n}',
  },
  'tower_card_power_mana': {
    AppLanguage.en: 'Mana +{n}',
    AppLanguage.fr: 'Mana +{n}',
  },
  'tower_card_power_mana_mage': {
    AppLanguage.en: 'Ink +{n}',
    AppLanguage.fr: 'Encre +{n}',
  },
  'tower_card_power_block': {
    AppLanguage.en: 'Block {n}',
    AppLanguage.fr: 'Parade {n}',
  },
  'tower_card_power_pierce': {
    AppLanguage.en: 'Pierces armour',
    AppLanguage.fr: 'Perce l’armure',
  },
  // A status for a single turn (the plural is face_tip_status).
  'tower_card_power_status_one': {
    AppLanguage.en: '{status} for 1 turn',
    AppLanguage.fr: '{status} pendant 1 tour',
  },
  'tower_card_power_strikes': {
    AppLanguage.en: '{n} strikes',
    AppLanguage.fr: '{n} frappes',
  },
  'tower_rank_die_damage': {
    AppLanguage.en: 'Damage {from} to {to}',
    AppLanguage.fr: 'D\u00e9g\u00e2ts {from} \u00e0 {to}',
  },
  'tower_rank_die_heal': {
    AppLanguage.en: 'Healing {from} to {to}',
    AppLanguage.fr: 'Soin {from} \u00e0 {to}',
  },
  'tower_rank_die_block': {
    AppLanguage.en: 'Block {from} to {to}',
    AppLanguage.fr: 'Blocage {from} \u00e0 {to}',
  },
  'tower_rank_die_mana': {
    AppLanguage.en: 'Mana {from} to {to}',
    AppLanguage.fr: 'Mana {from} \u00e0 {to}',
  },
  // A mage's mana is Ink in the Tower and the Descent (2.10.559).
  'tower_rank_die_mana_mage': {
    AppLanguage.en: 'Ink {from} to {to}',
    AppLanguage.fr: 'Encre {from} \u00e0 {to}',
  },
  'tower_rank_die_power': {
    AppLanguage.en: 'Power \u00d7{from} to \u00d7{to}',
    AppLanguage.fr: 'Puissance \u00d7{from} \u00e0 \u00d7{to}',
  },
  'tower_rank_die_none': {
    AppLanguage.en: 'Your die \u00b7 this skill is not on a face yet',
    AppLanguage.fr:
        'Votre d\u00e9 \u00b7 cette comp\u00e9tence n\u2019est pas encore sur une face',
  },
  // Rules 2's loot cards (Core's rules PR, placeholder words: Narrative
  // words them, UX draws them): a piece of gear, a bundle of potions and
  // antidotes, a purse of coins.
  'tower_kind_gear': {
    AppLanguage.en: 'Gear',
    AppLanguage.fr: 'Équipement',
  },
  // v2.10.144: the line under a gear card's numbers.
  'tower_gear_vs': {
    AppLanguage.en: 'vs your {worn}',
    AppLanguage.fr: 'vs {worn}',
  },
  'tower_kind_bundle': {
    AppLanguage.en: 'Supplies',
    AppLanguage.fr: 'Provisions',
  },
  'tower_bundle_name': {
    AppLanguage.en: 'Flasks',
    AppLanguage.fr: 'Fioles',
  },
  // The flasks card's line: the two counted parts, each with its own singular
  // and plural, joined here (a part that is zero is left out).
  'tower_bundle_text': {
    AppLanguage.en: '{potions}, {antidotes}',
    AppLanguage.fr: '{potions}, {antidotes}',
  },
  'tower_bundle_potions': {
    AppLanguage.en: '{n} potions',
    AppLanguage.fr: '{n} potions',
  },
  'tower_bundle_potions_one': {
    AppLanguage.en: '{n} potion',
    AppLanguage.fr: '{n} potion',
  },
  'tower_bundle_antidotes': {
    AppLanguage.en: '{n} antidotes',
    AppLanguage.fr: '{n} antidotes',
  },
  'tower_bundle_antidotes_one': {
    AppLanguage.en: '{n} antidote',
    AppLanguage.fr: '{n} antidote',
  },
  'tower_kind_purse': {
    AppLanguage.en: 'Purse',
    AppLanguage.fr: 'Bourse',
  },
  'tower_purse_name': {
    AppLanguage.en: '{n} coins',
    AppLanguage.fr: '{n} pièces',
  },
  // The large purse's catch, said in red on its card and its confirm page:
  // the health it really takes now.
  'tower_purse_catch_cost': {
    AppLanguage.en: '\u2212{n} health',
    AppLanguage.fr: '\u2212{n} de santé',
  },
  // Rules 4's cards (Core's placeholders; Narrative's words to come).
  'tower_kind_gamble': {
    AppLanguage.en: 'Gamble',
    AppLanguage.fr: 'Pari',
  },
  'tower_gamble_name': {
    AppLanguage.en: 'A card laid face down',
    AppLanguage.fr: 'Une carte posée face cachée',
  },
  'tower_kind_stat_pick': {
    AppLanguage.en: 'Training',
    AppLanguage.fr: 'Entraînement',
  },
  'tower_stat_pick_name': {
    AppLanguage.en: 'A stat of your choice, a little stronger',
    AppLanguage.fr: 'Une caractéristique de votre choix, un peu plus forte',
  },
  // Rules 10 (tower_rare_cards.dart, off in the app): the rare rule cards
  // and the fuse card. Core's drafts; Narrative words them.
  'tower_kind_goblin': {
    AppLanguage.en: 'Machine',
    AppLanguage.fr: 'Machine',
  },
  'goblin_cw_part': {AppLanguage.en: 'part', AppLanguage.fr: 'composant'},
  'goblin_cw_parts': {AppLanguage.en: 'parts', AppLanguage.fr: 'composants'},
  'goblin_cw_risk': {AppLanguage.en: 'risk', AppLanguage.fr: 'risque'},
  'goblin_cw_coins': {AppLanguage.en: 'coins', AppLanguage.fr: 'pièces'},
  'goblin_cw_others': {
    AppLanguage.en: 'to the others',
    AppLanguage.fr: 'aux autres'
  },
  'goblin_cw_blows': {
    AppLanguage.en: 'their blows',
    AppLanguage.fr: 'leurs coups'
  },
  'tower_goblin_on_top': {
    AppLanguage.en: 'On top of your card.',
    AppLanguage.fr: 'En plus de votre carte.',
  },
  'tower_goblin_bigger_workshop_name': {
    AppLanguage.en: 'Bigger Workshop',
    AppLanguage.fr: 'Atelier agrandi',
  },
  'tower_goblin_bigger_workshop_text': {
    AppLanguage.en: 'One more part fits on the bench.',
    AppLanguage.fr: 'Un composant de plus tient sur l’établi.',
  },
  'tower_goblin_steady_hands_name': {
    AppLanguage.en: 'Steady Hands',
    AppLanguage.fr: 'Mains sûres',
  },
  'tower_goblin_steady_hands_text': {
    AppLanguage.en: 'Less risk of a backfire.',
    AppLanguage.fr: 'Moins de risque de contrecoup.',
  },
  'tower_goblin_spare_parts_name': {
    AppLanguage.en: 'Spare Parts',
    AppLanguage.fr: 'Composants de rechange',
  },
  'tower_goblin_spare_parts_text': {
    AppLanguage.en: 'Once a fight, buy a part with coins.',
    AppLanguage.fr: 'Une fois par combat, achetez un composant.',
  },
  'tower_goblin_heavier_head_name': {
    AppLanguage.en: 'Heavier Head',
    AppLanguage.fr: 'Tête plus lourde',
  },
  'tower_goblin_heavier_head_text': {
    AppLanguage.en: 'The hammer hits the other enemies too.',
    AppLanguage.fr: 'Le marteau frappe aussi les autres ennemis.',
  },
  'tower_goblin_bigger_magazine_name': {
    AppLanguage.en: 'Bigger Magazine',
    AppLanguage.fr: 'Grand chargeur',
  },
  'tower_goblin_bigger_magazine_text': {
    AppLanguage.en: 'The goblin’s face adds more parts.',
    AppLanguage.fr: 'La face du gobelin ajoute plus de composants.',
  },
  'tower_goblin_sticky_mixture_name': {
    AppLanguage.en: 'Sticky Mixture',
    AppLanguage.fr: 'Mélange collant',
  },
  'tower_goblin_sticky_mixture_text': {
    AppLanguage.en: 'Poisoned enemies hit weaker.',
    AppLanguage.fr: 'Les ennemis empoisonnés frappent moins fort.',
  },
  'tower_goblin_safety_filter_name': {
    AppLanguage.en: 'Safety Filter',
    AppLanguage.fr: 'Filtre de sécurité',
  },
  'tower_goblin_safety_filter_text': {
    AppLanguage.en:
        'A backfire still heals you the shot’s whole amount, never the enemies.',
    AppLanguage.fr:
        'Contrecoup\u00a0: vous gardez tout le soin du tir, jamais les ennemis.',
  },
  'tower_goblin_ink_tank_name': {
    AppLanguage.en: 'Ink Tank',
    AppLanguage.fr: 'Réservoir d’encre',
  },
  'tower_goblin_ink_tank_text': {
    AppLanguage.en: 'Casting a spell adds a part.',
    AppLanguage.fr: 'Lancer un sort ajoute un composant.',
  },
  'tower_kind_rare': {
    AppLanguage.en: 'Rule',
    AppLanguage.fr: 'Règle',
  },
  'tower_rare_overflow_name': {
    AppLanguage.en: 'Brimming',
    AppLanguage.fr: 'À ras bord',
  },
  'tower_rare_overflow_text': {
    AppLanguage.en:
        'A potion drunk for want of room heals far more, and pays in coin.',
    AppLanguage.fr:
        'Une potion bue faute de place soigne bien plus, et rapporte des pièces.',
  },
  'tower_rare_spare_die_name': {
    AppLanguage.en: 'Spare die',
    AppLanguage.fr: 'Dé de rechange',
  },
  'tower_rare_spare_die_text': {
    AppLanguage.en: 'Each fight opens with a free roll of your best die.',
    AppLanguage.fr:
        'Chaque combat s’ouvre sur un lancer gratuit de votre meilleur dé.',
  },
  'tower_rare_grudge_name': {
    AppLanguage.en: 'Grudge',
    AppLanguage.fr: 'Rancune',
  },
  'tower_rare_grudge_text': {
    AppLanguage.en:
        'Every setback, and any bargain with the Tally-Clerk or the Cup-Factor, sharpens your blows, before and after.',
    AppLanguage.fr:
        'Chaque revers, et tout marché avec le Greffier des comptes ou le Facteur à la coupe, aiguise vos coups, avant comme après.',
  },
  'tower_rare_hexborn_name': {
    AppLanguage.en: 'Hexborn',
    AppLanguage.fr: 'Né du mauvais sort',
  },
  'tower_rare_hexborn_text': {
    AppLanguage.en:
        'A gamble’s Wound or Spill turns to Hex; a hexed floor pays more: coin, a finer chest.',
    AppLanguage.fr:
        'Blessure ou Fiole brisée tourne en mauvais sort\u00a0; l’étage maudit paie plus\u00a0: pièces, coffre.',
  },
  // The Spare die's opening roll, told in the fight's log (UX).
  'tower_spare_die_log': {
    AppLanguage.en: 'Spare die: {text}',
    AppLanguage.fr: 'Dé de rechange\u00a0: {text}',
  },
  // The death recap on the Tower's end screen (UX; the hints are Narrative's).
  'tower_recap_title': {
    AppLanguage.en: 'The fall',
    AppLanguage.fr: 'La chute',
  },
  'tower_recap_place': {
    AppLanguage.en: 'Floor {floor} · round {round}',
    AppLanguage.fr: 'Étage {floor} · manche {round}',
  },
  'tower_recap_floor': {
    AppLanguage.en: 'Floor {floor}',
    AppLanguage.fr: 'Étage {floor}',
  },
  'tower_recap_blows': {
    AppLanguage.en: 'Last blows',
    AppLanguage.fr: 'Derniers coups',
  },
  'tower_recap_plain_hit': {
    AppLanguage.en: 'a blow',
    AppLanguage.fr: 'un coup',
  },
  'tower_recap_potions': {
    AppLanguage.en: 'Potions left: {n}',
    AppLanguage.fr: 'Potions restantes\u00a0: {n}',
  },
  'tower_recap_elite': {AppLanguage.en: 'Elite', AppLanguage.fr: 'Élite'},
  'tower_recap_boss': {AppLanguage.en: 'Boss', AppLanguage.fr: 'Boss'},
  // The Tower's door step (rules 12, UX): the button, the kind of each door
  // and the figures under Narrative's line (tower_door_<id>, _line, _title).
  'tower_door_take': {
    AppLanguage.en: 'Go through',
    AppLanguage.fr: 'Franchir',
  },
  'tower_door_kind_event': {
    AppLanguage.en: 'Event',
    AppLanguage.fr: 'Événement'
  },
  'tower_door_kind_market': {
    AppLanguage.en: 'Market',
    AppLanguage.fr: 'Étal',
  },
  'tower_door_kind_rest': {AppLanguage.en: 'Rest', AppLanguage.fr: 'Repos'},
  // What follows the doors, whichever is taken (it read like the Elite door;
  // the manager's words, 26 Dec, Narrative's yes).
  'tower_door_landing_elite': {
    AppLanguage.en: 'Past the door: an Elite.',
    AppLanguage.fr: 'Après la porte\u00a0: un adversaire d’élite.',
  },
  'tower_door_landing_elite_pack': {
    AppLanguage.en: 'Past the door: an Elite pack.',
    AppLanguage.fr: 'Après la porte\u00a0: une meute d’élite.',
  },
  'tower_door_kind_elite': {AppLanguage.en: 'Elite', AppLanguage.fr: 'Élite'},
  // Fresher doors (Core, 4 December 2026; English and French drafts,
  // Narrative rewords).
  'tower_door_kind_shrine': {
    AppLanguage.en: 'Shrine',
    AppLanguage.fr: 'Oratoire',
  },
  'tower_door_kind_cache': {
    AppLanguage.en: 'Cache',
    AppLanguage.fr: 'Cachette'
  },
  'tower_door_figure_shrine': {
    AppLanguage.en: 'Heal {n} health; a Hex on the next fight is lifted.',
    AppLanguage.fr:
        'Soignez {n} points de vie\u00a0; un mauvais sort sur le prochain combat est levé.',
  },
  // At full health (#1946); with no Hex to lift, tower_door_figure_rest_full.
  'tower_door_figure_shrine_full_hex': {
    AppLanguage.en: 'Health is full: a Hex on the next fight is lifted.',
    AppLanguage.fr:
        'Santé au maximum\u00a0: un mauvais sort sur le prochain combat est levé.',
  },
  'tower_door_figure_cache': {
    AppLanguage.en: '+{coins} coins.',
    AppLanguage.fr: '+{coins}\u00a0pièces.',
  },
  'tower_door_figure_test': {
    AppLanguage.en: '{ability} check, {chance}%. Pass: a finer chest above.',
    AppLanguage.fr:
        'Jet de {ability}, {chance}\u00a0%. Réussi\u00a0: un meilleur coffre au-dessus.',
  },
  'tower_door_figure_parley': {
    AppLanguage.en: 'Guardian ({clan}), {chance}%: skip a floor.',
    AppLanguage.fr:
        'Gardien ({clan}), {chance}\u00a0%\u00a0: l’étage sans combattre.',
  },
  'tower_door_figure_rival': {
    AppLanguage.en: 'Win within {rounds} rounds to land on floor {to}.',
    AppLanguage.fr:
        'Gagnez en {rounds} tours au plus et montez à l’étage {to}.',
  },
  'tower_door_figure_shortcut': {
    AppLanguage.en: 'Win to land on floor {to}.',
    AppLanguage.fr: 'Gagnez et montez à l’étage {to}.',
  },
  'tower_door_figure_rest': {
    AppLanguage.en: 'Heal {n} health before the fight.',
    AppLanguage.fr: 'Soignez {n} points de vie avant le combat.',
  },
  'tower_door_figure_rest_full': {
    AppLanguage.en: 'Health is full: nothing to heal.',
    AppLanguage.fr: 'Santé au maximum\u00a0: rien à soigner.',
  },
  'tower_door_figure_elite': {
    AppLanguage.en: 'A finer chest and {coins} more coins.',
    AppLanguage.fr: 'Un meilleur coffre et {coins} pièces de plus.',
  },
  // Feedback notes (the user's note button, UX).
  'feedback_button_label': {
    AppLanguage.en: 'Feedback note',
    AppLanguage.fr: 'Note de retour',
  },
  'feedback_title': {
    AppLanguage.en: 'Feedback notes',
    AppLanguage.fr: 'Notes de retour',
  },
  'feedback_about': {AppLanguage.en: 'Screen', AppLanguage.fr: 'Écran'},
  'feedback_hint': {
    AppLanguage.en: 'What do you notice on this screen?',
    AppLanguage.fr: 'Que remarquez-vous sur cet écran\u00a0?',
  },
  'feedback_add': {
    AppLanguage.en: 'Add note',
    AppLanguage.fr: 'Ajouter la note'
  },
  'feedback_added': {
    AppLanguage.en: 'Note added.',
    AppLanguage.fr: 'Note ajoutée.',
  },
  'feedback_saved': {
    AppLanguage.en: 'Saved notes: {n}',
    AppLanguage.fr: 'Notes gardées\u00a0: {n}',
  },
  'feedback_empty': {
    AppLanguage.en: 'No notes yet.',
    AppLanguage.fr: 'Aucune note pour l’instant.',
  },
  'feedback_copy_all': {
    AppLanguage.en: 'Copy all',
    AppLanguage.fr: 'Tout copier',
  },
  'feedback_copied': {
    AppLanguage.en: 'Copied {n} notes. Paste them into the conversation.',
    AppLanguage.fr: '{n} notes copiées. Collez-les dans la conversation.',
  },
  'feedback_clear': {AppLanguage.en: 'Clear', AppLanguage.fr: 'Effacer'},
  'feedback_cleared': {
    AppLanguage.en: 'Notes cleared.',
    AppLanguage.fr: 'Notes effacées.',
  },
  'feedback_setting_title': {
    AppLanguage.en: 'Feedback notes',
    AppLanguage.fr: 'Notes de retour',
  },
  'feedback_setting_desc': {
    AppLanguage.en:
        'A small button on every screen to write a note about it and copy them all.',
    AppLanguage.fr:
        'Un petit bouton sur chaque écran pour écrire une note et tout copier.',
  },
  'tower_kind_fuse': {
    AppLanguage.en: 'Fuse',
    AppLanguage.fr: 'Fusion',
  },
  // The ribbon a beaten boss leaves at its plate.
  'boss_beaten': {
    AppLanguage.en: 'BOSS DEFEATED',
    AppLanguage.fr: 'BOSS VAINCU',
  },
  // The merge moment's ribbon over the new skill.
  'tower_fuse_done': {
    AppLanguage.en: 'FUSION',
    AppLanguage.fr: 'FUSION',
  },
  'tower_fuse_text': {
    AppLanguage.en: '{a} and {b} become one skill. Their ranks are lost.',
    AppLanguage.fr:
        '{a} et {b} ne font plus qu’une compétence. Leurs rangs sont perdus.',
  },
  // v2.10.449, the merges' rules (Core's words; Narrative may reword).
  'tower_fuse_text_both': {
    AppLanguage.en:
        '{a} and {b} become one skill, on every face they held. Their ranks are lost.',
    AppLanguage.fr:
        '{a} et {b} ne font plus qu’une compétence, sur chaque face qu’elles occupaient. Leurs rangs sont perdus.',
  },
  // Rules 4: the gamble card's hints, its confirm and reveal, the stat
  // choice, the pedlar and the Hex mark (UX words; Narrative may reword).
  'tower_gamble_confirm_title': {
    AppLanguage.en: 'No turning back',
    AppLanguage.fr: 'Pas de retour possible',
  },
  'tower_gamble_confirm_hint': {
    AppLanguage.en: 'Take it unseen. You cannot change your mind.',
    AppLanguage.fr:
        'Prenez-la sans la voir. Vous ne pourrez pas changer d’avis.',
  },
  'tower_gamble_take': {
    AppLanguage.en: 'Take it',
    AppLanguage.fr: 'La prendre',
  },
  'tower_gamble_look': {
    AppLanguage.en: 'Look again',
    AppLanguage.fr: 'Regarder encore',
  },
  'tower_stat_pick_card': {
    AppLanguage.en: 'Stat point',
    AppLanguage.fr: 'Point de stat',
  },
  'tower_stat_pick_choice': {
    AppLanguage.en: 'your choice',
    AppLanguage.fr: 'au choix',
  },
  'tower_stat_pick_text': {
    AppLanguage.en: 'Put +1 in a stat of your choice.',
    AppLanguage.fr: 'Mettez +1 dans une caractéristique de votre choix.',
  },
  // A clan's stat card: the stat it names, no choice.
  // A clan's stat card that lets you choose between its stats (v2.10.450).
  'tower_stat_card_choice': {
    AppLanguage.en: 'Put +1 in one of these: {stats}.',
    AppLanguage.fr:
        'Mettez +1 dans l’une de ces caractéristiques\u00a0: {stats}.',
  },
  'tower_stat_card_text': {
    AppLanguage.en: 'Your {stat} rises by 1.',
    AppLanguage.fr: 'Votre {stat} augmente de 1.',
  },
  'tower_stat_choose': {
    AppLanguage.en: 'Choose a stat',
    AppLanguage.fr: 'Choisissez une caractéristique',
  },
  'tower_stat_confirm': {
    AppLanguage.en: 'Confirm +1 {stat}',
    AppLanguage.fr: 'Confirmer +1 {stat}',
  },
  'tower_buy_potion': {
    AppLanguage.en: 'Buy a potion ({n} coins)',
    AppLanguage.fr: 'Acheter une potion ({n} pièces)',
  },
  'tower_gear_replace_title': {
    AppLanguage.en: 'Replace your {worn}?',
    AppLanguage.fr: 'Remplacer {worn}\u00a0?',
  },
  'tower_gear_equip_title': {
    AppLanguage.en: 'Equip the {new}?',
    AppLanguage.fr: 'Équiper {new}\u00a0?',
  },
  'tower_gear_lost_line': {
    AppLanguage.en:
        'The piece you wear goes to your bag for good: you can\'t put it back on.',
    AppLanguage.fr:
        'La pièce portée finit dans votre sac\u00a0: vous ne pourrez plus la porter.',
  },
  // A piece's set, as the gear card and the replace sheet say it: the
  // pieces worn with it, and the bonus reached, or the next one.
  'tower_gear_set_on': {
    AppLanguage.en: '{set} {n}/{max}: {bonus}',
    AppLanguage.fr: '{set} {n}/{max}\u00a0: {bonus}',
  },
  'tower_gear_set_next': {
    AppLanguage.en: '{set} {n}/{max}. At {k}: {bonus}',
    AppLanguage.fr: '{set} {n}/{max}. À {k}\u00a0: {bonus}',
  },
  // What a swap gives up besides the numbers (a worn unique, a set bonus).
  'tower_gear_lost_effect': {
    AppLanguage.en: 'You lose: {effect}',
    AppLanguage.fr: 'Vous perdez\u00a0: {effect}',
  },
  'tower_gear_worn': {AppLanguage.en: 'Worn', AppLanguage.fr: 'Portée'},
  'tower_gear_new': {AppLanguage.en: 'New', AppLanguage.fr: 'Nouvelle'},
  'tower_gear_empty_slot': {
    AppLanguage.en: 'Empty slot',
    AppLanguage.fr: 'Emplacement vide',
  },
  'tower_gear_replace': {
    AppLanguage.en: 'Replace',
    AppLanguage.fr: 'Remplacer'
  },
  'tower_gear_keep': {
    AppLanguage.en: 'Keep mine',
    AppLanguage.fr: 'Garder la mienne',
  },
  'tower_gear_equip': {AppLanguage.en: 'Equip', AppLanguage.fr: 'Équiper'},
  'tower_gear_leave': {
    AppLanguage.en: 'Leave them',
    AppLanguage.fr: 'La laisser',
  },
  'tower_ambush_tag': {
    AppLanguage.en: 'Ambush: foes strike first',
    AppLanguage.fr: 'Embuscade\u00a0: les adversaires frappent d’abord',
  },
  // The alert after a check that ends in a fight (UX, 5 December 2026; draft,
  // Narrative rewords).
  // The ambush alert stays until the player taps.
  'tower_check_tap': {
    AppLanguage.en: 'Tap to continue',
    AppLanguage.fr: 'Touchez pour continuer',
  },
  'tower_check_ambush': {
    AppLanguage.en: 'Ambush!',
    AppLanguage.fr: 'Embuscade\u00a0!',
  },
  // The floor-arrival pop-in's words (Core, 4 December 2026, for UX's
  // pop-in; English and French drafts, Narrative rewords).
  'tower_arrival_ok': {
    AppLanguage.en: 'Got it',
    AppLanguage.fr: 'Compris',
  },
  'tower_arrival_floor': {
    AppLanguage.en: 'Floor {n}',
    AppLanguage.fr: 'Étage {n}',
  },
  'tower_arrival_ambush': {
    AppLanguage.en: 'Ambushed!',
    AppLanguage.fr: 'Embuscade\u00a0!',
  },
  'tower_arrival_ambush_line': {
    AppLanguage.en: 'Foes strike first.',
    AppLanguage.fr: 'Les adversaires frappent les premiers.',
  },
  'tower_arrival_elite_line': {
    AppLanguage.en:
        'A tougher foe leads this fight: more health, a bigger chest.',
    AppLanguage.fr:
        'Un adversaire plus coriace mène ce combat\u00a0: plus de vie, un coffre plus riche.',
  },
  'tower_arrival_elite_plain_line': {
    AppLanguage.en: 'A tougher foe leads this fight: more health.',
    AppLanguage.fr:
        'Un adversaire plus coriace mène ce combat\u00a0: plus de vie.',
  },
  'tower_arrival_warden_line': {
    AppLanguage.en: 'A Warden guards the way up: a long, hard fight.',
    AppLanguage.fr: 'Un gardien barre la montée\u00a0: un combat long et rude.',
  },
  'tower_arrival_hex_line': {
    AppLanguage.en: 'A Hex taken below makes this floor’s foes stronger.',
    AppLanguage.fr:
        'Un mauvais sort pris plus bas rend les adversaires de cet étage plus forts.',
  },
  'tower_hex_tag': {
    AppLanguage.en: 'Hex: foes stronger',
    AppLanguage.fr: 'Mauvais sort\u00a0: adversaires plus forts',
  },
  // A clan offers its oath on the way up (v1.855).
  'tower_oath_title': {
    AppLanguage.en: '{clan}',
    AppLanguage.fr: '{clan}',
  },
  'tower_oath_die': {
    AppLanguage.en: 'Their die: {die}',
    AppLanguage.fr: 'Leur dé : {die}',
  },
  'tower_oath_die_after': {
    AppLanguage.en: 'Their die after floor\u00a0{n}: {die}',
    AppLanguage.fr: 'Leur dé après l\u2019étage\u00a0{n}\u00a0: {die}',
  },
  'descent_oath_die_after': {
    AppLanguage.en: 'Their die after depth\u00a0{n}: {die}',
    AppLanguage.fr: 'Leur dé après la profondeur\u00a0{n}\u00a0: {die}',
  },
  'tower_die_no_ink': {
    AppLanguage.en: 'No Mana face for your spells',
    AppLanguage.fr: 'Aucune face de Mana pour vos sorts',
  },
  'tower_die_no_ink_mage': {
    AppLanguage.en: 'No Ink face for your spells',
    AppLanguage.fr: 'Aucune face d\u2019Encre pour vos sorts',
  },
  'tower_oath_ask': {
    AppLanguage.en: 'Swear to {clan}?',
    AppLanguage.fr: 'Prêter serment\u00a0: {clan}\u00a0?',
  },
  'tower_oath_their_die': {
    AppLanguage.en: 'Their die',
    AppLanguage.fr: 'Leur dé',
  },
  // Oaths v2 (2.10.561): the clan's die comes after the first growth.
  'tower_oath_their_die_after': {
    AppLanguage.en: 'Their die, after floor\u00a0{n}',
    AppLanguage.fr: 'Leur dé, après l\u2019étage\u00a0{n}',
  },
  'descent_oath_their_die_after': {
    AppLanguage.en: 'Their die, after depth\u00a0{n}',
    AppLanguage.fr: 'Leur dé, après la profondeur\u00a0{n}',
  },
  'tower_oath_standing': {
    AppLanguage.en: 'Standing',
    AppLanguage.fr: 'Estime',
  },
  'tower_swear': {
    AppLanguage.en: 'Swear',
    AppLanguage.fr: 'Jurer',
  },
  'tower_unsworn': {
    AppLanguage.en: 'Unsworn',
    AppLanguage.fr: 'Sans serment',
  },
  'tower_oaths_label': {
    AppLanguage.en: 'Oaths',
    AppLanguage.fr: 'Serments',
  },
  'tower_main_clan': {
    AppLanguage.en: 'main',
    AppLanguage.fr: 'principal',
  },
  'tower_kind_oath': {
    AppLanguage.en: 'Oath',
    AppLanguage.fr: 'Serment',
  },
  'tower_oath_text': {
    AppLanguage.en: 'Swear to them: their standing and their die.',
    AppLanguage.fr: 'Prêtez-leur serment : leur estime et leur dé.',
  },
  // The oath card's effect first, then its cost (Narrative's
  // card-effect-lines note, from clan-gains-and-costs.md).
  'tower_oath_card_gain': {
    AppLanguage.en: 'Gain: the clan\'s die, a free parley, half-price stalls.',
    AppLanguage.fr:
        'Gain\u00a0: le dé du clan, un pourparler offert, des étals à moitié prix.',
  },
  'tower_oath_card_cost': {
    AppLanguage.en: 'Cost: only one oath a climb.',
    AppLanguage.fr: 'Coût\u00a0: un seul serment par ascension.',
  },
  // The oaths of rules 38 (Narrative's words, docs/proposals/
  // oaths-v2-words.md on claude/narrative-oaths-v2): the cards' gain and cost
  // (each figure from TowerOathView), the fight's log, the growth.
  'tower_oath_dominion_gain': {
    AppLanguage.en: 'Attacks deal +{n}, skills +{m}.',
    AppLanguage.fr: 'Les attaques infligent +{n}, les compétences +{m}.',
  },
  'tower_oath_dominion_cost': {
    AppLanguage.en: 'One roll fewer each round.',
    AppLanguage.fr: 'Un lancer de moins par manche.',
  },
  'tower_oath_vigil_gain': {
    AppLanguage.en: 'Heal {n} at the start of each round.',
    AppLanguage.fr: 'Soin de {n} au début de chaque manche.',
  },
  'tower_oath_vigil_cost': {
    AppLanguage.en: 'Your hits deal {n} less.',
    AppLanguage.fr: 'Vos coups infligent {n} de moins.',
  },
  'tower_oath_compact_gain': {
    AppLanguage.en:
        'What you block, you strike back with on your next hit: {n}%.',
    AppLanguage.fr:
        'Ce que vous bloquez, vous le rendez au prochain coup\u00a0: {n}\u00a0%.',
  },
  'tower_oath_compact_gain_short': {
    AppLanguage.en: 'Block now, strike back next hit: {n}%.',
    AppLanguage.fr: 'Bloquez, rendez au prochain coup\u00a0: {n}\u00a0%.',
  },
  'tower_oath_compact_cost': {
    AppLanguage.en: 'Your hits deal {n} less.',
    AppLanguage.fr: 'Vos coups infligent {n} de moins.',
  },
  'tower_oath_mire_gain': {
    AppLanguage.en: 'Your hits add {n} poison to the foe, up to {max}.',
    AppLanguage.fr:
        'Vos coups ajoutent {n} de poison à l’ennemi, jusqu’à {max}.',
  },
  'tower_oath_mire_cost': {
    AppLanguage.en: 'Each fight starts with {n} poison on you.',
    AppLanguage.fr: 'Chaque combat commence avec {n} de poison sur vous.',
  },
  'tower_oath_crows_gain_1': {
    AppLanguage.en:
        'Your Momentum builds twice as fast and survives the first hit you take each fight.',
    AppLanguage.fr:
        'Votre Élan monte deux fois plus vite et survit au premier coup reçu à chaque combat.',
  },
  'tower_oath_crows_gain_2': {
    AppLanguage.en:
        'Your Momentum builds twice as fast and survives the first two hits you take each fight.',
    AppLanguage.fr:
        'Votre Élan monte deux fois plus vite et survit aux deux premiers coups reçus à chaque combat.',
  },
  'tower_oath_crows_gain_3': {
    AppLanguage.en:
        'Your Momentum builds twice as fast and survives the first three hits you take each fight.',
    AppLanguage.fr:
        'Votre Élan monte deux fois plus vite et survit aux trois premiers coups reçus à chaque combat.',
  },
  'tower_oath_crows_cost': {
    AppLanguage.en: 'After that, a hit ends it.',
    AppLanguage.fr: 'Ensuite, un coup le brise.',
  },
  'tower_oath_riposte_stored_log': {
    AppLanguage.en: 'Riposte stored: +{n} on your next hit.',
    AppLanguage.fr: 'Riposte en réserve\u00a0: +{n} au prochain coup.',
  },
  'tower_oath_riposte_struck_log': {
    AppLanguage.en: 'Riposte! +{n} damage.',
    AppLanguage.fr: 'Riposte\u00a0! +{n} dégâts.',
  },
  // The peoples' skills (rules 39, people_core.dart): the fight's log.
  'people_day_log': {
    AppLanguage.en: 'Day: your guards block more.',
    AppLanguage.fr: 'Jour\u00a0: vos gardes bloquent plus.',
  },
  'people_night_log': {
    AppLanguage.en: 'Night: your strikes hit harder, with fewer rolls.',
    AppLanguage.fr:
        'Nuit\u00a0: vos coups frappent plus fort, avec moins de lancers.',
  },
  'people_swell_log': {
    AppLanguage.en: 'The swell breaks on {name} for {n}.',
    AppLanguage.fr: 'La houle se brise sur {name}\u00a0: {n}.',
  },
  'people_roots_log': {
    AppLanguage.en: 'The roots strike {name} for {n}.',
    AppLanguage.fr: 'Les racines frappent {name} de {n}.',
  },
  'people_roots_held_log': {
    AppLanguage.en: 'The roots hold {name}: it loses its turn.',
    AppLanguage.fr: 'Les racines retiennent {name}\u00a0: son tour est perdu.',
  },
  'people_swell_weak_log': {
    AppLanguage.en:
        'The swell drags at every enemy: its next attack is {n}% weaker.',
    AppLanguage.fr:
        'La houle retient chaque ennemi\u00a0: sa prochaine attaque perd {n}\u00a0%.',
  },
  'people_volley_log': {
    AppLanguage.en: 'The volley strikes {name} for {n}.',
    AppLanguage.fr: 'La volée frappe {name} de {n}.',
  },
  'people_again_log': {
    AppLanguage.en: 'The arrow strikes {name} again for {n}.',
    AppLanguage.fr: 'La flèche frappe {name} encore de {n}.',
  },
  'people_hits_log': {
    AppLanguage.en: 'A blade falls on {name} for {n}.',
    AppLanguage.fr: 'Une lame tombe sur {name}\u00a0: {n}.',
  },
  'people_poison_log': {
    AppLanguage.en: 'The stink poisons every foe ({n}).',
    AppLanguage.fr: 'La puanteur empoisonne chaque ennemi ({n}).',
  },
  'people_memory_log': {
    AppLanguage.en: 'You turn its own blow on {name}: {n}.',
    AppLanguage.fr: 'Vous retournez son propre coup contre {name}\u00a0: {n}.',
  },
  'people_vow_made_log': {
    AppLanguage.en: 'You promise to strike next turn.',
    AppLanguage.fr: 'Vous promettez de frapper au prochain tour.',
  },
  'people_vow_kept_log': {
    AppLanguage.en: 'Promise kept: +{n} damage.',
    AppLanguage.fr: 'Promesse tenue\u00a0: +{n} dégâts.',
  },
  'people_vow_broken_log': {
    AppLanguage.en: 'Promise broken: you lose {n} health.',
    AppLanguage.fr: 'Promesse rompue\u00a0: vous perdez {n} de santé.',
  },
  'people_explode_log': {
    AppLanguage.en: 'The hammer blows up: {n} to everyone!',
    AppLanguage.fr: 'Le marteau explose\u00a0: {n} à tout le monde\u00a0!',
  },
  'people_debt_blow_log': {
    AppLanguage.en: 'The unfinished blow strikes {name} for {n}.',
    AppLanguage.fr: 'Le coup inachevé frappe {name}\u00a0: {n}.',
  },
  'people_debt_borrow_log': {
    AppLanguage.en: 'You borrow {n} health (debt {debt}).',
    AppLanguage.fr: 'Vous empruntez {n} de santé (dette {debt}).',
  },
  'people_debt_repaid_log': {
    AppLanguage.en: 'Victory pays your debt: +{n} health (debt {debt}).',
    AppLanguage.fr:
        'La victoire paie votre dette\u00a0: +{n} de santé (dette {debt}).',
  },
  // The cleric's and the mage's (rules 39).
  'people_vow_made_cleric_log': {
    AppLanguage.en: 'You promise to protect next turn.',
    AppLanguage.fr: 'Vous promettez de protéger au prochain tour.',
  },
  'people_vow_made_mage_log': {
    AppLanguage.en: 'You promise a spell within two turns.',
    AppLanguage.fr: 'Vous promettez un sort d’ici deux tours.',
  },
  'people_vow_kept_guard_log': {
    AppLanguage.en: 'Promise kept: +{n} guard.',
    AppLanguage.fr: 'Promesse tenue\u00a0: +{n} de garde.',
  },
  'people_vow_kept_heal_log': {
    AppLanguage.en: 'Promise kept: +{n} health.',
    AppLanguage.fr: 'Promesse tenue\u00a0: +{n} de santé.',
  },
  'people_vow_kept_spell_log': {
    AppLanguage.en: 'Promise kept: your spell +{n}.',
    AppLanguage.fr: 'Promesse tenue\u00a0: votre sort +{n}.',
  },
  'people_swell_heal_log': {
    AppLanguage.en: 'The swell heals you: +{n} health.',
    AppLanguage.fr: 'La houle vous soigne\u00a0: +{n} de santé.',
  },
  'people_swell_ink_log': {
    AppLanguage.en: 'The swell fills your ink: +{n}.',
    AppLanguage.fr: 'La houle remplit votre encre\u00a0: +{n}.',
  },
  'goblin_weapon_warrior': {
    AppLanguage.en: 'Boom Hammer',
    AppLanguage.fr: 'Marteau-Boum',
  },
  'goblin_weapon_ranger': {
    AppLanguage.en: 'Auto-Crossbow',
    AppLanguage.fr: 'Arbalète auto',
  },
  'goblin_weapon_rogue': {
    AppLanguage.en: 'Stink Bomb',
    AppLanguage.fr: 'Bombe puante',
  },
  'goblin_weapon_cleric': {
    AppLanguage.en: 'Healing Machine',
    AppLanguage.fr: 'Machine à soigner',
  },
  'goblin_weapon_mage': {
    AppLanguage.en: 'Ink Pump',
    AppLanguage.fr: 'Pompe à encre',
  },
  'goblin_part_bought_log': {
    AppLanguage.en: 'You buy a part for {n} coins.',
    AppLanguage.fr: 'Vous achetez un composant pour {n} pièces.',
  },
  'goblin_shot_log': {
    AppLanguage.en: '{weapon}: {n} to {name}.',
    AppLanguage.fr: '{weapon}\u00a0: {n} à {name}.',
  },
  'goblin_shot_poison_log': {
    AppLanguage.en:
        'Stink Bomb: every enemy takes {n} poison a turn, {t} turns.',
    AppLanguage.fr:
        'Bombe puante\u00a0: {n} de poison par tour à chaque ennemi, {t} tours.',
  },
  'goblin_shot_weaken_log': {
    AppLanguage.en: 'Every enemy’s next attack: -{n}%.',
    AppLanguage.fr: 'Prochaine attaque de chaque ennemi\u00a0: -{n}\u00a0%.',
  },
  'goblin_shot_weaken_turns_log': {
    AppLanguage.en: 'Every enemy’s attacks: -{n}%, {t} turns.',
    AppLanguage.fr: 'Attaques de chaque ennemi\u00a0: -{n}\u00a0%, {t} tours.',
  },
  'goblin_shot_heal_log': {
    AppLanguage.en: 'Healing Machine: you recover {n} health.',
    AppLanguage.fr: 'Machine à soigner\u00a0: vous récupérez {n} de santé.',
  },
  'goblin_shot_block_log': {
    AppLanguage.en: 'The machine also gives {n} block.',
    AppLanguage.fr: 'La machine donne aussi {n} de blocage.',
  },
  'goblin_shot_cleanse_log': {
    AppLanguage.en: 'It lifts a bad effect.',
    AppLanguage.fr: 'Elle retire un effet néfaste.',
  },
  'goblin_shot_ink_log': {
    AppLanguage.en: 'Ink Pump: +{n} ink.',
    AppLanguage.fr: 'Pompe à encre\u00a0: +{n} d’encre.',
  },
  'goblin_shot_spell_log': {
    AppLanguage.en: 'Your next spell: +{n}.',
    AppLanguage.fr: 'Votre prochain sort\u00a0: +{n}.',
  },
  'goblin_shot_damage_lent_log': {
    AppLanguage.en: '+{n} damage until the end of the fight.',
    AppLanguage.fr: '+{n} de dégâts jusqu’à la fin du combat.',
  },
  'goblin_shot_damage_lost_log': {
    AppLanguage.en: '-{n} damage until the end of the fight.',
    AppLanguage.fr: '-{n} de dégâts jusqu’à la fin du combat.',
  },
  'goblin_shot_heal_lent_log': {
    AppLanguage.en: 'Your heals: +{n} until the end of the fight.',
    AppLanguage.fr: 'Vos soins\u00a0: +{n} jusqu’à la fin du combat.',
  },
  'goblin_shot_stun_log': {
    AppLanguage.en: '{name} is stunned.',
    AppLanguage.fr: 'Étourdissement pour {name}.',
  },
  'goblin_backfire_warrior_log': {
    AppLanguage.en: 'Boom Hammer: “It worked. Just not for us.”',
    AppLanguage.fr:
        'Marteau-Boum\u00a0: «\u00a0Ça a marché. Pas pour nous, c’est tout.\u00a0»',
  },
  'goblin_backfire_ranger_log': {
    AppLanguage.en: 'The crossbow reloads itself. Into your foot.',
    AppLanguage.fr: 'L’arbalète se recharge seule. Dans votre pied.',
  },
  'goblin_backfire_rogue_log': {
    AppLanguage.en: 'The stink bomb was, technically, not aimed.',
    AppLanguage.fr: 'La bombe puante n’était, techniquement, pas dirigée.',
  },
  'goblin_backfire_cleric_log': {
    AppLanguage.en: 'The machine heals everyone. Everyone.',
    AppLanguage.fr: 'La machine soigne tout le monde. Tout le monde.',
  },
  'goblin_backfire_mage_log': {
    AppLanguage.en: 'The pump spills ink. On you.',
    AppLanguage.fr: 'La pompe déborde d’encre. Sur vous.',
  },
  'goblin_cost_health_log': {
    AppLanguage.en: 'The backfire costs you {n} health.',
    AppLanguage.fr: 'Le contrecoup vous coûte {n} de santé.',
  },
  'goblin_cost_guard_log': {
    AppLanguage.en: 'Your next guard is halved.',
    AppLanguage.fr: 'Votre prochaine garde est réduite de moitié.',
  },
  'goblin_cost_aim_log': {
    AppLanguage.en: 'You lose {n} Aim.',
    AppLanguage.fr: 'Vous perdez {n} de Visée.',
  },
  'goblin_cost_poison_log': {
    AppLanguage.en: 'You take {n} poison a turn, {t} turns.',
    AppLanguage.fr: 'Vous subissez {n} de poison par tour, {t} tours.',
  },
  'goblin_cost_foes_log': {
    AppLanguage.en: 'Every enemy recovers {n} health.',
    AppLanguage.fr: 'Chaque ennemi récupère {n} de santé.',
  },
  'goblin_cost_ink_log': {
    AppLanguage.en: 'You lose {n} ink.',
    AppLanguage.fr: 'Vous perdez {n} d’encre.',
  },
  'people_burst_heal_log': {
    AppLanguage.en: 'The machine blows up: everyone heals {n}, foes too!',
    AppLanguage.fr:
        'La machine explose\u00a0: tout le monde récupère {n} de santé, ennemis compris\u00a0!',
  },
  'people_crossbow_explode_log': {
    AppLanguage.en: 'The crossbow blows up: {n} to everyone!',
    AppLanguage.fr: 'L’arbalète explose\u00a0: {n} à tout le monde\u00a0!',
  },
  'people_stink_explode_log': {
    AppLanguage.en: 'The stink bomb blows up: {n} to everyone!',
    AppLanguage.fr: 'La bombe puante explose\u00a0: {n} à tout le monde\u00a0!',
  },
  'people_vow_made_rogue_log': {
    AppLanguage.en: 'You promise no one will touch you.',
    AppLanguage.fr: 'Vous promettez que personne ne vous touchera.',
  },
  'people_vow_made_ranger_log': {
    AppLanguage.en: 'You name the enemy you will strike next turn.',
    AppLanguage.fr:
        'Vous désignez l’ennemi que vous frapperez au prochain tour.',
  },
  'people_spark_explode_log': {
    AppLanguage.en: 'The spark blows up: {n} to everyone, and you lose 2 ink!',
    AppLanguage.fr:
        'L’étincelle explose\u00a0: {n} à tout le monde, et vous perdez 2 d’encre\u00a0!',
  },
  'people_wound_mark_log': {
    AppLanguage.en: '{name} is marked: it shares your wounds (up to {n}).',
    AppLanguage.fr:
        '{name} est marqué\u00a0: il partage vos blessures (jusqu’à {n}).',
  },
  'people_wound_log': {
    AppLanguage.en: '{name} shares your wound: {n}.',
    AppLanguage.fr: '{name} partage votre blessure\u00a0: {n}.',
  },
  'people_spell_ready_log': {
    AppLanguage.en: 'Your next spell: +{n}.',
    AppLanguage.fr: 'Votre prochain sort\u00a0: +{n}.',
  },
  'people_spell_cheaper_log': {
    AppLanguage.en: 'Your next spell costs {n} ink less.',
    AppLanguage.fr: 'Votre prochain sort coûte {n} d’encre de moins.',
  },
  'tower_oath_mire_start_log': {
    AppLanguage.en: 'The Mire marks you before the fight: {n} poison.',
    AppLanguage.fr:
        'Les Cours vous marquent avant le combat\u00a0: {n} de poison.',
  },
  'tower_oath_blow_log': {
    AppLanguage.en: 'Your oath adds {n} to the blow.',
    AppLanguage.fr: 'Votre serment ajoute {n} au coup.',
  },
  'tower_oath_grows': {
    AppLanguage.en: 'Your oath grows: {gain}',
    AppLanguage.fr: 'Votre serment grandit\u00a0: {gain}',
  },
  'tower_oath_grows_note': {
    AppLanguage.en: 'Grows after floors {a} and {b}.',
    AppLanguage.fr: 'Grandit après les étages {a} et {b}.',
  },
  'descent_oath_grows_note': {
    AppLanguage.en: 'Grows after depths {a} and {b}.',
    AppLanguage.fr: 'Grandit après les profondeurs {a} et {b}.',
  },
  'tower_oath_level': {
    AppLanguage.en: '{clan} {level}',
    AppLanguage.fr: '{clan} {level}',
  },
  'tower_oath_die_yours': {
    AppLanguage.en: 'The clan\'s die is yours: it is in your bag.',
    AppLanguage.fr: 'Le dé du clan est à vous\u00a0: il est dans votre sac.',
  },
  'tower_oath_tip_riposte': {
    AppLanguage.en: 'Riposte: what you block is added to your next hit.',
    AppLanguage.fr:
        'Riposte\u00a0: ce que vous bloquez s’ajoute à votre prochain coup.',
  },
  'tower_oath_tip_momentum': {
    AppLanguage.en:
        'Momentum: builds with every strike you land. Enough hits taken break it.',
    AppLanguage.fr:
        'Élan\u00a0: monte à chaque coup porté. Assez de coups reçus le brisent.',
  },
  'tower_oath_progress': {
    AppLanguage.en: 'Oath {n}/{max}',
    AppLanguage.fr: 'Serment {n}/{max}',
  },
  'tower_oath_word': {
    AppLanguage.en: 'Oath',
    AppLanguage.fr: 'Serment',
  },
  // Under a clan's card in hand: the other clans taking it moves (its own
  // is on the card's pips), 2.10.520.
  'tower_ripple_also': {
    AppLanguage.en: 'Also: {list}',
    AppLanguage.fr: 'Aussi\u00a0: {list}',
  },
  'tower_standing_line': {
    AppLanguage.en: 'Standing {n}/{max}',
    AppLanguage.fr: 'Estime {n}/{max}',
  },
  'tower_standing_step': {
    AppLanguage.en: 'Standing {from} to {to}',
    AppLanguage.fr: 'Estime : {from} à {to}',
  },
  // The door page's one line when a clan's standing moves (2 Jan 2027,
  // Narrative's words, one key per clan): "Crows: standing 0 → 1".
  'tower_standing_notice_dominion': {
    AppLanguage.en: 'Dominion: standing {from} → {to}',
    AppLanguage.fr: 'Domaine\u00a0: estime {from} → {to}',
  },
  'tower_standing_notice_vigil': {
    AppLanguage.en: 'Vigil: standing {from} → {to}',
    AppLanguage.fr: 'Veille\u00a0: estime {from} → {to}',
  },
  'tower_standing_notice_compact': {
    AppLanguage.en: 'Compact: standing {from} → {to}',
    AppLanguage.fr: 'Pacte\u00a0: estime {from} → {to}',
  },
  'tower_standing_notice_mire': {
    AppLanguage.en: 'Mire: standing {from} → {to}',
    AppLanguage.fr: 'Marais\u00a0: estime {from} → {to}',
  },
  'tower_standing_notice_crows': {
    AppLanguage.en: 'Crows: standing {from} → {to}',
    AppLanguage.fr: 'Corneilles\u00a0: estime {from} → {to}',
  },
  'tower_standing_notice_penitents': {
    AppLanguage.en: 'Penitents: standing {from} → {to}',
    AppLanguage.fr: 'Pénitents\u00a0: estime {from} → {to}',
  },
  // The pouch screen (rules 7, behind towerPouchLive).
  'tower_enter_question': {
    AppLanguage.en: 'Would you like to enter?',
    AppLanguage.fr: 'Voulez-vous entrer\u00a0?',
  },
  // Under the door’s question, the goal (2.10.445, Narrative’s words): the
  // number is the Tower’s floor count.
  // Vica on a first climb (2.10.445, Narrative’s words): the flag on the
  // first landing (the tap is the answer), the foes' unread die on floor 3.
  'discover_flag': {
    AppLanguage.en: 'Tap the flag to fight.',
    AppLanguage.fr: 'Touchez le drapeau pour combattre.',
  },
  // The first fire whose flag tells a setback (2.10.523): what "DEX 65 %"
  // is, once.
  'discover_setback': {
    AppLanguage.en: 'After this fight, a test of {stat}.',
    AppLanguage.fr: 'Après ce combat, un test de {stat}.',
  },
  'tower_door_goal': {
    AppLanguage.en: 'Reach the top of the Tower: {n}\u00a0floors.',
    AppLanguage.fr: 'Atteignez le sommet de la Tour\u00a0: {n}\u00a0étages.',
  },
  // The hero by the door (2.10.555): the character page again.
  'tower_change_hero': {
    AppLanguage.en: 'Change hero',
    AppLanguage.fr: 'Changer de héros',
  },
  'tower_enter': {
    AppLanguage.en: 'Enter',
    AppLanguage.fr: 'Entrer',
  },
  'discover_stats': {
    AppLanguage.en: 'Woof! Your Stats: health, armour, abilities.',
    AppLanguage.fr:
        'Wouf\u00a0! Vos caractéristiques\u00a0: santé, armure, aptitudes.',
  },
  'discover_gear': {
    AppLanguage.en: 'That is your Gear: what you wear.',
    AppLanguage.fr: 'Voilà votre Équipement\u00a0: ce que vous portez.',
  },
  'discover_dice': {
    AppLanguage.en: 'Your Dice: see their faces, set a skill on one.',
    AppLanguage.fr: 'Vos dés\u00a0: voyez leurs faces, posez-y une compétence.',
  },
  'discover_spells': {
    AppLanguage.en: 'A new spell! Cast it from Spells, before you confirm.',
    AppLanguage.fr:
        'Un sort\u00a0! Lancez-le depuis Sorts, avant de confirmer.',
  },
  // The Drawer's own word (callingLabelKeys).
  'discover_spells_mage': {
    AppLanguage.en: 'A new spell! Cast it from Spells, before you confirm.',
    AppLanguage.fr:
        'Un sort\u00a0! Lancez-le depuis Sorts, avant de confirmer.',
  },
  'discover_gold': {
    AppLanguage.en: 'Coins! Spend them at the stalls. I hope for bread.',
    AppLanguage.fr: 'Des pièces\u00a0! À dépenser aux étals. J’espère du pain.',
  },
  'discover_weather': {
    AppLanguage.en: 'Weather! Tap its tag: I’ll tell you what it does.',
    AppLanguage.fr:
        'Météo\u00a0! Touchez l’étiquette\u00a0: je vous dis ce qu’elle change.',
  },
  'discover_marks': {
    AppLanguage.en: 'Marks, earned from climbs: spend them on perks and clans.',
    AppLanguage.fr:
        'Les Marques gagnées\u00a0: à dépenser en atouts et en clans.',
  },
  'discover_cards': {
    AppLanguage.en: 'Tap a card, or swipe it up to take it.',
    AppLanguage.fr:
        'Touchez une carte, ou glissez-la vers le haut pour la prendre.',
  },
  'discover_oaths': {
    AppLanguage.en: 'Swear to a clan: its die joins your bag from the start.',
    AppLanguage.fr:
        'Serment à un clan\u00a0: son dé dans votre sac dès le départ.',
  },
  'discover_descent': {
    AppLanguage.en: 'You won! Choose the Green Descent for a second way down.',
    AppLanguage.fr:
        'Gagné\u00a0! Choisissez la Descente verte\u00a0: une seconde voie.',
  },
  'discover_heat': {
    AppLanguage.en: 'The Heat: hotter climbs pay more Marks. Pick a level.',
    AppLanguage.fr:
        'La Chaleur\u00a0: plus c’est chaud, plus ça rapporte de Marques.',
  },
  'tower_vica_ok': {AppLanguage.en: 'Got it', AppLanguage.fr: 'Compris'},
  'tower_vica_replay_title': {
    AppLanguage.en: 'Hear Vica’s Tower tips again',
    AppLanguage.fr: 'Réentendre les conseils de Vica dans la Tour',
  },
  'tower_vica_replay_desc': {
    AppLanguage.en:
        'She says each one again, once, the next time what it shows is on the screen.',
    AppLanguage.fr:
        'Elle redit chacun une fois, la prochaine fois que ce qu’il montre est à l’écran.',
  },
  'tower_vica_replay_done': {
    AppLanguage.en: 'Vica will say them again in the Tower.',
    AppLanguage.fr: 'Vica les redira dans la Tour.',
  },
  'tower_show_all_title': {
    AppLanguage.en: 'Show every part of the Tower',
    AppLanguage.fr: 'Afficher toute la Tour',
  },
  'tower_show_all_desc': {
    AppLanguage.en:
        'Otherwise the Tower’s tabs and chips appear as the climb reaches them.',
    AppLanguage.fr:
        'Sinon les onglets et pastilles de la Tour apparaissent quand la montée les atteint.',
  },
  'tower_bonfire_next': {
    AppLanguage.en: 'Next: {name}',
    AppLanguage.fr: 'Prochain\u00a0: {name}',
  },
  'face_tip_deals': {
    AppLanguage.en: 'Deals {n} damage',
    AppLanguage.fr: 'Inflige {n} dégâts',
  },
  'face_tip_heals': {
    AppLanguage.en: 'Heals {n}',
    AppLanguage.fr: 'Soigne {n}',
  },
  'face_tip_blocks': {
    AppLanguage.en: 'Blocks {n} damage',
    AppLanguage.fr: 'Bloque {n} dégâts',
  },
  'face_tip_mana': {
    AppLanguage.en: 'Restores {n} mana',
    AppLanguage.fr: 'Rend {n} mana',
  },
  'face_tip_mana_mage': {
    AppLanguage.en: 'Restores {n} ink',
    AppLanguage.fr: 'Rend {n} d’encre',
  },
  'face_tip_status': {
    AppLanguage.en: '{status} for {n} turns',
    AppLanguage.fr: '{status} pendant {n} tours',
  },
  'tower_arrival_tap': {
    AppLanguage.en: 'Tap to close',
    AppLanguage.fr: 'Touchez pour fermer',
  },
  // The word on the foe's banner by the fire (QA's L3 of 2.10.498): what a
  // tap on it does.
  'tower_banner_fight': {
    AppLanguage.en: 'Fight',
    AppLanguage.fr: 'Combattre',
  },
  'tower_banner_climb': {
    AppLanguage.en: 'Go up',
    AppLanguage.fr: 'Monter',
  },
  'tower_banner_again': {
    AppLanguage.en: 'Tap again to fight',
    AppLanguage.fr: 'Touchez encore pour combattre',
  },
  // The merchant seated by the fire on a merchant's landing (v2.10.406).
  'tower_merchant_tap': {
    AppLanguage.en: 'Tap the merchant to trade',
    AppLanguage.fr: 'Touchez le marchand pour commercer',
  },
  'tower_banner_unread': {
    AppLanguage.en: 'Your Perception cannot read it.',
    AppLanguage.fr: 'Votre Perception ne peut pas le lire.',
  },
  'tower_bonfire_next_many': {
    AppLanguage.en: 'Next: {n} foes: {names}',
    AppLanguage.fr: 'Prochains\u00a0: {n} ennemis\u00a0: {names}',
  },
  'tower_next_loot': {
    AppLanguage.en: 'Next loot: floor {n}',
    AppLanguage.fr: 'Prochain butin\u00a0: étage {n}',
  },
  // The one short line of a basic skill's card (print cards): what a rank
  // really does, +1 to every face of its kind on every die the hero holds
  // (tower_basic_skills.dart). The face names are the game's own.
  'skill_line_basic_strike': {
    AppLanguage.en: '+1 to every Attack face.',
    AppLanguage.fr: '+1 à chaque face Attaque.',
  },
  'skill_line_basic_guard': {
    AppLanguage.en: '+1 to every Guard face.',
    AppLanguage.fr: '+1 à chaque face Garde.',
  },
  'skill_line_basic_mend': {
    AppLanguage.en: '+1 to every Heal face.',
    AppLanguage.fr: '+1 à chaque face Soin.',
  },
  'skill_line_basic_focus': {
    AppLanguage.en: '+1 to every Mana face.',
    AppLanguage.fr: '+1 à chaque face Mana.',
  },
  'skill_line_basic_focus_mage': {
    AppLanguage.en: '+1 to every Ink face.',
    AppLanguage.fr: '+1 à chaque face Encre.',
  },
  'tower_pouch_pick': {
    AppLanguage.en: 'Choose a pack',
    AppLanguage.fr: 'Choisissez un paquet',
  },

  // The clan choice of a Level Up as a pantheon.
  'tower_pantheon_title': {
    AppLanguage.en: 'Choose a clan',
    AppLanguage.fr: 'Choisissez un clan',
  },
  'tower_pouch_open': {
    AppLanguage.en: 'Open',
    AppLanguage.fr: 'Ouvrir',
  },
  'tower_pouch_opened': {
    AppLanguage.en: '{name} packet opened',
    AppLanguage.fr: 'Paquet {name} ouvert',
  },

  'tower_pouch_gear': {
    AppLanguage.en: 'Gear',
    AppLanguage.fr: 'Équipement',
  },
  'tower_pouch_supplies': {
    AppLanguage.en: 'Supplies',
    AppLanguage.fr: 'Provisions',
  },
  'tower_pouch_purse': {
    AppLanguage.en: 'Purse',
    AppLanguage.fr: 'Bourse',
  },
  'tower_pouch_gamble': {
    AppLanguage.en: 'Gamble',
    AppLanguage.fr: 'Pari',
  },
  'tower_pouch_gear_hint': {
    AppLanguage.en: 'Pick 1 of {n} pieces of gear',
    AppLanguage.fr: '1 équipement au choix sur {n}',
  },
  'tower_pouch_supplies_hint': {
    AppLanguage.en: 'Pick 1: potions or gear',
    AppLanguage.fr: 'Au choix\u00a0: potions ou équipement',
  },
  'tower_pouch_purse_hint': {
    AppLanguage.en: 'Pick 1: coins or lesser gear',
    AppLanguage.fr: 'Au choix\u00a0: pièces ou petit équipement',
  },
  'tower_pouch_gamble_hint': {
    AppLanguage.en: 'A wager: one card hidden',
    AppLanguage.fr: 'Un pari\u00a0: une carte cachée',
  },
  'tower_pouch_clan_hint': {
    AppLanguage.en: 'A skill, a stat, a piece of gear',
    AppLanguage.fr: 'Une compétence, une stat, une pièce',
  },
  'tower_not_now': {
    AppLanguage.en: 'Not now (+2 coins)',
    AppLanguage.fr: 'Pas maintenant (+2 pièces)',
  },
  // The late oath (v2.8.0): why a climb with no oath is offered one below
  // standing 6/6, in the clan's envoy's voice (Narrative).
  'tower_oath_late_dominion': {
    AppLanguage.en:
        'You climb with no banner. The Dominion leaves no lamp unlit.',
    AppLanguage.fr:
        'Vous montez sans bannière. Le Domaine ne laisse aucune lampe éteinte.',
  },
  'tower_oath_late_vigil': {
    AppLanguage.en:
        'Halfway up, and nobody has kept your count. The Vigil will.',
    AppLanguage.fr:
        'À mi-hauteur, et personne n’a tenu votre compte. La Veille le tiendra.',
  },
  'tower_oath_late_compact': {
    AppLanguage.en:
        'A climber with no ledger is a debt nobody holds. The Compact will.',
    AppLanguage.fr:
        'Qui monte sans livre est une dette que nul ne tient. Le Pacte la tiendra.',
  },
  'tower_oath_late_mire': {
    AppLanguage.en:
        'You climb far without a banner. The Mire will not wait to be asked.',
    AppLanguage.fr:
        'Sans bannière si haut\u00a0? Les Cours n’attendront pas que vous demandiez.',
  },
  'tower_oath_late_crows': {
    AppLanguage.en:
        'Far up, with no flag to carry. The Crows keep a perch for that.',
    AppLanguage.fr:
        'Si haut, sans pavillon à porter. Les Corneilles gardent un perchoir.',
  },
  'tower_oath_late_penitents': {
    AppLanguage.en: 'You climb in debt. The Penitents will make room.',
    AppLanguage.fr:
        'Vous montez en dette. Les Pénitents vous font de la place.',
  },
  'tower_one_oath': {
    AppLanguage.en: 'One oath a climb.',
    AppLanguage.fr: 'Un seul serment par ascension.',
  },
  'tower_offer_frame_title': {
    AppLanguage.en: 'The clans come to you',
    AppLanguage.fr: 'Les clans viennent à vous',
  },
  'tower_offer_frame_body': {
    AppLanguage.en:
        'News climbs a stair faster than a climber. Those who watched you pass have sent someone to the landing.',
    AppLanguage.fr:
        'La rumeur monte un escalier plus vite qu’un grimpeur. On vous a vu passer\u00a0: quelqu’un attend sur le palier.',
  },
  'tower_standing_toast_dominion': {
    AppLanguage.en: 'The Dominion thinks more of you.',
    AppLanguage.fr: 'Le Domaine vous estime davantage.',
  },
  'tower_unlock_banner_dominion': {
    AppLanguage.en: 'A door opens: the Dominion thinks you worthy of its oath.',
    AppLanguage.fr:
        'Une porte s’ouvre\u00a0: le Domaine vous juge digne de son serment.',
  },
  'tower_oath_line_dominion': {
    AppLanguage.en: 'Lamps lit, books closed: it will keep you.',
    AppLanguage.fr: 'Lampes allumées, livres fermés\u00a0: il vous gardera.',
  },
  'tower_standing_toast_vigil': {
    AppLanguage.en: 'The Vigil thinks more of you.',
    AppLanguage.fr: 'La Veille vous estime davantage.',
  },
  'tower_unlock_banner_vigil': {
    AppLanguage.en: 'A door opens: the Vigil thinks you worthy of its oath.',
    AppLanguage.fr:
        'Une porte s’ouvre\u00a0: la Veille vous juge digne de son serment.',
  },
  'tower_oath_line_vigil': {
    AppLanguage.en: 'The Vigil keeps the count. Swear, and yours is kept.',
    AppLanguage.fr: 'La Veille tient le compte. Jurez\u00a0: le vôtre aussi.',
  },
  'tower_standing_toast_compact': {
    AppLanguage.en: 'The Compact thinks more of you.',
    AppLanguage.fr: 'Le Pacte vous estime davantage.',
  },
  'tower_unlock_banner_compact': {
    AppLanguage.en: 'A door opens: the Compact thinks you worthy of its oath.',
    AppLanguage.fr:
        'Une porte s’ouvre\u00a0: le Pacte vous juge digne de son serment.',
  },
  'tower_oath_line_compact': {
    AppLanguage.en: 'It trades in ash, but not in you.',
    AppLanguage.fr: 'Il commerce la cendre, mais pas vous.',
  },
  'tower_standing_toast_mire': {
    AppLanguage.en: 'The Mire Courts think more of you.',
    AppLanguage.fr: 'Les Cours du Marais vous estiment davantage.',
  },
  'tower_unlock_banner_mire': {
    AppLanguage.en:
        'A door opens: the Mire Courts think you worthy of their oath.',
    AppLanguage.fr:
        'Une porte s’ouvre\u00a0: les Cours du Marais vous jugent digne de leur serment.',
  },
  'tower_oath_line_mire': {
    AppLanguage.en: 'Nothing forgotten. Swear, and be remembered kindly.',
    AppLanguage.fr: 'Elles n’oublient rien. Jurez, et c’est en bien.',
  },
  'tower_standing_toast_crows': {
    AppLanguage.en: 'The Crows think more of you.',
    AppLanguage.fr: 'Les Corneilles vous estiment davantage.',
  },
  'tower_unlock_banner_crows': {
    AppLanguage.en: 'A door opens: the Crows think you worthy of their oath.',
    AppLanguage.fr:
        'Une porte s’ouvre\u00a0: les Corneilles vous jugent digne de leur serment.',
  },
  'tower_oath_line_crows': {
    AppLanguage.en: 'Salt on the rope: they carry you if you carry them.',
    AppLanguage.fr:
        'Du sel sur la corde\u00a0: portez-les, elles vous porteront.',
  },
  'tower_standing_toast_penitents': {
    AppLanguage.en: 'The Penitents think more of you.',
    AppLanguage.fr: 'Les Pénitents vous estiment davantage.',
  },
  'tower_unlock_banner_penitents': {
    AppLanguage.en:
        'A door opens: the Penitents think you worthy of their oath.',
    AppLanguage.fr:
        'Une porte s’ouvre\u00a0: les Pénitents vous jugent digne de leur serment.',
  },
  'tower_oath_line_penitents': {
    AppLanguage.en: 'They climb on their knees: they will make room.',
    AppLanguage.fr: 'Ils montent à genoux\u00a0: ils vous feront place.',
  },
  // The Tower's dice bag (towerDiceOf): a die gained waits in it.
  'tower_dice_in_play': {
    AppLanguage.en: 'In play',
    AppLanguage.fr: 'En jeu',
  },
  'tower_dice_roll': {
    AppLanguage.en: 'Roll this die',
    AppLanguage.fr: 'Lancer ce dé',
  },
  'tower_dice_resonates': {
    AppLanguage.en: 'Resonates',
    AppLanguage.fr: 'Résonne',
  },
  'tower_dice_new': {
    AppLanguage.en: 'New',
    AppLanguage.fr: 'Nouveau',
  },
  // Heat (v2.9.0, docs/simulation/tower-heat.md): the plain climb and the
  // five levels (tower_tables.dart's towerHeatLevels: tower_heat_<id> and
  // its curse line), then the picker's, the chip's, the curse list's and
  // the end screen's lines. Narrative's wording
  // (docs/narrative/drafts/tower-heat-and-coins-wording.md); no figure in
  // the text, so Core can retune a curse without touching a string.
  'tower_hand_change': {
    AppLanguage.en: 'Change the hand',
    AppLanguage.fr: 'Changer la main',
  },
  'tower_hand_skip': {
    AppLanguage.en: 'Skip the table',
    AppLanguage.fr: 'Passer la table',
  },
  'tower_hand_banish_first': {
    AppLanguage.en: 'Hold a card first',
    AppLanguage.fr: 'Tenez d’abord une carte',
  },
  // The direct path (2.10.522): the die's swap mark on the fight page, and the
  // sheet of the hero's dice it opens before the first roll.
  // The fire's flag (2.10.522): a guardian's floor says so under "Fight".
  // The floor's setback on the fire's flag (2.10.523): told before the
  // fight, rolled after the win.
  'tower_banner_setback': {
    AppLanguage.en: '{stat} {p}%',
    AppLanguage.fr: '{stat} {p}\u00a0%',
  },
  'tower_banner_setback_detail': {
    AppLanguage.en:
        'After the fight, a {stat} test. Fail: back to floor {f}. Pass: +{g} potions.',
    AppLanguage.fr:
        'Après le combat, un test de {stat}. Échec\u00a0: retour à l’étage {f}. Réussite\u00a0: +{g} potions.',
  },
  'tower_banner_guardian': {
    AppLanguage.en: 'Guardian',
    AppLanguage.fr: 'Gardien',
  },
  // A guardian named by its kind, the same word on the flag, the fight's plate
  // and the end page (2.10.541, the manager's rule: two foes, two words).
  'tower_banner_warden': {AppLanguage.en: 'Warden', AppLanguage.fr: 'Gardien'},
  'tower_banner_boss': {AppLanguage.en: 'Boss', AppLanguage.fr: 'Boss'},
  'tower_die_swap': {
    AppLanguage.en: 'Change die',
    AppLanguage.fr: 'Changer de dé',
  },
  'tower_die_pick_title': {
    AppLanguage.en: 'Fight with',
    AppLanguage.fr: 'Combattre avec',
  },
  'tower_fight_with': {
    AppLanguage.en: 'Fight with {die}',
    AppLanguage.fr: 'Combattre avec {die}',
  },
  'tower_pedlar_title': {
    AppLanguage.en: 'The pedlar',
    AppLanguage.fr: 'Le colporteur',
  },
  'tower_pedlar_ask': {
    AppLanguage.en: 'Buy a potion for {n} coins?',
    AppLanguage.fr: 'Acheter une potion pour {n} pièces\u00a0?',
  },
  'tower_pedlar_yes': {
    AppLanguage.en: 'Yes, buy it',
    AppLanguage.fr: 'Oui, l’acheter',
  },
  'tower_pedlar_no': {
    AppLanguage.en: 'Go on',
    AppLanguage.fr: 'Continuer',
  },
  // v2.10.159, the playtest's hints (Narrative's words,
  // docs/proposals/tower-playtest-hints.md).
  'tower_perception_dice_hint': {
    AppLanguage.en: 'Perception shows their dice.',
    AppLanguage.fr: 'La Perception révèle leurs dés.',
  },
  'tower_perception_dice_hint_long': {
    AppLanguage.en: 'Not yet legible. Enough Perception, and their dice show.',
    AppLanguage.fr:
        'Pas encore lisible. Avec assez de Perception, leurs dés se montrent.',
  },
  'tower_looks_locked': {
    AppLanguage.en: 'The Looks are sealed. Buy every Unlock to open them.',
    AppLanguage.fr:
        'Les looks sont scellés. Achetez tous les déblocages pour les ouvrir.',
  },
  'settings_group_fights': {
    AppLanguage.en: 'Fights',
    AppLanguage.fr: 'Combats',
  },
  'settings_group_tower': {
    AppLanguage.en: 'The Tower',
    AppLanguage.fr: 'La Tour',
  },
  'settings_group_story': {
    AppLanguage.en: 'Story',
    AppLanguage.fr: 'Histoire',
  },
  'tower_perks_locked': {
    AppLanguage.en: 'The Perks are sealed. Buy every Unlock to open them.',
    AppLanguage.fr:
        'Les atouts sont scellés. Achetez tous les déblocages pour les ouvrir.',
  },
  'fight_throw_hint': {
    AppLanguage.en: 'Swipe up to throw',
    AppLanguage.fr: 'Glissez vers le haut pour lancer',
  },
  'fight_your_turn': {
    AppLanguage.en: 'Your turn',
    AppLanguage.fr: 'À votre tour',
  },
  // The new page's turn word (the word is « ennemis » everywhere on it).
  'simple_foe_turn': {
    AppLanguage.en: 'Foe\u2019s turn',
    AppLanguage.fr: 'Au tour des ennemis',
  },
  'foe_turn_banner': {
    AppLanguage.en: 'Foe\u2019s turn',
    AppLanguage.fr: 'Au tour des adversaires',
  },
  'foe_die_strike': {
    AppLanguage.en: 'Strike',
    AppLanguage.fr: 'Frappe',
  },
  'foe_die_releases': {
    AppLanguage.en: 'releases next',
    AppLanguage.fr: 'libéré au prochain tour',
  },
  // A foe winding up a big hit, always shown in the Tower (2.10.441): its
  // chip’s two words, and the sentence a tap opens.
  'foe_sheet_big_hit': {
    AppLanguage.en: 'Big hit: {n}, unless you break it',
    AppLanguage.fr: 'Gros coup\u00a0: {n}, sauf si vous le brisez',
  },
  'foe_windup_title': {
    AppLanguage.en: 'Big hit!',
    AppLanguage.fr: 'Gros coup\u00a0!',
  },
  'foe_windup_next': {
    AppLanguage.en: 'next turn',
    AppLanguage.fr: 'au prochain tour',
  },
  'foe_windup_now': {
    AppLanguage.en: 'this turn',
    AppLanguage.fr: 'ce tour-ci',
  },
  'foe_windup_line': {
    AppLanguage.en: 'Big hit next turn: strike hard to break it, or guard.',
    AppLanguage.fr:
        'Gros coup au prochain tour\u00a0: frappez fort pour le briser, ou gardez-vous.',
  },
  'foe_windup_line_now': {
    AppLanguage.en: 'Big hit this turn: strike hard to break it, or guard.',
    AppLanguage.fr:
        'Gros coup ce tour-ci\u00a0: frappez fort pour le briser, ou gardez-vous.',
  },
  'foe_die_damage': {
    AppLanguage.en: 'Damage',
    AppLanguage.fr: 'Dégâts',
  },
  'foe_die_before_weaken': {
    AppLanguage.en: '{n} (before your armour)',
    AppLanguage.fr: '{n} (avant votre armure)',
  },
  'told_after_armour': {
    AppLanguage.en: '{n} after armour',
    AppLanguage.fr: '{n} après armure',
  },
  'foe_die_element': {
    AppLanguage.en: 'Element',
    AppLanguage.fr: 'Élément',
  },
  'foe_die_target': {
    AppLanguage.en: 'Target',
    AppLanguage.fr: 'Cible',
  },
  'foe_die_move': {
    AppLanguage.en: 'Move',
    AppLanguage.fr: 'Coup',
  },
  'foe_die_faces': {
    AppLanguage.en: 'Its die\u2019s faces',
    AppLanguage.fr: 'Les faces de son dé',
  },
  'foe_die_then': {
    AppLanguage.en: 'then: {move}',
    AppLanguage.fr: 'ensuite\u00a0: {move}',
  },
  'foe_die_close': {
    AppLanguage.en: 'Close',
    AppLanguage.fr: 'Fermer',
  },
  'tower_heat_step_title': {
    AppLanguage.en: 'The Heat',
    AppLanguage.fr: 'La Chaleur',
  },
  'tower_heat_tab_ladder': {
    AppLanguage.en: 'Ladder',
    AppLanguage.fr: 'Échelle',
  },
  'tower_heat_tab_carte': {
    AppLanguage.en: 'À la carte',
    AppLanguage.fr: 'À la carte',
  },
  'tower_carte_locked': {
    AppLanguage.en: 'Win the Tower ({heat}) to open this.',
    AppLanguage.fr: 'Gagnez la Tour ({heat}) pour l’ouvrir.',
  },
  'tower_carte_hint': {
    AppLanguage.en: 'Pick 2 or 3 rules.',
    AppLanguage.fr: 'Choisissez 2 ou 3 règles.',
  },
  'tower_carte_marks': {
    AppLanguage.en: 'Marks ×{n}',
    AppLanguage.fr: 'Marques ×{n}',
  },
  'tower_carte_weight': {
    AppLanguage.en: '+{n}% marks',
    AppLanguage.fr: '+{n}\u00a0% de marques',
  },
  'tower_carte_best': {
    AppLanguage.en: 'Best floor {n}',
    AppLanguage.fr: 'Meilleur étage {n}',
  },
  'tower_carte_won': {
    AppLanguage.en: 'won',
    AppLanguage.fr: 'gagné',
  },
  'tower_start_new_card': {
    AppLanguage.en: 'A new climb',
    AppLanguage.fr: 'Une nouvelle ascension',
  },
  'tower_start_new_climb': {
    AppLanguage.en: 'Start a new climb',
    AppLanguage.fr: 'Commencer une nouvelle ascension',
  },
  'tower_heat_plain': {
    AppLanguage.en: 'The plain climb',
    AppLanguage.fr: 'L’ascension simple',
  },
  'tower_heat_plain_line': {
    AppLanguage.en: 'Today’s climb, as the Tower made it.',
    AppLanguage.fr: 'L’ascension du jour, telle que la Tour l’a faite.',
  },
  'tower_heat_embers': {
    AppLanguage.en: 'Embers',
    AppLanguage.fr: 'Braises',
  },
  'tower_heat_embers_line': {
    AppLanguage.en: 'Every foe hits a little harder.',
    AppLanguage.fr: 'Chaque adversaire frappe un peu plus fort.',
  },
  'tower_heat_smoke': {
    AppLanguage.en: 'Smoke',
    AppLanguage.fr: 'Fumée',
  },
  'tower_heat_smoke_line': {
    AppLanguage.en: 'Wardens and bosses carry more affixes.',
    AppLanguage.fr: 'Les gardiens et les boss portent plus d’affixes.',
  },
  'tower_heat_flame': {
    AppLanguage.en: 'Flame',
    AppLanguage.fr: 'Flamme',
  },
  'tower_heat_flame_line': {
    AppLanguage.en:
        'You recover less after a floor, and Elites turn up more often in the upper Tower.',
    AppLanguage.fr:
        'Vous récupérez moins après un étage, et les Élites se montrent plus souvent dans la haute Tour.',
  },
  'tower_heat_pyre': {
    AppLanguage.en: 'Pyre',
    AppLanguage.fr: 'Bûcher',
  },
  'tower_heat_pyre_line': {
    AppLanguage.en: 'Some floors give nothing now, and foes are tougher above.',
    AppLanguage.fr:
        'Certains étages ne donnent plus rien, et les adversaires sont plus coriaces plus haut.',
  },
  'tower_heat_ash': {
    AppLanguage.en: 'Ash',
    AppLanguage.fr: 'Cendre',
  },
  'tower_heat_ash_line': {
    AppLanguage.en:
        'The upper Tower is fiercer still, and a gift turns the rival clans harder against you.',
    AppLanguage.fr:
        'La haute Tour est plus féroce encore, et un don braque plus fort les clans rivaux contre vous.',
  },
  'tower_heat_by_calling': {
    AppLanguage.en: 'Best Heat by calling',
    AppLanguage.fr: 'Meilleur niveau de Chaleur par vocation',
  },
  'tower_heat_locked': {
    AppLanguage.en: 'Win at the top ({heat}) to open',
    AppLanguage.fr: 'Gagnez au sommet ({heat}) pour ouvrir',
  },
  'tower_heat_marks': {
    AppLanguage.en: 'Marks ×{n}',
    AppLanguage.fr: 'Marques ×{n}',
  },
  'tower_heat_curses_title': {
    AppLanguage.en: 'Curses in force this climb',
    AppLanguage.fr: 'Malédictions en vigueur durant cette ascension',
  },
  'tower_heat_curse_new': {
    AppLanguage.en: 'new',
    AppLanguage.fr: 'nouvelle',
  },
  'tower_heat_end': {
    AppLanguage.en: '{heat} · marks ×{n}',
    AppLanguage.fr: '{heat} · marques ×{n}',
  },
  'tower_heat_opened': {
    AppLanguage.en: 'Open: {heat}',
    AppLanguage.fr: 'Niveau ouvert\u00a0: {heat}',
  },
  'tower_heat_record': {
    AppLanguage.en: 'Your best climb',
    AppLanguage.fr: 'Votre meilleure ascension',
  },
  'tower_heat_ash_done': {
    AppLanguage.en: 'Ash conquered',
    AppLanguage.fr: 'Cendre conquise',
  },
  // Tower coins, perks and trims (v2.10.0, docs/simulation/tower-coins.md;
  // Narrative's wording, tower-heat-and-coins-wording.md).
  'tower_perk_purse': {
    AppLanguage.en: 'Purse',
    AppLanguage.fr: 'Bourse',
  },
  'tower_perk_purse_line': {
    AppLanguage.en: 'Start the climb with coins in hand.',
    AppLanguage.fr: 'Commencez l’ascension avec des pièces en poche.',
  },
  // Rules 4 (the redesigned perk); the line above stays for rules-3 climbs.
  'tower_perk_purse_line_r4': {
    AppLanguage.en:
        'Start with a purse of coins, and buy a potion on any landing.',
    AppLanguage.fr:
        'Commencez avec une bourse de pièces, et achetez une potion à chaque palier.',
  },
  'tower_perk_deep_pockets': {
    AppLanguage.en: 'Deep pockets',
    AppLanguage.fr: 'Poches profondes',
  },
  'tower_perk_deep_pockets_line': {
    AppLanguage.en: 'Room for one more potion in the bag.',
    AppLanguage.fr: 'De la place pour une potion de plus dans le sac.',
  },
  // Rules 4 (the redesigned perk); the line above stays for rules-3 climbs.
  'tower_perk_deep_pockets_line_r4': {
    AppLanguage.en:
        'The flask holds potions for every fight, and the bag has room for one more.',
    AppLanguage.fr:
        'La fiole contient des potions pour chaque combat, et le sac a de la place pour une de plus.',
  },
  'tower_perk_early_word': {
    AppLanguage.en: 'Early word',
    AppLanguage.fr: 'Mot d’avance',
  },
  'tower_perk_early_word_line': {
    AppLanguage.en: 'The late oath comes sooner.',
    AppLanguage.fr: 'Le serment tardif vient plus tôt.',
  },
  // Rules 4 (the redesigned perk); the line above stays for rules-3 climbs.
  'tower_perk_early_word_line_r4': {
    AppLanguage.en:
        'Wardens and bosses give extra flask potions; the late oath comes sooner.',
    AppLanguage.fr:
        'Gardiens et boss donnent des potions en plus\u00a0; le serment tardif vient plus tôt.',
  },
  'tower_perk_old_friend': {
    AppLanguage.en: 'Old friend',
    AppLanguage.fr: 'Vieil ami',
  },
  'tower_perk_old_friend_line': {
    AppLanguage.en: 'One clan of the climb starts out thinking better of you.',
    AppLanguage.fr:
        'Un clan de l’ascension vous estime déjà davantage au départ.',
  },
  // Rules 4 (the redesigned perk); the line above stays for rules-3 climbs.
  'tower_perk_old_friend_line_r4': {
    AppLanguage.en: 'Start with a piece of gear from a much better chest.',
    AppLanguage.fr:
        'Commencez avec une pièce d’équipement tirée d’un coffre bien meilleur.',
  },
  'tower_perk_second_wind': {
    AppLanguage.en: 'Second wind',
    AppLanguage.fr: 'Second souffle',
  },
  'tower_perk_second_wind_line': {
    AppLanguage.en: 'After a warden or a boss, you get your breath back.',
    AppLanguage.fr: 'Après un gardien ou un boss, vous reprenez votre souffle.',
  },
  // Rules 4 (the redesigned perk); the line above stays for rules-3 climbs.
  'tower_perk_second_wind_line_r4': {
    AppLanguage.en:
        'You recover a little after every floor, and more after a warden or a boss.',
    AppLanguage.fr:
        'Vous récupérez un peu après chaque étage, et davantage après un gardien ou un boss.',
  },
  'tower_perk_keen_eye': {
    AppLanguage.en: 'Keen eye',
    AppLanguage.fr: 'Œil vif',
  },
  'tower_perk_keen_eye_line': {
    AppLanguage.en: 'The first boon is a rarity better.',
    AppLanguage.fr: 'La première faveur est d’une rareté supérieure.',
  },
  // Rules 4 (the redesigned perk); the line above stays for rules-3 climbs.
  'tower_perk_keen_eye_line_r4': {
    AppLanguage.en: 'You see what every face-down card holds.',
    AppLanguage.fr: 'Vous voyez ce que contient chaque carte face cachée.',
  },
  'tower_perk_free_hand': {
    AppLanguage.en: 'Free hand',
    AppLanguage.fr: 'Main libre',
  },
  'tower_perk_free_hand_line': {
    AppLanguage.en: 'Your first reroll of each climb costs nothing.',
    AppLanguage.fr: 'Votre premier retirage de chaque ascension ne coûte rien.',
  },
  // Rules 4 (the redesigned perk); the line above stays for rules-3 climbs.
  'tower_perk_free_hand_line_r4': {
    AppLanguage.en:
        'The first reroll of each table is free on the lower floors.',
    AppLanguage.fr:
        'Le premier retirage de chaque table ne coûte rien dans les étages bas.',
  },
  'tower_perk_fourth_card': {
    AppLanguage.en: 'Fourth card',
    AppLanguage.fr: 'Quatrième carte',
  },
  'tower_perk_fourth_card_line': {
    AppLanguage.en: 'The first boon tables show one card more.',
    AppLanguage.fr:
        'Les premières tables de faveurs montrent une carte de plus.',
  },
  // Rules 4 (the redesigned perk); the line above stays for rules-3 climbs.
  'tower_perk_fourth_card_line_r4': {
    AppLanguage.en:
        'One more piece in the Gear pouch on the lower and middle floors, and one more card on your first Level Ups.',
    AppLanguage.fr:
        'Une pièce de plus dans la bourse d’Équipement aux étages bas et moyens, et une carte de plus à vos premières montées de niveau.',
  },
  // Rules 4: what lies under the gamble card (a name for the Perception hint
  // that reads the kind, a line when it is turned over) and the hints.
  'tower_gamble_gilded': {
    AppLanguage.en: 'Gilded',
    AppLanguage.fr: 'Dorée',
  },
  'tower_gamble_gilded_line': {
    AppLanguage.en:
        'The best of the spoils comes from a finer chest than it looked.',
    AppLanguage.fr:
        'Le meilleur du butin sort d’un coffre plus beau qu’il n’y paraissait.',
  },
  'tower_gamble_twin': {
    AppLanguage.en: 'Twin',
    AppLanguage.fr: 'Jumelle',
  },
  'tower_gamble_twin_line': {
    AppLanguage.en: 'Beneath it, both the other cards: take them all.',
    AppLanguage.fr: 'Dessous, les deux autres cartes\u00a0: prenez-les toutes.',
  },
  'tower_gamble_hoard': {
    AppLanguage.en: 'Hoard',
    AppLanguage.fr: 'Magot',
  },
  'tower_gamble_hoard_line': {
    AppLanguage.en: 'A hoard of coins was tucked in behind it.',
    AppLanguage.fr: 'Un magot de pièces était glissé derrière.',
  },
  'tower_gamble_dud': {
    AppLanguage.en: 'Dud',
    AppLanguage.fr: 'Fausse carte',
  },
  'tower_gamble_dud_line': {
    AppLanguage.en: 'Nothing. It was only a card.',
    AppLanguage.fr: 'Rien. Ce n’était qu’une carte.',
  },
  'tower_gamble_wound': {
    AppLanguage.en: 'Wound',
    AppLanguage.fr: 'Blessure',
  },
  'tower_gamble_wound_line': {
    AppLanguage.en: 'It bites: you lose a good part of your health.',
    AppLanguage.fr:
        'Elle mord\u00a0: vous perdez une bonne part de vos forces.',
  },
  'tower_gamble_spill': {
    AppLanguage.en: 'Spill',
    AppLanguage.fr: 'Fiole brisée',
  },
  'tower_gamble_spill_line': {
    AppLanguage.en:
        'A flask spills in your bag; with none to spill, it costs you health.',
    AppLanguage.fr:
        'Une fiole se renverse dans votre sac\u00a0; sans fiole, cela vous coûte des forces.',
  },
  'tower_gamble_bright': {
    AppLanguage.en: 'Bright',
    AppLanguage.fr: 'Éclat',
  },
  'tower_gamble_bright_line': {
    AppLanguage.en: 'The skill shines a rarity higher.',
    AppLanguage.fr: 'La compétence brille d’une rareté de plus.',
  },
  'tower_gamble_hex': {
    AppLanguage.en: 'Hex',
    AppLanguage.fr: 'Mauvais sort',
  },
  'tower_gamble_hex_line': {
    AppLanguage.en: 'A hex: the next floor’s foes will be tougher.',
    AppLanguage.fr:
        'Un mauvais sort\u00a0: les adversaires du prochain étage seront plus coriaces.',
  },
  'tower_gamble_hint_good': {
    AppLanguage.en: 'It feels lucky.',
    AppLanguage.fr: 'Elle semble porter chance.',
  },
  'tower_gamble_hint_bad': {
    AppLanguage.en: 'Something about it feels wrong.',
    AppLanguage.fr: 'Quelque chose en elle sonne faux.',
  },
  'tower_gamble_hint_kind': {
    AppLanguage.en: 'You can tell what it is: {name}.',
    AppLanguage.fr: 'Vous devinez ce que c’est\u00a0: {name}.',
  },
  'tower_trim_moth': {
    AppLanguage.en: 'Moth trim',
    AppLanguage.fr: 'Galon de mite',
  },
  'tower_trim_stitch': {
    AppLanguage.en: 'Stitch trim',
    AppLanguage.fr: 'Galon de fil',
  },
  'tower_trim_brass': {
    AppLanguage.en: 'Brass trim',
    AppLanguage.fr: 'Galon de laiton',
  },
  'tower_trim_bone': {
    AppLanguage.en: 'Bone trim',
    AppLanguage.fr: 'Galon d’os',
  },
  'tower_trim_lamp': {
    AppLanguage.en: 'Lamp trim',
    AppLanguage.fr: 'Galon de lampe',
  },
  'tower_trim_ash': {
    AppLanguage.en: 'Ash trim: earned at Ash, never sold',
    AppLanguage.fr: 'Galon de cendre\u00a0: gagné à Cendre, jamais vendu',
  },
  'tower_marks_tab_unlocks': {
    AppLanguage.en: 'Unlocks',
    AppLanguage.fr: 'Déblocages',
  },
  'tower_marks_tab_perks': {
    AppLanguage.en: 'Perks',
    AppLanguage.fr: 'Atouts',
  },
  'tower_marks_tab_looks': {
    AppLanguage.en: 'Looks',
    AppLanguage.fr: 'Apparences',
  },
  'tower_perk_worn': {
    AppLanguage.en: 'Worn',
    AppLanguage.fr: 'Porté',
  },
  'tower_perk_worn_n': {
    AppLanguage.en: 'Worn {n}',
    AppLanguage.fr: 'Porté {n}',
  },
  'tower_perk_owned': {
    AppLanguage.en: 'Owned',
    AppLanguage.fr: 'Possédé',
  },
  'tower_perks_hint': {
    AppLanguage.en:
        'Perks are chosen at the door and worn for the whole climb.',
    AppLanguage.fr:
        'Les atouts se choisissent à la porte et se portent durant toute l’ascension.',
  },
  'tower_perk_next': {
    AppLanguage.en: 'Next perk: {perk}, {n} more marks',
    AppLanguage.fr: 'Prochain atout\u00a0: {perk}, encore {n} marques',
  },
  'tower_tree_full': {
    AppLanguage.en:
        'Every unlock is owned: the tree is full. Marks now buy perks and looks.',
    AppLanguage.fr:
        'Tout est débloqué\u00a0: l’arbre est plein. Les marques achètent désormais des atouts et des apparences.',
  },
  'tower_door_perks': {
    AppLanguage.en: 'Perks for this climb',
    AppLanguage.fr: 'Atouts pour cette ascension',
  },
  'tower_door_slot': {
    AppLanguage.en: 'Slot {n}: choose',
    AppLanguage.fr: 'Emplacement {n}\u00a0: choisir',
  },
  // The title of the pick a slot opens (UX-3's draft, for Narrative).
  'tower_door_pick_title': {
    AppLanguage.en: 'A perk for slot {n}',
    AppLanguage.fr: 'Un atout pour l’emplacement {n}',
  },
  // Doors (ruleset 12): a fork's three doors, named and told in a line.
  'tower_door_title': {
    AppLanguage.en: 'Three doors',
    AppLanguage.fr: 'Trois portes',
  },
  'tower_door_skipped': {
    AppLanguage.en: 'The way up carries you past the doors.',
    AppLanguage.fr: 'La voie vous emporte au-dessus des portes.',
  },
  'tower_door_test': {
    AppLanguage.en: 'Trial',
    AppLanguage.fr: 'Épreuve',
  },
  'tower_door_test_line': {
    AppLanguage.en: 'The wall asks something of you.',
    AppLanguage.fr: 'Le mur exige quelque chose de vous.',
  },
  'tower_door_parley': {
    AppLanguage.en: 'Parley',
    AppLanguage.fr: 'Pourparlers',
  },
  'tower_door_parley_line': {
    AppLanguage.en: 'Someone waits to talk.',
    AppLanguage.fr: 'Quelqu’un attend pour parler.',
  },
  'tower_door_rival': {
    AppLanguage.en: 'Rival',
    AppLanguage.fr: 'Rival',
  },
  'tower_door_rival_line': {
    AppLanguage.en: 'A shadow climbs ahead of you.',
    AppLanguage.fr: 'Une ombre grimpe devant vous.',
  },
  'tower_door_shortcut': {
    AppLanguage.en: 'Stair',
    AppLanguage.fr: 'Escalier',
  },
  'tower_door_shortcut_line': {
    AppLanguage.en: 'A narrow stair, and a harder guard.',
    AppLanguage.fr: 'Un escalier étroit, et un garde plus coriace.',
  },
  'tower_door_merchant': {
    AppLanguage.en: 'Merchant',
    AppLanguage.fr: 'Marchand',
  },
  'tower_door_merchant_line': {
    AppLanguage.en: 'A lamp, a table, wares for coin.',
    AppLanguage.fr: 'Une lampe, une table, des marchandises contre des pièces.',
  },
  'tower_door_bargain': {
    AppLanguage.en: 'Bargain',
    AppLanguage.fr: 'Marché',
  },
  'tower_door_bargain_line': {
    AppLanguage.en: 'Someone names a price, and a prize.',
    AppLanguage.fr: 'Quelqu’un annonce un prix, et un gain.',
  },
  'tower_door_rest': {
    AppLanguage.en: 'Rest',
    AppLanguage.fr: 'Repos',
  },
  'tower_door_rest_line': {
    AppLanguage.en: 'A quiet landing. Breathe.',
    AppLanguage.fr: 'Un palier tranquille. Reprenez souffle.',
  },
  'tower_door_elite': {
    AppLanguage.en: 'Elite',
    AppLanguage.fr: 'Élite',
  },
  'tower_door_elite_line': {
    AppLanguage.en: 'A harder fight, a richer chest.',
    AppLanguage.fr: 'Un combat plus dur, un coffre plus riche.',
  },
  'tower_end_floors': {
    AppLanguage.en: 'Floors',
    AppLanguage.fr: 'Étages',
  },
  'tower_end_wardens': {
    AppLanguage.en: 'Wardens',
    AppLanguage.fr: 'Gardiens',
  },
  'tower_end_bosses': {
    AppLanguage.en: 'Bosses',
    AppLanguage.fr: 'Boss',
  },
  'tower_end_refusals': {
    AppLanguage.en: 'Refusals',
    AppLanguage.fr: 'Refus',
  },
  'tower_end_heat': {
    AppLanguage.en: 'Heat: {heat} ×{n}',
    AppLanguage.fr: 'Niveau\u00a0: {heat} ×{n}',
  },
  'tower_end_first_win': {
    AppLanguage.en: 'First win at this heat',
    AppLanguage.fr: 'Première victoire à ce niveau',
  },
  'tower_end_banked': {
    AppLanguage.en: 'Ash Marks banked',
    AppLanguage.fr: 'Marques de cendre mises de côté',
  },
  'tower_end_coins_lost': {
    AppLanguage.en: 'Coins left: {n} (lost)',
    AppLanguage.fr: 'Pièces restantes\u00a0: {n} (perdues)',
  },
  // The death recap's hints (one by what the build lacked, else one by the
  // cause) and the weak gifts' health line.
  'tower_recap_hint_oath': {
    AppLanguage.en: 'No oath sworn. A clan’s oath changes how the stair plays.',
    AppLanguage.fr:
        'Aucun serment prêté. Le serment d’un clan change la montée.',
  },
  'tower_recap_hint_potions': {
    AppLanguage.en:
        'Keep a couple of potions in the bag: they decide the hard fights.',
    AppLanguage.fr:
        'Gardez quelques potions dans le sac\u00a0: elles décident les combats durs.',
  },
  // Fell with a potion they had the time to drink (#1744).
  'tower_recap_hint_potion_unused': {
    AppLanguage.en: 'A potion kept is a potion lost: drink before the blow.',
    AppLanguage.fr: 'Potion gardée, potion perdue\u00a0: buvez avant le coup.',
  },
  'tower_recap_hint_die': {
    AppLanguage.en:
        'Carry a die other than your calling’s: it covers what yours cannot.',
    AppLanguage.fr:
        'Portez un dé autre que celui de votre vocation\u00a0: il couvre ce que le vôtre ne peut pas.',
  },
  'tower_recap_hint_gear': {
    AppLanguage.en:
        'Your gear lagged the floors. Take and wear what they offer.',
    AppLanguage.fr:
        'Votre équipement a pris du retard sur les étages. Prenez ce qu’ils offrent.',
  },
  'tower_recap_hint_spell': {
    AppLanguage.en:
        'No spell in your hand. One well-timed spell can turn a fight.',
    AppLanguage.fr:
        'Aucun sort en main. Un sort bien placé peut retourner un combat.',
  },
  'tower_recap_hint_spell_mage': {
    AppLanguage.en:
        'No spell in your hand. One well-timed spell can turn a fight.',
    AppLanguage.fr:
        'Aucun sort en main. Un sort bien placé peut retourner un combat.',
  },
  'tower_recap_hint_cause_status': {
    AppLanguage.en: 'A status wore you down. Cleanse it, or strike first.',
    AppLanguage.fr:
        'Un statut a eu raison de vous. Purgez-le, ou frappez d’abord.',
  },
  'tower_recap_hint_cause_attrition': {
    AppLanguage.en: 'Small hits added up. Heal before the fight, not after.',
    AppLanguage.fr:
        'Les petits coups ont fini par peser. Soignez-vous avant le combat.',
  },
  'tower_recap_hint_cause_boss': {
    AppLanguage.en: 'A boss punishes the wrong die. Read its weakness first.',
    AppLanguage.fr:
        'Un boss punit le mauvais dé. Lisez d’abord son point faible.',
  },
  'tower_recap_hint_cause_burst': {
    AppLanguage.en: 'One big blow ended it. Go into the fight in good health.',
    AppLanguage.fr:
        'Un seul grand coup a tout fini. Entrez au combat en bonne santé.',
  },
  'tower_recap_hint_cause_ambush': {
    AppLanguage.en: 'The foes struck first. Watch for the Ambush tag.',
    AppLanguage.fr:
        'Les adversaires ont frappé les premiers. Repérez l’étiquette Embuscade.',
  },
  'tower_recap_hint_cause_elite': {
    AppLanguage.en: 'An Elite was the end of you. Meet it with your best dice.',
    AppLanguage.fr:
        'Un adversaire d’élite a eu raison de vous. Sortez vos meilleurs dés.',
  },
  'tower_recap_hint_cause_affix': {
    AppLanguage.en: 'An affix turned the fight. Read it before you strike.',
    AppLanguage.fr:
        'Un affixe a retourné le combat. Lisez-le avant de frapper.',
  },
  'tower_recap_hint_cause_plain': {
    AppLanguage.en: 'The stair is the same every climb; you are not.',
    AppLanguage.fr:
        'L’escalier est le même à chaque ascension\u00a0; pas vous.',
  },
  'tower_gift_health': {
    AppLanguage.en: 'More health for the rest of the climb.',
    AppLanguage.fr: 'Plus de santé pour le reste de l’ascension.',
  },
  'tower_coins_name': {
    AppLanguage.en: 'Tower coins',
    AppLanguage.fr: 'Pièces de la Tour',
  },
  'tower_coins_chip': {
    AppLanguage.en: '{n}',
    AppLanguage.fr: '{n}',
  },
  'tower_coins_gained': {
    AppLanguage.en: '+{n} coins',
    AppLanguage.fr: '+{n} pièces',
  },
  'tower_reroll': {
    AppLanguage.en: 'Reroll',
    AppLanguage.fr: 'Retirer',
  },
  'tower_reroll_price': {
    AppLanguage.en: 'Reroll · {n}',
    AppLanguage.fr: 'Retirer · {n}',
  },
  'tower_banish': {
    AppLanguage.en: 'Banish',
    AppLanguage.fr: 'Bannir',
  },
  'tower_banish_confirm': {
    AppLanguage.en: 'Banish this card for good? It will not return this climb.',
    AppLanguage.fr:
        'Bannir cette carte\u00a0? Elle ne reviendra pas durant cette ascension.',
  },
  'tower_merchant_extra_boon': {
    AppLanguage.en: 'Another boon',
    AppLanguage.fr: 'Une autre faveur',
  },
  'tower_merchant_smith': {
    AppLanguage.en: 'Recut a face',
    AppLanguage.fr: 'Retailler une face',
  },
  'tower_merchant_smith_text': {
    AppLanguage.en: 'The graver raises one face of one of your dice a notch.',
    AppLanguage.fr: 'Le burin hausse d’un cran une face d’un de vos dés.',
  },
  'tower_merchant_smith_sold': {
    AppLanguage.en: 'sold out here',
    AppLanguage.fr: 'épuisé ici',
  },
  'tower_merchant_smith_die': {
    AppLanguage.en: 'Which die?',
    AppLanguage.fr: 'Quel dé\u00a0?',
  },
  'tower_merchant_smith_face': {
    AppLanguage.en: 'Which face?',
    AppLanguage.fr: 'Quelle face\u00a0?',
  },
  'tower_merchant_smith_to': {
    AppLanguage.en: '{from} → {to}',
    AppLanguage.fr: '{from} → {to}',
  },
  'tower_merchant_smith_none': {
    AppLanguage.en: 'cannot be recut',
    AppLanguage.fr: 'ne peut plus être retaillée',
  },
  // The Hooded Stranger (rules 19, tower_stranger.dart): Narrative's words.
  'tower_stranger_name': {
    AppLanguage.en: 'The Hooded Stranger',
    AppLanguage.fr: 'L’Inconnu encapuchonné',
  },
  'tower_stranger_body': {
    AppLanguage.en:
        'A cloak spread on the stone, and on it things from no stair you know. He does not look up.',
    AppLanguage.fr:
        'Une cape étalée sur la pierre, et dessus des choses d’aucun escalier que vous connaissiez. Il ne lève pas les yeux.',
  },
  'tower_stranger_greeting': {
    AppLanguage.en: '“Look. Nothing here is lying.”',
    AppLanguage.fr: '«\u00a0Regardez. Rien ici ne ment.\u00a0»',
  },
  // The Market's screen (v2.10.276, tower_market_screen.dart).
  'tower_market_title': {
    AppLanguage.en: 'The Market',
    AppLanguage.fr: 'Le marché'
  },
  'tower_market_hint': {
    AppLanguage.en: 'Tap a merchant to see his goods',
    AppLanguage.fr: 'Touchez un marchand pour voir ses articles',
  },
  'tower_market_greet_trader': {
    AppLanguage.en:
        'Coins first, friend. Salves, potions, and a boon if you dare.',
    AppLanguage.fr:
        'Les pièces d’abord, l’ami. Baumes, potions, et une faveur si vous l’osez.',
  },
  // Floor 9's trader, before the floor-10 boss (#1241).
  'tower_market_greet_floor9': {
    AppLanguage.en:
        'The Blank Judge holds the next floor, friend. Mend first, and stock up on potions.',
    AppLanguage.fr:
        'Le Juge sans visage tient l’étage d’après. Soignez-vous, prenez des potions, l’ami.',
  },
  'tower_market_greet_smith': {
    AppLanguage.en: 'Bring me a die and a few coins, and I will recut a face.',
    AppLanguage.fr:
        'Apportez-moi un dé et quelques pièces, et je retaillerai une face.',
  },
  'tower_market_close': {AppLanguage.en: 'Leave', AppLanguage.fr: 'Partir'},
  'tower_market_trader': {AppLanguage.en: 'Trader', AppLanguage.fr: 'Marchand'},
  'tower_market_smith': {AppLanguage.en: 'Smith', AppLanguage.fr: 'Forgeron'},
  'tower_market_stranger': {
    AppLanguage.en: 'The Stranger',
    AppLanguage.fr: 'L’Étranger',
  },
  'tower_market_closed': {AppLanguage.en: 'Closed', AppLanguage.fr: 'Fermé'},
  'tower_market_smith_later': {
    AppLanguage.en: 'Closed until floor {n}',
    AppLanguage.fr: 'Fermé jusqu’à l’étage {n}',
  },
  'tower_market_sold': {
    AppLanguage.en: 'Sold out',
    AppLanguage.fr: 'Tout vendu'
  },
  'tower_pouch_take': {AppLanguage.en: 'Take', AppLanguage.fr: 'Prendre'},
  // The basic faces as skills (v2.10.280, tower_basic_marks.dart).
  'tower_basic_rank_gain': {
    AppLanguage.en: '+1 {to}',
    AppLanguage.fr: '+1 {to}'
  },
  // The skill info pop-in (v2.10.333, tower_skill_info.dart).
  'tower_skill_rank': {AppLanguage.en: 'Rank', AppLanguage.fr: 'Rang'},
  'tower_skill_bonus': {
    AppLanguage.en: 'Bonus on its faces',
    AppLanguage.fr: 'Bonus sur ses faces'
  },
  'tower_basic_unit_attack': {
    AppLanguage.en: 'damage',
    AppLanguage.fr: 'dégâts'
  },
  'tower_basic_unit_defend': {
    AppLanguage.en: 'block',
    AppLanguage.fr: 'blocage'
  },
  'tower_basic_unit_heal': {AppLanguage.en: 'health', AppLanguage.fr: 'santé'},
  'tower_basic_unit_mana': {AppLanguage.en: 'mana', AppLanguage.fr: 'mana'},
  // The Drawer's own word (callingLabelKeys).
  'tower_basic_unit_mana_mage': {
    AppLanguage.en: 'ink',
    AppLanguage.fr: 'encre',
  },
  'tower_basic_rank_text_attack': {
    AppLanguage.en: 'Every Attack face on every die you hold: +1 damage.',
    AppLanguage.fr:
        'Chaque face Attaque de chaque dé que vous portez\u00a0: +1 dégât.',
  },
  'tower_basic_rank_text_defend': {
    AppLanguage.en: 'Every Defend face on every die you hold: +1 block.',
    AppLanguage.fr:
        'Chaque face Défense de chaque dé que vous portez\u00a0: +1 blocage.',
  },
  'tower_basic_rank_text_heal': {
    AppLanguage.en: 'Every Heal face on every die you hold: +1 health.',
    AppLanguage.fr:
        'Chaque face Soin de chaque dé que vous portez\u00a0: +1 santé.',
  },
  'tower_basic_rank_text_mana': {
    AppLanguage.en: 'Every Mana face on every die you hold: +1 mana.',
    AppLanguage.fr:
        'Chaque face Mana de chaque dé que vous portez\u00a0: +1 mana.',
  },
  'tower_basic_rank_text_mana_mage': {
    AppLanguage.en: 'Every Ink face on every die you hold: +1 ink.',
    AppLanguage.fr:
        'Chaque face Encre de chaque dé que vous portez\u00a0: +1 d’encre.',
  },
  'tower_ware_rare': {
    AppLanguage.en: 'A rule, held back',
    AppLanguage.fr: 'Une règle mise de côté',
  },
  'tower_ware_rare_desc': {
    AppLanguage.en: 'A rare card, the kind the Tower keeps for itself.',
    AppLanguage.fr: 'Une carte rare, de celles que la Tour garde pour elle.',
  },
  // The rule held back, to a hero who already carries a rare card.
  'tower_ware_rare_held': {
    AppLanguage.en: 'You already carry a rule card.',
    AppLanguage.fr: 'Vous portez déjà une carte de règle.',
  },
  'tower_ware_sealed': {
    AppLanguage.en: 'The sealed bundle',
    AppLanguage.fr: 'Le ballot scellé',
  },
  'tower_ware_sealed_desc': {
    AppLanguage.en:
        'Gear tied in black thread. You will not see it until it is yours.',
    AppLanguage.fr:
        'Un équipement noué de fil noir. Vous ne le verrez qu’une fois à vous.',
  },
  'tower_ware_charm': {
    AppLanguage.en: 'A charm for the air',
    AppLanguage.fr: 'Un charme pour l’air',
  },
  'tower_ware_charm_desc': {
    AppLanguage.en:
        'Tied to the wrist, it asks the next sky for a favour. The sky listens, sometimes.',
    AppLanguage.fr:
        'Noué au poignet, il demande une faveur au prochain ciel. Le ciel écoute, parfois.',
  },
  'tower_ware_map': {
    AppLanguage.en: 'A scrap of map',
    AppLanguage.fr: 'Un bout de carte',
  },
  'tower_ware_map_desc': {
    AppLanguage.en: 'The next {n} floors, drawn by someone who went.',
    AppLanguage.fr:
        'Les {n} prochains étages, dessinés par quelqu’un qui y est allé.',
  },
  'tower_scrap_reach': {
    AppLanguage.en: 'The next {n} floors, as drawn',
    AppLanguage.fr: 'Les {n} prochains étages, tels que dessinés',
  },
  'tower_scrap_fight': {AppLanguage.en: 'Fight', AppLanguage.fr: 'Combat'},
  'tower_scrap_warden': {AppLanguage.en: 'Warden', AppLanguage.fr: 'Gardien'},
  'tower_scrap_boss': {AppLanguage.en: 'Boss', AppLanguage.fr: 'Boss'},
  'tower_scrap_elite': {AppLanguage.en: 'Elite', AppLanguage.fr: 'Élite'},
  'tower_scrap_doors': {AppLanguage.en: 'Doors', AppLanguage.fr: 'Portes'},
  'tower_scrap_test': {AppLanguage.en: 'A test', AppLanguage.fr: 'Une épreuve'},
  'tower_scrap_rival': {AppLanguage.en: 'A rival', AppLanguage.fr: 'Un rival'},
  'tower_scrap_shortcut': {
    AppLanguage.en: 'A shortcut',
    AppLanguage.fr: 'Un raccourci',
  },
  'tower_scrap_parley': {
    AppLanguage.en: 'A parley',
    AppLanguage.fr: 'Un pourparler',
  },
  'tower_scrap_merchant': {
    AppLanguage.en: 'A merchant',
    AppLanguage.fr: 'Un marchand',
  },
  'tower_scrap_bargain': {
    AppLanguage.en: 'A bargain',
    AppLanguage.fr: 'Un marché',
  },
  'tower_scrap_chip': {
    AppLanguage.en: 'Map scrap',
    AppLanguage.fr: 'Bout de carte',
  },
  'tower_ware_blood': {
    AppLanguage.en: 'The blood price',
    AppLanguage.fr: 'Le prix du sang',
  },
  'tower_ware_blood_desc': {
    AppLanguage.en:
        '{n}% of your health, and one face of your die is sharpened.',
    AppLanguage.fr:
        '{n}\u00a0% de votre santé, et une face de votre dé est affûtée.',
  },
  'tower_stranger_blood_line': {
    AppLanguage.en:
        'He names the price quietly: a little of what keeps you standing.',
    AppLanguage.fr:
        'Il annonce le prix à voix basse\u00a0: un peu de ce qui vous tient debout.',
  },
  'tower_stranger_bought': {
    AppLanguage.en: 'He closes your hand over it. Neither of you speaks.',
    AppLanguage.fr:
        'Il referme votre main dessus. Ni l’un ni l’autre ne parle.',
  },
  'tower_stranger_leave': {
    AppLanguage.en:
        'He folds the cloak without a sound. When you look back, there is only stone.',
    AppLanguage.fr:
        'Il replie sa cape sans un bruit. Quand vous regardez derrière vous, il n’y a que la pierre.',
  },
  // The rare merchants (rules 23, tower_rare_merchants.dart): their names,
  // card lines, greetings, bought and leave lines (Narrative's words), and
  // their wares (tower_ware_<id>, _desc).
  'tower_rare_skills_name': {
    AppLanguage.en: 'The Scribe in the Margin',
    AppLanguage.fr: 'Le Scribe de la marge',
  },
  'tower_rare_skills_body': {
    AppLanguage.en:
        'A thin figure at a slanted desk, writing small in the margin of what you are. The nib does not stop.',
    AppLanguage.fr:
        'Une silhouette maigre à un pupitre incliné, qui écrit en petit dans la marge de ce que vous êtes. La plume ne s’arrête pas.',
  },
  'tower_rare_skills_greeting': {
    AppLanguage.en: '“Hold still. I am only correcting.”',
    AppLanguage.fr: '«\u00a0Ne bougez pas. Je ne fais que corriger.\u00a0»',
  },
  'tower_rare_skills_bought': {
    AppLanguage.en: 'He writes it in, small. You feel it settle.',
    AppLanguage.fr: 'Il l’inscrit, tout petit. Vous le sentez se poser.',
  },
  'tower_rare_skills_leave': {
    AppLanguage.en:
        'The nib stops, for the first time. Then the desk is only stone.',
    AppLanguage.fr:
        'La plume s’arrête, pour la première fois. Puis le pupitre n’est plus que pierre.',
  },
  'tower_rare_dice_name': {
    AppLanguage.en: 'The Knot-Mender',
    AppLanguage.fr: 'La Raccommodeuse',
  },
  'tower_rare_dice_body': {
    AppLanguage.en:
        'A woman on a low stool, tying thread round a hundred dice. She knows which of yours has come loose.',
    AppLanguage.fr:
        'Une femme sur un tabouret bas, qui noue un fil autour de cent dés. Elle sait lequel des vôtres s’est desserré.',
  },
  'tower_rare_dice_greeting': {
    AppLanguage.en: '“Give me the die. I will tie what has come undone.”',
    AppLanguage.fr:
        '«\u00a0Donnez-moi le dé. Je renouerai ce qui s’est défait.\u00a0»',
  },
  'tower_rare_dice_bought': {
    AppLanguage.en: 'She bites the thread. It holds.',
    AppLanguage.fr: 'Elle coupe le fil du bout des dents. Il tient.',
  },
  'tower_rare_dice_leave': {
    AppLanguage.en:
        'When you look back, there is only a loose end of thread on the stone.',
    AppLanguage.fr:
        'Quand vous regardez derrière vous, il ne reste qu’un bout de fil sur la pierre.',
  },
  'tower_rare_relics_name': {
    AppLanguage.en: 'The Reliquarist',
    AppLanguage.fr: 'Le Gardien de reliquaire',
  },
  'tower_rare_relics_body': {
    AppLanguage.en:
        'Candles in a ring on the stone, and in the ring, things that were once someone’s. He counts them without moving.',
    AppLanguage.fr:
        'Des bougies en cercle sur la pierre, et dans le cercle, des choses qui furent à quelqu’un. Il les compte sans bouger.',
  },
  'tower_rare_relics_greeting': {
    AppLanguage.en: '“Everything here was kept for someone. Perhaps you.”',
    AppLanguage.fr:
        '«\u00a0Tout ici a été gardé pour quelqu’un. Peut-être pour vous.\u00a0»',
  },
  'tower_rare_relics_bought': {
    AppLanguage.en: 'He sets it in your hand as if it were still warm.',
    AppLanguage.fr:
        'Il la pose dans votre main comme si elle était encore tiède.',
  },
  'tower_rare_relics_leave': {
    AppLanguage.en:
        'The candles go out one by one, and he is not where he stood.',
    AppLanguage.fr:
        'Les bougies s’éteignent une à une, et il n’est plus là où il se tenait.',
  },
  'tower_ware_skill_fuse': {
    AppLanguage.en: 'Two lines made one',
    AppLanguage.fr: 'Deux lignes en une',
  },
  'tower_ware_skill_fuse_desc': {
    AppLanguage.en:
        'Two skills you hold, written as one. The ink runs together, and holds.',
    AppLanguage.fr:
        'Deux compétences que vous tenez, écrites en une seule. L’encre se mêle, et tient.',
  },
  'tower_ware_skill_rank': {
    AppLanguage.en: 'A rank, your choice',
    AppLanguage.fr: 'Un rang, à votre choix',
  },
  'tower_ware_skill_rank_desc': {
    AppLanguage.en: 'He lets you choose which line he underlines.',
    AppLanguage.fr: 'Il vous laisse choisir quelle ligne il souligne.',
  },
  'tower_ware_skill_fresh': {
    AppLanguage.en: 'A fresh line',
    AppLanguage.fr: 'Une ligne neuve',
  },
  'tower_ware_skill_fresh_desc': {
    AppLanguage.en: 'Three rarer skills set before you: pick one.',
    AppLanguage.fr:
        'Trois compétences plus rares posées devant vous\u00a0: à vous d’en choisir une.',
  },
  'tower_ware_dice_mastery': {
    AppLanguage.en: 'The die not yet earned',
    AppLanguage.fr: 'Le dé pas encore gagné',
  },
  'tower_ware_dice_mastery_desc': {
    AppLanguage.en:
        'The die your calling has not earned, tied off early. It holds, for now.',
    AppLanguage.fr:
        'Le dé que votre vocation n’a pas encore gagné, noué à l’avance. Il tient, pour l’instant.',
  },
  'tower_ware_dice_clan': {
    AppLanguage.en: 'A stranger clan’s die',
    AppLanguage.fr: 'Le dé d’un autre clan',
  },
  'tower_ware_dice_clan_desc': {
    AppLanguage.en:
        'A die of a clan you never swore to, knotted into your bag. No one will ask where it came from.',
    AppLanguage.fr:
        'Un dé d’un clan auquel vous n’avez rien juré, noué dans votre sac. Personne ne demandera d’où il vient.',
  },
  'tower_ware_dice_cut': {
    AppLanguage.en: 'Two knots on one face',
    AppLanguage.fr: 'Deux nœuds sur une face',
  },
  'tower_ware_dice_cut_desc': {
    AppLanguage.en:
        'One face of your die, tied twice. It will hold more than it should.',
    AppLanguage.fr:
        'Une seule face de votre dé, nouée deux fois. Elle tiendra plus qu’elle ne devrait.',
  },
  'tower_ware_relic_piece': {
    AppLanguage.en: 'A relic, face up',
    AppLanguage.fr: 'Une relique, face visible',
  },
  'tower_ware_relic_piece_desc': {
    AppLanguage.en:
        'One thing from the ring, held out where you can see it. He does not say whose it was.',
    AppLanguage.fr:
        'Une chose du cercle, tendue là où vous la voyez. Il ne dit pas à qui elle fut.',
  },
  'tower_ware_relic_sigil': {
    AppLanguage.en: 'The Phoenix Sigil',
    AppLanguage.fr: 'Le Sceau du phénix',
  },
  'tower_ware_relic_sigil_desc': {
    AppLanguage.en:
        'A blow that would fell you leaves you standing, once. Then the sigil goes cold.',
    AppLanguage.fr:
        'Un coup qui vous aurait abattu vous laisse debout, une fois. Puis le sceau refroidit.',
  },
  'tower_ware_relic_light': {
    AppLanguage.en: 'The end of a candle',
    AppLanguage.fr: 'Le bout d’une bougie',
  },
  'tower_ware_relic_light_desc': {
    AppLanguage.en:
        'A candle burns down in you, and everything closes. It costs only coin.',
    AppLanguage.fr:
        'Une bougie se consume en vous, et tout se referme. Elle ne coûte que des pièces.',
  },
  'tower_merchant_blood_price': {
    AppLanguage.en: '{n} max health',
    AppLanguage.fr: '{n} de santé max',
  },
  'tower_merchant_poor': {
    AppLanguage.en: 'The stall wants more coin than you have.',
    AppLanguage.fr: 'L’étal en demande plus que vous n’avez.',
  },
  // Coins enough, and nothing in the good for the hero now (#1729).
  'tower_merchant_no_use_health': {
    AppLanguage.en: 'Your health is already full: nothing to mend.',
    AppLanguage.fr: 'Votre santé est déjà pleine\u00a0: rien à soigner.',
  },
  'tower_merchant_no_use_bag': {
    AppLanguage.en: 'Your bag is full: no room for more.',
    AppLanguage.fr: 'Votre sac est plein\u00a0: plus de place.',
  },
  'tower_merchant_no_use_fuse': {
    AppLanguage.en: 'No two of your skills can be fused.',
    AppLanguage.fr: 'Aucune paire de vos compétences ne peut être fusionnée.',
  },
  'tower_merchant_no_use_rank': {
    AppLanguage.en: 'You hold no skill that can rise a rank.',
    AppLanguage.fr: 'Aucune de vos compétences ne peut monter d’un rang.',
  },
  'tower_merchant_no_use': {
    AppLanguage.en: 'You have the coin, but this holds nothing for you now.',
    AppLanguage.fr:
        'Vous avez les pièces, mais ceci ne vous apporte rien pour l’instant.',
  },
  'tower_merchant_back': {
    AppLanguage.en: 'Back',
    AppLanguage.fr: 'Retour',
  },
  'tower_merchant_boon': {
    AppLanguage.en: 'A boon',
    AppLanguage.fr: 'Une faveur',
  },
  'tower_merchant_boon_text': {
    AppLanguage.en: 'A skill, a die or a spell, your pick of three.',
    AppLanguage.fr: 'Une compétence, un dé ou un sort, au choix parmi trois.',
  },
  'tower_merchant_boon_text_mage': {
    AppLanguage.en: 'A skill, a die or a spell, your pick of three.',
    AppLanguage.fr: 'Une compétence, un dé ou un sort, au choix parmi trois.',
  },
  'menu_back_to_menu': {
    AppLanguage.en: 'Main menu',
    AppLanguage.fr: 'Menu principal',
  },
  'camp_tab_locked_body': {
    AppLanguage.en:
        'Your camp is set up on the shore in chapter 3. From then on it is your base: you rest there, choose who comes along, build, and set out to the towns and expeditions around it.',
    AppLanguage.fr:
        'Votre campement s’installe sur le rivage au chapitre 3. Il devient alors votre base\u00a0: vous vous y reposez, choisissez qui vous accompagne, bâtissez et partez vers les villes et les expéditions alentour.',
  },
  'nav_data': {AppLanguage.en: 'Data', AppLanguage.fr: 'Données'},
  'title_story': {AppLanguage.en: 'Story', AppLanguage.fr: 'Histoire'},
  'title_play': {AppLanguage.en: 'Play', AppLanguage.fr: 'Jouer'},
  'world_map_title': {AppLanguage.en: 'Map', AppLanguage.fr: 'Carte'},
  'world_map_semantics': {
    AppLanguage.en: 'Chart of the places the story has reached',
    AppLanguage.fr: 'Carte des lieux atteints par l’histoire',
  },
  'world_map_hint': {
    AppLanguage.en:
        'Places appear as the story reaches them. Tap one to read about it. Pinch, double-tap or use + and − to zoom.',
    AppLanguage.fr:
        'Les lieux apparaissent à mesure que l’histoire les atteint. Touchez-en un pour en savoir plus. Pincez, touchez deux fois ou utilisez + et − pour zoomer.',
  },
  'world_map_shape': {
    AppLanguage.en: 'Map geography',
    AppLanguage.fr: 'Géographie de la carte',
  },
  'world_map_look': {
    AppLanguage.en: 'Map style',
    AppLanguage.fr: 'Style de carte',
  },
  'world_map_look_night': {AppLanguage.en: 'Night', AppLanguage.fr: 'Nuit'},
  'world_map_shape_continental': {
    AppLanguage.en: 'The Two Shores',
    AppLanguage.fr: 'Les Deux Rives'
  },
  'world_map_shape_archipelago': {
    AppLanguage.en: 'The Ring',
    AppLanguage.fr: 'L’Anneau'
  },
  'world_map_shape_delta': {
    AppLanguage.en: 'The River & the Frost',
    AppLanguage.fr: 'Le Fleuve et le Givre'
  },
  'world_map_look_parchment': {
    AppLanguage.en: 'Parchment',
    AppLanguage.fr: 'Parchemin',
  },
  'world_map_look_shroud': {
    AppLanguage.en: 'Shroud',
    AppLanguage.fr: 'Linceul',
  },
  'world_map_zoom_in': {AppLanguage.en: 'Zoom in', AppLanguage.fr: 'Zoomer'},
  'world_map_zoom_out': {
    AppLanguage.en: 'Zoom out',
    AppLanguage.fr: 'Dézoomer',
  },
  'world_map_centre': {
    AppLanguage.en: 'Centre on me',
    AppLanguage.fr: 'Centrer sur moi',
  },
  'world_map_replay': {
    AppLanguage.en: 'Replay the journey',
    AppLanguage.fr: 'Rejouer le voyage',
  },
  'world_map_all': {AppLanguage.en: 'All', AppLanguage.fr: 'Tout'},
  'world_map_chapter_short': {AppLanguage.en: 'Ch', AppLanguage.fr: 'Ch.'},
  'world_map_here': {
    AppLanguage.en: 'You are here',
    AppLanguage.fr: 'Vous êtes ici',
  },
  'world_map_scenes_read': {
    AppLanguage.en: 'Scenes read',
    AppLanguage.fr: 'Scènes lues',
  },
  'world_map_fights': {
    AppLanguage.en: 'Fights here',
    AppLanguage.fr: 'Combats ici',
  },
  'world_map_back': {AppLanguage.en: 'Back', AppLanguage.fr: 'Retour'},
  'world_map_next': {AppLanguage.en: 'Next', AppLanguage.fr: 'Suite'},
  'world_map_start': {AppLanguage.en: 'the start', AppLanguage.fr: 'le début'},
  'world_map_end': {AppLanguage.en: 'the end', AppLanguage.fr: 'la fin'},
  'world_map_first_ally': {
    AppLanguage.en: 'Your first ally',
    AppLanguage.fr: 'Votre premier allié',
  },
  'title_map': {
    AppLanguage.en: 'Story Map',
    AppLanguage.fr: "Carte de l’histoire"
  },
  'title_data': {AppLanguage.en: 'Game Data', AppLanguage.fr: 'Données du jeu'},
  'settings': {AppLanguage.en: 'Settings', AppLanguage.fr: 'Paramètres'},
  'back': {AppLanguage.en: 'Back', AppLanguage.fr: 'Retour'},
  'node': {AppLanguage.en: 'Node', AppLanguage.fr: 'Nœud'},
  'detour': {AppLanguage.en: 'Detour', AppLanguage.fr: 'Détour'},
  'detour_on_the_way': {
    AppLanguage.en: 'Detour on your way:',
    AppLanguage.fr: 'Détour en chemin\u00a0:',
  },
  'detour_resumes': {
    AppLanguage.en:
        'Something met on the road. The story picks up where you were going once it is dealt with.',
    AppLanguage.fr:
        'Une rencontre en chemin. Le récit reprend là où vous alliez une fois ceci réglé.',
  },
  'detour_leave_it': {
    AppLanguage.en: 'Leave it and go on',
    AppLanguage.fr: 'Passer son chemin',
  },
  'detour_takes_watch': {
    AppLanguage.en: 'The detour takes part of the day.',
    AppLanguage.fr: 'Le détour prend un moment de la journée.',
  },
  'choice_fight_roster': {
    AppLanguage.en: 'Fight: {roster}',
    AppLanguage.fr: 'Combat\u00a0: {roster}',
  },
  'restart_story': {
    AppLanguage.en: 'Restart Story',
    AppLanguage.fr: "Recommencer l’histoire"
  },
  'the_end': {AppLanguage.en: 'The End', AppLanguage.fr: 'Fin'},
  'branch_end_message': {
    AppLanguage.en: 'You have reached the end of this branch.',
    AppLanguage.fr: 'Vous avez atteint la fin de cette branche.',
  },
  'trail_cold_title': {
    AppLanguage.en: 'The trail goes cold',
    AppLanguage.fr: 'La piste se perd',
  },
  'trail_cold_message': {
    AppLanguage.en: 'This path leads nowhere in the current story data.',
    AppLanguage.fr: "Ce chemin ne mène nulle part dans les données actuelles.",
  },
  'quests': {AppLanguage.en: 'Quests', AppLanguage.fr: 'Quêtes'},
  'shops': {AppLanguage.en: 'Shops', AppLanguage.fr: 'Boutiques'},
  'bestiary': {AppLanguage.en: 'Bestiary', AppLanguage.fr: 'Bestiaire'},
  'character': {AppLanguage.en: 'Character', AppLanguage.fr: 'Personnage'},
  'language': {AppLanguage.en: 'Language', AppLanguage.fr: 'Langue'},
  'legend_title': {AppLanguage.en: 'Legend', AppLanguage.fr: 'Légende'},
  'node_kind_camp': {
    AppLanguage.en: 'Camp',
    AppLanguage.fr: 'Camp',
  },
  'node_kind_character_creation': {
    AppLanguage.en: 'Character Creation',
    AppLanguage.fr: 'Création de personnage',
  },
  'node_kind_combat': {AppLanguage.en: 'Combat', AppLanguage.fr: 'Combat'},
  'node_kind_shop': {AppLanguage.en: 'Shop', AppLanguage.fr: 'Boutique'},
  'node_kind_quest': {AppLanguage.en: 'Quest', AppLanguage.fr: 'Quête'},
  'node_kind_companion_quest': {
    AppLanguage.en: 'Companion Quest',
    AppLanguage.fr: 'Quête de compagnon',
  },
  'node_kind_generic': {AppLanguage.en: 'Generic', AppLanguage.fr: 'Générique'},
  'chapter_band_prefix': {
    AppLanguage.en: 'Chapter',
    AppLanguage.fr: 'Chapitre'
  },
  'chapter_band_prologue': {
    AppLanguage.en: 'Prologue',
    AppLanguage.fr: 'Prologue'
  },
  'main_story_beat': {
    AppLanguage.en: 'Main Story Beat',
    AppLanguage.fr: "Étape principale de l’histoire",
  },
  'undiscovered_node_legend': {
    AppLanguage.en: 'Undiscovered',
    AppLanguage.fr: 'Non découvert',
  },
  'node_not_yet_discovered': {
    AppLanguage.en: "You haven't reached this part of the story yet.",
    AppLanguage.fr:
        "Vous n’avez pas encore atteint cette partie de l’histoire.",
  },
  'main_beat_chip': {
    AppLanguage.en: 'Main Beat',
    AppLanguage.fr: 'Étape principale'
  },
  'requires_label': {
    AppLanguage.en: 'Requires:',
    AppLanguage.fr: 'Nécessite\u00a0:'
  },
  'choices_label': {AppLanguage.en: 'Choices', AppLanguage.fr: 'Choix'},
  'no_choices_ending': {
    AppLanguage.en: '(none — this is an ending)',
    AppLanguage.fr: '(aucun — ceci est une fin)',
  },
  'jump_to_node': {
    AppLanguage.en: 'Jump to this node',
    AppLanguage.fr: 'Aller à ce nœud'
  },
  'autoplay_to_node': {
    AppLanguage.en: 'Autoplay to this node',
    AppLanguage.fr: 'Jouer automatiquement jusqu’à ce nœud',
  },
  'autoplay_running': {
    AppLanguage.en: 'Playing ahead…',
    AppLanguage.fr: 'Avancement automatique…',
  },
  'autoplay_already_there': {
    AppLanguage.en: 'Already there.',
    AppLanguage.fr: 'Déjà arrivé.',
  },
  'autoplay_no_path': {
    AppLanguage.en: 'No forward path to that node from here.',
    AppLanguage.fr: "Aucun chemin possible jusqu’à ce nœud depuis ici.",
  },
  'autoplay_step_cap_reached': {
    AppLanguage.en: 'Stopped after many steps without reaching the chapter — '
        'progress made so far is still saved.',
    AppLanguage.fr:
        "Arrêt après de nombreuses étapes sans atteindre le chapitre — "
            'la progression réalisée est tout de même conservée.',
  },
  'autoplay_stuck_prefix': {
    AppLanguage.en: 'Stuck — couldn\'t win the fight against',
    AppLanguage.fr: 'Bloqué — impossible de gagner le combat contre',
  },
  'autoplay_reached_prefix': {
    AppLanguage.en: 'Reached the target.',
    AppLanguage.fr: 'Cible atteinte.',
  },
  'autoplay_steps_suffix': {
    AppLanguage.en: 'steps applied',
    AppLanguage.fr: 'étapes appliquées',
  },
  'autoplay_attempt_label': {
    AppLanguage.en: 'attempt',
    AppLanguage.fr: 'tentative',
  },
  'autoplay_forced_suffix': {
    AppLanguage.en: 'fights won by force',
    AppLanguage.fr: 'combats gagnés d’office',
  },
  'end_label': {AppLanguage.en: 'End', AppLanguage.fr: 'Fin'},
  'tap_to_filter': {
    AppLanguage.en: 'Tap a legend row to hide/show that node type',
    AppLanguage.fr: "Touchez une ligne pour afficher/masquer ce type de nœud",
  },
  'edit_node': {
    AppLanguage.en: 'Edit node',
    AppLanguage.fr: 'Modifier le nœud'
  },
  'save': {AppLanguage.en: 'Save', AppLanguage.fr: 'Enregistrer'},
  'description_en': {
    AppLanguage.en: 'Description (English)',
    AppLanguage.fr: 'Description (anglais)'
  },
  'description_fr_label': {
    AppLanguage.en: 'Description (French)',
    AppLanguage.fr: 'Description (français)',
  },
  'choice_n': {AppLanguage.en: 'Choice', AppLanguage.fr: 'Choix'},
  'choice_text_en': {
    AppLanguage.en: 'Choice text (English)',
    AppLanguage.fr: 'Texte du choix (anglais)'
  },
  'choice_text_fr': {
    AppLanguage.en: 'Choice text (French)',
    AppLanguage.fr: 'Texte du choix (français)'
  },
  'destination_node': {
    AppLanguage.en: 'Destination node',
    AppLanguage.fr: 'Nœud de destination'
  },
  'add_choice': {
    AppLanguage.en: 'Add choice',
    AppLanguage.fr: 'Ajouter un choix'
  },
  'remove_choice': {
    AppLanguage.en: 'Remove choice',
    AppLanguage.fr: 'Supprimer le choix'
  },
  'advanced_options': {
    AppLanguage.en: 'Advanced options',
    AppLanguage.fr: 'Options avancées'
  },
  'requirements': {
    AppLanguage.en: 'Requirements to view this node',
    AppLanguage.fr: 'Conditions pour voir ce nœud'
  },
  'required_gold': {
    AppLanguage.en: 'Required gold',
    AppLanguage.fr: "Or requis"
  },
  'required_alignment': {
    AppLanguage.en: 'Required alignment score (minimum)',
    AppLanguage.fr: "Score d’alignement requis (minimum)",
  },
  'required_alignment_max': {
    AppLanguage.en: 'Required alignment score (maximum)',
    AppLanguage.fr: "Score d’alignement requis (maximum)",
  },
  'required_flags': {
    AppLanguage.en: 'Required flags (comma-separated)',
    AppLanguage.fr: 'Drapeaux requis (séparés par des virgules)',
  },
  'required_charisma': {
    AppLanguage.en: 'Required charisma (minimum)',
    AppLanguage.fr: 'Charisme requis (minimum)',
  },
  'ability_check_section': {
    AppLanguage.en:
        'Ability Check (rolled attempt, not a hard gate — see Charisma above)',
    AppLanguage.fr:
        'Jet de caractéristique (tentative, pas un verrou strict — voir Charisme ci-dessus)',
  },
  'check_ability': {
    AppLanguage.en: 'Ability to check',
    AppLanguage.fr: 'Caractéristique testée',
  },
  'challenge_successes_needed': {
    AppLanguage.en: 'Skill challenge: successes needed',
    AppLanguage.fr: 'Épreuve de compétence\u00a0: réussites requises',
  },
  'challenge_max_failures': {
    AppLanguage.en: 'Skill challenge: max failures',
    AppLanguage.fr: 'Épreuve de compétence\u00a0: échecs max.',
  },
  'challenge_hint': {
    AppLanguage.en:
        'Leave both blank for an ordinary single-roll check. Set both to turn '
            'this into a multi-round skill challenge instead.',
    AppLanguage.fr:
        'Laissez les deux champs vides pour un simple jet unique. Remplissez '
            'les deux pour en faire une épreuve de compétence à plusieurs manches.',
  },
  'check_dc': {
    AppLanguage.en: 'Difficulty Class (DC)',
    AppLanguage.fr: 'Classe de Difficulté (DD)',
  },
  'lose_destination_node': {
    AppLanguage.en:
        'Defeat Destination Node (a lost fight goes here instead of retrying)',
    AppLanguage.fr:
        'Nœud de destination en cas de défaite (un combat perdu y mène au lieu d’être rejoué)',
  },
  'fail_destination_node': {
    AppLanguage.en: 'Fail Destination Node (empty = same node, no reward)',
    AppLanguage.fr:
        'Nœud de destination en cas d’échec (vide = même nœud, sans récompense)',
  },
  'none_option': {AppLanguage.en: 'None', AppLanguage.fr: 'Aucun(e)'},
  'check_label': {AppLanguage.en: 'check', AppLanguage.fr: 'jet de'},
  'vs_dc_label': {AppLanguage.en: 'vs DC', AppLanguage.fr: 'contre DD'},
  'ability_check_success': {
    AppLanguage.en: 'Success!',
    AppLanguage.fr: 'Réussite\u00a0!',
  },
  'ability_check_fail': {
    AppLanguage.en: 'Failure.',
    AppLanguage.fr: 'Échec.',
  },
  'skill_challenge_title': {
    AppLanguage.en: 'Skill Challenge',
    AppLanguage.fr: 'Épreuve de compétence',
  },
  'skill_challenge_begin': {
    AppLanguage.en: 'Begin',
    AppLanguage.fr: 'Commencer',
  },
  'skill_challenge_continue': {
    AppLanguage.en: 'Continue',
    AppLanguage.fr: 'Continuer',
  },
  'skill_challenge_round_label': {
    AppLanguage.en: 'Round',
    AppLanguage.fr: 'Manche',
  },
  'skill_challenge_successes_label': {
    AppLanguage.en: 'Successes',
    AppLanguage.fr: 'Réussites',
  },
  'skill_challenge_failures_label': {
    AppLanguage.en: 'Failures',
    AppLanguage.fr: 'Échecs',
  },
  'skill_challenge_success_banner': {
    AppLanguage.en: 'You pulled it off.',
    AppLanguage.fr: 'Vous y êtes arrivé.',
  },
  'skill_challenge_fail_banner': {
    AppLanguage.en: 'Not this time.',
    AppLanguage.fr: 'Pas cette fois.',
  },
  'node_saved': {
    AppLanguage.en: 'Node saved.',
    AppLanguage.fr: 'Nœud enregistré.'
  },
  'reset_story': {
    AppLanguage.en: 'Reset story to defaults',
    AppLanguage.fr: "Réinitialiser l’histoire"
  },
  'reset_story_confirm': {
    AppLanguage.en:
        'This discards all edits to the story text and reloads the bundled version.',
    AppLanguage.fr:
        "Ceci annule toutes les modifications du texte de l’histoire et recharge la version d’origine.",
  },
  'cancel': {AppLanguage.en: 'Cancel', AppLanguage.fr: 'Annuler'},
  'reset': {AppLanguage.en: 'Reset', AppLanguage.fr: 'Réinitialiser'},
  'save_game_tooltip': {
    AppLanguage.en: 'Save game',
    AppLanguage.fr: 'Sauvegarder la partie'
  },
  'load_game_tooltip': {
    AppLanguage.en: 'Load game',
    AppLanguage.fr: 'Charger la partie'
  },
  'game_saved_message': {
    AppLanguage.en: 'Game saved.',
    AppLanguage.fr: 'Partie sauvegardée.'
  },
  'session_unreadable_notice': {
    AppLanguage.en:
        'Your last session could not be read, so a new one started. The old save was kept aside, untouched.',
    AppLanguage.fr:
        'Votre dernière partie n’a pas pu être lue\u00a0: une nouvelle a commencé. L’ancienne sauvegarde a été mise de côté, intacte.',
  },
  'hub_done_count': {
    AppLanguage.en: '{done}/{total} done',
    AppLanguage.fr: '{done}/{total} faits',
  },
  'journal_title': {
    AppLanguage.en: 'The story so far',
    AppLanguage.fr: 'L’histoire jusqu’ici',
  },
  'journal_empty': {
    AppLanguage.en: 'Nothing written yet.',
    AppLanguage.fr: 'Rien d’écrit pour l’instant.',
  },
  'journal_you_are_here': {
    AppLanguage.en: 'You are here.',
    AppLanguage.fr: 'Vous êtes ici.',
  },
  'previously_title': {
    AppLanguage.en: 'Previously…',
    AppLanguage.fr: 'Précédemment…',
  },
  'previously_quests_label': {
    AppLanguage.en: 'Still on your mind',
    AppLanguage.fr: 'Ce qui vous occupe encore',
  },
  'previously_continue_button': {
    AppLanguage.en: 'Go on',
    AppLanguage.fr: 'Reprendre',
  },
  'sell_title': {AppLanguage.en: 'Sell', AppLanguage.fr: 'Vendre'},
  'sell_button': {AppLanguage.en: 'Sell', AppLanguage.fr: 'Vendre'},
  'sell_nothing': {
    AppLanguage.en: 'Nothing in the pack to sell.',
    AppLanguage.fr: 'Rien à vendre dans le sac.',
  },
  'sell_worn_note': {
    AppLanguage.en: 'Worn: take it off to sell it',
    AppLanguage.fr: 'Porté\u00a0: retirez-le pour le vendre',
  },
  'sold_prefix': {AppLanguage.en: 'Sold', AppLanguage.fr: 'Vendu\u00a0:'},
  'forge_title': {AppLanguage.en: 'Forge', AppLanguage.fr: 'Forge'},
  'forge_button': {AppLanguage.en: 'Forge', AppLanguage.fr: 'Forger'},
  // The forge's roll (forge_roll.dart): its tiers, what moves it, and a
  // forged piece's name around the base item's.
  'forge_tier_flawed': {AppLanguage.en: 'Flawed', AppLanguage.fr: 'Défectueux'},
  'forge_tier_sound': {AppLanguage.en: 'Sound', AppLanguage.fr: 'Solide'},
  'forge_tier_fine': {AppLanguage.en: 'Fine', AppLanguage.fr: 'Fin'},
  'forge_tier_masterwork': {
    AppLanguage.en: 'Masterwork',
    AppLanguage.fr: 'De maître',
  },
  'forge_mod_dwarf': {AppLanguage.en: 'Dwarf', AppLanguage.fr: 'Nain'},
  'forge_mod_friends': {
    AppLanguage.en: 'Friends {of}',
    AppLanguage.fr: 'Amis {of}',
  },
  'forge_mod_distrust': {
    AppLanguage.en: '{clan} distrusts you',
    AppLanguage.fr: '{clan} se méfie de vous',
  },
  'forged_name_flawed': {
    AppLanguage.en: 'Flawed {item}',
    AppLanguage.fr: '{item} (facture défectueuse)',
  },
  'forged_name_fine': {
    AppLanguage.en: 'Fine {item}',
    AppLanguage.fr: '{item} (belle facture)',
  },
  'forged_name_masterwork': {
    AppLanguage.en: 'Masterwork {item}',
    AppLanguage.fr: '{item} de maître',
  },
  // The Forge sheet with tabs and the forging moment (v1.593).
  'forge_slot_Head': {AppLanguage.en: 'Head', AppLanguage.fr: 'Tête'},
  'forge_slot_Top': {AppLanguage.en: 'Body', AppLanguage.fr: 'Corps'},
  'forge_slot_Bottom': {AppLanguage.en: 'Legs', AppLanguage.fr: 'Jambes'},
  'forge_slot_Foot': {AppLanguage.en: 'Feet', AppLanguage.fr: 'Pieds'},
  'forge_slot_Weapon': {AppLanguage.en: 'Weapon', AppLanguage.fr: 'Arme'},
  'forge_slot_Banner': {AppLanguage.en: 'Banner', AppLanguage.fr: 'Bannière'},
  'forge_roll_line': {
    AppLanguage.en: 'Roll d20 {mod}',
    AppLanguage.fr: 'Jet de d20 {mod}',
  },
  'forge_odds_open': {AppLanguage.en: 'odds', AppLanguage.fr: 'chances'},
  'forge_odds_close': {AppLanguage.en: 'hide', AppLanguage.fr: 'masquer'},
  'forge_odds_note': {
    AppLanguage.en:
        'A flawed piece is −1 on its main number and loses nothing else; Fine is +1, Masterwork +2.',
    AppLanguage.fr:
        'Une pièce défectueuse perd 1 sur son chiffre principal et rien d’autre\u00a0; belle facture\u00a0: +1, de maître\u00a0: +2.',
  },
  'forge_hint_tip': {
    AppLanguage.en: 'Where to find the ore',
    AppLanguage.fr: 'Où trouver le minerai',
  },
  'forge_have_need': {
    AppLanguage.en: '{item} have {have} · need {need}',
    AppLanguage.fr: '{item}\u00a0: {have} en main · {need} requis',
  },
  'forge_short_of': {
    AppLanguage.en: 'Short of {n} {item}',
    AppLanguage.fr: 'Il manque {n} {item}',
  },
  'forge_short_gold': {
    AppLanguage.en: 'Short of {n} gold',
    AppLanguage.fr: 'Il manque {n} d’or',
  },
  'forge_cast': {
    AppLanguage.en: 'The forge rolls its own d20…',
    AppLanguage.fr: 'La forge lance son propre d20…',
  },
  'forge_die': {AppLanguage.en: 'Die', AppLanguage.fr: 'Dé'},
  'forge_total': {AppLanguage.en: 'Total', AppLanguage.fr: 'Total'},
  'forge_effect_flawed': {
    AppLanguage.en: '1–4 · −1 to the main number',
    AppLanguage.fr: '1–4 · −1 au chiffre principal',
  },
  'forge_effect_sound': {
    AppLanguage.en: '5–14 · as listed',
    AppLanguage.fr: '5–14 · comme indiqué',
  },
  'forge_effect_fine': {
    AppLanguage.en: '15–19 · +1 to the main number',
    AppLanguage.fr: '15–19 · +1 au chiffre principal',
  },
  'forge_effect_masterwork': {
    AppLanguage.en: '20+ · +2 to the main number',
    AppLanguage.fr: '20+ · +2 au chiffre principal',
  },
  'forge_flaw_note': {
    AppLanguage.en:
        'A flawed roll loses nothing more: the piece is made, weaker, and can be sold.',
    AppLanguage.fr:
        'Un jet défectueux ne coûte rien de plus\u00a0: la pièce est faite, plus faible, et peut se vendre.',
  },
  'forge_sells_for': {AppLanguage.en: 'Sells for', AppLanguage.fr: 'Se vend'},
  'forge_spent': {
    AppLanguage.en: 'Spent: {list}',
    AppLanguage.fr: 'Dépensé\u00a0: {list}',
  },
  'forge_take_it': {AppLanguage.en: 'Take it', AppLanguage.fr: 'La prendre'},
  'forge_another': {
    AppLanguage.en: 'Forge another',
    AppLanguage.fr: 'En forger une autre',
  },
  'forge_needs_label': {AppLanguage.en: 'Needs', AppLanguage.fr: 'Il faut'},
  'forge_hint': {
    AppLanguage.en:
        'Iron ore comes off Inquisition soldiers, the dock overseer, wisps, the iron golem and the dead of the catacombs.',
    AppLanguage.fr:
        'Le minerai de fer se prend sur les soldats de l’Inquisition, le contremaître des docks, les feux follets, le golem de fer et les morts des catacombes.',
  },
  'save_slots_save_title': {
    AppLanguage.en: 'Save to a slot',
    AppLanguage.fr: 'Sauvegarder dans un emplacement',
  },
  'save_slots_load_title': {
    AppLanguage.en: 'Load a saved game',
    AppLanguage.fr: 'Charger une sauvegarde',
  },
  'save_slot_label': {AppLanguage.en: 'Slot', AppLanguage.fr: 'Emplacement'},
  'save_slot_empty': {AppLanguage.en: 'Empty', AppLanguage.fr: 'Vide'},
  'save_slot_overwrite_title': {
    AppLanguage.en: 'Save over this game?',
    AppLanguage.fr: 'Écraser cette sauvegarde\u00a0?',
  },
  'save_slot_overwrite_button': {
    AppLanguage.en: 'Save over it',
    AppLanguage.fr: 'Écraser',
  },
  'save_slot_delete_tooltip': {
    AppLanguage.en: 'Delete this save',
    AppLanguage.fr: 'Supprimer cette sauvegarde',
  },
  'save_slot_unreadable': {
    AppLanguage.en: 'This save could not be read. It was left as it is.',
    AppLanguage.fr:
        'Cette sauvegarde est illisible. Elle a été laissée telle quelle.',
  },
  'ironman_note': {
    AppLanguage.en:
        'Ironman: with permadeath on, a saved game can’t be loaded, and a death deletes every save.',
    AppLanguage.fr:
        'Ironman\u00a0: avec la mort définitive, une sauvegarde ne peut pas être chargée, et une mort les efface toutes.',
  },
  'ironman_load_tooltip': {
    AppLanguage.en: 'Ironman: no loading while permadeath is on',
    AppLanguage.fr: 'Ironman\u00a0: pas de chargement avec la mort définitive',
  },
  'game_loaded_message': {
    AppLanguage.en: 'Game loaded.',
    AppLanguage.fr: 'Partie chargée.'
  },
  'close_legend': {
    AppLanguage.en: 'Close legend',
    AppLanguage.fr: 'Fermer la légende'
  },
  'show_legend': {
    AppLanguage.en: 'Show legend',
    AppLanguage.fr: 'Afficher la légende'
  },
  'map_theme_section': {AppLanguage.en: 'Map', AppLanguage.fr: 'Carte'},
  'map_theme_description': {
    AppLanguage.en:
        'The 5 main beats per chapter never change. This picks the flavour of the random '
            'encounters, shops, and quests generated between them. Auto matches each scene\'s '
            'own setting automatically; pick a fixed theme to override every chapter with it.',
    AppLanguage.fr:
        'Les 5 étapes principales de chaque chapitre ne changent jamais. Ceci choisit '
            "l’ambiance des rencontres, boutiques et quêtes générées entre elles. Le mode "
            'automatique correspond au décor propre à chaque scène\u00a0; choisissez une ambiance '
            'fixe pour l’imposer à tous les chapitres.',
  },
  'map_theme_auto_label': {
    AppLanguage.en: 'Auto (match story)',
    AppLanguage.fr: 'Automatique (selon le récit)',
  },
  'map_theme_ashen_streets': {
    AppLanguage.en: 'Ashen Streets',
    AppLanguage.fr: 'Rues de Cendre',
  },
  'map_theme_salt_roads': {
    AppLanguage.en: 'Salt Roads',
    AppLanguage.fr: 'Routes du Sel'
  },
  'map_theme_hollow_reaches': {
    AppLanguage.en: 'Hollow Reaches',
    AppLanguage.fr: 'Étendues Creuses',
  },
  'map_theme_wilds_beyond': {
    AppLanguage.en: 'Wilds Beyond',
    AppLanguage.fr: 'Terres Sauvages'
  },
  'gold_mod': {AppLanguage.en: 'Gold mod', AppLanguage.fr: "Modif. d’or"},
  'alignment_mod': {
    AppLanguage.en: 'Alignment mod',
    AppLanguage.fr: "Modif. d’alignement"
  },
  'heal_amount': {AppLanguage.en: 'Heal amount', AppLanguage.fr: 'Soins'},
  'flags_to_add': {
    AppLanguage.en: 'Flags to add (comma-separated)',
    AppLanguage.fr: 'Drapeaux à ajouter (séparés par des virgules)',
  },
  'quest_id_to_progress': {
    AppLanguage.en: 'Quest ID to progress',
    AppLanguage.fr: 'ID de quête à faire progresser',
  },
  'trigger_enemy_id': {
    AppLanguage.en: 'Trigger enemy ID',
    AppLanguage.fr: "ID d’ennemi déclenché"
  },
  'trigger_enemy_ids': {
    AppLanguage.en: 'Trigger enemy IDs (pack, comma-separated)',
    AppLanguage.fr: "IDs d’ennemis déclenchés (groupe, séparés par virgule)"
  },
  'trigger_enemy_ids_helper': {
    AppLanguage.en:
        'Overrides Trigger enemy ID above when set — a 2-3 enemy pack fight. '
            'Never include a tuned boss/unique enemy here.',
    AppLanguage.fr:
        "Remplace l’ID d’ennemi déclenché ci-dessus si renseigné — un combat "
            "de groupe de 2 à 3 ennemis. N’incluez jamais un boss ou un "
            "ennemi unique ici.",
  },
  'unlock_shop_id': {
    AppLanguage.en: 'Unlock shop ID',
    AppLanguage.fr: 'ID de boutique débloquée'
  },
  'unlock_quest_id': {
    AppLanguage.en: 'Unlock quest ID',
    AppLanguage.fr: 'ID de quête débloquée'
  },
  'locked_text': {
    AppLanguage.en: 'Locked text (English, shown when requirements unmet)',
    AppLanguage.fr:
        'Texte verrouillé (anglais, affiché si conditions non remplies)',
  },
  'locked_text_fr': {
    AppLanguage.en: 'Locked text (French)',
    AppLanguage.fr: 'Texte verrouillé (français)',
  },
  'fail_note': {
    AppLanguage.en:
        'Map note when the roll fails (English, e.g. "You are put in prison")',
    AppLanguage.fr: 'Note de carte si le jet échoue (anglais)',
  },
  'fail_note_fr': {
    AppLanguage.en: 'Map note when the roll fails (French)',
    AppLanguage.fr: 'Note de carte si le jet échoue (français)',
  },
  'lose_note': {
    AppLanguage.en:
        'Map note when the fight is lost (English, e.g. "You are put in prison")',
    AppLanguage.fr: 'Note de carte si le combat est perdu (anglais)',
  },
  'lose_note_fr': {
    AppLanguage.en: 'Map note when the fight is lost (French)',
    AppLanguage.fr: 'Note de carte si le combat est perdu (français)',
  },
  'opens_character_creation': {
    AppLanguage.en: 'Opens character creation',
    AppLanguage.fr: 'Ouvre la création de personnage',
  },
  'failed_to_load_story': {
    AppLanguage.en: 'Failed to load story',
    AppLanguage.fr: "Échec du chargement de l’histoire",
  },
  'player_session': {
    AppLanguage.en: 'Player Session',
    AppLanguage.fr: 'Session du joueur'
  },
  'failed_to_load_quests': {
    AppLanguage.en: 'Failed to load quests',
    AppLanguage.fr: 'Échec du chargement des quêtes',
  },
  'failed_to_load_shops': {
    AppLanguage.en: 'Failed to load shops',
    AppLanguage.fr: 'Échec du chargement des boutiques',
  },
  'failed_to_load_enemies': {
    AppLanguage.en: 'Failed to load enemies',
    AppLanguage.fr: 'Échec du chargement des ennemis',
  },
  'failed_to_load_npcs': {
    AppLanguage.en: 'Failed to load NPCs',
    AppLanguage.fr: 'Échec du chargement des PNJ',
  },
  'no_quests_defined': {
    AppLanguage.en: 'No quests defined yet.',
    AppLanguage.fr: 'Aucune quête définie pour le moment.',
  },
  'no_shops_defined': {
    AppLanguage.en: 'No shops defined yet.',
    AppLanguage.fr: 'Aucune boutique définie pour le moment.',
  },
  'no_enemies_defined': {
    AppLanguage.en: 'No enemies defined yet.',
    AppLanguage.fr: 'Aucun ennemi défini pour le moment.',
  },
  'no_npcs_defined': {
    AppLanguage.en: 'No NPCs defined yet.',
    AppLanguage.fr: 'Aucun PNJ défini pour le moment.',
  },
  'status_completed': {AppLanguage.en: 'Completed', AppLanguage.fr: 'Terminée'},
  'status_active': {AppLanguage.en: 'Active', AppLanguage.fr: 'En cours'},
  'status_undiscovered': {
    AppLanguage.en: 'Undiscovered',
    AppLanguage.fr: 'Non découverte'
  },
  'status_locked': {AppLanguage.en: 'Locked', AppLanguage.fr: 'Verrouillée'},
  'status_available': {
    AppLanguage.en: 'Available',
    AppLanguage.fr: 'Disponible'
  },
  'quest_accepted_prefix': {
    AppLanguage.en: 'Quest accepted',
    AppLanguage.fr: 'Quête acceptée',
  },
  'complete': {AppLanguage.en: 'Complete', AppLanguage.fr: 'Terminer'},
  'accept': {AppLanguage.en: 'Accept', AppLanguage.fr: 'Accepter'},
  'status_label': {AppLanguage.en: 'Status', AppLanguage.fr: 'Statut'},
  'shop_undiscovered': {
    AppLanguage.en: 'Undiscovered — find this shop during the story.',
    AppLanguage.fr:
        "Non découverte — trouvez cette boutique au cours de l’histoire.",
  },
  'not_yet_encountered': {
    AppLanguage.en: 'Not yet encountered.',
    AppLanguage.fr: 'Pas encore rencontré.',
  },
  'npc_talked_message': {
    AppLanguage.en: 'Conversation recorded.',
    AppLanguage.fr: 'Conversation enregistrée.',
  },
  'npc_already_talked': {
    AppLanguage.en: 'Already talked',
    AppLanguage.fr: 'Déjà discuté',
  },
  'talk_button': {AppLanguage.en: 'Talk', AppLanguage.fr: 'Discuter'},
  'hp_label': {AppLanguage.en: 'HP', AppLanguage.fr: 'PV'},
  'damage_label': {AppLanguage.en: 'Damage', AppLanguage.fr: 'Dégâts'},
  'luck_label': {AppLanguage.en: 'Luck', AppLanguage.fr: 'Chance'},
  'charisma_label': {AppLanguage.en: 'Charisma', AppLanguage.fr: 'Charisme'},
  'strength_label': {AppLanguage.en: 'Strength', AppLanguage.fr: 'Force'},
  'dexterity_label': {AppLanguage.en: 'Dexterity', AppLanguage.fr: 'Dextérité'},
  'constitution_label': {
    AppLanguage.en: 'Constitution',
    AppLanguage.fr: 'Constitution',
  },
  'intelligence_label': {
    AppLanguage.en: 'Intelligence',
    AppLanguage.fr: 'Intelligence',
  },
  'wisdom_label': {AppLanguage.en: 'Wisdom', AppLanguage.fr: 'Sagesse'},
  'perception_label': {
    AppLanguage.en: 'Perception',
    AppLanguage.fr: 'Perspicacité',
  },
  'base_damage_desc': {
    AppLanguage.en: 'Added to every attack you land in combat.',
    AppLanguage.fr: 'S’ajoute à chaque attaque que vous portez en combat.',
  },
  'base_armor_desc': {
    AppLanguage.en: 'Reduces the damage you take from enemy attacks.',
    AppLanguage.fr: 'Réduit les dégâts subis lors des attaques ennemies.',
  },
  'max_health_desc': {
    AppLanguage.en: 'How much damage you can take before you go down.',
    AppLanguage.fr:
        'La quantité de dégâts que vous pouvez encaisser avant de tomber.',
  },
  'luck_desc': {
    AppLanguage.en: 'Raises your chance of a critical hit, and your odds of '
        'finding better loot after a fight. Every 3 points of the party\'s '
        'best Luck also give a nudge per fight, up to 3: long-press a '
        'landed die to turn it to its opposite face.',
    AppLanguage.fr:
        'Augmente vos chances de coup critique, et de trouver un meilleur '
            'butin après un combat. Tous les 3 points de la meilleure Chance '
            'du groupe donnent aussi un coup de pouce par combat, jusqu’à '
            '3\u00a0: un appui long sur un dé tombé le tourne sur sa face opposée.',
  },
  'charisma_desc': {
    AppLanguage.en: 'Opens persuasion-gated dialogue and story choices.',
    AppLanguage.fr:
        'Débloque des dialogues et choix narratifs liés à la persuasion.',
  },
  'strength_desc': {
    AppLanguage.en: 'Backs Strength checks on story choices — forcing your way '
        'through, moving what won\'t move. Also boosts damage on '
        'Strength-scaling weapons like swords and spears, and unlocks the '
        'heaviest ones.',
    AppLanguage.fr:
        'Intervient dans les jets de Force des choix narratifs — forcer '
            'un passage, déplacer ce qui ne bouge pas. Augmente aussi les '
            'dégâts des armes liées à la Force (épées, lances) et débloque '
            'les plus lourdes.',
  },
  'dexterity_desc': {
    AppLanguage.en: 'Backs Dexterity checks on story choices — picking locks, '
        'staying light on your feet. Also boosts damage on Dexterity-scaling '
        'weapons like daggers.',
    AppLanguage.fr:
        'Intervient dans les jets de Dextérité des choix narratifs — '
            'crocheter une serrure, rester agile. Augmente aussi les dégâts '
            'des armes liées à la Dextérité (dagues).',
  },
  'constitution_desc': {
    AppLanguage.en:
        'Backs Constitution checks on story choices — enduring what '
            'would stop most people. Also boosts the armour of '
            'Constitution-scaling shields, and unlocks the heaviest gear.',
    AppLanguage.fr:
        'Intervient dans les jets de Constitution des choix narratifs — '
            'endurer ce qui arrêterait la plupart des gens. Augmente aussi '
            'l’armure des boucliers liés à la Constitution et débloque '
            'l’équipement le plus lourd.',
  },
  'intelligence_desc': {
    AppLanguage.en:
        'Backs Intelligence checks on story choices — puzzling things '
            'out, reading what others missed. Also boosts damage on '
            'Intelligence-scaling weapons like staves.',
    AppLanguage.fr:
        'Intervient dans les jets d’Intelligence des choix narratifs — '
            'comprendre ce que d’autres ont manqué. Augmente aussi les '
            'dégâts des armes liées à l’Intelligence (bâtons).',
  },
  'wisdom_desc': {
    AppLanguage.en:
        'Backs Wisdom checks on story choices — reading people, sensing '
            'what\'s really going on. In a fight, it also strengthens every '
            'point you heal, adds 1 mana to every Mana face and mana skill '
            'per 3 Wisdom, and shortens how long Poison, Stun, or Weaken '
            'holds on to you.',
    AppLanguage.fr:
        'Intervient dans les jets de Sagesse des choix narratifs — lire '
            'les gens, sentir ce qui se trame vraiment. En combat, elle '
            'renforce aussi chaque soin, ajoute 1 point de mana à chaque '
            'face Mana et compétence de mana tous les 3 points de Sagesse, '
            'et raccourcit la durée du Poison, de l’Étourdissement ou de '
            'l’Affaiblissement.',
  },
  'wisdom_desc_mage': {
    AppLanguage.en:
        'Backs Wisdom checks on story choices — reading people, sensing what\'s really going on. In a fight, it also strengthens every point you heal, adds 1 ink to every Ink face and ink skill per 3 Wisdom, and shortens how long Poison, Stun, or Weaken holds on to you.',
    AppLanguage.fr:
        'Intervient dans les jets de Sagesse des choix narratifs — lire les gens, sentir ce qui se trame vraiment. En combat, elle renforce aussi chaque soin, ajoute 1 point d’encre à chaque face Encre et compétence d’encre tous les 3 points de Sagesse, et raccourcit la durée du Poison, de l’Étourdissement ou de l’Affaiblissement.',
  },
  'perception_desc': {
    AppLanguage.en:
        'Lets you read an enemy\'s next move before it happens — who '
            'they\'ll target, and (with enough Perception relative to '
            'their Guile) what kind of move it is or exactly what it '
            'does. In the Tower and the Descent every move is announced: '
            'with {a} more Perception than a foe\'s Guile you read it '
            'through fog, {b} more in the dark.',
    AppLanguage.fr:
        'Vous permet de lire le prochain coup d’un ennemi avant qu’il '
            'ne survienne — qui il va viser, et (avec assez de '
            'Perception face à sa Ruse) le type de coup ou exactement '
            'ce qu’il fait. Dans la Tour et la Descente, chaque coup est '
            'annoncé\u00a0: avec {a} de Perception de plus que la Ruse '
            'd’un ennemi, vous le lisez dans le brouillard, avec {b} dans '
            'l’obscurité.',
  },
  'fight': {AppLanguage.en: 'Fight', AppLanguage.fr: 'Combattre'},
  'gold_label': {AppLanguage.en: 'gold', AppLanguage.fr: 'or'},
  'level_abbrev': {AppLanguage.en: 'Lvl', AppLanguage.fr: 'Niv.'},
  'item_count_label': {AppLanguage.en: 'item(s)', AppLanguage.fr: 'objet(s)'},
  'skill_pt_label': {
    AppLanguage.en: 'skill pt(s)',
    AppLanguage.fr: 'pt(s) de compétence'
  },
  'stat_pt_label': {
    AppLanguage.en: 'stat pt(s)',
    AppLanguage.fr: 'pt(s) de statistique'
  },
  'char_not_set': {
    AppLanguage.en: 'Not set — tap to create a character',
    AppLanguage.fr: 'Non défini — touchez pour créer un personnage',
  },
  'race_profession_title': {
    AppLanguage.en: 'Race & Profession',
    AppLanguage.fr: 'Race et profession',
  },
  'skills': {AppLanguage.en: 'Skills', AppLanguage.fr: 'Compétences'},
  'level_up': {AppLanguage.en: 'Level Up', AppLanguage.fr: 'Monter de niveau'},
  'level_up_done': {AppLanguage.en: 'Done', AppLanguage.fr: 'Terminé'},
  'dice_loadout': {
    AppLanguage.en: 'Dice Loadout',
    AppLanguage.fr: 'Équipement de dés'
  },
  'failed_to_load_dice': {
    AppLanguage.en: 'Failed to load dice',
    AppLanguage.fr: 'Échec du chargement des dés',
  },
  'failed_to_load_items': {
    AppLanguage.en: 'Failed to load items',
    AppLanguage.fr: 'Échec du chargement des objets',
  },
  'equipment_section': {
    AppLanguage.en: 'Equipment',
    AppLanguage.fr: 'Équipement'
  },
  'dice_label': {AppLanguage.en: 'Dice', AppLanguage.fr: 'Dé'},
  // The inventory's tabs, rows and slots (v1.594, UX).
  'inv_title': {AppLanguage.en: 'Inventory', AppLanguage.fr: 'Inventaire'},
  'inv_tab_all': {AppLanguage.en: 'All', AppLanguage.fr: 'Tout'},
  'inv_tab_gear': {AppLanguage.en: 'Gear', AppLanguage.fr: 'Équipement'},
  'inv_tab_charms': {AppLanguage.en: 'Charms', AppLanguage.fr: 'Charmes'},
  'inv_tab_potions': {AppLanguage.en: 'Potions', AppLanguage.fr: 'Potions'},
  'inv_tab_materials': {
    AppLanguage.en: 'Materials',
    AppLanguage.fr: 'Matériaux'
  },
  'inv_tab_books': {AppLanguage.en: 'Books', AppLanguage.fr: 'Livres'},
  'inv_tab_quest': {AppLanguage.en: 'Quest', AppLanguage.fr: 'Quête'},
  'inv_tab_dice': {AppLanguage.en: 'Dice', AppLanguage.fr: 'Dés'},
  'inv_sort_newest': {AppLanguage.en: 'Newest', AppLanguage.fr: 'Récents'},
  'inv_sort_rarity': {AppLanguage.en: 'Rarity', AppLanguage.fr: 'Rareté'},
  'inv_sort_name': {AppLanguage.en: 'Name', AppLanguage.fr: 'Nom'},
  'inv_take_off': {AppLanguage.en: 'Take off', AppLanguage.fr: 'Retirer'},
  'inv_new': {AppLanguage.en: 'New', AppLanguage.fr: 'Nouveau'},
  'inv_goes_on': {
    AppLanguage.en: 'goes on the {slot}',
    AppLanguage.fr: 'se porte\u00a0: {slot}',
  },
  'inv_worn_on': {
    AppLanguage.en: 'worn on the {slot}',
    AppLanguage.fr: 'porté\u00a0: {slot}',
  },
  'inv_compare_hold': {
    AppLanguage.en: 'Hold a row to compare',
    AppLanguage.fr: 'Maintenez une ligne pour comparer',
  },
  'inv_in_hand': {AppLanguage.en: 'In your hand', AppLanguage.fr: 'En main'},
  'inv_in_bag': {AppLanguage.en: 'In the bag', AppLanguage.fr: 'Dans le sac'},
  'inv_die_line': {
    AppLanguage.en: 'd{n} · {n} faces · {material}',
    AppLanguage.fr: 'd{n} · {n} faces · {material}',
  },
  'inv_die_made_for': {
    AppLanguage.en: 'Made for the {who}',
    AppLanguage.fr: 'Conçu pour\u00a0: {who}',
  },
  'inv_type_weapon': {AppLanguage.en: 'Weapon', AppLanguage.fr: 'Arme'},
  'inv_type_armor': {AppLanguage.en: 'Armour', AppLanguage.fr: 'Armure'},
  'inv_type_artifact': {AppLanguage.en: 'Artifact', AppLanguage.fr: 'Artéfact'},
  'inv_type_charm': {AppLanguage.en: 'Charm', AppLanguage.fr: 'Charme'},
  'inv_type_potion': {AppLanguage.en: 'Potion', AppLanguage.fr: 'Potion'},
  'inv_type_material': {AppLanguage.en: 'Material', AppLanguage.fr: 'Matériau'},
  'inv_type_spellbook': {
    AppLanguage.en: 'Spellbook',
    AppLanguage.fr: 'Grimoire'
  },
  'inv_type_spellbook_mage': {AppLanguage.en: 'Folio', AppLanguage.fr: 'Folio'},
  'inv_type_tome': {AppLanguage.en: 'Tome', AppLanguage.fr: 'Tome'},
  'inv_type_scroll': {AppLanguage.en: 'Scroll', AppLanguage.fr: 'Parchemin'},
  'inv_type_quest': {
    AppLanguage.en: 'Quest item',
    AppLanguage.fr: 'Objet de quête'
  },
  'inv_empty_tab': {
    AppLanguage.en: 'Nothing of this kind in the bag.',
    AppLanguage.fr: 'Rien de ce genre dans le sac.',
  },
  'wisdom_mana_bonus_line': {
    AppLanguage.en: 'Wisdom {wis}: +{n} mana on every Mana face and mana '
        'skill (1 more per 3 Wisdom).',
    AppLanguage.fr: 'Sagesse {wis}\u00a0: +{n} mana sur chaque face Mana et '
        'compétence de mana (1 de plus tous les 3 points).',
  },
  'wisdom_mana_bonus_line_mage': {
    AppLanguage.en:
        'Wisdom {wis}: +{n} ink on every Ink face and ink skill (1 more per 3 Wisdom).',
    AppLanguage.fr:
        'Sagesse {wis}\u00a0: +{n} d’encre sur chaque face Encre et compétence d’encre (1 de plus tous les 3 points).',
  },
  'quest_goal_ready': {
    AppLanguage.en: 'Goal reached: turn it in',
    AppLanguage.fr: 'Objectif atteint\u00a0: à rendre',
  },
  'quest_goal_prefix': {
    AppLanguage.en: 'Goal:',
    AppLanguage.fr: 'Objectif\u00a0:'
  },
  'quest_updated_label': {
    AppLanguage.en: 'Updated',
    AppLanguage.fr: 'Mis à jour',
  },
  'quest_turn_in_button': {AppLanguage.en: 'Turn in', AppLanguage.fr: 'Rendre'},
  'quest_main': {
    AppLanguage.en: 'Main quest',
    AppLanguage.fr: 'Quête principale'
  },
  'quest_side': {
    AppLanguage.en: 'Side quest',
    AppLanguage.fr: 'Quête secondaire'
  },
  'quest_following_label': {
    AppLanguage.en: 'Followed: its goal shows above the story',
    AppLanguage.fr: 'Suivie\u00a0: son objectif s’affiche au-dessus du récit',
  },
  'quest_objectives_title': {
    AppLanguage.en: 'Objectives',
    AppLanguage.fr: 'Objectifs',
  },
  'quest_rewards_label': {
    AppLanguage.en: 'Reward',
    AppLanguage.fr: 'Récompense'
  },
  'quest_follow_button': {AppLanguage.en: 'Follow', AppLanguage.fr: 'Suivre'},
  'quest_others_title': {
    AppLanguage.en: 'Other quests in progress',
    AppLanguage.fr: 'Autres quêtes en cours',
  },
  'quest_ally_joins_suffix': {
    AppLanguage.en: 'joins you',
    AppLanguage.fr: 'vous rejoint',
  },
  'quests_section_following': {
    AppLanguage.en: 'Followed',
    AppLanguage.fr: 'Suivie',
  },
  'quests_none_found': {
    AppLanguage.en: 'No quest yet. People and places in the story will ask '
        'things of you.',
    AppLanguage.fr: 'Aucune quête pour l’instant. Les gens et les lieux du '
        'récit vous demanderont des choses.',
  },
  'bestiary_none_met': {
    AppLanguage.en: 'No creature met yet.',
    AppLanguage.fr: 'Aucune créature rencontrée pour l’instant.',
  },
  'bestiary_unmet_count': {
    AppLanguage.en: '{n} more to meet on the road.',
    AppLanguage.fr: 'Encore {n} à croiser en chemin.',
  },
  'shops_none_found': {
    AppLanguage.en: 'No shop found yet.',
    AppLanguage.fr: 'Aucune boutique trouvée pour l’instant.',
  },
  'shop_met_on_road': {
    AppLanguage.en: 'Met on the road, and gone on down it.',
    AppLanguage.fr: 'Une rencontre de la route, qui a repris son chemin.',
  },
  'shop_back_where_found': {
    AppLanguage.en: 'Go back where you found it to trade.',
    AppLanguage.fr: 'Retournez là où vous l’avez trouvée pour commercer.',
  },
  'shop_at_camp': {
    AppLanguage.en: 'At the camp: open it from the Camp tab.',
    AppLanguage.fr: 'Au camp\u00a0: ouvrez-la depuis l’onglet Campement.',
  },
  'npcs_none_met': {
    AppLanguage.en: 'No one to speak with yet.',
    AppLanguage.fr: 'Personne à qui parler pour l’instant.',
  },
  // The People codex (v1.204).
  'people_section': {AppLanguage.en: 'People', AppLanguage.fr: 'Les gens'},
  'people_unmet_count': {
    AppLanguage.en: '{n} more to meet.',
    AppLanguage.fr: 'Encore {n} à rencontrer.',
  },
  'npc_met_in_chapter': {
    AppLanguage.en: 'Met in chapter {n}',
    AppLanguage.fr: 'Rencontre au chapitre {n}',
  },
  'npc_want_label': {
    AppLanguage.en: 'What they want',
    AppLanguage.fr: 'Ce qui l’anime',
  },
  'npc_passed_between': {
    AppLanguage.en: 'What passed between you',
    AppLanguage.fr: 'Ce qui s’est passé entre vous',
  },
  // The person's part in the intrigues (v1.210).
  'npc_intrigues_label': {
    AppLanguage.en: 'In the intrigues',
    AppLanguage.fr: 'Dans les intrigues',
  },
  'npc_intrigue_outcome': {AppLanguage.en: 'Outcome', AppLanguage.fr: 'Issue'},
  // Items' rarity and provenance (v1.204).
  'item_rarity_label': {AppLanguage.en: 'Rarity', AppLanguage.fr: 'Rareté'},
  'item_rarity_common': {AppLanguage.en: 'Common', AppLanguage.fr: 'Commun'},
  'item_rarity_uncommon': {
    AppLanguage.en: 'Uncommon',
    AppLanguage.fr: 'Peu commun',
  },
  'item_rarity_rare': {AppLanguage.en: 'Rare', AppLanguage.fr: 'Rare'},
  'item_rarity_relic': {AppLanguage.en: 'Relic', AppLanguage.fr: 'Relique'},
  'item_origin_line': {
    AppLanguage.en: 'Yours since {place}, chapter {n}',
    AppLanguage.fr: 'À vous depuis {place}, chapitre {n}',
  },
  'item_origin_chapter_line': {
    AppLanguage.en: 'Yours since chapter {n}',
    AppLanguage.fr: 'À vous depuis le chapitre {n}',
  },
  'achievement_hidden_name': {
    AppLanguage.en: 'Hidden achievement',
    AppLanguage.fr: 'Succès caché',
  },
  'achievement_hidden_desc': {
    AppLanguage.en: 'Keep playing to reveal it.',
    AppLanguage.fr: 'Continuez à jouer pour le révéler.',
  },
  'face_kind_attack': {AppLanguage.en: 'Attack', AppLanguage.fr: 'Attaque'},
  'face_kind_defend': {AppLanguage.en: 'Guard', AppLanguage.fr: 'Garde'},
  'face_kind_heal': {AppLanguage.en: 'Heal', AppLanguage.fr: 'Soin'},
  'face_kind_mana': {AppLanguage.en: 'Mana', AppLanguage.fr: 'Mana'},
  // The Drawer's own word (callingLabelKeys).
  'face_kind_mana_mage': {AppLanguage.en: 'Ink', AppLanguage.fr: 'Encre'},
  'face_kind_poison': {AppLanguage.en: 'Poison', AppLanguage.fr: 'Poison'},
  'face_kind_stun': {AppLanguage.en: 'Stun', AppLanguage.fr: 'Étourdit'},
  'face_kind_weaken': {AppLanguage.en: 'Weaken', AppLanguage.fr: 'Affaiblit'},
  'face_kind_empty': {AppLanguage.en: 'Empty', AppLanguage.fr: 'Face vide'},
  'face_kind_skill': {AppLanguage.en: 'Skill', AppLanguage.fr: 'Compétence'},
  'die_made_for_prefix': {
    AppLanguage.en: 'Made for',
    AppLanguage.fr: 'Conçu pour',
  },
  'reward_kind_quest': {
    AppLanguage.en: 'Quest complete',
    AppLanguage.fr: 'Quête accomplie',
  },
  'reward_kind_item': {
    AppLanguage.en: 'Item found',
    AppLanguage.fr: 'Objet trouvé',
  },
  'reward_kind_clan_gift': {
    AppLanguage.en: 'A clan\u2019s gift',
    AppLanguage.fr: 'Le don d\u2019un clan',
  },
  'reward_chapter': {
    AppLanguage.en: 'Chapter {n}',
    AppLanguage.fr: 'Chapitre {n}'
  },
  'reward_gold': {AppLanguage.en: 'Gold', AppLanguage.fr: 'Or'},
  'reward_gold_sub': {
    AppLanguage.en: 'Paid for the job',
    AppLanguage.fr: 'Le prix du travail',
  },
  'reward_gold_zone_sub': {
    AppLanguage.en: 'The zone\u2019s reward',
    AppLanguage.fr: 'La r\u00e9compense de la zone',
  },
  'reward_xp': {AppLanguage.en: 'Experience', AppLanguage.fr: 'Expérience'},
  'reward_xp_sub': {
    AppLanguage.en: '{before} \u2192 {after} / {need} XP · level {n}',
    AppLanguage.fr: '{before} \u2192 {after} / {need} XP · niveau {n}',
  },
  'reward_xp_levelup': {
    AppLanguage.en: 'Level up! You are level {n}',
    AppLanguage.fr: 'Niveau supérieur\u00a0! Vous êtes niveau {n}',
  },
  'reward_level_reached': {
    AppLanguage.en: 'Level {n}!',
    AppLanguage.fr: 'Niveau {n}\u00a0!',
  },
  'reward_new': {AppLanguage.en: 'NEW', AppLanguage.fr: 'NOUVEAU'},
  'reward_joins': {AppLanguage.en: 'JOINS', AppLanguage.fr: 'REJOINT'},
  'reward_continue': {AppLanguage.en: 'Continue', AppLanguage.fr: 'Continuer'},
  'reward_standing': {AppLanguage.en: 'Standing', AppLanguage.fr: 'Réputation'},
  'reward_die_made_for': {
    AppLanguage.en: 'A die for your hand',
    AppLanguage.fr: 'Un dé pour votre main',
  },
  'reward_materials_title': {
    AppLanguage.en: 'Materials found',
    AppLanguage.fr: 'Matériaux trouvés',
  },
  'reward_die_traded': {
    AppLanguage.en: 'The {die} is made for another class: you took its '
        'price in gold instead.',
    AppLanguage.fr: 'Le {die} est fait pour une autre classe\u00a0: vous en '
        'avez pris le prix en or.',
  },
  'choose_die': {AppLanguage.en: 'Choose die', AppLanguage.fr: 'Choisir un dé'},
  'unequip': {AppLanguage.en: 'Unequip', AppLanguage.fr: 'Déséquiper'},
  'choose_item': {
    AppLanguage.en: 'Choose item',
    AppLanguage.fr: 'Choisir un objet'
  },
  'inventory_empty': {
    AppLanguage.en: 'Your inventory is empty. Buy or loot some gear!',
    AppLanguage.fr:
        "Votre inventaire est vide. Achetez ou pillez de l’équipement\u00a0!",
  },
  'faces_label': {AppLanguage.en: 'faces', AppLanguage.fr: 'faces'},
  'skill_tree_intro': {
    AppLanguage.en:
        'Skills are no longer bought with points: the clans offer them. Each branch is sponsored by a clan, and a clan offers a branch’s skills from the top down, deeper as it trusts you more: the first at Unknown, the second at Known, the third at Trusted, the fourth at Sworn. Learn a whole branch of your class to master it with essence: its skills then fight a tier higher.',
    AppLanguage.fr:
        'Les compétences ne s’achètent plus avec des points\u00a0: les clans les offrent. Chaque branche est parrainée par un clan, qui en offre les compétences de haut en bas, plus profondes à mesure qu’il vous fait confiance\u00a0: la première à l’Anonymat, la deuxième à l’Estime, la troisième à la Confiance, la quatrième au Serment. Apprenez toute une branche de votre classe pour la maîtriser avec de l’essence\u00a0: ses compétences combattent alors un rang au-dessus.',
  },
  'skill_tree_mastered': {
    AppLanguage.en:
        'Mastered: {branch}. Its skills fight a tier higher. Each other branch can still be learned, but not mastered.',
    AppLanguage.fr:
        'Maîtrisée\u00a0: {branch}. Ses compétences combattent un rang au-dessus. Les autres branches s’apprennent encore, mais ne se maîtrisent plus.',
  },
  'skill_after_label': {
    AppLanguage.en: 'After {skill}',
    AppLanguage.fr: 'Après {skill}',
  },
  'learn_for_point': {
    AppLanguage.en: 'Learn (1 point)',
    AppLanguage.fr: 'Apprendre (1 point)',
  },
  'learn_for_points': {
    AppLanguage.en: 'Learn ({n} points)',
    AppLanguage.fr: 'Apprendre ({n} points)',
  },
  'skill_points_needed': {
    AppLanguage.en: 'Needs {n} skill points',
    AppLanguage.fr: 'Il faut {n} points de compétence',
  },
  'no_skill_points': {
    AppLanguage.en: 'No skill point to spend',
    AppLanguage.fr: 'Aucun point de compétence à dépenser',
  },
  'mastery_label': {AppLanguage.en: 'Mastery', AppLanguage.fr: 'Maîtrise'},
  'mastery_title': {
    AppLanguage.en: 'Mastery of the {branch}',
    AppLanguage.fr: 'Maîtrise\u00a0: {branch}',
  },
  'mastery_body': {
    AppLanguage.en:
        'Every skill of this branch fights one tier higher. It costs {cost} essence once the whole branch is learned, and only one branch can ever be mastered.',
    AppLanguage.fr:
        'Chaque compétence de cette branche combat un rang au-dessus. Elle coûte {cost}\u00a0d’essence une fois toute la branche apprise, et une seule branche peut être maîtrisée.',
  },
  'mastery_done': {
    AppLanguage.en: 'Mastered.',
    AppLanguage.fr: 'Maîtrisée.',
  },
  'mastery_closed': {
    AppLanguage.en: 'Another branch is already mastered.',
    AppLanguage.fr: 'Une autre branche est déjà maîtrisée.',
  },
  'mastery_needs_branch': {
    AppLanguage.en: 'Learn every skill of this branch first.',
    AppLanguage.fr: 'Apprenez d’abord toutes les compétences de cette branche.',
  },
  'mastery_button': {
    AppLanguage.en: 'Master this branch ({cost} essence)',
    AppLanguage.fr: 'Maîtriser cette branche ({cost}\u00a0d’essence)',
  },
  'mastery_gained': {
    AppLanguage.en: 'Mastered: {branch}',
    AppLanguage.fr: 'Maîtrisée\u00a0: {branch}',
  },
  'skill_filter_all': {AppLanguage.en: 'All', AppLanguage.fr: 'Toutes'},
  'filter_attack': {AppLanguage.en: 'Attack', AppLanguage.fr: 'Attaque'},
  'filter_heal': {AppLanguage.en: 'Healing', AppLanguage.fr: 'Soin'},
  'filter_mana': {AppLanguage.en: 'Mana', AppLanguage.fr: 'Mana'},
  // The Drawer's own word (callingLabelKeys).
  'filter_mana_mage': {AppLanguage.en: 'Ink', AppLanguage.fr: 'Encre'},
  'filter_status': {AppLanguage.en: 'Status', AppLanguage.fr: 'Altération'},
  'filter_nothing': {
    AppLanguage.en: 'No skill matches these filters.',
    AppLanguage.fr: 'Aucune compétence ne correspond à ces filtres.',
  },
  'ally_skills_note': {
    AppLanguage.en:
        'A companion keeps to their own trade: {class} skills only, one point each, in any order. What their die already carries is theirs from the start.',
    AppLanguage.fr:
        'Un compagnon s’en tient à son métier\u00a0: compétences de {class} uniquement, un point chacune, dans l’ordre voulu. Ce que porte déjà son dé lui appartient dès le départ.',
  },
  'skill_points_label': {
    AppLanguage.en: 'Skill Points',
    AppLanguage.fr: 'Points de compétence',
  },
  'failed_to_load_skills': {
    AppLanguage.en: 'Failed to load skills',
    AppLanguage.fr: 'Échec du chargement des compétences',
  },
  'unlocked_prefix': {AppLanguage.en: 'Unlocked', AppLanguage.fr: 'Débloqué'},
  'unlock_button': {AppLanguage.en: 'Unlock', AppLanguage.fr: 'Débloquer'},
  'reserved_prefix': {AppLanguage.en: 'Reserved', AppLanguage.fr: 'Réservé'},
  'good_aligned_label': {
    AppLanguage.en: 'Good-aligned',
    AppLanguage.fr: 'Aligné bien',
  },
  'evil_aligned_label': {
    AppLanguage.en: 'Evil-aligned',
    AppLanguage.fr: 'Aligné mal',
  },
  'skill_essence_label': {
    AppLanguage.en: 'Skill Essence',
    AppLanguage.fr: "Essence de compétence",
  },
  'tier_label': {AppLanguage.en: 'Tier', AppLanguage.fr: 'Niveau'},
  'craft_skill_button': {
    AppLanguage.en: 'Craft a Skill',
    AppLanguage.fr: 'Fusionner une compétence',
  },
  'merge_button': {AppLanguage.en: 'Merge', AppLanguage.fr: 'Fusionner'},
  'merge_only_hint': {
    AppLanguage.en:
        'Crafted by merging two skills — tap the craft button above.',
    AppLanguage.fr:
        'Obtenue en fusionnant deux compétences — touchez le bouton de fusion ci-dessus.',
  },
  'merge_consumes_hint': {
    AppLanguage.en: 'Both skills below are consumed by this merge.',
    AppLanguage.fr:
        'Les deux compétences ci-dessous seront consommées par cette fusion.',
  },
  'merge_confirm_message': {
    AppLanguage.en: 'Merge these skills? Both are lost for good this life:',
    AppLanguage.fr:
        'Fusionner ces compétences\u00a0? Les deux seront perdues pour cette vie\u00a0:',
  },
  'craft_sheet_intro': {
    AppLanguage.en:
        'At the Skillwright\'s bench, two skills you know become one. Both are spent.',
    AppLanguage.fr:
        'Sur l’établi de l’Atelier des techniques, deux compétences connues n’en font plus qu’une. Les deux sont perdues.',
  },
  'craft_known_tag': {AppLanguage.en: 'Known', AppLanguage.fr: 'Connue'},
  'craft_missing_tag': {AppLanguage.en: 'Missing', AppLanguage.fr: 'Manquante'},
  'already_crafted_label': {
    AppLanguage.en: 'Already crafted',
    AppLanguage.fr: 'Déjà fusionnée',
  },
  'no_merge_recipes': {
    AppLanguage.en: 'No merge recipes defined yet.',
    AppLanguage.fr: 'Aucune recette de fusion définie pour le moment.',
  },
  // Two d8s recut into the tally die at the Skillwright (dice_weave.dart).
  'weave_title': {
    AppLanguage.en: 'Recut two d8s into a tally die',
    AppLanguage.fr: 'Retailler deux d8 en dé du décompte',
  },
  'weave_intro': {
    AppLanguage.en:
        'Pick two eight-faced dice you own. Both are spent, with the skills set on them; Hammersmith work on them is paid back. The tally die has twelve plain faces to fill.',
    AppLanguage.fr:
        'Choisissez deux dés à huit faces que vous possédez. Les deux sont perdus, avec les compétences posées dessus\u00a0; le travail du Maître-forgeron vous est rendu. Le dé du décompte a douze faces simples à garnir.',
  },
  'weave_button': {
    AppLanguage.en: 'Recut',
    AppLanguage.fr: 'Retailler',
  },
  'weave_need_two': {
    AppLanguage.en: 'You need two eight-faced dice.',
    AppLanguage.fr: 'Il vous faut deux dés à huit faces.',
  },
  'weave_owned': {
    AppLanguage.en: 'You already own a tally die.',
    AppLanguage.fr: 'Vous possédez déjà un dé du décompte.',
  },
  'skills_reset_label': {
    AppLanguage.en: 'Skills Reset',
    AppLanguage.fr: 'Compétences réinitialisées',
  },
  'shop_no_stock': {
    AppLanguage.en: 'This shop has no stock configured.',
    AppLanguage.fr: "Cette boutique n’a aucun stock configuré.",
  },
  'buy_button': {AppLanguage.en: 'Buy', AppLanguage.fr: 'Acheter'},
  'bought_prefix': {AppLanguage.en: 'Bought', AppLanguage.fr: 'Achat de'},
  'for_label': {AppLanguage.en: 'for', AppLanguage.fr: 'pour'},
  'owned_label': {AppLanguage.en: 'Owned', AppLanguage.fr: 'Possédé'},
  'continue_button': {AppLanguage.en: 'Continue', AppLanguage.fr: 'Continuer'},
  'sort_name': {AppLanguage.en: 'Name (A-Z)', AppLanguage.fr: 'Nom (A-Z)'},
  'sort_price_low': {
    AppLanguage.en: 'Price: Low to High',
    AppLanguage.fr: 'Prix\u00a0: croissant',
  },
  'sort_price_high': {
    AppLanguage.en: 'Price: High to Low',
    AppLanguage.fr: 'Prix\u00a0: décroissant',
  },
  'sort_stock': {
    AppLanguage.en: 'Most in stock',
    AppLanguage.fr: 'Plus en stock'
  },
  'filter_all': {AppLanguage.en: 'All', AppLanguage.fr: 'Tous'},
  'item_type_weapon': {AppLanguage.en: 'Weapon', AppLanguage.fr: 'Arme'},
  'item_type_armor': {AppLanguage.en: 'Armour', AppLanguage.fr: 'Armure'},
  'item_type_spellbook': {
    AppLanguage.en: 'Spellbook',
    AppLanguage.fr: 'Grimoire'
  },
  'item_type_spellbook_mage': {
    AppLanguage.en: 'Folio',
    AppLanguage.fr: 'Folio',
  },
  'item_type_material': {
    AppLanguage.en: 'Material',
    AppLanguage.fr: 'Matériau'
  },
  'item_type_artifact': {
    AppLanguage.en: 'Artifact',
    AppLanguage.fr: 'Artefact'
  },
  'item_type_charm': {AppLanguage.en: 'Charm', AppLanguage.fr: 'Talisman'},
  'item_type_potion': {AppLanguage.en: 'Potion', AppLanguage.fr: 'Potion'},
  'item_type_scroll': {AppLanguage.en: 'Scroll', AppLanguage.fr: 'Parchemin'},
  'item_type_tome': {AppLanguage.en: 'Tome', AppLanguage.fr: 'Tome'},
  'item_type_quest': {
    AppLanguage.en: 'Quest item',
    AppLanguage.fr: 'Objet de quête'
  },
  'item_type_quest_short': {AppLanguage.en: 'Quest', AppLanguage.fr: 'Quête'},
  'shop_filtered_empty': {
    AppLanguage.en: 'No items match this filter.',
    AppLanguage.fr: 'Aucun objet ne correspond à ce filtre.',
  },
  'interface_section_title': {
    AppLanguage.en: 'Interface',
    AppLanguage.fr: 'Interface'
  },
  'companion_name_label': {
    AppLanguage.en: 'Companion name',
    AppLanguage.fr: 'Nom du compagnon'
  },
  'companion_name_hint': {
    AppLanguage.en: 'e.g. Rex',
    AppLanguage.fr: 'ex. Rex'
  },
  'voice_section_title': {
    AppLanguage.en: 'Read-Aloud Voice',
    AppLanguage.fr: 'Voix de lecture'
  },
  'voice_section_desc': {
    AppLanguage.en: 'Choose which voice reads the story aloud.',
    AppLanguage.fr: "Choisis la voix qui lit l’histoire à voix haute.",
  },
  'auto_read_aloud_setting_title': {
    AppLanguage.en: 'Auto-read narration',
    AppLanguage.fr: 'Lecture automatique du récit',
  },
  'auto_read_aloud_setting_desc': {
    AppLanguage.en: 'Reads each scene aloud as soon as it appears: in the '
        "ElevenLabs voice when it is on, otherwise in the device's built-in "
        'voice.',
    AppLanguage.fr: "Lit chaque scène à voix haute dès son affichage\u00a0: avec "
        "la voix ElevenLabs si elle est activée, sinon avec la voix intégrée "
        "de l’appareil.",
  },
  'elevenlabs_voice_setting_title': {
    AppLanguage.en: 'Use the ElevenLabs voice (recorded)',
    AppLanguage.fr: 'Utiliser la voix ElevenLabs (enregistrée)',
  },
  'elevenlabs_voice_setting_desc': {
    AppLanguage.en: 'Each paragraph is recorded once with your ElevenLabs API '
        'key and kept on this device, then plays offline. Scenes not recorded '
        "yet are recorded when read (this uses ElevenLabs credits). Without a "
        "key, only recorded scenes use this voice; the rest use the device "
        'voice.',
    AppLanguage.fr: "Chaque paragraphe est enregistré une fois avec votre clé API "
        "ElevenLabs et gardé sur cet appareil, puis lu hors ligne. Les scènes "
        "pas encore enregistrées le sont à la lecture (cela consomme des "
        "crédits ElevenLabs). Sans clé, seules les scènes enregistrées "
        "utilisent cette voix\u00a0; les autres, la voix de l’appareil.",
  },
  'elevenlabs_api_key_label': {
    AppLanguage.en: 'ElevenLabs API key',
    AppLanguage.fr: 'Clé API ElevenLabs',
  },
  'elevenlabs_api_key_saved_hint': {
    AppLanguage.en: 'A key is saved on this device. Enter a new one to '
        'replace it.',
    AppLanguage.fr: 'Une clé est enregistrée sur cet appareil. Saisis-en une '
        'nouvelle pour la remplacer.',
  },
  'elevenlabs_api_key_missing_hint': {
    AppLanguage.en: 'No key: only scenes already recorded can be heard in '
        'this voice. Stored only on this device.',
    AppLanguage.fr: 'Pas de clé\u00a0: seules les scènes déjà enregistrées '
        "peuvent être lues avec cette voix. Stockée uniquement sur cet "
        'appareil.',
  },
  'elevenlabs_voice_id_label': {
    AppLanguage.en: 'ElevenLabs voice ID',
    AppLanguage.fr: 'ID de voix ElevenLabs',
  },
  'elevenlabs_voice_id_hint': {
    AppLanguage.en: 'Leave empty for the narrator voice ({id}). Each voice '
        'keeps its own recordings.',
    AppLanguage.fr: 'Laisse vide pour la voix du narrateur ({id}). Chaque '
        'voix garde ses propres enregistrements.',
  },
  'elevenlabs_recorded_count': {
    AppLanguage.en: 'In this language: {count} paragraphs recorded on this '
        'device, {bundled} shipped inside the app. Recorded here:',
    AppLanguage.fr: 'Dans cette langue\u00a0: {count} paragraphes enregistrés sur '
        "cet appareil, {bundled} fournis avec l’application. Enregistrés ici\u00a0:",
  },
  'elevenlabs_record_all_button': {
    AppLanguage.en: 'Record the whole story',
    AppLanguage.fr: "Enregistrer toute l’histoire",
  },
  'elevenlabs_record_button': {
    AppLanguage.en: 'Record',
    AppLanguage.fr: 'Enregistrer',
  },
  'elevenlabs_record_confirm_body': {
    AppLanguage.en: '{count} paragraphs are not recorded yet in this '
        'language. Recording them sends about {chars} characters to '
        'ElevenLabs, which uses about as many credits. Recordings already '
        'made are kept if you stop.',
    AppLanguage.fr: "{count} paragraphes ne sont pas encore enregistrés dans "
        "cette langue. Les enregistrer envoie environ {chars} caractères à "
        "ElevenLabs, soit à peu près autant de crédits. Les enregistrements "
        "déjà faits sont gardés si vous arrêtez.",
  },
  'elevenlabs_record_nothing': {
    AppLanguage.en: 'The whole story is already recorded in this language.',
    AppLanguage.fr: "Toute l’histoire est déjà enregistrée dans cette langue.",
  },
  'elevenlabs_recording_title': {
    AppLanguage.en: 'Recording the story…',
    AppLanguage.fr: "Enregistrement de l’histoire…",
  },
  'elevenlabs_progress': {
    AppLanguage.en: '{done} / {total}',
    AppLanguage.fr: '{done} / {total}',
  },
  'elevenlabs_needs_key': {
    AppLanguage.en: 'Set an ElevenLabs API key in Settings → Read-Aloud Voice '
        'to record.',
    AppLanguage.fr:
        'Définissez une clé API ElevenLabs dans Paramètres → Voix de '
            'lecture pour enregistrer.',
  },
  'record_scene': {
    AppLanguage.en: 'Record this scene',
    AppLanguage.fr: 'Enregistrer cette scène',
  },
  'scene_recorded': {
    AppLanguage.en: 'This scene is recorded',
    AppLanguage.fr: 'Cette scène est enregistrée',
  },
  'narration_recording_open_button': {
    AppLanguage.en: 'Choose scenes to record…',
    AppLanguage.fr: 'Choisir les scènes à enregistrer…',
  },
  'narration_recording_title': {
    AppLanguage.en: 'Record narration',
    AppLanguage.fr: 'Enregistrer la narration',
  },
  'narration_recording_desc': {
    AppLanguage.en: 'Pick scenes by kind and chapter, tick them, and record '
        'them in the ElevenLabs voice. The mark on each scene shows how many '
        'of its paragraphs are recorded (on this device or inside the app). '
        'Push the recordings to GitHub to ship them with the game.',
    AppLanguage.fr: "Choisissez les scènes par type et par chapitre, cochez-les et "
        "enregistrez-les avec la voix ElevenLabs. La marque de chaque scène "
        "indique combien de ses paragraphes sont enregistrés (sur cet appareil "
        "ou dans l’application). Envoyez les enregistrements sur GitHub pour "
        'les livrer avec le jeu.',
  },
  'narration_filter_kind': {AppLanguage.en: 'Kind', AppLanguage.fr: 'Type'},
  'narration_filter_chapter': {
    AppLanguage.en: 'Chapter',
    AppLanguage.fr: 'Chapitre',
  },
  'narration_filter_language': {
    AppLanguage.en: 'Languages',
    AppLanguage.fr: 'Langues',
  },
  'narration_language_en': {
    AppLanguage.en: 'English',
    AppLanguage.fr: 'Anglais',
  },
  'narration_language_fr': {
    AppLanguage.en: 'French',
    AppLanguage.fr: 'Français',
  },
  'narration_category_main': {
    AppLanguage.en: 'Main story',
    AppLanguage.fr: 'Histoire principale',
  },
  'narration_category_places': {
    AppLanguage.en: 'Places',
    AppLanguage.fr: 'Lieux',
  },
  'narration_category_side': {
    AppLanguage.en: 'Side scenes',
    AppLanguage.fr: 'Scènes annexes',
  },
  'narration_category_endings': {
    AppLanguage.en: 'Endings',
    AppLanguage.fr: 'Fins',
  },
  'narration_chapter_prologue': {
    AppLanguage.en: 'Prologue',
    AppLanguage.fr: 'Prologue',
  },
  'narration_chapter_n': {
    AppLanguage.en: 'Chapter {n}',
    AppLanguage.fr: 'Chapitre {n}',
  },
  'narration_variations_title': {
    AppLanguage.en: 'Include asides and variations',
    AppLanguage.fr: 'Inclure apartés et variantes',
  },
  'narration_variations_desc': {
    AppLanguage.en: "Each companion's aside, and the callback, race, "
        "profession and hub lines a scene can add.",
    AppLanguage.fr: "L’aparté de chaque compagnon, et les rappels, lignes de "
        "race, de profession et de lieu qu’une scène peut ajouter.",
  },
  'narration_scenes_shown': {
    AppLanguage.en: '{count} scenes',
    AppLanguage.fr: '{count} scènes',
  },
  'narration_select_all': {
    AppLanguage.en: 'Select all',
    AppLanguage.fr: 'Tout cocher',
  },
  'narration_select_none': {
    AppLanguage.en: 'Clear',
    AppLanguage.fr: 'Tout décocher',
  },
  'narration_record_selected': {
    AppLanguage.en: 'Record {count} selected scenes',
    AppLanguage.fr: 'Enregistrer les {count} scènes cochées',
  },
  'elevenlabs_push_button': {
    AppLanguage.en: 'Push recordings to GitHub',
    AppLanguage.fr: 'Envoyer les enregistrements sur GitHub',
  },
  'elevenlabs_push_needs_token': {
    AppLanguage.en: 'Set your GitHub token in Settings (Edit Mode) first.',
    AppLanguage.fr: "Renseignez d’abord votre jeton GitHub dans les Paramètres "
        '(mode Édition).',
  },
  'elevenlabs_push_checking': {
    AppLanguage.en: 'Checking the repository…',
    AppLanguage.fr: 'Vérification du dépôt…',
  },
  'elevenlabs_push_nothing': {
    AppLanguage.en: 'Every recording on this device is already in the '
        'repository.',
    AppLanguage.fr: 'Tous les enregistrements de cet appareil sont déjà dans '
        'le dépôt.',
  },
  'elevenlabs_push_confirm_body': {
    AppLanguage.en: '{count} recordings are not in the repository yet. They '
        'will be pushed in one commit to a new branch, {branch}, under '
        'assets/narration/. Open a pull request from it to ship them inside '
        'the app.',
    AppLanguage.fr: "{count} enregistrements ne sont pas encore dans le dépôt. "
        "Ils seront envoyés en un seul commit sur une nouvelle branche, "
        "{branch}, dans assets/narration/. Ouvrez une pull request depuis "
        "celle-ci pour les livrer dans l’application.",
  },
  'elevenlabs_pushing_title': {
    AppLanguage.en: 'Pushing recordings…',
    AppLanguage.fr: 'Envoi des enregistrements…',
  },
  'elevenlabs_push_success_body': {
    AppLanguage.en: 'The recordings are on a new branch. Merge a pull request '
        'from it and the next build plays them without a key or a download.',
    AppLanguage.fr: "Les enregistrements sont sur une nouvelle branche. "
        "Fusionnez une pull request depuis celle-ci et la prochaine version "
        "les lira sans clé ni téléchargement.",
  },
  'elevenlabs_record_done': {
    AppLanguage.en: '{count} paragraphs recorded.',
    AppLanguage.fr: '{count} paragraphes enregistrés.',
  },
  'elevenlabs_delete_button': {
    AppLanguage.en: 'Delete recordings',
    AppLanguage.fr: 'Supprimer les enregistrements',
  },
  'elevenlabs_delete_confirm': {
    AppLanguage.en: "Delete this voice's recordings in both languages? "
        'Recording them again uses ElevenLabs credits.',
    AppLanguage.fr: 'Supprimer les enregistrements de cette voix dans les '
        'deux langues\u00a0? Les refaire consommera des crédits ElevenLabs.',
  },
  'elevenlabs_deleted': {
    AppLanguage.en: 'Recordings deleted.',
    AppLanguage.fr: 'Enregistrements supprimés.',
  },
  'elevenlabs_web_unsupported': {
    AppLanguage.en: 'Recorded voices need the app (Android, iOS or desktop); '
        'the web version uses the device voice.',
    AppLanguage.fr: "Les voix enregistrées nécessitent l’application "
        '(Android, iOS ou ordinateur)\u00a0; la version web utilise la voix de '
        "l’appareil.",
  },
  'voice_error_prefix': {
    AppLanguage.en: 'Voice failed',
    AppLanguage.fr: 'Échec de la voix',
  },
  'item_type_label': {AppLanguage.en: 'Type', AppLanguage.fr: 'Type'},
  'cost_label': {AppLanguage.en: 'Cost', AppLanguage.fr: 'Coût'},
  'equip_slot_label': {
    AppLanguage.en: 'Equip Slot',
    AppLanguage.fr: "Emplacement d’équipement"
  },
  'attack_damage_label': {
    AppLanguage.en: 'Attack Damage',
    AppLanguage.fr: "Dégâts d’attaque"
  },
  'armor_label': {AppLanguage.en: 'Armour', AppLanguage.fr: 'Armure'},
  'fire_dmg_label': {AppLanguage.en: 'Fire Dmg', AppLanguage.fr: 'Dégâts Feu'},
  'wind_dmg_label': {AppLanguage.en: 'Wind Dmg', AppLanguage.fr: 'Dégâts Vent'},
  'earth_dmg_label': {
    AppLanguage.en: 'Earth Dmg',
    AppLanguage.fr: 'Dégâts Terre'
  },
  'water_dmg_label': {
    AppLanguage.en: 'Water Dmg',
    AppLanguage.fr: 'Dégâts Eau'
  },
  'elec_dmg_label': {
    AppLanguage.en: 'Elec Dmg',
    AppLanguage.fr: 'Dégâts Élec.'
  },
  'fire_resist_label': {
    AppLanguage.en: 'Fire Resist',
    AppLanguage.fr: 'Résist. Feu'
  },
  'wind_resist_label': {
    AppLanguage.en: 'Wind Resist',
    AppLanguage.fr: 'Résist. Vent'
  },
  'earth_resist_label': {
    AppLanguage.en: 'Earth Resist',
    AppLanguage.fr: 'Résist. Terre'
  },
  'water_resist_label': {
    AppLanguage.en: 'Water Resist',
    AppLanguage.fr: 'Résist. Eau'
  },
  'elec_resist_label': {
    AppLanguage.en: 'Elec Resist',
    AppLanguage.fr: 'Résist. Élec.'
  },
  'unknown_label': {AppLanguage.en: 'Unknown', AppLanguage.fr: 'Inconnu'},
  'ice_dmg_label': {AppLanguage.en: 'Ice Dmg', AppLanguage.fr: 'Dégâts Glace'},
  'light_dmg_label': {
    AppLanguage.en: 'Light Dmg',
    AppLanguage.fr: 'Dégâts Lumière'
  },
  'void_dmg_label': {AppLanguage.en: 'Void Dmg', AppLanguage.fr: 'Dégâts Vide'},
  'ice_resist_label': {
    AppLanguage.en: 'Ice Resist',
    AppLanguage.fr: 'Résist. Glace'
  },
  'light_resist_label': {
    AppLanguage.en: 'Light Resist',
    AppLanguage.fr: 'Résist. Lumière'
  },
  'void_resist_label': {
    AppLanguage.en: 'Void Resist',
    AppLanguage.fr: 'Résist. Vide'
  },
  'compare_vs_label': {
    AppLanguage.en: 'Compared with your',
    AppLanguage.fr: 'Comparé à votre',
  },
  'shop_alignment_locked': {
    AppLanguage.en: 'Your alignment cannot wear this',
    AppLanguage.fr: 'Votre alignement ne peut pas porter ceci',
  },
  'potion_use_desc': {
    AppLanguage.en: 'Drink to restore {hp} HP.',
    AppLanguage.fr: 'Se boit pour rendre {hp} PV.',
  },
  'potion_major_use_desc': {
    AppLanguage.en: 'Two draughts, each restoring {hp} HP.',
    AppLanguage.fr: 'Deux gorgées, chacune rend {hp} PV.',
  },
  'antidote_use_desc': {
    AppLanguage.en: 'Drink to cure poison and other afflictions.',
    AppLanguage.fr: 'Se boit pour guérir le poison et les afflictions.',
  },
  'charm_use_prefix': {
    AppLanguage.en: 'Burned at the start of a fight:',
    AppLanguage.fr: 'Consumé au début d’un combat\u00a0:',
  },
  'tome_stat_point_desc': {
    AppLanguage.en: 'Read on the spot: one stat point.',
    AppLanguage.fr: 'Lu sur-le-champ\u00a0: un point de caractéristique.',
  },
  'tome_skill_point_desc': {
    AppLanguage.en: 'Read on the spot: the clans come to you with an offer.',
    AppLanguage.fr:
        'Lu sur-le-champ\u00a0: les clans viennent à vous avec une offre.',
  },
  'loot_sheet_changes': {
    AppLanguage.en: 'What the spoils change',
    AppLanguage.fr: 'Ce que le butin change',
  },
  'loot_sheet_details': {AppLanguage.en: 'Details', AppLanguage.fr: 'Détail'},
  'loot_line_gold': {AppLanguage.en: 'Gold', AppLanguage.fr: 'Or'},
  'loot_line_potions': {AppLanguage.en: 'Potions', AppLanguage.fr: 'Potions'},
  'loot_line_antidotes': {
    AppLanguage.en: 'Antidotes',
    AppLanguage.fr: 'Antidotes',
  },
  'loot_line_rolls': {
    AppLanguage.en: 'Dice rolls a round',
    AppLanguage.fr: 'Lancers de dés par tour',
  },
  'loot_line_health': {AppLanguage.en: 'Health', AppLanguage.fr: 'Santé'},
  'loot_line_spell': {AppLanguage.en: 'Spell', AppLanguage.fr: 'Sort'},
  'loot_line_spell_mage': {AppLanguage.en: 'Spell', AppLanguage.fr: 'Sort'},
  'loot_line_spell_learnt': {
    AppLanguage.en: 'Learnt',
    AppLanguage.fr: 'Appris',
  },
  'loot_line_stat_points': {
    AppLanguage.en: 'Stat points',
    AppLanguage.fr: 'Points de caractéristique',
  },
  'loot_line_offers': {
    AppLanguage.en: 'Clan offers',
    AppLanguage.fr: 'Offres des clans',
  },
  'loot_use_now': {
    AppLanguage.en: 'Use right away',
    AppLanguage.fr: 'Utiliser tout de suite',
  },
  'drink_now_button': {AppLanguage.en: 'Drink', AppLanguage.fr: 'Boire'},
  'loot_replaces': {
    AppLanguage.en: 'Replaces {name}',
    AppLanguage.fr: 'Remplace {name}',
  },
  'loot_undo_button': {AppLanguage.en: 'Undo', AppLanguage.fr: 'Annuler'},
  'loot_auto_read_note': {
    AppLanguage.en: 'Read on the spot when you take it.',
    AppLanguage.fr: 'Lu sur-le-champ quand vous le prenez.',
  },
  'loot_cannot_wear_note': {
    AppLanguage.en: 'You cannot wear this yet; it goes to your pack.',
    AppLanguage.fr:
        'Vous ne pouvez pas encore le porter\u00a0; il va dans votre sac.',
  },
  'loot_equipped_message': {
    AppLanguage.en: 'You put on',
    AppLanguage.fr: 'Vous équipez',
  },
  'loot_drank_message': {
    AppLanguage.en: 'You drink a potion from the chest: +{hp} HP.',
    AppLanguage.fr: 'Vous buvez une potion du coffre\u00a0: +{hp} PV.',
  },
  'loot_potion_kept_message': {
    AppLanguage.en: 'Leveling up healed you; the potion stays in your pack.',
    AppLanguage.fr:
        'La montée de niveau vous a soigné\u00a0; la potion reste dans votre sac.',
  },
  'face_attack_label': {AppLanguage.en: 'Attack', AppLanguage.fr: 'Attaque'},
  'face_guard_label': {AppLanguage.en: 'Guard', AppLanguage.fr: 'Garde'},
  'face_heal_label': {AppLanguage.en: 'Heal', AppLanguage.fr: 'Soin'},
  'face_mana_label': {AppLanguage.en: 'Mana', AppLanguage.fr: 'Mana'},
  // The Drawer's own word (callingLabelKeys).
  'face_mana_label_mage': {AppLanguage.en: 'Ink', AppLanguage.fr: 'Encre'},
  'channeled_face_note': {
    AppLanguage.en:
        'Set on a {face} face, a skill replaces the face\'s own action and works at 70% power. On an Attack face it never hits for less than the attack; on a Heal face it never heals less than the heal.',
    AppLanguage.fr:
        'Posée sur une face {face}, une compétence remplace l’action de la face et agit à 70\u00a0% de sa puissance. Sur une face Attaque, elle ne frappe jamais moins fort que l’attaque\u00a0; sur une face Soin, elle ne soigne jamais moins que le soin.',
  },
  'pick_face_skill_title': {
    AppLanguage.en: 'Choose this face\'s skill',
    AppLanguage.fr: 'Choisir la compétence de cette face',
  },
  'face_set_button': {
    AppLanguage.en: 'Set on this face',
    AppLanguage.fr: 'Mettre sur cette face',
  },
  'face_full_pill': {
    AppLanguage.en: 'full',
    AppLanguage.fr: 'complet',
  },
  'face_change_kind': {
    AppLanguage.en: 'changes kind',
    AppLanguage.fr: 'change de nature',
  },
  'face_change_same': {
    AppLanguage.en: 'same',
    AppLanguage.fr: 'identique',
  },
  'face_now_line': {
    AppLanguage.en: 'Face {n} · now: {face}',
    AppLanguage.fr: 'Face {n} · actuellement\u00a0: {face}',
  },
  'map_replay_all': {
    AppLanguage.en: 'Replay all',
    AppLanguage.fr: 'Tout rejouer',
  },
  'map_set_out': {
    AppLanguage.en: 'Set out',
    AppLanguage.fr: 'Partir',
  },
  'map_set_out_expedition': {
    AppLanguage.en: 'You set out on the expedition that finds it: {zone}.',
    AppLanguage.fr: 'Vous partez en expédition pour la trouver\u00a0: {zone}.',
  },
  'map_mark_goal': {
    AppLanguage.en: 'Mark as goal',
    AppLanguage.fr: 'En faire un objectif',
  },
  'map_clear_goal': {
    AppLanguage.en: 'Clear the goal',
    AppLanguage.fr: 'Retirer l’objectif',
  },
  'map_goal_is': {
    AppLanguage.en: 'This is your goal.',
    AppLanguage.fr: 'C’est votre objectif.',
  },
  'reset_face_button': {
    AppLanguage.en: 'Back to the face\'s own action',
    AppLanguage.fr: 'Revenir à l’action de la face',
  },
  'face_chance_suffix': {
    AppLanguage.en: 'of rolls',
    AppLanguage.fr: 'des jets'
  },
  'die_turn_hint': {
    AppLanguage.en: 'Drag the die to turn it; tap a side to bring it round.',
    AppLanguage.fr:
        'Faites tourner le dé du doigt\u00a0; touchez une face pour l’amener devant vous.',
  },
  'die_turn_hint_open': {
    AppLanguage.en:
        'Double-tap a face to give it a skill, or drop a skill on the die.',
    AppLanguage.fr:
        'Touchez deux fois une face pour lui donner une compétence, ou déposez-y une compétence.',
  },
  'channeled_face_badge': {
    AppLanguage.en: 'On a {face} face · 70%',
    AppLanguage.fr: 'Sur une face {face} · 70\u00a0%',
  },
  'edit_auto_win_tooltip': {
    AppLanguage.en: 'Win this fight (edit mode)',
    AppLanguage.fr: 'Gagner ce combat (mode édition)',
  },
  'edit_auto_win_log': {
    AppLanguage.en: 'Edit mode: the fight is won on the spot.',
    AppLanguage.fr: 'Mode édition\u00a0: le combat est gagné sur-le-champ.',
  },
  'hub_expeditions_section': {
    AppLanguage.en: 'Expeditions',
    AppLanguage.fr: 'Expéditions',
  },
  'hub_onward_section': {AppLanguage.en: 'Onward', AppLanguage.fr: 'Plus loin'},
  'day_abbrev': {AppLanguage.en: 'D', AppLanguage.fr: 'J'},
  'day_label': {AppLanguage.en: 'Day {n}', AppLanguage.fr: 'Jour {n}'},
  'watch_0': {AppLanguage.en: 'Dawn', AppLanguage.fr: 'Aube'},
  'watch_1': {AppLanguage.en: 'Daytime', AppLanguage.fr: 'Plein jour'},
  'watch_2': {AppLanguage.en: 'Dusk', AppLanguage.fr: 'Crépuscule'},
  'watch_3': {AppLanguage.en: 'Night', AppLanguage.fr: 'Nuit'},
  'skills_tab_tree': {
    AppLanguage.en: 'Tree',
    AppLanguage.fr: 'Arbre',
  },
  'skills_tab_mine': {
    AppLanguage.en: 'My skills',
    AppLanguage.fr: 'Mes compétences',
  },
  'skills_tab_spells': {
    AppLanguage.en: 'Spells',
    AppLanguage.fr: 'Sorts',
  },
  'skills_tab_spells_mage': {AppLanguage.en: 'Spells', AppLanguage.fr: 'Sorts'},
  'purse_points_one': {
    AppLanguage.en: '1 point',
    AppLanguage.fr: '1 point',
  },
  'purse_points_many': {
    AppLanguage.en: '{n} points',
    AppLanguage.fr: '{n} points',
  },
  'purse_points_note': {
    AppLanguage.en: 'to learn skills · 1 per level',
    AppLanguage.fr: 'pour apprendre · 1 par niveau',
  },
  'purse_essence': {
    AppLanguage.en: 'essence',
    AppLanguage.fr: 'essence',
  },
  'purse_essence_note': {
    AppLanguage.en: 'to raise a tier · earned with XP',
    AppLanguage.fr: 'pour monter d’un rang · gagnée avec l’XP',
  },
  'skills_rules_short': {
    AppLanguage.en:
        'The clans offer skills · deeper with standing · one Mastery',
    AppLanguage.fr:
        'Les clans offrent les compétences · plus profondes avec la réputation · une seule Maîtrise',
  },
  'skills_how_it_works': {
    AppLanguage.en: 'How it works',
    AppLanguage.fr: 'Comment ça marche',
  },
  'mastery_cost_label': {
    AppLanguage.en: 'Mastery · {n} essence',
    AppLanguage.fr: 'Maîtrise · {n}\u00a0d’essence',
  },
  'skill_step_of': {
    AppLanguage.en: '{branch} · step {i} of {n}',
    AppLanguage.fr: '{branch} · étape {i} sur {n}',
  },
  'skill_by_tier': {
    AppLanguage.en: 'By tier',
    AppLanguage.fr: 'Par rang',
  },
  'tier_base': {
    AppLanguage.en: 'Base',
    AppLanguage.fr: 'Base',
  },
  'skill_on_die_one': {
    AppLanguage.en: 'On 1 face of {die}',
    AppLanguage.fr: 'Sur 1 face de {die}',
  },
  'skill_on_die_many': {
    AppLanguage.en: 'On {n} faces of {die}',
    AppLanguage.fr: 'Sur {n} faces de {die}',
  },
  'skill_not_on_die': {
    AppLanguage.en: 'Not on your die yet',
    AppLanguage.fr: 'Pas encore sur votre dé',
  },
  'skill_dice_link': {
    AppLanguage.en: 'Dice',
    AppLanguage.fr: 'Dés',
  },
  'raise_tier_button': {
    AppLanguage.en: 'Raise to tier {n} · {cost} essence',
    AppLanguage.fr: 'Monter au rang {n} · {cost} essence',
  },
  'raise_tier_short': {
    AppLanguage.en: '{n} more essence needed; it comes with XP.',
    AppLanguage.fr: 'Encore {n} d’essence\u00a0; elle vient avec l’XP.',
  },
  'tier_max_label': {
    AppLanguage.en: 'Highest tier',
    AppLanguage.fr: 'Rang maximal',
  },
  'no_tiers_label': {
    AppLanguage.en: 'no tiers',
    AppLanguage.fr: 'sans rang',
  },
  'skill_no_tiers_note': {
    AppLanguage.en: 'Everyone has this one: it has no tiers.',
    AppLanguage.fr: 'Tout le monde l’a\u00a0: elle n’a pas de rang.',
  },
  'compare_with': {
    AppLanguage.en: 'Compare with…',
    AppLanguage.fr: 'Comparer avec…',
  },
  'compare_pick_title': {
    AppLanguage.en: 'Compare with',
    AppLanguage.fr: 'Comparer avec',
  },
  'craft_link': {
    AppLanguage.en: 'Craft…',
    AppLanguage.fr: 'Fusionner…',
  },
  'craft_card_body': {
    AppLanguage.en: 'Two skills you know make a new one.',
    AppLanguage.fr: 'Deux compétences connues en font une nouvelle.',
  },
  'merge_ready_title': {
    AppLanguage.en: 'A merge is ready',
    AppLanguage.fr: 'Une fusion est prête',
  },
  'merge_ready_body': {
    AppLanguage.en: '{a} and {b} become {c}. Both are spent.',
    AppLanguage.fr: '{a} et {b} deviennent {c}. Les deux sont perdues.',
  },
  'merge_ready_more': {
    AppLanguage.en: '+{n} more',
    AppLanguage.fr: '+{n} de plus',
  },
  'merge_ready_unbuilt': {
    AppLanguage.en:
        'The Skillwright is not built yet: {gold} gold, and materials, at the camp.',
    AppLanguage.fr:
        'L’Atelier des techniques n’est pas encore bâti\u00a0: {gold} or, et des matériaux, au camp.',
  },
  'merge_ready_go_camp': {
    AppLanguage.en: 'Go to the camp',
    AppLanguage.fr: 'Aller au camp',
  },
  'badge_merge_ready': {
    AppLanguage.en: 'a skill merge is ready',
    AppLanguage.fr: 'une fusion de compétences est prête',
  },
  'skills_group_other': {
    AppLanguage.en: 'Other',
    AppLanguage.fr: 'Autres',
  },
  'skills_reputation_section': {
    AppLanguage.en: 'Earned by reputation',
    AppLanguage.fr: 'Selon votre réputation',
  },
  'mine_empty': {
    AppLanguage.en: 'Nothing here yet: learn skills in the Tree.',
    AppLanguage.fr: 'Rien ici pour l’instant\u00a0: apprenez dans l’Arbre.',
  },
  'spells_known': {
    AppLanguage.en: 'Known',
    AppLanguage.fr: 'Connus',
  },
  'spells_to_find': {
    AppLanguage.en: 'To find',
    AppLanguage.fr: 'À trouver',
  },
  'summary_damage': {
    AppLanguage.en: '+{n} damage',
    AppLanguage.fr: '+{n} dégâts',
  },
  'summary_heal': {
    AppLanguage.en: 'heals {n}',
    AppLanguage.fr: 'soigne {n}',
  },
  'summary_mana': {
    AppLanguage.en: '+{n} mana',
    AppLanguage.fr: '+{n} mana',
  },
  'summary_mana_mage': {
    AppLanguage.en: '+{n} ink',
    AppLanguage.fr: '+{n} d’encre',
  },
  'fights_at_tier': {
    AppLanguage.en: 'Fights at tier {n} (Mastery)',
    AppLanguage.fr: 'Combat au rang {n} (Maîtrise)',
  },
  'ship_shield_line': {
    AppLanguage.en: 'Shield: blocks {n} hit(s) a fight, then recharges',
    AppLanguage.fr:
        'Bouclier\u00a0: pare {n} coup(s) par combat, puis se recharge',
  },
  'shield_short_label': {
    AppLanguage.en: 'Shield',
    AppLanguage.fr: 'Bouclier',
  },
  'camp_tab_road': {
    AppLanguage.en: 'Road',
    AppLanguage.fr: 'Route',
  },
  'camp_tab_town': {
    AppLanguage.en: 'Town',
    AppLanguage.fr: 'Ville',
  },
  'camp_tab_party': {
    AppLanguage.en: 'Party',
    AppLanguage.fr: 'Groupe',
  },
  'camp_tab_sea': {
    AppLanguage.en: 'Sea',
    AppLanguage.fr: 'Mer',
  },
  'camp_scene_put_away': {
    AppLanguage.en: 'Put it away',
    AppLanguage.fr: 'Ranger',
  },
  'level_signpost': {
    AppLanguage.en: 'Chapter {n} asks for level {level}. You are level {you}.',
    AppLanguage.fr:
        'Le chapitre {n} demande le niveau {level}. Vous êtes niveau {you}.',
  },
  'level_signpost_row': {
    AppLanguage.en: 'Chapter {n}: level {level} advised (you: {you})',
    AppLanguage.fr:
        'Chapitre {n}\u00a0: niveau {level} conseillé (vous\u00a0: {you})',
  },
  'level_signpost_short': {
    AppLanguage.en: 'Ch. {n} · lvl {level}',
    AppLanguage.fr: 'Ch. {n} · niv. {level}',
  },
  'level_signpost_lv': {
    AppLanguage.en: 'Lvl {level}',
    AppLanguage.fr: 'Niv. {level}',
  },
  'next_main_quest_label': {
    AppLanguage.en: 'Next · main quest',
    AppLanguage.fr: 'Ensuite · quête principale',
  },
  'main_quest_open_label': {
    AppLanguage.en: 'Main quest · open',
    AppLanguage.fr: 'Quête principale · ouverte',
  },
  'next_visit_place': {
    AppLanguage.en: 'Visit {place}',
    AppLanguage.fr: 'Visiter {place}',
  },
  'next_visit_place_sub': {
    AppLanguage.en: 'on the Road, under Places',
    AppLanguage.fr: 'sur la Route, parmi les Lieux',
  },
  'next_explore_sub': {
    AppLanguage.en: 'places, expeditions and bounties count',
    AppLanguage.fr: 'lieux, expéditions et primes comptent',
  },
  'steps_left_one': {
    AppLanguage.en: '1 step left',
    AppLanguage.fr: 'Encore 1 étape',
  },
  'steps_left_many': {
    AppLanguage.en: '{n} steps left',
    AppLanguage.fr: 'Encore {n} étapes',
  },
  'harbour_not_built_title': {
    AppLanguage.en: 'The Harbour: not built yet',
    AppLanguage.fr: 'Le Port\u00a0: pas encore bâti',
  },
  'harbour_not_built_body': {
    AppLanguage.en:
        'The Eel lies hauled up on the shingle. Build the harbour in Town ({cost}) and she sails again, with guns, plates and a sail to fit.',
    AppLanguage.fr:
        'Le Rusty Eel est hissé sur les galets. Bâtissez le port en Ville ({cost}) et il reprend la mer, avec canons, plaques et voile à monter.',
  },
  'crossing_ruler': {
    AppLanguage.en: 'Held by {clan}',
    AppLanguage.fr: 'Tenue par {clan}',
  },
  'crossing_day': {
    AppLanguage.en: 'Day {n} of {m}',
    AppLanguage.fr: 'Jour {n} sur {m}',
  },
  'crossing_turn_back': {
    AppLanguage.en: 'Turn back',
    AppLanguage.fr: 'Rebrousser chemin',
  },
  'crossing_arrived': {
    AppLanguage.en: 'You reach the far side, {n} days on.',
    AppLanguage.fr: 'Vous atteignez l’autre bout, {n} jours plus tard.',
  },
  'crossing_failed': {
    AppLanguage.en:
        'The road beats you. You are carried back to where you set out, wounded, {n} days lost.',
    AppLanguage.fr:
        'La route a raison de vous. On vous ramène là d’où vous êtes parti, blessé, {n} jours perdus.',
  },
  'crossing_turned_back': {
    AppLanguage.en: 'You turn back to where you set out, {n} days lost.',
    AppLanguage.fr:
        'Vous rebroussez chemin jusqu’à votre point de départ, {n} jours perdus.',
  },
  'crossing_fight_tag': {
    AppLanguage.en: '(fight)',
    AppLanguage.fr: '(combat)',
  },
  'crossing_fight_won': {
    AppLanguage.en: 'You hold the ground.',
    AppLanguage.fr: 'Vous tenez le terrain.',
  },
  'crossing_fight_fled': {
    AppLanguage.en: 'You break away while you still can.',
    AppLanguage.fr: 'Vous vous dégagez tant qu’il est encore temps.',
  },
  'crossing_fight_lost': {
    AppLanguage.en: 'You go down, and are left where you lie.',
    AppLanguage.fr: 'Vous tombez, et l’on vous laisse sur place.',
  },
  // The fate coin on a failed crossing check (fate_coin.dart).
  'fate_coin_offer': {
    AppLanguage.en: 'The check fails. Flip your fate coin to roll it again?',
    AppLanguage.fr:
        'L’épreuve échoue. Lancer votre pièce du destin pour la rejouer\u00a0?',
  },
  'forge_hut_offer': {
    AppLanguage.en:
        'The piece comes out flawed. The Bone-Caster’s Hut can roll it again ({n} left). Spend a charge?',
    AppLanguage.fr:
        'La pièce sort défectueuse. La Hutte du jeteur d’os peut la relancer ({n} restant). Dépenser une charge\u00a0?',
  },
  'forge_hut_rolled': {
    AppLanguage.en: 'The Bone-Caster’s Hut rolled it again.',
    AppLanguage.fr: 'La Hutte du jeteur d’os l’a relancée.',
  },
  'forge_coin_offer': {
    AppLanguage.en:
        'The piece comes out flawed. Flip your fate coin to forge it again?',
    AppLanguage.fr:
        'La pièce sort défectueuse. Lancer votre pièce du destin pour la forger de nouveau\u00a0?',
  },
  'fate_coin_flip_button': {
    AppLanguage.en: 'Flip the fate coin',
    AppLanguage.fr: 'Lancer la pièce du destin',
  },
  'fate_coin_keep_button': {
    AppLanguage.en: 'Let it stand',
    AppLanguage.fr: 'En rester là',
  },
  'fate_coin_landed': {
    AppLanguage.en: 'The coin lands {face}, and is spent.',
    AppLanguage.fr: 'La pièce tombe sur {face}, et elle est dépensée.',
  },
  'fate_coin_heads': {
    AppLanguage.en: 'heads',
    AppLanguage.fr: 'face',
  },
  'fate_coin_tails': {
    AppLanguage.en: 'tails',
    AppLanguage.fr: 'pile',
  },
  // The full map's places only heard of (heard_of.dart).
  'heard_reason_storyOnly': {
    AppLanguage.en: 'The story will take you there.',
    AppLanguage.fr: 'L’histoire vous y mènera.',
  },
  'heard_reason_noCamp': {
    AppLanguage.en: 'Not while the story leads the way.',
    AppLanguage.fr: 'Pas tant que l’histoire ouvre la route.',
  },
  'heard_reason_laterChapter': {
    AppLanguage.en: 'Not yet: chapter {n}.',
    AppLanguage.fr: 'Pas encore : chapitre {n}.',
  },
  'heard_reason_needsHarbour': {
    AppLanguage.en: 'The Eel must sail: build the harbour first.',
    AppLanguage.fr:
        'Le Rusty Eel doit prendre la mer : bâtissez d’abord le port.',
  },
  'heard_reason_needsExpedition': {
    AppLanguage.en: 'First: {zone}.',
    AppLanguage.fr: 'D’abord : {zone}.',
  },
  'heard_setout_warning': {
    AppLanguage.en:
        'You have only heard of this place. The road may hold anything.',
    AppLanguage.fr:
        'Vous n’avez fait qu’en entendre parler. La route peut réserver n’importe quoi.',
  },
  // The building screen's sections (camp_works.dart, building-screen.md).
  'works_category_sea': {AppLanguage.en: 'The Sea', AppLanguage.fr: 'La Mer'},
  'works_category_sea_blurb': {
    AppLanguage.en:
        'What the Rusty Eel needs to put out: a quay, a yard, a berth.',
    AppLanguage.fr:
        'Ce qu’il faut au Rusty Eel pour reprendre la mer : un quai, un chantier, un poste d’amarrage.',
  },
  'works_category_company': {
    AppLanguage.en: 'The Company',
    AppLanguage.fr: 'La Compagnie',
  },
  'works_category_company_blurb': {
    AppLanguage.en:
        'Roofs for the people who follow you, and a home for some of them.',
    AppLanguage.fr:
        'Des toits pour ceux qui vous suivent, et un foyer pour certains d’entre eux.',
  },
  'works_category_workshops': {
    AppLanguage.en: 'The Workshops',
    AppLanguage.fr: 'Les Ateliers',
  },
  'works_category_workshops_blurb': {
    AppLanguage.en:
        'Four houses that sell the camp what the road does not give.',
    AppLanguage.fr:
        'Quatre maisons qui vendent au camp ce que la route ne donne pas.',
  },
  'works_category_greatWorks': {
    AppLanguage.en: 'The Great Works',
    AppLanguage.fr: 'Les Grands Ouvrages',
  },
  'works_category_greatWorks_blurb': {
    AppLanguage.en:
        'What is built to outlast you: the hearth, the banner, the shrine.',
    AppLanguage.fr:
        'Ce qu’on bâtit pour vous survivre : le foyer, la bannière, le sanctuaire.',
  },
  // The building screen's cards and sheet (camp_works_list.dart).
  'works_tag_missing': {AppLanguage.en: 'Missing', AppLanguage.fr: 'Manque'},
  'works_need_chapter': {
    AppLanguage.en: 'Chapter {n}',
    AppLanguage.fr: 'Chapitre {n}',
  },
  'works_need_ally': {
    AppLanguage.en: 'When {name} joins',
    AppLanguage.fr: 'Quand {name} nous rejoint',
  },
  'works_need_flag': {
    AppLanguage.en: 'Clear {zones}',
    AppLanguage.fr: 'Terminer {zones}',
  },
  'works_need_flag_other': {
    AppLanguage.en: 'Something is still to be done',
    AppLanguage.fr: 'Il reste quelque chose à faire',
  },
  'works_need_gold': {
    AppLanguage.en: 'Gold {have}/{need}',
    AppLanguage.fr: 'Or {have}/{need}',
  },
  'works_need_item': {
    AppLanguage.en: '{item} {have}/{need}',
    AppLanguage.fr: '{item} {have}/{need}',
  },
  'works_sheet_needs': {AppLanguage.en: 'Needs', AppLanguage.fr: 'Il faut'},
  'works_sheet_expeditions': {
    AppLanguage.en: 'Expeditions',
    AppLanguage.fr: 'Expéditions',
  },
  'works_sheet_shops': {AppLanguage.en: 'Shops', AppLanguage.fr: 'Boutiques'},
  'works_sheet_no_shop': {
    AppLanguage.en: 'No shop sells it.',
    AppLanguage.fr: 'Aucune boutique ne le vend.',
  },
  'works_sheet_gold_more': {
    AppLanguage.en: '{n} G more.',
    AppLanguage.fr: 'Encore {n} G.',
  },
  'harbour_needed_to_sail': {
    AppLanguage.en:
        'The Eel is hauled up at the camp. Build the harbour in Town before she can sail.',
    AppLanguage.fr:
        'Le Rusty Eel est hissé au camp. Bâtissez le port en Ville avant qu’il puisse prendre la mer.',
  },
  'harbour_built_body': {
    AppLanguage.en: 'Refit the Eel: parts for her slots.',
    AppLanguage.fr:
        'Radouber le Rusty Eel\u00a0: des pièces pour ses emplacements.',
  },
  'tut_camp_0': {
    AppLanguage.en:
        'Next: what the chapter’s main quest still needs. Tap a place to find it on the Road.',
    AppLanguage.fr:
        'Ensuite\u00a0: ce qu’il manque à la quête principale du chapitre. Touchez un lieu pour le trouver sur la Route.',
  },
  'tut_camp_harbour': {
    AppLanguage.en:
        'First, the Harbour. The wreck’s timber and the burned wall’s stone are set aside: that is what it costs. Until the quay stands, the Eel cannot put to sea.',
    AppLanguage.fr:
        'D’abord, le port. Le bois de l’épave et la pierre du mur brûlé sont mis de côté\u00a0: voilà ce qu’il coûte. Tant que le quai n’est pas debout, le Rusty Eel ne peut pas reprendre la mer.',
  },
  'tut_camp_6': {
    AppLanguage.en:
        'Road: the places you know, expeditions from the shore, and the bounty board.',
    AppLanguage.fr:
        'Route\u00a0: les lieux connus, les expéditions depuis la côte et le tableau des primes.',
  },
  'slots_filled': {
    AppLanguage.en: '{used} of {cap} filled',
    AppLanguage.fr: '{used} sur {cap} occupés',
  },
  'stake_safe_gold': {
    AppLanguage.en: 'Safe · +{n} gold',
    AppLanguage.fr: 'Sans risque · +{n} or',
  },
  'stake_board': {
    AppLanguage.en: 'win +{gold} gold · fail −{hull} hull',
    AppLanguage.fr: 'réussite +{gold} or · échec −{hull} coque',
  },
  'stake_nothing': {
    AppLanguage.en: 'Nothing gained, nothing lost',
    AppLanguage.fr: 'Rien de gagné, rien de perdu',
  },
  'stake_lose_hull': {
    AppLanguage.en: 'Certain · −{n} hull',
    AppLanguage.fr: 'Certain · −{n} coque',
  },
  'stake_push': {
    AppLanguage.en: 'win: nothing lost · fail −{n} hull',
    AppLanguage.fr: 'réussite\u00a0: rien de perdu · échec −{n} coque',
  },
  'stake_shelter': {
    AppLanguage.en: 'Safe · one more day at sea',
    AppLanguage.fr: 'Sans risque · un jour de mer de plus',
  },
  'stake_repair': {
    AppLanguage.en: 'Safe · +{n} hull',
    AppLanguage.fr: 'Sans risque · +{n} coque',
  },
  'stake_rest': {
    AppLanguage.en: 'Safe · +{n} health',
    AppLanguage.fr: 'Sans risque · +{n} santé',
  },
  'stake_pay': {
    AppLanguage.en: '−{n} gold · they sheer off',
    AppLanguage.fr: '−{n} or · ils s’éloignent',
  },
  'stake_outrun': {
    AppLanguage.en: 'win: away clean · fail −{n} hull, then a fight',
    AppLanguage.fr:
        'réussite\u00a0: on s’échappe · échec −{n} coque, puis combat',
  },
  'stake_hold_still': {
    AppLanguage.en: 'win: it passes, a sign of it · fail: a fight',
    AppLanguage.fr:
        'réussite\u00a0: elle passe, un signe d’elle · échec\u00a0: combat',
  },
  'stake_fight': {
    AppLanguage.en: 'A sea fight: guns, crew and rooms',
    AppLanguage.fr: 'Un combat naval\u00a0: canons, équipage et salles',
  },
  'route_today': {
    AppLanguage.en: 'today',
    AppLanguage.fr: 'aujourd’hui',
  },
  'route_day_quiet': {
    AppLanguage.en: 'quiet',
    AppLanguage.fr: 'calme',
  },
  'ships_log_title': {
    AppLanguage.en: 'SHIP\'S LOG',
    AppLanguage.fr: 'JOURNAL DE BORD',
  },
  'route_from_to': {
    AppLanguage.en: 'From {from} to {to}',
    AppLanguage.fr: 'De {from} à {to}',
  },
  'hub_tab_all': {AppLanguage.en: 'All', AppLanguage.fr: 'Tout'},
  'hub_enter_button': {
    AppLanguage.en: 'Enter {place}',
    AppLanguage.fr: 'Entrer\u00a0: {place}',
  },
  'hub_back_button': {
    AppLanguage.en: 'Back to {place}',
    AppLanguage.fr: 'Retour\u00a0: {place}',
  },
  'hub_enter_hint': {
    AppLanguage.en: 'Read once: Reread it any time from the place\'s card.',
    AppLanguage.fr:
        'Lu une fois\u00a0: «\u00a0Relire\u00a0» sur la carte du lieu.',
  },
  'hub_story_unfold': {
    AppLanguage.en: 'Read the scene again',
    AppLanguage.fr: 'Relire le récit',
  },
  'hub_story_fold': {
    AppLanguage.en: 'Fold the scene',
    AppLanguage.fr: 'Replier le récit',
  },
  'leave_settlement_title': {
    AppLanguage.en: 'Move on',
    AppLanguage.fr: 'Quitter les lieux',
  },
  'arrival_town_title': {
    AppLanguage.en: '{place}',
    AppLanguage.fr: '{place}',
  },
  'arrival_town_body': {
    AppLanguage.en:
        'You arrive in a town. Read what is happening here, then enter: its shops, expeditions, people and challenges are sorted into tabs, and you can come and go between them as you like. When you want to go on with the story, open "Move on" at the bottom.',
    AppLanguage.fr:
        'Vous arrivez en ville. Lisez ce qui s’y passe, puis entrez\u00a0: ses boutiques, expéditions, habitants et défis sont rangés par onglets\u00a0; allez de l’un à l’autre à votre guise. Quand vous voudrez reprendre la route, ouvrez «\u00a0Quitter les lieux\u00a0» en bas.',
  },
  'arrival_town_button': {
    AppLanguage.en: 'Enter the town',
    AppLanguage.fr: 'Entrer en ville',
  },
  'arrival_town_away_body': {
    AppLanguage.en:
        'You arrive at {place}. Its shops, people and challenges are sorted into tabs once you enter, and everything you do here counts toward the chapter. "Back to the camp" takes you home; "Travel on" takes you to the other places you know.',
    AppLanguage.fr:
        'Vous arrivez à {place}. Ses boutiques, habitants et défis sont rangés par onglets une fois entré, et tout ce que vous y faites compte pour le chapitre. «\u00a0Retour au camp\u00a0» vous ramène à la base\u00a0; «\u00a0Aller ailleurs\u00a0» vous mène vers les autres lieux connus.',
  },
  'arrival_away_button': {AppLanguage.en: 'Go in', AppLanguage.fr: 'Entrer'},
  'story_end_message': {
    AppLanguage.en:
        'Your story ends here. Begin again as someone new, or carry this run into New Game+.',
    AppLanguage.fr:
        'Votre histoire s’achève ici. Recommencez sous un autre visage, ou emportez cette partie dans une Nouvelle Partie+.',
  },
  'fight_not_over_notice': {
    AppLanguage.en: 'The fight is not over. Win it or fall.',
    AppLanguage.fr: 'Le combat n’est pas fini. Gagnez-le ou tombez.',
  },
  'worn_by_prefix': {AppLanguage.en: 'Worn by', AppLanguage.fr: 'Porté par'},
  'read_button': {AppLanguage.en: 'Read', AppLanguage.fr: 'Lire'},
  'tome_read_prefix': {
    AppLanguage.en: 'You read',
    AppLanguage.fr: 'Vous lisez'
  },
  'slot_empty_label': {
    AppLanguage.en: 'Nothing worn',
    AppLanguage.fr: 'Rien de porté'
  },
  'slot_empty_compare_note': {
    AppLanguage.en: 'Nothing worn in this slot yet',
    AppLanguage.fr: "Rien n’est porté à cet emplacement",
  },
  'shop_details_hint': {
    AppLanguage.en: 'Tap or hold an item for its full stats.',
    AppLanguage.fr: 'Touchez ou maintenez un objet pour voir tous ses effets.',
  },
  'element_label': {AppLanguage.en: 'Element', AppLanguage.fr: 'Élément'},
  'damage_mod_label': {
    AppLanguage.en: 'Damage Mod',
    AppLanguage.fr: 'Modif. de dégâts'
  },
  'damage_multiplier_label': {
    AppLanguage.en: 'Damage Multiplier',
    AppLanguage.fr: 'Multiplicateur de dégâts',
  },
  // What a skill's blow does to the foes beside its target (splashShare).
  'splash_label': {
    AppLanguage.en: 'To other foes',
    AppLanguage.fr: 'Aux autres ennemis',
  },
  'splash_label_one': {
    AppLanguage.en: 'To one other foe',
    AppLanguage.fr: 'À un autre ennemi',
  },
  'active_skill_label': {
    AppLanguage.en: 'Active Skill',
    AppLanguage.fr: 'Compétence active'
  },
  'yes_label': {AppLanguage.en: 'Yes', AppLanguage.fr: 'Oui'},
  'no_label': {AppLanguage.en: 'No', AppLanguage.fr: 'Non'},
  'equipped_prefix': {AppLanguage.en: 'Equipped', AppLanguage.fr: 'Équipé'},
  'atk_abbrev': {AppLanguage.en: 'ATK', AppLanguage.fr: 'ATQ'},
  // The short word of a die face's kind on the Tower's die lists (the
  // attack's is atk_abbrev).
  'face_kind_def_abbr': {AppLanguage.en: 'DEF', AppLanguage.fr: 'DÉF'},
  'face_kind_skill_abbr': {AppLanguage.en: 'SKL', AppLanguage.fr: 'COMP'},
  'face_kind_heal_abbr': {AppLanguage.en: 'HEAL', AppLanguage.fr: 'SOIN'},
  'face_kind_mana_abbr': {AppLanguage.en: 'MANA', AppLanguage.fr: 'MANA'},
  'face_kind_mana_abbr_mage': {AppLanguage.en: 'INK', AppLanguage.fr: 'ENCRE'},
  'arm_abbrev': {AppLanguage.en: 'ARM', AppLanguage.fr: 'ARM'},
  'str_abbrev': {AppLanguage.en: 'STR', AppLanguage.fr: 'FOR'},
  'dex_abbrev': {AppLanguage.en: 'DEX', AppLanguage.fr: 'DEX'},
  'con_abbrev': {AppLanguage.en: 'CON', AppLanguage.fr: 'CON'},
  'int_abbrev': {AppLanguage.en: 'INT', AppLanguage.fr: 'INT'},
  'wis_abbrev': {AppLanguage.en: 'WIS', AppLanguage.fr: 'SAG'},
  'per_abbrev': {AppLanguage.en: 'PER', AppLanguage.fr: 'PER'},
  'stat_requirement_label': {
    AppLanguage.en: 'Requires',
    AppLanguage.fr: 'Requiert',
  },
  'scales_with_label': {
    AppLanguage.en: 'Scales with',
    AppLanguage.fr: 'Évolue avec',
  },
  'level_field_label': {AppLanguage.en: 'Level', AppLanguage.fr: 'Niveau'},
  'experience_label': {
    AppLanguage.en: 'Experience',
    AppLanguage.fr: 'Expérience'
  },
  'health_label': {AppLanguage.en: 'Health', AppLanguage.fr: 'Santé'},
  'base_damage_label': {
    AppLanguage.en: 'Base Damage',
    AppLanguage.fr: 'Dégâts de base'
  },
  'base_armor_label': {
    AppLanguage.en: 'Base Armour',
    AppLanguage.fr: 'Armure de base'
  },
  'gold_field_label': {AppLanguage.en: 'Gold', AppLanguage.fr: 'Or'},
  'alignment_label': {
    AppLanguage.en: 'Alignment',
    AppLanguage.fr: 'Alignement'
  },
  'stat_points_label': {
    AppLanguage.en: 'Stat Points',
    AppLanguage.fr: 'Points de statistique'
  },
  // The singular, for one point (in French also for none).
  'stat_point_label_one': {
    AppLanguage.en: 'Stat Point',
    AppLanguage.fr: 'Point de statistique'
  },
  'debug_stats_section_title': {
    AppLanguage.en: 'Debug: Edit Stats',
    AppLanguage.fr: 'Débogage\u00a0: modifier les statistiques',
  },
  'debug_stats_section_desc': {
    AppLanguage.en:
        'Edit mode only — directly overwrites stats for testing, bypassing normal game rules.',
    AppLanguage.fr:
        'Mode Édition uniquement — modifie directement les statistiques pour les tests, en '
            'contournant les règles normales du jeu.',
  },
  'current_hp_label': {
    AppLanguage.en: 'Current HP',
    AppLanguage.fr: 'PV actuels'
  },
  'max_hp_label': {AppLanguage.en: 'Max HP', AppLanguage.fr: 'PV max'},
  'alignment_score_label': {
    AppLanguage.en: 'Alignment',
    AppLanguage.fr: 'Alignement'
  },
  'potion_count_label': {AppLanguage.en: 'Potions', AppLanguage.fr: 'Potions'},
  'antidote_count_label': {
    AppLanguage.en: 'Antidotes',
    AppLanguage.fr: 'Antidotes',
  },
  'current_xp_label': {
    AppLanguage.en: 'Current XP',
    AppLanguage.fr: 'XP actuelle'
  },
  'apply_button': {AppLanguage.en: 'Apply', AppLanguage.fr: 'Appliquer'},
  'stats_updated_message': {
    AppLanguage.en: 'Stats updated.',
    AppLanguage.fr: 'Statistiques mises à jour.',
  },
  'potions_label': {AppLanguage.en: 'Potions', AppLanguage.fr: 'Potions'},
  'antidotes_label': {AppLanguage.en: 'Antidotes', AppLanguage.fr: 'Antidotes'},
  'inventory_items_label': {
    AppLanguage.en: 'Inventory Items',
    AppLanguage.fr: "Objets d’inventaire",
  },
  'equipped_items_label': {
    AppLanguage.en: 'Equipped Items',
    AppLanguage.fr: 'Objets équipés'
  },
  'unlocked_skills_label': {
    AppLanguage.en: 'Unlocked Skills',
    AppLanguage.fr: 'Compétences débloquées',
  },
  'choose_who_desc': {
    AppLanguage.en:
        'Choose who you are. This sets your starting stats and starts a new game.',
    AppLanguage.fr:
        'Choisissez qui vous êtes. Ceci définit vos statistiques de départ et démarre une nouvelle partie.',
  },
  // The race and profession choice (v1.599, UX): two steps of cards, the
  // clans behind each, what it unlocks, Compare, and the summary.
  'rp_step_people': {
    AppLanguage.en: '1 · People',
    AppLanguage.fr: '1 · Peuple'
  },
  'rp_step_calling': {
    AppLanguage.en: '2 · Calling',
    AppLanguage.fr: '2 · Vocation'
  },
  'rp_choose': {AppLanguage.en: 'Choose', AppLanguage.fr: 'Choisir'},
  'rp_hint_people': {
    AppLanguage.en:
        'Who are your people? The clans behind them will court you.',
    AppLanguage.fr:
        'Qui sont les vôtres\u00a0? Les clans qui les soutiennent vous courtiseront.',
  },
  // The Tower's hero choice, step 2 (UX, 5 December 2026; drafts, Narrative
  // rewords per people if it needs to).
  'tower_callings_row': {
    AppLanguage.en: '{people} callings',
    AppLanguage.fr: 'Vocations\u00a0: {people}',
  },
  'tower_hero_clans': {
    AppLanguage.en: 'Your clans',
    AppLanguage.fr: 'Vos clans',
  },
  'tower_hint_people': {
    AppLanguage.en: 'Who climbs the Tower?',
    AppLanguage.fr: 'Qui gravit la Tour\u00a0?',
  },
  'rp_hint_calling': {
    AppLanguage.en:
        'How will you fight? Your calling opens three branches of skills.',
    AppLanguage.fr:
        'Comment combattrez-vous\u00a0? Votre vocation ouvre trois branches de compétences.',
  },
  'rp_compare': {AppLanguage.en: 'Compare', AppLanguage.fr: 'Comparer'},
  'rp_clans_count': {AppLanguage.en: '{n} clans', AppLanguage.fr: '{n} clans'},
  'rp_clans_court': {
    AppLanguage.en: 'These clans will court you',
    AppLanguage.fr: 'Ces clans vous courtiseront',
  },
  'rp_unlocks': {AppLanguage.en: 'It unlocks', AppLanguage.fr: 'Cela ouvre'},
  'rp_sponsors_heritage': {
    AppLanguage.en: 'Sponsors your heritage: {names}',
    AppLanguage.fr: 'Parraine votre héritage\u00a0: {names}',
  },
  'rp_offers_branch': {
    AppLanguage.en: 'Offers the {branch} branch',
    AppLanguage.fr: 'Offre la branche {branch}',
  },
  'rp_heritage_branch': {
    AppLanguage.en: 'Heritage branch: {names}',
    AppLanguage.fr: 'Branche d’héritage\u00a0: {names}',
  },
  'rp_power_medium': {
    AppLanguage.en: 'Power medium: {name}',
    AppLanguage.fr: 'Support de pouvoir\u00a0: {name}',
  },
  'rp_three_branches': {
    AppLanguage.en: 'Branches: {names}',
    AppLanguage.fr: 'Branches\u00a0: {names}',
  },
  'rp_scales_with': {
    AppLanguage.en: 'Its gear scales with {stat}',
    AppLanguage.fr: 'Son équipement dépend de {stat}',
  },
  'rp_casts': {
    AppLanguage.en: 'Starts with a die and spells',
    AppLanguage.fr: 'Commence avec un dé et des sorts',
  },
  'rp_casts_mage': {
    AppLanguage.en: 'Starts with a die and spells',
    AppLanguage.fr: 'Commence avec un dé et des sorts',
  },
  'rp_starting_skill': {
    AppLanguage.en: 'Starting skill: {skill}',
    AppLanguage.fr: 'Compétence de départ\u00a0: {skill}',
  },
  'rp_clan_offers': {
    AppLanguage.en: 'What it offers you',
    AppLanguage.fr: 'Ce qu’il vous offre',
  },
  'rp_missing_both': {
    AppLanguage.en: 'Still to choose: a people and a calling',
    AppLanguage.fr: 'Reste à choisir\u00a0: un peuple et une vocation',
  },
  'rp_missing_people': {
    AppLanguage.en: 'Still to choose: a people',
    AppLanguage.fr: 'Reste à choisir\u00a0: un peuple',
  },
  'rp_missing_calling': {
    AppLanguage.en: 'Still to choose: a calling',
    AppLanguage.fr: 'Reste à choisir\u00a0: une vocation',
  },
  'rp_next_calling': {
    AppLanguage.en: 'Next: your calling',
    AppLanguage.fr: 'Suite\u00a0: votre vocation',
  },
  'rp_next_people': {
    AppLanguage.en: 'Next: your people',
    AppLanguage.fr: 'Suite\u00a0: votre peuple',
  },
  'rp_you_will_play': {
    AppLanguage.en: 'You will play as',
    AppLanguage.fr: 'Vous jouerez',
  },
  'rp_first_clans': {
    AppLanguage.en: 'The clans that will come first',
    AppLanguage.fr: 'Les clans qui viendront d’abord',
  },
  'rp_back_both': {
    AppLanguage.en: '{n} back both',
    AppLanguage.fr: '{n} soutiennent les deux'
  },
  'rp_pick_the': {
    AppLanguage.en: 'Pick the {name}',
    AppLanguage.fr: 'Choisir\u00a0: {name}'
  },
  'rp_compare_with': {
    AppLanguage.en: 'Compare with',
    AppLanguage.fr: 'Comparer avec'
  },
  'rp_branches_title': {AppLanguage.en: 'Branches', AppLanguage.fr: 'Branches'},
  'rp_clans_title': {AppLanguage.en: 'Clans', AppLanguage.fr: 'Clans'},
  'lore_more': {AppLanguage.en: 'more', AppLanguage.fr: 'plus'},
  'lore_less': {AppLanguage.en: 'less', AppLanguage.fr: 'moins'},
  'randomize_character_button': {
    AppLanguage.en: 'Randomize',
    AppLanguage.fr: 'Aléatoire',
  },
  'race_label': {AppLanguage.en: 'Race', AppLanguage.fr: 'Race'},
  'your_character_label': {
    AppLanguage.en: 'Your character',
    AppLanguage.fr: 'Votre personnage',
  },
  'starting_body_label': {
    AppLanguage.en: 'At the start',
    AppLanguage.fr: 'Au départ',
  },
  'abilities_label': {
    AppLanguage.en: 'Abilities',
    AppLanguage.fr: 'Aptitudes',
  },
  'profession_label': {
    AppLanguage.en: 'Profession',
    AppLanguage.fr: 'Profession'
  },
  'start_new_game_button': {
    AppLanguage.en: 'Start New Game With This Character',
    AppLanguage.fr: 'Commencer une nouvelle partie avec ce personnage',
  },
  'start_new_game_dialog_title': {
    AppLanguage.en: 'Start new game?',
    AppLanguage.fr: 'Commencer une nouvelle partie\u00a0?',
  },
  'start_new_game_dialog_prefix': {
    AppLanguage.en: 'This begins your journey as a',
    AppLanguage.fr: 'Ceci commence votre voyage en tant que',
  },
  'start_button': {AppLanguage.en: 'Start', AppLanguage.fr: 'Commencer'},
  'new_character_prefix': {
    AppLanguage.en: 'New character',
    AppLanguage.fr: 'Nouveau personnage'
  },
  'skill_pt_bonus_label': {
    AppLanguage.en: 'Skill Pt',
    AppLanguage.fr: 'Pt Comp.'
  },
  'race_profession_footer_note': {
    AppLanguage.en:
        'Race and profession can only be changed by restarting the story '
            'from the very beginning.',
    AppLanguage.fr:
        "La race et la profession ne peuvent être modifiées qu’en recommençant "
            "l’histoire depuis le tout début.",
  },
  'luck_abbrev': {AppLanguage.en: 'LUCK', AppLanguage.fr: 'CHC'},
  'cha_abbrev': {AppLanguage.en: 'CHA', AppLanguage.fr: 'CHR'},
  'radar_before_label': {AppLanguage.en: 'Before', AppLanguage.fr: 'Avant'},
  'radar_memories_label': {
    AppLanguage.en: 'Your memories',
    AppLanguage.fr: 'Vos souvenirs',
  },
  'element_short_electricity': {
    AppLanguage.en: 'Elec',
    AppLanguage.fr: 'Élec',
  },
  'elements_title': {AppLanguage.en: 'Elements', AppLanguage.fr: 'Éléments'},
  'elements_hint': {
    AppLanguage.en: 'Damage and resistance from what you wear and carry',
    AppLanguage.fr: 'Dégâts et résistance de ce que vous portez',
  },
  'elements_empty': {
    AppLanguage.en: 'Equip gear to see your elements.',
    AppLanguage.fr: 'Équipez-vous pour voir vos éléments.',
  },
  'elements_damage': {AppLanguage.en: 'Damage', AppLanguage.fr: 'Dégâts'},
  'elements_resist': {
    AppLanguage.en: 'Resistance',
    AppLanguage.fr: 'Résistance',
  },
  'elements_view_radar': {AppLanguage.en: 'Radar', AppLanguage.fr: 'Radar'},
  'elements_view_split': {AppLanguage.en: 'Split', AppLanguage.fr: 'Séparé'},
  'elements_view_rose': {AppLanguage.en: 'Rose', AppLanguage.fr: 'Rose'},
  'elements_view_rows': {AppLanguage.en: 'Rows', AppLanguage.fr: 'Liste'},
  'sheet_belongings_title': {
    AppLanguage.en: 'Belongings',
    AppLanguage.fr: 'Possessions',
  },
  'granted_skill_label': {
    AppLanguage.en: 'Starting Skill',
    AppLanguage.fr: 'Compétence de départ',
  },
  'lock_character_dialog_title': {
    AppLanguage.en: 'Your Character, Set in Stone',
    AppLanguage.fr: 'Votre personnage, gravé dans la pierre',
  },
  'lock_character_dialog_desc': {
    AppLanguage.en:
        "Once you begin, your race and profession can't be changed for the rest "
            'of this run. Choose a name to carry with you.',
    AppLanguage.fr:
        "Une fois l’histoire commencée, votre race et votre profession ne "
            'pourront plus changer pour le reste de cette partie. Choisissez '
            'un nom à porter.',
  },
  'character_name_field_label': {
    AppLanguage.en: 'Character name',
    AppLanguage.fr: 'Nom du personnage',
  },
  'character_name_field_hint': {
    AppLanguage.en: 'e.g. Kaelen',
    AppLanguage.fr: 'ex. Kaelen'
  },
  'random_name_tooltip': {
    AppLanguage.en: 'Generate a random name',
    AppLanguage.fr: 'Générer un nom aléatoire',
  },
  'begin_story_button': {
    AppLanguage.en: 'Begin Your Story',
    AppLanguage.fr: 'Commencer votre histoire',
  },
  'origin_stories_section_title': {
    AppLanguage.en: 'A Life Before This One',
    AppLanguage.fr: 'Une vie avant celle-ci',
  },
  'origin_stories_intro': {
    AppLanguage.en: 'Six moments from before the story, from the age of six '
        'to sixteen. Each answer leans who you are, and teaches you something '
        'you will carry into it.',
    AppLanguage.fr: "Six moments d’avant l’histoire, de six à seize ans. "
        'Chaque réponse oriente la personne que vous êtes, et vous apprend '
        "quelque chose que vous emporterez dans l’histoire.",
  },
  'origin_memory_progress': {
    AppLanguage.en: 'Memory {n} of {total}',
    AppLanguage.fr: 'Souvenir {n} sur {total}',
  },
  'origin_age_label': {
    AppLanguage.en: 'Age {n}',
    AppLanguage.fr: '{n} ans',
  },
  'origin_stage_childhood': {
    AppLanguage.en: 'Childhood',
    AppLanguage.fr: 'Enfance',
  },
  'origin_stage_youth': {
    AppLanguage.en: 'Adolescence',
    AppLanguage.fr: 'Adolescence',
  },
  'origin_random_one': {
    AppLanguage.en: 'Let fate choose',
    AppLanguage.fr: 'Laisser le destin choisir',
  },
  'origin_random_all': {
    AppLanguage.en: 'Choose my whole life at random',
    AppLanguage.fr: 'Tirer toute ma vie au sort',
  },
  'origin_random_again': {
    AppLanguage.en: 'Choose again at random',
    AppLanguage.fr: 'Tirer de nouveau au sort',
  },
  'origin_teaches': {
    AppLanguage.en: '+1 {ability}',
    AppLanguage.fr: '+1 {ability}',
  },
  'origin_lean_good': {
    AppLanguage.en: 'Leans Good (+{n})',
    AppLanguage.fr: 'Penche vers le Bien (+{n})',
  },
  'origin_lean_evil': {
    AppLanguage.en: 'Leans Evil (−{n})',
    AppLanguage.fr: 'Penche vers le Mal (−{n})',
  },
  'origin_lean_neutral': {
    AppLanguage.en: 'Leans neither way',
    AppLanguage.fr: "Ne penche d’aucun côté",
  },
  'origin_next_memory': {
    AppLanguage.en: 'Next memory',
    AppLanguage.fr: 'Souvenir suivant',
  },
  'origin_to_summary': {
    AppLanguage.en: 'See who you became',
    AppLanguage.fr: 'Voir ce que ces années ont fait de vous',
  },
  'origin_choose_again': {
    AppLanguage.en: 'Choose again',
    AppLanguage.fr: 'Choisir autrement',
  },
  'origin_summary_title': {
    AppLanguage.en: 'Who You Are',
    AppLanguage.fr: 'Qui vous êtes',
  },
  'origin_summary_intro': {
    AppLanguage.en: 'These memories are yours now. From here on, you tell '
        'the story yourself.',
    AppLanguage.fr: 'Ces souvenirs sont désormais les vôtres. À partir '
        "d’ici, c’est vous qui racontez l’histoire.",
  },
  'origin_portrait_good': {
    AppLanguage.en: 'The slums never managed to teach you to look away.',
    AppLanguage.fr: "Les taudis n’ont jamais réussi à vous apprendre à "
        'détourner les yeux.',
  },
  'origin_portrait_evil': {
    AppLanguage.en: 'The slums taught you early, and you were a quick study.',
    AppLanguage.fr: 'Les taudis ont fait votre éducation très tôt, et la leçon '
        'a pris.',
  },
  'origin_portrait_neutral': {
    AppLanguage.en: 'You learned to keep your head down and your eyes open.',
    AppLanguage.fr: 'Vous avez appris à baisser la tête et à garder les yeux '
        'ouverts.',
  },
  'origin_portrait_mixed': {
    AppLanguage.en: 'You were whatever the day needed you to be.',
    AppLanguage.fr: 'Vous avez été ce que chaque jour exigeait de vous.',
  },
  'origin_summary_lessons': {
    AppLanguage.en: 'What it taught you',
    AppLanguage.fr: 'Ce que cela vous a appris',
  },
  'origin_summary_change_hint': {
    AppLanguage.en: 'Tap a memory to change your answer.',
    AppLanguage.fr: 'Touchez un souvenir pour changer votre réponse.',
  },
  'origin_starting_alignment': {
    AppLanguage.en: 'Starting alignment',
    AppLanguage.fr: 'Alignement de départ',
  },
  'failed_to_load_races': {
    AppLanguage.en: 'Failed to load races',
    AppLanguage.fr: 'Échec du chargement des races',
  },
  'failed_to_load_professions': {
    AppLanguage.en: 'Failed to load professions',
    AppLanguage.fr: 'Échec du chargement des professions',
  },
  'empty_slot_label': {AppLanguage.en: '(empty)', AppLanguage.fr: '(vide)'},
  'xp_label': {AppLanguage.en: 'XP', AppLanguage.fr: 'XP'},
  'max_health_label': {
    AppLanguage.en: 'Max Health',
    AppLanguage.fr: 'Santé max.'
  },
  'plus_one_point': {AppLanguage.en: '+1 Point', AppLanguage.fr: '+1 Point'},
  'level_group_fighting': {
    AppLanguage.en: 'Fighting',
    AppLanguage.fr: 'Combat'
  },
  'level_group_body': {AppLanguage.en: 'Body', AppLanguage.fr: 'Corps'},
  'level_group_mind': {AppLanguage.en: 'Mind', AppLanguage.fr: 'Esprit'},
  'level_group_fortune': {
    AppLanguage.en: 'Fortune & presence',
    AppLanguage.fr: 'Fortune et présence',
  },
  'stat_pick_title': {
    AppLanguage.en: 'Pick a gain',
    AppLanguage.fr: 'Choisissez un gain',
  },
  'stat_pick_hint': {
    AppLanguage.en: 'Tap one of the three to see what it brings.',
    AppLanguage.fr: 'Touchez l’un des trois pour voir ce qu’il apporte.',
  },
  'stat_picks_count': {
    AppLanguage.en: '{n} picks',
    AppLanguage.fr: '{n} choix',
  },
  'stat_pick_take': {
    AppLanguage.en: 'Take this pick',
    AppLanguage.fr: 'Prendre ce choix',
  },
  'stat_pick_rare': {AppLanguage.en: 'Rare', AppLanguage.fr: 'Rare'},
  'stat_pick_worth': {
    AppLanguage.en: 'Worth {n} points',
    AppLanguage.fr: 'Vaut {n} points',
  },
  // A stat's popin on the Character radar (stat_sheet.dart).
  'stat_sheet_does': {
    AppLanguage.en: 'What a point does',
    AppLanguage.fr: 'Ce que fait un point'
  },
  'stat_sheet_per_point': {
    AppLanguage.en: 'Each point: {effects}',
    AppLanguage.fr: 'Chaque point\u00a0: {effects}',
  },
  'stat_sheet_from': {
    AppLanguage.en: 'Where it comes from',
    AppLanguage.fr: 'D’où elle vient'
  },
  'stat_sheet_total': {AppLanguage.en: 'Total', AppLanguage.fr: 'Total'},
  'stat_sheet_lent': {
    AppLanguage.en: 'Lent for a fight',
    AppLanguage.fr: 'Prêté pour un combat'
  },
  'stat_sheet_in_fight': {
    AppLanguage.en: 'In a fight: {n}',
    AppLanguage.fr: 'En combat\u00a0: {n}',
  },
  'stat_radar_hint': {
    AppLanguage.en: 'Tap an ability to see where it comes from.',
    AppLanguage.fr: 'Touchez une caractéristique pour voir d’où elle vient.',
  },
  'stat_src_base': {
    AppLanguage.en: 'Starting score',
    AppLanguage.fr: 'Score de départ'
  },
  'stat_src_race': {AppLanguage.en: 'Race', AppLanguage.fr: 'Race'},
  'stat_src_profession': {
    AppLanguage.en: 'Calling',
    AppLanguage.fr: 'Vocation'
  },
  'stat_src_floor': {AppLanguage.en: 'Floor', AppLanguage.fr: 'Plancher'},
  'stat_src_level': {AppLanguage.en: 'Levels', AppLanguage.fr: 'Niveaux'},
  'stat_src_perk': {AppLanguage.en: 'Perks', AppLanguage.fr: 'Atouts'},
  'stat_src_origin': {AppLanguage.en: 'Origin', AppLanguage.fr: 'Origine'},
  'stat_src_pick': {AppLanguage.en: 'Picks', AppLanguage.fr: 'Choix'},
  'stat_src_tome': {AppLanguage.en: 'Tomes', AppLanguage.fr: 'Livres'},
  'stat_src_patron': {
    AppLanguage.en: 'Patron clan',
    AppLanguage.fr: 'Clan patron'
  },
  'stat_src_open_hand': {
    AppLanguage.en: 'The Open Hand',
    AppLanguage.fr: 'La Main Ouverte'
  },
  'stat_src_earlier': {AppLanguage.en: 'Earlier', AppLanguage.fr: 'Avant'},
  'stat_src_gear': {AppLanguage.en: 'Gear', AppLanguage.fr: 'Équipement'},
  'stat_src_sign': {AppLanguage.en: 'Signs', AppLanguage.fr: 'Signes'},
  'stat_src_title': {AppLanguage.en: 'Titles', AppLanguage.fr: 'Titres'},
  'stat_src_sworn': {
    AppLanguage.en: 'Sworn boon',
    AppLanguage.fr: 'Faveur du serment'
  },
  'stat_effect_damage': {
    AppLanguage.en: '+{n} damage',
    AppLanguage.fr: '+{n} dégâts',
  },
  'stat_effect_health': {
    AppLanguage.en: '+{n} health',
    AppLanguage.fr: '+{n} santé',
  },
  'stat_effect_dodge': {
    AppLanguage.en: '+{n}% dodge',
    AppLanguage.fr: '+{n}\u00a0% d’esquive',
  },
  'stat_effect_crit': {
    AppLanguage.en: '+{n}% crit',
    AppLanguage.fr: '+{n}\u00a0% de critique',
  },
  'stat_effect_block': {
    AppLanguage.en: '+{n}% block',
    AppLanguage.fr: '+{n}\u00a0% de blocage',
  },
  'stat_effect_mana': {
    AppLanguage.en: '+{n} mana',
    AppLanguage.fr: '+{n} mana',
  },
  'stat_effect_mana_mage': {
    AppLanguage.en: '+{n} ink',
    AppLanguage.fr: '+{n} d’encre',
  },
  'stat_effect_read_foes': {
    AppLanguage.en: 'reads foes better',
    AppLanguage.fr: 'lit mieux l’ennemi',
  },
  'stat_effect_luckier_picks': {
    AppLanguage.en: 'rarer picks',
    AppLanguage.fr: 'choix plus rares',
  },
  'stat_effect_shop_prices': {
    AppLanguage.en: '−{n}% shop prices',
    AppLanguage.fr: '−{n}\u00a0% en boutique',
  },
  'stat_effect_story_checks': {
    AppLanguage.en: 'story checks',
    AppLanguage.fr: 'épreuves du récit',
  },
  'stat_effect_tower_checks': {
    AppLanguage.en: 'Tower checks',
    AppLanguage.fr: 'épreuves de la Tour',
  },
  'stat_preview_damage': {
    AppLanguage.en: 'Damage',
    AppLanguage.fr: 'Dégâts',
  },
  'stat_preview_max_health': {
    AppLanguage.en: 'Max health',
    AppLanguage.fr: 'Santé max',
  },
  'stat_preview_dodge': {
    AppLanguage.en: 'Dodge',
    AppLanguage.fr: 'Esquive',
  },
  'stat_preview_crit': {
    AppLanguage.en: 'Critical hit',
    AppLanguage.fr: 'Coup critique',
  },
  'stat_preview_block': {
    AppLanguage.en: 'Block',
    AppLanguage.fr: 'Blocage',
  },
  'stat_preview_max_mana': {
    AppLanguage.en: 'Max mana',
    AppLanguage.fr: 'Mana max',
  },
  'stat_preview_max_mana_mage': {
    AppLanguage.en: 'Max ink',
    AppLanguage.fr: 'Encre max',
  },
  'stat_preview_heal': {
    AppLanguage.en: 'Healing bonus',
    AppLanguage.fr: 'Bonus de soin',
  },
  'stat_preview_mana': {
    AppLanguage.en: 'Mana bonus',
    AppLanguage.fr: 'Bonus de mana',
  },
  'stat_preview_mana_mage': {
    AppLanguage.en: 'Ink bonus',
    AppLanguage.fr: 'Bonus d’encre',
  },
  'stat_preview_spells': {
    AppLanguage.en: 'Stat-scaled spells',
    AppLanguage.fr: 'Sorts liés à la caractéristique',
  },
  'stat_preview_spells_mage': {
    AppLanguage.en: 'Stat-scaled spells',
    AppLanguage.fr: 'Sorts liés à la caractéristique',
  },
  'stat_preview_story_checks': {
    AppLanguage.en: 'Story checks',
    AppLanguage.fr: 'Épreuves du récit',
  },
  'stat_preview_tower_setback': {
    AppLanguage.en: 'Tower setbacks',
    AppLanguage.fr: 'Revers de la Tour',
  },
  'stat_preview_tower_parley': {
    AppLanguage.en: 'Tower parleys',
    AppLanguage.fr: 'Pourparlers de la Tour',
  },
  'stat_preview_rare_picks': {
    AppLanguage.en: 'Rarer picks',
    AppLanguage.fr: 'Choix plus rares',
  },
  'stat_preview_shop': {
    AppLanguage.en: 'Shop discount',
    AppLanguage.fr: 'Remise en boutique',
  },
  'stat_preview_read_foes': {
    AppLanguage.en: 'Reading foes',
    AppLanguage.fr: 'Lecture de l’ennemi',
  },
  'stat_preview_no_tower_effect': {
    AppLanguage.en: 'No effect in the Tower',
    AppLanguage.fr: 'Aucun effet dans la Tour',
  },
  'training_taken_label': {
    AppLanguage.en: 'Training',
    AppLanguage.fr: 'Entraînement',
  },
  'none_label': {AppLanguage.en: 'None', AppLanguage.fr: 'Aucun'},
  'restriction_label': {
    AppLanguage.en: 'Restriction',
    AppLanguage.fr: 'Restriction'
  },
  'own_no_dice': {
    AppLanguage.en: "You don't own any dice yet — buy or find one first.",
    AppLanguage.fr:
        "Vous ne possédez encore aucun dé — achetez-en ou trouvez-en un.",
  },
  'die_label': {AppLanguage.en: 'Die', AppLanguage.fr: 'Dé'},
  'skill_faces_title': {AppLanguage.en: 'Faces', AppLanguage.fr: 'Faces'},
  'die_ring_skill_faces': {
    AppLanguage.en: '{n}/{max} with a skill',
    AppLanguage.fr: '{n}/{max} avec une compétence',
  },
  'skill_rarity_label': {AppLanguage.en: 'Rarity', AppLanguage.fr: 'Rareté'},
  'skill_rarity_common': {AppLanguage.en: 'Common', AppLanguage.fr: 'Commune'},
  'skill_rarity_uncommon': {
    AppLanguage.en: 'Uncommon',
    AppLanguage.fr: 'Peu commune',
  },
  'skill_rarity_rare': {AppLanguage.en: 'Rare', AppLanguage.fr: 'Rare'},
  'skill_rarity_epic': {AppLanguage.en: 'Epic', AppLanguage.fr: 'Épique'},
  'skill_rarity_legendary': {
    AppLanguage.en: 'Legendary',
    AppLanguage.fr: 'Légendaire',
  },
  'skill_faces_limit_hint': {
    AppLanguage.en:
        'A skill fits on 3 faces of a die at most if it is common, 2 if uncommon or rare, and 1 if epic or legendary. A die also holds one copy of a skill per four faces: 1 on a d4, 2 on a d6 or d8, 3 on a d12.',
    AppLanguage.fr:
        'Une compétence tient sur 3 faces d’un dé au plus si elle est commune, 2 si elle est peu commune ou rare, et 1 si elle est épique ou légendaire. Un dé porte aussi un exemplaire d’une compétence par quatre faces\u00a0: 1 sur un d4, 2 sur un d6 ou un d8, 3 sur un d12.',
  },
  'skill_faces_count': {
    AppLanguage.en: '{rarity} · on {n}/{max} faces',
    AppLanguage.fr: '{rarity} · sur {n}/{max} faces',
  },
  'skill_faces_full': {
    AppLanguage.en: '{rarity} · already on {max} faces of this die',
    AppLanguage.fr: '{rarity} · déjà sur {max} faces de ce dé',
  },
  'skill_max_faces': {
    AppLanguage.en: '{rarity} · {max} faces per die at most',
    AppLanguage.fr: '{rarity} · {max} faces par dé au plus',
  },
  'face_over_limit_label': {
    AppLanguage.en: 'Over its limit: the face does its own action',
    AppLanguage.fr:
        'Au-delà de sa limite\u00a0: la face fait son action de base',
  },
  'drag_skill_hint': {
    AppLanguage.en:
        'Each face casts the skill it shows. Double-tap an open face (or tap its pencil) to choose its skill, or drag a skill below onto it. Locked faces are the die\'s own signature.',
    AppLanguage.fr:
        'Chaque face lance la compétence affichée. Touchez deux fois une face ouverte (ou son crayon) pour choisir sa compétence, ou glissez-y une compétence ci-dessous. Les faces verrouillées sont la signature du dé.',
  },
  'your_unlocked_skills': {
    AppLanguage.en: 'Your Unlocked Skills',
    AppLanguage.fr: 'Vos compétences débloquées',
  },
  'no_skills_unlocked_hint': {
    AppLanguage.en:
        'No skills unlocked yet — unlock some on the Skills screen.',
    AppLanguage.fr:
        "Aucune compétence débloquée pour le moment — débloquez-en sur l’écran Compétences.",
  },
  'clear_assigned_skill_tooltip': {
    AppLanguage.en: 'Clear assigned skill',
    AppLanguage.fr: 'Effacer la compétence assignée',
  },
  'custom_label': {AppLanguage.en: 'Custom', AppLanguage.fr: 'Personnalisé'},
  'fight_begins_prefix': {
    AppLanguage.en: 'The fight begins!',
    AppLanguage.fr: 'Le combat commence\u00a0!'
  },
  'has_label': {AppLanguage.en: 'has', AppLanguage.fr: 'a'},
  'you_take_damage_prefix': {
    AppLanguage.en: 'You take',
    AppLanguage.fr: 'Vous subissez'
  },
  'takes_damage_word': {AppLanguage.en: 'takes', AppLanguage.fr: 'subit'},
  // The story's first fight (see fight_lucky_die.dart).
  'lucky_die_opening_blow': {
    AppLanguage.en: '{enemy} strikes first: you take {n} damage.',
    AppLanguage.fr:
        '{enemy} frappe le premier\u00a0: vous subissez {n}\u00a0dégâts.',
  },
  'lucky_die_reveal': {
    AppLanguage.en:
        'Your old bone die jars loose from your coat, rolls across the floor and comes up six. A sign you have never seen flares on its face and strikes {enemy} for {n} damage.',
    AppLanguage.fr:
        'Votre vieux dé d’os s’échappe de votre manteau, roule sur le plancher et s’arrête sur le six. Un signe que vous n’avez jamais vu s’allume sur sa face et frappe {enemy}\u00a0: {n}\u00a0dégâts.',
  },
  'lucky_die_roll_it': {
    AppLanguage.en: 'The die is back in your hand, warm. Roll it.',
    AppLanguage.fr: 'Le dé est de nouveau dans votre main, tiède. Lancez-le.',
  },
  'damage_word': {AppLanguage.en: 'damage', AppLanguage.fr: 'dégâts'},
  'is_knocked_out_suffix': {
    AppLanguage.en: 'is knocked out!',
    AppLanguage.fr: 'est mis hors combat\u00a0!',
  },
  'knocked_out_label': {
    AppLanguage.en: 'Knocked Out',
    AppLanguage.fr: 'Hors combat'
  },
  'from_poison_suffix': {
    AppLanguage.en: 'from poison',
    AppLanguage.fr: 'à cause du poison',
  },
  'poisoned_suffix': {
    AppLanguage.en: 'is poisoned!',
    AppLanguage.fr: 'est empoisonné(e)\u00a0!',
  },
  'from_burn_suffix': {
    AppLanguage.en: 'from the burn',
    AppLanguage.fr: 'à cause de la brûlure',
  },
  'chilled_suffix': {
    AppLanguage.en: 'is chilled!',
    AppLanguage.fr: 'est transi(e)\u00a0!',
  },
  'charged_suffix': {
    AppLanguage.en: 'is charged!',
    AppLanguage.fr: 'est chargé(e)\u00a0!',
  },
  'frozen_suffix': {
    AppLanguage.en: 'is frozen!',
    AppLanguage.fr: 'est gelé(e)\u00a0!',
  },
  'burning_suffix': {
    AppLanguage.en: 'is burning!',
    AppLanguage.fr: 'brûle\u00a0!',
  },
  'burn_out_log': {
    AppLanguage.en: 'The fire on {name} goes out.',
    AppLanguage.fr: 'Le feu sur {name} s’éteint.',
  },
  'stunned_suffix': {
    AppLanguage.en: 'is stunned!',
    AppLanguage.fr: 'est étourdi(e)\u00a0!',
  },
  'weakened_suffix': {
    AppLanguage.en: 'is weakened!',
    AppLanguage.fr: 'est affaibli(e)\u00a0!',
  },
  'stunned_skip_turn_suffix': {
    AppLanguage.en: "is stunned and can't act this round.",
    AppLanguage.fr: 'est étourdi(e) et ne peut pas agir ce tour.',
  },
  'fight_pick_title': {
    AppLanguage.en: 'Who fights?',
    AppLanguage.fr: 'Qui combat\u00a0?'
  },
  'fight_pick_hint': {
    AppLanguage.en:
        'You and two companions at most. The others wait this one out.',
    AppLanguage.fr:
        'Vous et deux compagnons au plus. Les autres attendent ce combat.',
  },
  'fight_pick_keep': {
    AppLanguage.en: 'Keep this as my party',
    AppLanguage.fr: 'Garder comme mon groupe',
  },
  'fighting_alongside_prefix': {
    AppLanguage.en: 'Fighting alongside',
    AppLanguage.fr: 'Combat aux côtés de',
  },
  'recruited_prefix': {
    AppLanguage.en: 'recruited',
    AppLanguage.fr: 'recruté(e)'
  },
  'camp_title': {AppLanguage.en: 'Camp', AppLanguage.fr: 'Campement'},
  'roster_section': {AppLanguage.en: 'Roster', AppLanguage.fr: 'Compagnons'},
  'active_party_label': {
    AppLanguage.en: 'Active Party',
    AppLanguage.fr: 'Groupe actif'
  },
  'party_rested_message': {
    AppLanguage.en: 'You and your companions rest and recover fully.',
    AppLanguage.fr:
        'Vous et vos compagnons vous reposez et récupérez entièrement.',
  },
  'rest_button': {AppLanguage.en: 'Rest', AppLanguage.fr: 'Se reposer'},
  'rest_at_camp_button': {
    AppLanguage.en: 'Rest at camp',
    AppLanguage.fr: 'Se reposer au camp',
  },
  'party_rested_at_camp_message': {
    AppLanguage.en:
        'You walk back to camp, sleep by its fires and return rested.',
    AppLanguage.fr:
        'Vous regagnez le camp, dormez près de ses feux et revenez en pleine forme.',
  },
  'rest_blocked_hint': {
    AppLanguage.en: 'Not while a fight or expedition is in progress.',
    AppLanguage.fr: "Impossible pendant un combat ou une expédition.",
  },
  'no_companions_recruited': {
    AppLanguage.en: 'No companions recruited yet — their quests are out there.',
    AppLanguage.fr:
        "Aucun compagnon recruté pour l’instant — leurs quêtes vous attendent.",
  },
  'requires_house_prefix': {
    AppLanguage.en: 'Requires',
    AppLanguage.fr: 'Nécessite'
  },
  'party_at_capacity': {
    AppLanguage.en: 'Active party is full',
    AppLanguage.fr: 'Le groupe actif est complet',
  },
  'party_open_seat': {
    AppLanguage.en: 'Open seat',
    AppLanguage.fr: 'Place libre',
  },
  'party_open_seat_empty': {
    AppLanguage.en: 'Companions you recruit sit here',
    AppLanguage.fr: 'Les compagnons recrutés s’assoient ici',
  },
  'party_open_seat_bench': {
    AppLanguage.en: 'Seat one from the bench',
    AppLanguage.fr: 'Asseyez-en un depuis le banc',
  },
  'party_locked_seat': {
    AppLanguage.en: 'Another seat',
    AppLanguage.fr: 'Une place de plus',
  },
  'party_bench_title': {
    AppLanguage.en: 'On the bench',
    AppLanguage.fr: 'Sur le banc',
  },
  'party_bench_hint': {
    AppLanguage.en: 'tap to see them',
    AppLanguage.fr: 'touchez pour les voir',
  },
  'party_still_out_there': {
    AppLanguage.en: 'Other companions are still out there.',
    AppLanguage.fr: 'D’autres compagnons sont encore là-bas.',
  },
  'companion_guide_dog': {
    AppLanguage.en: 'Guide dog',
    AppLanguage.fr: 'Chien guide',
  },
  'companion_seat_take': {
    AppLanguage.en: 'Take a seat',
    AppLanguage.fr: 'Prendre une place',
  },
  'companion_seat_bench': {
    AppLanguage.en: 'Seated: move to the bench',
    AppLanguage.fr: 'Assis\u00a0: mettre sur le banc',
  },
  'companion_stays_alone': {
    AppLanguage.en: 'Stays seated while no one else is.',
    AppLanguage.fr: 'Reste assis tant que personne d’autre ne l’est.',
  },
  'companion_how_they_feel': {
    AppLanguage.en: 'How they feel about you',
    AppLanguage.fr: 'Ce qu’ils pensent de vous',
  },
  'companion_no_bonus': {
    AppLanguage.en: 'No bonus yet',
    AppLanguage.fr: 'Pas encore de bonus',
  },
  'companion_leaves_mark': {
    AppLanguage.en: 'leaves',
    AppLanguage.fr: 'part',
  },
  'companion_bench_note': {
    AppLanguage.en:
        'Your choices move it while they are in the party. Benched, they do not see them.',
    AppLanguage.fr:
        'Vos choix la font bouger tant qu’ils sont dans le groupe. Sur le banc, ils ne les voient pas.',
  },
  'companion_their_die': {
    AppLanguage.en: 'Their die',
    AppLanguage.fr: 'Leur dé',
  },
  'companion_to_learn': {
    AppLanguage.en: '{n} to learn',
    AppLanguage.fr: '{n} à apprendre',
  },
  'companion_starter_only': {
    AppLanguage.en: 'Starter skills only.',
    AppLanguage.fr: 'Compétences de départ seulement.',
  },
  'companion_gear_line': {
    AppLanguage.en: 'Open their inventory',
    AppLanguage.fr: 'Ouvrir leur inventaire',
  },
  'companion_dice_line': {
    AppLanguage.en: 'Open their dice',
    AppLanguage.fr: 'Ouvrir leurs dés',
  },
  'active_label': {AppLanguage.en: 'Active', AppLanguage.fr: 'Actif'},
  'benched_label': {AppLanguage.en: 'Benched', AppLanguage.fr: 'Sur le banc'},
  'houses_section': {AppLanguage.en: 'Houses', AppLanguage.fr: 'Maisons'},
  'party_health_bonus_label': {
    AppLanguage.en: 'party health',
    AppLanguage.fr: 'santé du groupe'
  },
  // The Barracks Annex (v1.668): the companions' own health.
  'companion_health_bonus_label': {
    AppLanguage.en: 'companion health with a full company',
    AppLanguage.fr: 'santé des compagnons au complet'
  },
  'party_damage_bonus_label': {
    AppLanguage.en: 'party damage',
    AppLanguage.fr: 'dégâts du groupe'
  },
  'camp_works_label': {
    AppLanguage.en: 'Camp works',
    AppLanguage.fr: 'Ouvrages du camp'
  },
  'resolve_label': {AppLanguage.en: 'Resolve', AppLanguage.fr: 'Résolution'},
  'resolve_bonus_suffix': {
    AppLanguage.en: 'health and damage: the Shroud has learned this enemy',
    AppLanguage.fr:
        'de santé et de dégâts\u00a0: le Linceul a appris cet ennemi'
  },
  'house_built_prefix': {AppLanguage.en: 'Built', AppLanguage.fr: 'Construit'},
  'build_button': {AppLanguage.en: 'Build', AppLanguage.fr: 'Construire'},
  'place_docks': {AppLanguage.en: 'The docks', AppLanguage.fr: 'Les quais'},
  'place_cathedral': {
    AppLanguage.en: 'The cathedral',
    AppLanguage.fr: 'La cathédrale'
  },
  'place_catacombs': {
    AppLanguage.en: 'The catacombs',
    AppLanguage.fr: 'Les catacombes'
  },
  'place_slums': {AppLanguage.en: 'The slums', AppLanguage.fr: 'Les bas-fonds'},
  'place_torture_chamber': {
    AppLanguage.en: 'The torture chamber',
    AppLanguage.fr: 'La salle de torture'
  },
  'place_market': {AppLanguage.en: 'The market', AppLanguage.fr: 'Le marché'},
  'place_sewers': {AppLanguage.en: 'The sewers', AppLanguage.fr: 'Les égouts'},
  'place_bridge': {AppLanguage.en: 'The bridge', AppLanguage.fr: 'Le pont'},
  'place_hovel': {AppLanguage.en: 'The hovel', AppLanguage.fr: 'Le taudis'},
  'place_gate': {AppLanguage.en: 'The gate', AppLanguage.fr: 'La porte'},
  'mood_grim': {AppLanguage.en: 'Grim', AppLanguage.fr: 'Sombre'},
  'mood_tense': {AppLanguage.en: 'Tense', AppLanguage.fr: 'Tendu'},
  'mood_action': {AppLanguage.en: 'Action', AppLanguage.fr: 'Action'},
  'mood_creepy': {AppLanguage.en: 'Eerie', AppLanguage.fr: 'Inquiétant'},
  'mood_suspense': {AppLanguage.en: 'Suspense', AppLanguage.fr: 'Suspense'},
  'mood_desperate': {AppLanguage.en: 'Desperate', AppLanguage.fr: 'Désespéré'},
  'mood_triumphant': {
    AppLanguage.en: 'Triumphant',
    AppLanguage.fr: 'Triomphant'
  },
  'mood_reflective': {AppLanguage.en: 'Reflective', AppLanguage.fr: 'Pensif'},
  'mood_hopeful': {AppLanguage.en: 'Hopeful', AppLanguage.fr: 'Plein d’espoir'},
  'mood_wistful': {AppLanguage.en: 'Wistful', AppLanguage.fr: 'Nostalgique'},
  'mood_solemn': {AppLanguage.en: 'Solemn', AppLanguage.fr: 'Solennel'},
  'mood_tender': {AppLanguage.en: 'Tender', AppLanguage.fr: 'Tendre'},
  'mood_uncanny': {AppLanguage.en: 'Uncanny', AppLanguage.fr: 'Étrange'},
  'mood_wry': {AppLanguage.en: 'Wry', AppLanguage.fr: 'Narquois'},
  'mood_defiant': {AppLanguage.en: 'Defiant', AppLanguage.fr: 'Insoumis'},
  'mood_mournful': {AppLanguage.en: 'Mournful', AppLanguage.fr: 'Funèbre'},
  'mood_ominous': {
    AppLanguage.en: 'Ominous',
    AppLanguage.fr: 'De mauvais augure'
  },
  'mood_bitter': {AppLanguage.en: 'Bitter', AppLanguage.fr: 'Amer'},
  'mood_wondrous': {AppLanguage.en: 'Wondrous', AppLanguage.fr: 'Merveilleux'},
  'town_title': {
    AppLanguage.en: 'The cliff town',
    AppLanguage.fr: 'La ville de la falaise'
  },
  'town_additions_tab': {AppLanguage.en: 'Additions', AppLanguage.fr: 'Ajouts'},
  'town_tap_to_preview': {
    AppLanguage.en: 'Tap to see where it goes',
    AppLanguage.fr: 'Touchez pour voir où il ira'
  },
  'town_need': {AppLanguage.en: 'need', AppLanguage.fr: 'manque'},
  'town_ready': {AppLanguage.en: 'Ready', AppLanguage.fr: 'Prêt'},
  'town_limit_short': {AppLanguage.en: 'Limit', AppLanguage.fr: 'Limite'},
  'town_slot_hint': {
    AppLanguage.en: 'Built / limit',
    AppLanguage.fr: 'Bâtis / limite',
  },
  'town_filter_ready': {AppLanguage.en: 'Ready', AppLanguage.fr: 'Prêts'},
  'town_filter_affordable': {
    AppLanguage.en: 'Can afford',
    AppLanguage.fr: 'Abordables',
  },
  'town_filter_built': {AppLanguage.en: 'Built', AppLanguage.fr: 'Bâtis'},
  'town_filter_empty': {
    AppLanguage.en: 'Nothing matches these filters.',
    AppLanguage.fr: 'Rien ne correspond à ces filtres.',
  },
  'town_filter_clear': {
    AppLanguage.en: 'Show everything',
    AppLanguage.fr: 'Tout afficher',
  },
  'works_chip_sea': {AppLanguage.en: 'Sea', AppLanguage.fr: 'Mer'},
  'works_chip_company': {
    AppLanguage.en: 'Company',
    AppLanguage.fr: 'Compagnie',
  },
  'works_chip_workshops': {
    AppLanguage.en: 'Workshops',
    AppLanguage.fr: 'Ateliers',
  },
  'works_chip_greatWorks': {
    AppLanguage.en: 'Great works',
    AppLanguage.fr: 'Grands ouvrages',
  },
  'town_limit_reached': {
    AppLanguage.en: 'Limit reached: {built} of {limit}',
    AppLanguage.fr: 'Limite atteinte\u00a0: {built} sur {limit}',
  },
  'town_ready_count': {
    AppLanguage.en: '{n} ready to build',
    AppLanguage.fr: '{n} à construire',
  },
  'town_goes_quay': {
    AppLanguage.en: '{name} would go up on the quay. Build to raise it.',
    AppLanguage.fr:
        '{name} s’élèverait sur le quai. Construisez pour le bâtir.',
  },
  'town_goes_level': {
    AppLanguage.en:
        '{name} would be raised on level {level}. Build to raise it.',
    AppLanguage.fr:
        '{name} s’élèverait au niveau {level}. Construisez pour le bâtir.',
  },
  'town_start': {
    AppLanguage.en: 'Build to climb the cliff.',
    AppLanguage.fr: 'Construisez pour gravir la falaise.'
  },
  'town_raised_quay': {
    AppLanguage.en: '{name} goes up on the quay.',
    AppLanguage.fr: '{name} s’élève sur le quai.'
  },
  'town_raised_level': {
    AppLanguage.en: '{name} is raised on level {level}.',
    AppLanguage.fr: '{name} s’élève au niveau {level}.'
  },
  'town_counts': {
    AppLanguage.en: '{houses} of {total} houses · {additions} additions',
    AppLanguage.fr: '{houses} maisons sur {total} · {additions} ajouts'
  },
  'add_floor_name': {
    AppLanguage.en: 'Timber room',
    AppLanguage.fr: 'Chambre à colombages'
  },
  'add_floor_desc': {
    AppLanguage.en: 'A room on stilts, one more light',
    AppLanguage.fr: 'Une pièce sur pilotis, une lumière de plus'
  },
  'add_stair_name': {
    AppLanguage.en: 'Lantern stair',
    AppLanguage.fr: 'Escalier à lanterne'
  },
  'add_stair_desc': {
    AppLanguage.en: 'Joins one level to the next',
    AppLanguage.fr: 'Relie un niveau au suivant'
  },
  'add_store_name': {AppLanguage.en: 'Storehouse', AppLanguage.fr: 'Entrepôt'},
  'add_store_desc': {
    AppLanguage.en: 'Planks, crates and rope',
    AppLanguage.fr: 'Planches, caisses et cordages'
  },
  'add_tower_name': {
    AppLanguage.en: 'Watchtower',
    AppLanguage.fr: 'Tour de guet'
  },
  'add_tower_desc': {
    AppLanguage.en: 'A lantern to see the Shroud coming',
    AppLanguage.fr: 'Une lanterne pour voir venir le Linceul'
  },
  'unlocks_shop_prefix': {
    AppLanguage.en: 'Unlocks',
    AppLanguage.fr: 'Débloque',
  },
  'boutiques_section': {
    AppLanguage.en: 'Boutiques',
    AppLanguage.fr: 'Boutiques',
  },
  'no_boutiques_yet': {
    AppLanguage.en:
        'Build a house that unlocks a shop (see Houses above) to browse one here.',
    AppLanguage.fr:
        'Construisez une maison qui débloque un commerce (voir Maisons '
            'ci-dessus) pour en visiter un ici.',
  },
  'town_hub_title': {
    AppLanguage.en: 'Town Hub',
    AppLanguage.fr: 'Place du village'
  },
  'town_hub_locked_subtitle': {
    AppLanguage.en: 'Open only while the story is in a town',
    AppLanguage.fr: 'Ouvert seulement quand le récit est en ville',
  },
  'camp_locked_subtitle': {
    AppLanguage.en: 'Opens once the camp is set up in chapter 3',
    AppLanguage.fr: 'S’ouvre une fois le campement installé au chapitre 3',
  },
  'zones_cleared_label': {
    AppLanguage.en: 'Zones Cleared',
    AppLanguage.fr: 'Zones nettoyées'
  },
  'zones_section': {AppLanguage.en: 'Zones', AppLanguage.fr: 'Zones'},
  'no_zones_available': {
    AppLanguage.en: 'No zones to explore here yet.',
    AppLanguage.fr: "Aucune zone à explorer ici pour l’instant.",
  },
  'zone_cleared_label': {AppLanguage.en: 'Cleared', AppLanguage.fr: 'Nettoyée'},
  'begin_expedition_button': {
    AppLanguage.en: 'Begin Expedition',
    AppLanguage.fr: "Partir en expédition"
  },
  'export_nodes_title': {
    AppLanguage.en: 'Export the story nodes',
    AppLanguage.fr: 'Exporter les nœuds du récit',
  },
  'export_nodes_light': {
    AppLanguage.en: 'Light',
    AppLanguage.fr: 'Légère',
  },
  'export_nodes_light_desc': {
    AppLanguage.en:
        'Id, chapter, text and choices of every node, in chapter order: for reading or review',
    AppLanguage.fr:
        'Id, chapitre, texte et choix de chaque nœud, par chapitre\u00a0: pour lire ou relire',
  },
  'export_nodes_full': {
    AppLanguage.en: 'Full',
    AppLanguage.fr: 'Complète',
  },
  'export_nodes_full_desc': {
    AppLanguage.en:
        'Every field of every node in both languages, in the story file format',
    AppLanguage.fr:
        'Tous les champs de chaque nœud dans les deux langues, au format du fichier du récit',
  },
  'export_nodes_copied': {
    AppLanguage.en: 'Story nodes copied to the clipboard.',
    AppLanguage.fr: 'Nœuds du récit copiés dans le presse-papiers.',
  },
  'hold_for_details_hint': {
    AppLanguage.en: 'Tap or hold for details',
    AppLanguage.fr: 'Touchez ou maintenez pour les détails',
  },
  'expedition_progress_label': {
    AppLanguage.en: 'Expedition',
    AppLanguage.fr: 'Expédition'
  },
  'expedition_goal': {
    AppLanguage.en:
        'Clear {n} encounters here, then its guardian, {boss}, to claim the zone.',
    AppLanguage.fr:
        'Franchissez {n} rencontres ici, puis son gardien, {boss}, pour conquérir la zone.',
  },
  'expedition_goal_no_boss': {
    AppLanguage.en: 'Clear {n} encounters here to claim the zone.',
    AppLanguage.fr: 'Franchissez {n} rencontres ici pour conquérir la zone.',
  },
  'expedition_goal_escort': {
    AppLanguage.en:
        'Bring the wagons through {n} stages; {boss} waits at the end. You are paid for what arrives.',
    AppLanguage.fr:
        'Menez les chariots à travers {n} étapes\u00a0; {boss} attend au bout. La paie dépend de ce qui arrive.',
  },
  'expedition_goal_delivery': {
    AppLanguage.en:
        'Deliver within {days} days: {n} stages, then {boss}. Destination: {place}. Late, it pays half.',
    AppLanguage.fr:
        'Livrez en {days} jours\u00a0: {n} étapes, puis {boss}. Destination\u00a0: {place}. En retard, la paie est de moitié.',
  },
  'escort_cargo_label': {
    AppLanguage.en: 'Wagons’ load',
    AppLanguage.fr: 'Chargement',
  },
  'delivery_days_line': {
    AppLanguage.en: 'Days on the road: {used} of {deadline}',
    AppLanguage.fr: 'Jours de route\u00a0: {used} sur {deadline}',
  },
  'escort_cargo_lost': {
    AppLanguage.en: 'The wagons lost {n}% of their load ({left}% left).',
    AppLanguage.fr:
        'Les chariots ont perdu {n}\u00a0% de leur chargement (il en reste {left}\u00a0%).',
  },
  'escort_day_lost': {
    AppLanguage.en: 'That cost a day on the road.',
    AppLanguage.fr: 'Cela a coûté une journée de route.',
  },
  'delivery_day_lost': {
    AppLanguage.en: 'That cost a day: {used} of {deadline} days gone.',
    AppLanguage.fr:
        'Cela a coûté une journée\u00a0: {used} jours sur {deadline}.',
  },
  'delivery_day_saved': {
    AppLanguage.en: 'A day saved: {used} of {deadline} days gone.',
    AppLanguage.fr: 'Une journée de gagnée\u00a0: {used} jours sur {deadline}.',
  },
  'expedition_hurt': {
    AppLanguage.en: 'The effort cost you {n} health.',
    AppLanguage.fr: 'L’effort vous a coûté {n} points de vie.',
  },
  'escort_lost_message': {
    AppLanguage.en:
        'The last wagon is gone. There is nothing left to deliver, and nobody left to pay you.',
    AppLanguage.fr:
        'Le dernier chariot est perdu. Il n’y a plus rien à livrer, et plus personne pour vous payer.',
  },
  'escort_arrived': {
    AppLanguage.en: 'The wagons arrived with {n}% of their load.',
    AppLanguage.fr:
        'Les chariots sont arrivés avec {n}\u00a0% de leur chargement.',
  },
  'escort_item_missed': {
    AppLanguage.en: 'Too little arrived for the merchant’s extra thanks.',
    AppLanguage.fr:
        'Trop peu est arrivé pour mériter la gratitude du marchand.',
  },
  'delivery_on_time': {
    AppLanguage.en: 'Delivered on time: {used} of {deadline} days.',
    AppLanguage.fr: 'Livré à temps\u00a0: {used} jours sur {deadline}.',
  },
  'delivery_late': {
    AppLanguage.en: 'Delivered {n} days late: half the pay, and no thanks.',
    AppLanguage.fr:
        'Livré avec {n} jours de retard\u00a0: la moitié de la paie, et aucun remerciement.',
  },
  'escort_done_title': {
    AppLanguage.en: 'The wagons are in',
    AppLanguage.fr: 'Les chariots sont arrivés',
  },
  'delivery_done_title': {
    AppLanguage.en: 'Delivered',
    AppLanguage.fr: 'Livraison faite',
  },
  'expedition_kind_escort': {
    AppLanguage.en: 'Escort',
    AppLanguage.fr: 'Escorte',
  },
  'expedition_kind_delivery': {
    AppLanguage.en: 'Delivery',
    AppLanguage.fr: 'Livraison',
  },
  'expedition_defeated_message': {
    AppLanguage.en:
        "You're overwhelmed and pull back to town — everything you'd already gained this run stays with you, but this zone's prize is still out there.",
    AppLanguage.fr:
        "Débordé, vous vous repliez vers la ville — tout ce que vous aviez déjà gagné durant cette sortie reste acquis, mais la récompense de cette zone vous échappe encore.",
  },
  'expedition_retreat_message': {
    AppLanguage.en:
        "You break off and head back to town — everything you'd already gained this run stays with you, but this zone's prize is still out there.",
    AppLanguage.fr:
        "Vous interrompez la sortie et rentrez en ville — tout ce que vous aviez déjà gagné durant cette sortie reste acquis, mais la récompense de cette zone vous échappe encore.",
  },
  'expedition_ended_title': {
    AppLanguage.en: 'Expedition Ended',
    AppLanguage.fr: 'Expédition interrompue'
  },
  'zone_cleared_prefix': {
    AppLanguage.en: 'Zone cleared',
    AppLanguage.fr: 'Zone nettoyée'
  },
  'return_to_town_button': {
    AppLanguage.en: 'Return to Town',
    AppLanguage.fr: 'Retourner en ville'
  },
  'zone_flag_banner_second_piece_lead': {
    AppLanguage.en: "A lead on the Shroud's next piece",
    AppLanguage.fr: "Une piste vers le prochain fragment du Linceul",
  },
  'zone_flag_hull_patched': {
    AppLanguage.en: "The Rusty Eel's hull, patched",
    AppLanguage.fr: "La coque du Rusty Eel, colmatée",
  },
  'zone_flag_sail_mended': {
    AppLanguage.en: "The Rusty Eel's sail, mended",
    AppLanguage.fr: "La voile du Rusty Eel, rapiécée",
  },
  'banner_piece_found_prefix': {
    AppLanguage.en: 'A piece of the Shroud, recovered',
    AppLanguage.fr: 'Un fragment du Linceul, récupéré',
  },
  'banner_pieces_title': {
    AppLanguage.en: 'The Shroud, in Pieces',
    AppLanguage.fr: 'Le Linceul, en morceaux'
  },
  'banner_piece_unfound': {
    AppLanguage.en: 'Not yet found',
    AppLanguage.fr: 'Pas encore trouvé',
  },
  'banner_piece_heirloom_shroud': {
    AppLanguage.en: 'The heirloom piece',
    AppLanguage.fr: "Le fragment de l’héritage",
  },
  'banner_piece_moon_shard_shroud': {
    AppLanguage.en: 'The moon-shard piece',
    AppLanguage.fr: 'Le fragment de lune',
  },
  'banner_piece_warden_standard': {
    AppLanguage.en: "The Warden's standard",
    AppLanguage.fr: "L’étendard du Gardien",
  },
  'banner_piece_reliquary_thread': {
    AppLanguage.en: 'The reliquary thread',
    AppLanguage.fr: 'Le fil du reliquaire',
  },
  'banner_piece_white_fleet_sail': {
    AppLanguage.en: 'The White Fleet’s sail',
    AppLanguage.fr: 'La voile de la Flotte Blanche',
  },
  'banner_piece_sovereign_mantle': {
    AppLanguage.en: 'The Sovereign’s mantle',
    AppLanguage.fr: 'Le manteau du Souverain',
  },
  'grants_banner_piece_id': {
    AppLanguage.en: 'Grants Shroud piece (id)',
    AppLanguage.fr: 'Accorde une pièce du Linceul (id)',
  },
  'grant_item_id': {
    AppLanguage.en: 'Grants item (id)',
    AppLanguage.fr: 'Accorde un objet (id)',
  },
  'keyword_cleave': {
    AppLanguage.en: 'Cleave',
    AppLanguage.fr: 'Fauche',
  },
  'keyword_cleave_desc': {
    AppLanguage.en: 'the strike also hits every other enemy standing for half.',
    AppLanguage.fr:
        'le coup touche aussi chaque autre ennemi debout, pour moitié.',
  },
  'keyword_pierce': {
    AppLanguage.en: 'Pierce',
    AppLanguage.fr: 'Perce',
  },
  'keyword_pierce_desc': {
    AppLanguage.en:
        'the strike goes through a raised guard and an Armoured hide.',
    AppLanguage.fr: 'le coup traverse une garde levée et une peau Cuirassée.',
  },
  'keyword_growth': {
    AppLanguage.en: 'Growth',
    AppLanguage.fr: 'Croissance',
  },
  'keyword_growth_desc': {
    AppLanguage.en: 'the face gains 1 each time it is used in this fight.',
    AppLanguage.fr:
        'la face gagne 1 à chaque fois qu’elle sert dans ce combat.',
  },
  'keyword_echo': {
    AppLanguage.en: 'Echo',
    AppLanguage.fr: 'Écho',
  },
  'keyword_echo_desc': {
    AppLanguage.en:
        'the face does what the party member before it does this round (the first in line repeats last round).',
    AppLanguage.fr:
        'la face fait ce que fait le membre du groupe qui la précède cette manche (le premier de la file répète la manche précédente).',
  },
  'keyword_pain': {
    AppLanguage.en: 'Pain',
    AppLanguage.fr: 'Douleur',
  },
  'keyword_pain_cost_line': {
    AppLanguage.en: 'costs {n} health ({pct}% of your max)',
    AppLanguage.fr: 'coûte {n} PV ({pct}\u00a0% de votre max)',
  },
  'keyword_pain_desc': {
    AppLanguage.en:
        'the strike hits for double, and costs its roller 8% of their max health.',
    AppLanguage.fr:
        'le coup frappe double, et coûte à qui le lance 8\u00a0% de sa santé max.',
  },
  'keyword_steady': {
    AppLanguage.en: 'Steady',
    AppLanguage.fr: 'Stable',
  },
  'keyword_steady_desc': {
    AppLanguage.en:
        'the face can\'t be rerolled once it lands, and is worth 1 more.',
    AppLanguage.fr:
        'la face ne peut pas être relancée une fois tombée, et vaut 1 de plus.',
  },
  // The Tower Carver's Guard worth 1 more (carver_bastion.dart, v2.10.439).
  'tower_face_name': {
    AppLanguage.en: 'Carved Guard',
    AppLanguage.fr: 'Garde gravée',
  },
  'tower_face_desc': {
    AppLanguage.en: 'A Guard worth 1 more.',
    AppLanguage.fr: 'Une garde qui vaut 1 de plus.',
  },
  'combo_flank': {
    AppLanguage.en: 'Flank',
    AppLanguage.fr: 'Prise en tenaille',
  },
  'combo_flank_desc': {
    AppLanguage.en: 'Two strikes: each hits 15% harder.',
    AppLanguage.fr: 'Deux coups\u00a0: chacun frappe 15\u00a0% plus fort.',
  },
  'combo_volley': {
    AppLanguage.en: 'Volley',
    AppLanguage.fr: 'Salve',
  },
  'combo_volley_desc': {
    AppLanguage.en:
        'Three strikes or more: each hits 15% harder and catches every other enemy for a quarter.',
    AppLanguage.fr:
        'Trois coups ou plus\u00a0: chacun frappe 15\u00a0% plus fort et touche chaque autre ennemi pour un quart.',
  },
  'combo_shelter': {
    AppLanguage.en: 'Shelter',
    AppLanguage.fr: 'Abri',
  },
  'combo_shelter_desc': {
    AppLanguage.en:
        'A Guard and a Heal: the heal also mends the rest of the party for half.',
    AppLanguage.fr:
        'Une garde et un soin\u00a0: le soin soigne aussi le reste du groupe pour moitié.',
  },
  'combo_shieldWall': {
    AppLanguage.en: 'Shield Wall',
    AppLanguage.fr: 'Mur de boucliers',
  },
  'combo_shieldWall_desc': {
    AppLanguage.en:
        'Two Guards or more: every party member holds the biggest guard.',
    AppLanguage.fr:
        'Deux gardes ou plus\u00a0: chaque membre du groupe tient la plus grande garde.',
  },
  'combo_wellspring': {
    AppLanguage.en: 'Wellspring',
    AppLanguage.fr: 'Source vive',
  },
  'combo_wellspring_desc': {
    AppLanguage.en: 'Two Mana faces or more: 2 more mana.',
    AppLanguage.fr: 'Deux faces de mana ou plus\u00a0: 2 de mana en plus.',
  },
  'combo_wellspring_desc_mage': {
    AppLanguage.en: 'Two Ink faces or more: 2 more ink.',
    AppLanguage.fr: 'Deux faces Encre ou plus\u00a0: 2 d’encre en plus.',
  },
  'shelter_heals': {
    AppLanguage.en: 'Shelter: {name}\'s heal reaches the party (+{n} each).',
    AppLanguage.fr:
        'Abri\u00a0: le soin de {name} atteint le groupe (+{n} chacun).',
  },
  'heal_target_log': {
    AppLanguage.en: '{name} mends {target} (+{n}).',
    AppLanguage.fr: '{name} soigne {target} (+{n}).',
  },
  'splash_hits': {
    AppLanguage.en: '{name} is caught by the blow: {n} damage.',
    AppLanguage.fr: '{name} est pris dans le coup\u00a0: {n} dégâts.',
  },
  'pain_costs': {
    AppLanguage.en: 'Pain: {name} loses {n} health.',
    AppLanguage.fr: 'Douleur\u00a0: {name} perd {n} de santé.',
  },
  'tamper_hex': {
    AppLanguage.en: 'Hex',
    AppLanguage.fr: 'Maléfice',
  },
  'tamper_hex_desc': {
    AppLanguage.en:
        'on the party\'s next roll, the best die that lands is rolled again at once (a Steady face holds).',
    AppLanguage.fr:
        'au prochain lancer du groupe, le meilleur dé tombé est aussitôt relancé (une face Stable tient bon).',
  },
  'tamper_silence': {
    AppLanguage.en: 'Silence',
    AppLanguage.fr: 'Silence',
  },
  'tamper_silence_desc': {
    AppLanguage.en:
        'next round, your Skill faces do nothing (a skill set on a plain face plays that face instead).',
    AppLanguage.fr:
        'à la manche suivante, vos faces de compétence ne font rien (une compétence posée sur une face simple joue cette face à la place).',
  },
  'tamper_curse': {
    AppLanguage.en: 'Curse',
    AppLanguage.fr: 'Malédiction',
  },
  'tamper_curse_desc': {
    AppLanguage.en:
        'one face of the target\'s die becomes a Pain face for the rest of the fight.',
    AppLanguage.fr:
        'une face du dé de la cible devient une face de Douleur pour le reste du combat.',
  },
  'tamper_mirror': {
    AppLanguage.en: 'Mirror',
    AppLanguage.fr: 'Miroir',
  },
  'tamper_mirror_desc': {
    AppLanguage.en: 'hits back with the party\'s best blow of the round.',
    AppLanguage.fr: 'renvoie le meilleur coup du groupe de cette manche.',
  },
  'telegraph_category_tamper': {
    AppLanguage.en: 'Tampers with your dice',
    AppLanguage.fr: 'Trafique vos dés',
  },
  'tamper_hex_laid': {
    AppLanguage.en: 'Your best die will be rolled again on your next throw.',
    AppLanguage.fr: 'Votre meilleur dé sera relancé à votre prochain lancer.',
  },
  'tamper_silence_laid': {
    AppLanguage.en: 'Your Skill faces will do nothing next round.',
    AppLanguage.fr:
        'Vos faces de compétence ne feront rien à la prochaine manche.',
  },
  'tamper_curse_laid': {
    AppLanguage.en:
        '{name}\'s {face} face is cursed: it now strikes with Pain.',
    AppLanguage.fr:
        'La face {face} de {name} est maudite\u00a0: elle frappe désormais avec Douleur.',
  },
  'tamper_hex_sprung': {
    AppLanguage.en: 'Hex: {name}\'s {from} is rolled again: {to}.',
    AppLanguage.fr: 'Maléfice\u00a0: {from} de {name} est relancé\u00a0: {to}.',
  },
  'silenced_face_label': {
    AppLanguage.en: 'Silenced',
    AppLanguage.fr: 'Réduite au silence',
  },
  'silence_round_note': {
    AppLanguage.en: 'Silence: your Skill faces do nothing this round.',
    AppLanguage.fr:
        'Silence\u00a0: vos faces de compétence ne font rien cette manche.',
  },
  'cursed_face_note': {
    AppLanguage.en:
        'Cursed: this face strikes with Pain for the rest of the fight.',
    AppLanguage.fr:
        'Maudite\u00a0: cette face frappe avec Douleur pour le reste du combat.',
  },
  'steady_kept_note': {
    AppLanguage.en: 'Steady: this face stays put through the rerolls.',
    AppLanguage.fr:
        'Stable\u00a0: cette face reste en place pendant les relances.',
  },
  'nudges_label': {
    AppLanguage.en: 'Nudges',
    AppLanguage.fr: 'Coups de pouce',
  },
  'nudge_hint': {
    AppLanguage.en:
        'Luck: long-press a landed die to turn it to its opposite face.',
    AppLanguage.fr:
        'Chance\u00a0: appui long sur un dé tombé pour le tourner sur sa face opposée.',
  },
  'nudge_button': {
    AppLanguage.en: 'Nudge to {face} ({n} left)',
    AppLanguage.fr: 'Pousser sur {face} (reste {n})',
  },
  'nudge_log': {
    AppLanguage.en: 'Nudge: {name}\'s die turns from {from} to {to}.',
    AppLanguage.fr:
        'Coup de pouce\u00a0: le dé de {name} passe de {from} à {to}.',
  },
  'smith_hone': {
    AppLanguage.en: 'Hone',
    AppLanguage.fr: 'Affûter',
  },
  'smith_hone_desc': {
    AppLanguage.en:
        '+1 to an Attack, Guard or Heal face (three times at most).',
    AppLanguage.fr:
        '+1 à une face d’attaque, de garde ou de soin (trois fois au plus).',
  },
  'smith_temper': {
    AppLanguage.en: 'Temper',
    AppLanguage.fr: 'Tremper',
  },
  'smith_temper_desc': {
    AppLanguage.en: 'Give an Attack face an element.',
    AppLanguage.fr: 'Donner un élément à une face d’attaque.',
  },
  'smith_inscribe': {
    AppLanguage.en: 'Inscribe',
    AppLanguage.fr: 'Graver',
  },
  'smith_inscribe_desc': {
    AppLanguage.en:
        'Carve a keyword into the face (one per face; a new one replaces it).',
    AppLanguage.fr:
        'Graver un mot-clé sur la face (un par face\u00a0; un nouveau le remplace).',
  },
  'smith_recast': {
    AppLanguage.en: 'Recast',
    AppLanguage.fr: 'Refondre',
  },
  'smith_recast_desc': {
    AppLanguage.en:
        'Turn an Attack, Guard or Heal face into another of the three. It keeps its number, up to the die\'s best face of the new kind.',
    AppLanguage.fr:
        'Changer une face d’attaque, de garde ou de soin en une autre des trois. Elle garde son nombre, sans dépasser la meilleure face de ce type sur le dé.',
  },
  'smith_title': {
    AppLanguage.en: 'Dice smithing',
    AppLanguage.fr: 'Forge des dés',
  },
  'smith_hint': {
    AppLanguage.en:
        'The work stays on the die: a companion\'s die keeps it too, separately from your own copy of the same die.',
    AppLanguage.fr:
        'Le travail reste sur le dé\u00a0: le dé d’un compagnon le garde aussi, séparément de votre exemplaire du même dé.',
  },
  'smith_open_button': {
    AppLanguage.en: 'Smith dice',
    AppLanguage.fr: 'Forger les dés',
  },
  'smith_pick_face': {
    AppLanguage.en: 'Tap a face to work on it.',
    AppLanguage.fr: 'Touchez une face pour la travailler.',
  },
  'smith_cost_label': {
    AppLanguage.en: 'Cost',
    AppLanguage.fr: 'Coût',
  },
  'smith_trophy_label': {
    AppLanguage.en: 'trophy',
    AppLanguage.fr: 'trophée',
  },
  'smith_done': {
    AppLanguage.en: 'The Hammersmith worked the face: {work}.',
    AppLanguage.fr: 'Le Maître-forgeron a travaillé la face\u00a0: {work}.',
  },
  'smith_nothing': {
    AppLanguage.en: 'Nothing more can be done to this face.',
    AppLanguage.fr: 'Rien de plus ne peut être fait sur cette face.',
  },
  'smith_worked_label': {
    AppLanguage.en: 'Worked',
    AppLanguage.fr: 'Travaillée',
  },
  'die_keywords_label': {
    AppLanguage.en: 'Keywords',
    AppLanguage.fr: 'Mots-clés',
  },
  'lose_ally_id': {
    AppLanguage.en: 'Companion lost for good (id, or * for the first active)',
    AppLanguage.fr:
        'Compagnon perdu pour de bon (id, ou * pour le premier actif)',
  },
  'achievement_unlocked_prefix': {
    AppLanguage.en: 'Achievement unlocked',
    AppLanguage.fr: 'Haut fait débloqué',
  },
  'achievements_title': {
    AppLanguage.en: 'Achievements',
    AppLanguage.fr: 'Hauts faits'
  },
  'achievements_progress_label': {
    AppLanguage.en: 'Unlocked',
    AppLanguage.fr: 'Débloqués'
  },
  'failed_to_load_achievements': {
    AppLanguage.en: 'Failed to load achievements',
    AppLanguage.fr: 'Échec du chargement des hauts faits',
  },
  'potion_full_health': {
    AppLanguage.en: 'You are at full health: the potion stays in the bag.',
    AppLanguage.fr:
        'Votre santé est au plus haut\u00a0: la potion reste dans le sac.',
  },
  'drink_potion_prefix': {
    AppLanguage.en: 'You drink a potion and recover',
    AppLanguage.fr: 'Vous buvez une potion et récupérez',
  },
  'drink_antidote_prefix': {
    AppLanguage.en: 'You drink the antidote. Your afflictions fade.',
    AppLanguage.fr: "Vous buvez l’antidote. Vos afflictions se dissipent.",
  },
  'victory_prefix': {
    AppLanguage.en: 'Victory!',
    AppLanguage.fr: 'Victoire\u00a0!'
  },
  'loot_label': {AppLanguage.en: 'loot', AppLanguage.fr: 'butin'},
  'defeat_message': {
    AppLanguage.en: 'You are overwhelmed, but crawl away to recover.',
    AppLanguage.fr:
        'Vous êtes submergé, mais parvenez à ramper pour vous rétablir.',
  },
  'fight_prefix': {AppLanguage.en: 'Fight', AppLanguage.fr: 'Combat'},
  'scaled_to_level': {
    AppLanguage.en: 'scaled to level',
    AppLanguage.fr: 'ajusté au niveau'
  },
  'your_equipment_prefix': {
    AppLanguage.en: 'Your equipment',
    AppLanguage.fr: 'Votre équipement'
  },
  'equipped_die_label': {
    AppLanguage.en: 'Equipped Die',
    AppLanguage.fr: 'Dé équipé'
  },
  'no_die_equipped': {
    AppLanguage.en: 'No die equipped',
    AppLanguage.fr: 'Aucun dé équipé'
  },
  'equip_die_hint': {
    AppLanguage.en: 'Equip a die from Inventory before fighting.',
    AppLanguage.fr: "Équipez un dé depuis l’Inventaire avant de combattre.",
  },
  'enter_battle_button': {
    AppLanguage.en: 'Enter Battle',
    AppLanguage.fr: 'Entrer au combat'
  },
  'you_label': {AppLanguage.en: 'You', AppLanguage.fr: 'Vous'},
  'victory_return_button': {
    AppLanguage.en: 'Victory! Return',
    AppLanguage.fr: 'Victoire\u00a0! Retour'
  },
  'retreat_button': {
    AppLanguage.en: 'Retreat',
    AppLanguage.fr: 'Battre en retraite'
  },
  'defeat_continue_button': {
    AppLanguage.en: 'Face what comes',
    AppLanguage.fr: 'Affronter la suite'
  },
  // The colossus fights (the page under the die): what the kept die will do.
  'colossus_strike': {AppLanguage.en: 'Strike', AppLanguage.fr: 'Frappe'},
  'roll_dice_button': {
    AppLanguage.en: 'Roll Dice',
    AppLanguage.fr: 'Lancer le dé'
  },
  'reroll_button': {AppLanguage.en: 'Reroll', AppLanguage.fr: 'Relancer'},
  'confirm_roll_button': {
    AppLanguage.en: 'Confirm',
    AppLanguage.fr: 'Confirmer'
  },
  'skill_label': {AppLanguage.en: 'Skill', AppLanguage.fr: 'Compétence'},
  'rolling_label': {
    AppLanguage.en: 'Rolling…',
    AppLanguage.fr: 'Lancer en cours…'
  },
  // The new fight page's potion: the first tap names it, the second drinks.
  // The new fight page's line after the foes' turn: "Jaguar: 7, blocked 3".
  'simple_struck_blocked': {
    AppLanguage.en: 'blocked {n}',
    AppLanguage.fr: 'bloqué {n}',
  },
  'simple_struck_dodged': {
    AppLanguage.en: 'You dodged {name}',
    AppLanguage.fr: 'Vous avez esquivé {name}',
  },
  'simple_struck_blow': {AppLanguage.en: 'Blow', AppLanguage.fr: 'Coup'},
  'simple_struck_heavy': {
    AppLanguage.en: 'Heavy blow',
    AppLanguage.fr: 'Coup lourd',
  },
  // The word under the die when a face does several things.
  // The new dice's empty face (rules 28; Narrative's words): the fight's word
  // under the die, the face's name on the die, the line where a skill goes.
  'fight_face_empty': {
    AppLanguage.en: 'Empty face',
    AppLanguage.fr: 'Face vide',
  },
  'die_face_empty': {
    AppLanguage.en: 'Empty',
    AppLanguage.fr: 'Vide',
  },
  'tower_place_empty': {
    AppLanguage.en: 'Nothing is lost: the empty face takes it.',
    AppLanguage.fr: 'Rien n’est perdu\u00a0: la face vide l’accueille.',
  },
  'simple_word_empty': {
    AppLanguage.en: 'Empty: nothing happens',
    AppLanguage.fr: 'Vide\u00a0: rien ne se passe',
  },
  'simple_word_hits': {
    AppLanguage.en: 'hits {n}',
    AppLanguage.fr: 'frappe {n}'
  },
  'simple_word_heals': {
    AppLanguage.en: 'heals {n}',
    AppLanguage.fr: 'soigne {n}',
  },
  'simple_word_guards': {
    AppLanguage.en: 'guards {n}',
    AppLanguage.fr: 'garde {n}',
  },
  // The sum behind the word: a tap on it.
  // The parts of the number under the die (a tap on it), one line each.
  'simple_part_face': {AppLanguage.en: 'Face', AppLanguage.fr: 'Face'},
  'simple_part_skill': {AppLanguage.en: 'Skill', AppLanguage.fr: 'Compétence'},
  'simple_part_you': {AppLanguage.en: 'You', AppLanguage.fr: 'Vous'},
  'simple_part_gear': {AppLanguage.en: 'Gear', AppLanguage.fr: 'Équipement'},
  'simple_part_bonuses': {AppLanguage.en: 'Bonuses', AppLanguage.fr: 'Bonus'},
  'simple_part_calling': {
    AppLanguage.en: 'Calling',
    AppLanguage.fr: 'Vocation'
  },
  'simple_part_weak': {
    AppLanguage.en: 'Foe\u2019s weakness',
    AppLanguage.fr: 'Faiblesse ennemie',
  },
  'simple_part_armour': {
    AppLanguage.en: 'Foe\u2019s armour',
    AppLanguage.fr: 'Armure ennemie',
  },
  'simple_sum_line': {
    AppLanguage.en:
        '{face} on the face + {rest} from your rank, gear and bonuses',
    AppLanguage.fr:
        '{face} sur la face + {rest} de votre rang, équipement et bonus',
  },
  'simple_cannot_read': {
    AppLanguage.en: 'Perception too low to read its next blow.',
    AppLanguage.fr: 'Perception trop faible pour lire son prochain coup.',
  },
  // In the Tower and the Descent a foe's next move is always told, unless
  // one of these hides it: what a tap on its "?" says.
  'intent_hidden_fog': {
    AppLanguage.en: 'The fog hides its next move.',
    AppLanguage.fr: 'Le brouillard cache son prochain coup.',
  },
  'intent_hidden_ambush': {
    AppLanguage.en: 'Ambush: its move is hidden this first round.',
    AppLanguage.fr:
        'Embuscade\u00a0: son coup est caché pendant la première manche.',
  },
  // A keen eye (Perception over the foe's guile) reads it all the same.
  'intent_seen_fog': {
    AppLanguage.en: '(Your keen eye reads it through the fog.)',
    AppLanguage.fr: '(Votre œil perçant le lit à travers le brouillard.)',
  },
  'intent_seen_dark': {
    AppLanguage.en: '(Your keen eye reads it in the dark.)',
    AppLanguage.fr: '(Votre œil perçant le lit dans l’obscurité.)',
  },
  'intent_hidden_dark': {
    AppLanguage.en: 'Too dark to read its next move.',
    AppLanguage.fr: 'Trop sombre pour lire son prochain coup.',
  },
  'simple_struck_crit': {
    AppLanguage.en: 'critical',
    AppLanguage.fr: 'critique',
  },
  'simple_struck_many': {
    AppLanguage.en: '{n} foes',
    AppLanguage.fr: '{n} ennemis',
  },
  // The foes' turn in words (the new page's block).
  'simple_ev_guards': {
    AppLanguage.en: '{name} guards ({n})',
    AppLanguage.fr: '{name} se garde ({n})',
  },
  'simple_ev_broken': {
    AppLanguage.en: '{name}\u2019s heavy blow is broken',
    AppLanguage.fr: 'Le coup lourd de {name} est brisé',
  },
  'simple_ev_stunned': {
    AppLanguage.en: '{name} is stunned: its blow is lost',
    AppLanguage.fr: '{name} est étourdi\u00a0: son coup est perdu',
  },
  'simple_ev_tick': {
    AppLanguage.en: '{status}: {name} \u2212{n}',
    AppLanguage.fr: '{status}\u00a0: {name} \u2212{n}',
  },
  'simple_ev_guards_one': {
    AppLanguage.en: 'Guards ({n})',
    AppLanguage.fr: 'Se garde ({n})',
  },
  'simple_ev_broken_one': {
    AppLanguage.en: 'Its heavy blow is broken',
    AppLanguage.fr: 'Son coup lourd est brisé',
  },
  'simple_ev_stunned_one': {
    AppLanguage.en: 'Stunned: its blow is lost',
    AppLanguage.fr: 'Étourdi\u00a0: son coup est perdu',
  },
  'simple_ev_tick_one': {
    AppLanguage.en: '{status}: \u2212{n}',
    AppLanguage.fr: '{status}\u00a0: \u2212{n}',
  },
  'simple_legend_next': {
    AppLanguage.en:
        'The foe\u2019s next blow: its mark and its damage. Tap it to see what it is.',
    AppLanguage.fr:
        'Le prochain coup de l\u2019ennemi\u00a0: sa marque et ses dégâts. Touchez-le pour voir ce que c\u2019est.',
  },
  'simple_hurry_hint': {
    AppLanguage.en: 'Tap to hurry',
    AppLanguage.fr: 'Touchez pour accélérer',
  },
  'simple_aim_hint': {
    AppLanguage.en: 'Tap a foe to aim',
    AppLanguage.fr: 'Touchez un ennemi pour viser',
  },
  'simple_tap_again_drink': {
    AppLanguage.en: 'Tap again to drink',
    AppLanguage.fr: 'Touchez encore pour boire',
  },
  'potion_button_prefix': {AppLanguage.en: 'Potion', AppLanguage.fr: 'Potion'},
  'new_tag': {AppLanguage.en: 'New', AppLanguage.fr: 'Nouveau'},
  'spells_button_label': {AppLanguage.en: 'Spells', AppLanguage.fr: 'Sorts'},
  // The Drawer's own word (callingLabelKeys).
  'spells_button_label_mage': {
    AppLanguage.en: 'Spells',
    AppLanguage.fr: 'Sorts',
  },
  'spell_needs_label': {AppLanguage.en: 'needs', AppLanguage.fr: 'faut'},
  'drawer_starters_title': {
    AppLanguage.en: 'First spells',
    AppLanguage.fr: 'Premiers sorts',
  },
  // A Drawer's line one drop of ink short, paid in health (Open Nib).
  'spell_blood_cost': {
    AppLanguage.en: '\u2212{n} health',
    AppLanguage.fr: '\u2212{n} de santé',
  },
  'drawer_starter_ready': {AppLanguage.en: 'ready', AppLanguage.fr: 'prêt'},
  'drawer_starter_used': {
    AppLanguage.en: 'spent this round',
    AppLanguage.fr: 'épuisé ce tour',
  },
  'drawer_starters_label': {
    AppLanguage.en: 'FIRST STROKES',
    AppLanguage.fr: 'PREMIERS TRAITS',
  },
  'drawer_starter_kind': {
    AppLanguage.en: 'First spell, once a round',
    AppLanguage.fr: 'Premier sort, une fois par tour',
  },
  'drawer_starter_brimming_hand': {
    AppLanguage.en: 'Full Nib',
    AppLanguage.fr: 'Plume pleine',
  },
  'drawer_starter_brimming_hand_tip': {
    AppLanguage.en:
        'Once a round, a pour that leaves the well a drop or two short of full tops it up.',
    AppLanguage.fr:
        'Une fois par tour, un versement qui laisse l’encrier à une goutte ou deux du plein l’emplit.',
  },
  'drawer_starter_open_vein': {
    AppLanguage.en: 'Open Nib',
    AppLanguage.fr: 'Plume ouverte',
  },
  'drawer_starter_open_vein_tip': {
    AppLanguage.en:
        'Once a round, a spell one drop short is paid in blood instead: the old ink, never your last health.',
    AppLanguage.fr:
        'Une fois par tour, un sort auquel il manque une goutte se paie en sang, l’encre d’autrefois, jamais votre dernière santé.',
  },
  'drawer_starter_two_hands': {
    AppLanguage.en: 'Both Hands',
    AppLanguage.fr: 'Les deux mains',
  },
  'drawer_starter_two_hands_tip': {
    AppLanguage.en:
        'Once a round, a spell of another element than your last one this fight costs a drop less (never under one).',
    AppLanguage.fr:
        'Une fois par tour, un sort d’un autre élément que votre dernier sort de ce combat coûte une goutte de moins (jamais sous une).',
  },
  'rime_passives_label': {
    AppLanguage.en: 'PASSIVES',
    AppLanguage.fr: 'PASSIFS'
  },
  'rime_brittle': {
    AppLanguage.en: 'Brittle Page',
    AppLanguage.fr: 'Page cassante',
  },
  'rime_brittle_tip': {
    AppLanguage.en: 'A Frozen foe takes more from every hit of yours.',
    AppLanguage.fr: 'Un ennemi gelé subit davantage de chacun de vos coups.',
  },
  'rime_bite': {AppLanguage.en: 'Hoar Nib', AppLanguage.fr: 'Plume de givre'},
  'rime_bite_tip': {
    AppLanguage.en: 'Your spells hit harder for each Chill on their target.',
    AppLanguage.fr:
        'Vos sorts frappent plus fort pour chaque Froid sur leur cible.',
  },
  'rime_glass_shards': {
    AppLanguage.en: 'Splintered Rule',
    AppLanguage.fr: 'Règle brisée',
  },
  'rime_glass_shards_tip': {
    AppLanguage.en:
        'When your hit shatters a Frozen foe, the others take half of it.',
    AppLanguage.fr:
        'Quand votre coup brise un ennemi gelé, les autres en subissent la moitié.',
  },
  'rime_absolute_zero': {
    AppLanguage.en: 'The Last Spell',
    AppLanguage.fr: 'Le dernier sort',
  },
  'rime_absolute_zero_tip': {
    AppLanguage.en:
        'Once a fight, when enough Chill has been laid: every foe that can freeze is Frozen (not bosses).',
    AppLanguage.fr:
        'Une fois par combat, quand assez de Froid est posé\u00a0: tout ennemi qui peut geler est gelé (pas les boss).',
  },
  'rime_passive_unlocked': {
    AppLanguage.en: 'Hairline passive · from Tower floor',
    AppLanguage.fr: 'Passif du trait fin · à partir de l’étage',
  },
  'pool_full': {AppLanguage.en: 'FULL', AppLanguage.fr: 'PLEIN'},
  'pool_over': {AppLanguage.en: 'BLOT', AppLanguage.fr: 'PÂTÉ'},
  // The round's spill once the pool is back under the top (Narrative's words).
  'pool_spilt': {
    AppLanguage.en: 'blotted +{n} this round',
    AppLanguage.fr: 'pâté +{n} ce tour',
  },
  'pool_dry': {AppLanguage.en: 'DRY', AppLanguage.fr: 'À SEC'},
  'pool_empty': {AppLanguage.en: 'BLANK', AppLanguage.fr: 'BLANC'},
  'pool_need': {AppLanguage.en: 'need', AppLanguage.fr: 'faut'},
  'frost_label': {AppLanguage.en: 'FROST', AppLanguage.fr: 'GIVRE'},
  'frost_melted': {
    AppLanguage.en: 'FROST MELTED',
    AppLanguage.fr: 'GIVRE FONDU'
  },
  'frost_frozen': {AppLanguage.en: 'FROZEN', AppLanguage.fr: 'GELÉ'},
  'mana_label': {AppLanguage.en: 'Mana', AppLanguage.fr: 'Mana'},
  // The Drawer's own word (callingLabelKeys).
  'mana_label_mage': {AppLanguage.en: 'Ink', AppLanguage.fr: 'Encre'},
  'spells_label': {AppLanguage.en: 'Spells', AppLanguage.fr: 'Sorts'},
  // The Drawer's own word (callingLabelKeys).
  'spells_label_mage': {AppLanguage.en: 'Spells', AppLanguage.fr: 'Sorts'},
  'spell_known_label': {
    AppLanguage.en: 'Already known',
    AppLanguage.fr: 'Déjà connu',
  },
  'spell_profession_only_prefix': {
    AppLanguage.en: 'Only for a',
    AppLanguage.fr: 'Réservé à la classe',
  },
  'spell_learned_prefix': {
    AppLanguage.en: 'Learned',
    AppLanguage.fr: 'Appris\u00a0:',
  },
  'round_label': {AppLanguage.en: 'Round', AppLanguage.fr: 'Manche'},
  // The Tower's automatic first roll (F8's A): the stamp, the setting.
  'fight_auto_rolled': {
    AppLanguage.en: 'Round {n} · rolled',
    AppLanguage.fr: 'Manche {n} · lancée',
  },
  'fight_auto_rolling': {
    AppLanguage.en: 'Rolling…',
    AppLanguage.fr: 'Lancement…',
  },
  'fight_auto_roll_hint': {
    AppLanguage.en: 'Your dice roll themselves; keep or reroll.',
    AppLanguage.fr: 'Vos dés se lancent seuls\u00a0: gardez ou relancez.',
  },
  // The riskier gamble, a trial switch (Core, 3 December 2026).
  'tower_risky_gamble_setting_title': {
    AppLanguage.en: 'Tower: riskier gamble (trial)',
    AppLanguage.fr: 'Tour\u00a0: pari plus risqué (essai)',
  },
  'tower_risky_gamble_setting_desc': {
    AppLanguage.en:
        'A face-down card goes bad about one time in three, not one in five. Applies from the next climb.',
    AppLanguage.fr:
        'Une carte face cachée tourne mal environ une fois sur trois, et non une sur cinq. S’applique dès la prochaine ascension.',
  },
  // Presence, a trial switch (Core, 3 December 2026), and the Charisma
  // stat's fight line (English draft; Narrative rewords).
  'tower_presence_setting_title': {
    AppLanguage.en: 'Tower: Presence (trial)',
    AppLanguage.fr: 'Tour\u00a0: Prestance (essai)',
  },
  'tower_presence_setting_desc': {
    AppLanguage.en:
        'Your Charisma unnerves ordinary foes: they lose heart sooner and may flee. Never wardens or bosses. Applies from the next climb.',
    AppLanguage.fr:
        'Votre Charisme intimide les adversaires ordinaires\u00a0: ils perdent courage plus tôt et peuvent fuir. Jamais les gardiens ni les boss. S’applique dès la prochaine ascension.',
  },
  // The coin sink, a trial switch (Core, 3 December 2026).
  'tower_coin_sink_setting_title': {
    AppLanguage.en: 'Tower: more to buy (trial)',
    AppLanguage.fr: 'Tour\u00a0: plus à acheter (essai)',
  },
  'tower_coin_sink_setting_desc': {
    AppLanguage.en:
        'Stalls sell a second and third boon, and the late stores hone a die face. Applies from the next climb.',
    AppLanguage.fr:
        'Les étals vendent une deuxième et une troisième faveur, et les boutiques du haut affûtent une face de dé. S’applique dès la prochaine ascension.',
  },
  // Builds and pace, four trial switches (Core, 4 December 2026; English
  // and French drafts, Narrative rewords).
  'tower_mage_mana_setting_title': {
    AppLanguage.en: 'Tower: Drawer starts with ink (trial)',
    AppLanguage.fr: 'Tour\u00a0: le Dessinateur débute avec de l’encre (essai)',
  },
  'tower_mage_mana_setting_desc': {
    AppLanguage.en:
        'In the early floors, the Drawer opens each fight with ink for one spell instead of none. Applies from the next climb.',
    AppLanguage.fr:
        'Aux premiers étages, le Dessinateur ouvre chaque combat avec de quoi lancer un sort, au lieu de rien. S’applique dès la prochaine ascension.',
  },
  'tower_early_die_setting_title': {
    AppLanguage.en: 'Tower: second die sooner (trial)',
    AppLanguage.fr: 'Tour\u00a0: deuxième dé plus tôt (essai)',
  },
  'tower_early_die_setting_desc': {
    AppLanguage.en:
        'In the early floors, a Level Up hand offers a new die while you carry only one. Applies from the next climb.',
    AppLanguage.fr:
        'Aux premiers étages, une main de niveau propose un nouveau dé tant que vous n’en portez qu’un. S’applique dès la prochaine ascension.',
  },
  'tower_one_stat_card_setting_title': {
    AppLanguage.en: 'Tower: one stat card a hand (trial)',
    AppLanguage.fr: 'Tour\u00a0: une carte de caractéristique par main (essai)',
  },
  'tower_one_stat_card_setting_desc': {
    AppLanguage.en:
        'A Level Up hand shows at most one “+1 to a stat” card; the rest are skills. Applies from the next climb.',
    AppLanguage.fr:
        'Une main de niveau contient au plus une carte «\u00a0+1 à une caractéristique\u00a0»\u00a0; les autres sont des compétences. S’applique dès la prochaine ascension.',
  },
  'tower_short_wardens_setting_title': {
    AppLanguage.en: 'Tower: shorter Warden fights (trial)',
    AppLanguage.fr: 'Tour\u00a0: combats de gardien plus courts (essai)',
  },
  'tower_short_wardens_setting_desc': {
    AppLanguage.en:
        'Wardens have less health, so their fights end sooner. Applies from the next climb.',
    AppLanguage.fr:
        'Les gardiens ont moins de vie\u00a0: leurs combats finissent plus tôt. S’applique dès la prochaine ascension.',
  },
  'tower_blow_cap_setting_title': {
    AppLanguage.en: 'Tower: gentler early blows (trial)',
    AppLanguage.fr: 'Tour\u00a0: coups adoucis au début (essai)',
  },
  'tower_blow_cap_setting_desc': {
    AppLanguage.en:
        'On the first floors, no single blow from a foe can take more than a set share of your health, so one bad roll does not end the climb. Applies from the next climb.',
    AppLanguage.fr:
        'Aux premiers étages, aucun coup d’un adversaire ne peut prendre plus d’une part fixe de votre santé\u00a0: un mauvais jet ne met pas fin à l’ascension. S’applique dès la prochaine ascension.',
  },
  'tower_skill_face_setting_title': {
    AppLanguage.en: 'Tower: choose a new skill\'s face (trial)',
    AppLanguage.fr:
        'Tour\u00a0: choisir la face d’une nouvelle compétence (essai)',
  },
  'tower_calm_first_setting_title': {
    AppLanguage.en: 'Tower: a plain first fight (trial)',
    AppLanguage.fr: 'Tour\u00a0: un premier combat ordinaire (essai)',
  },
  'tower_calm_first_setting_desc': {
    AppLanguage.en:
        'The first fight of a climb is a plain one: no ambush, no Elite, no affix, no event. An ambush after it goes straight to its fight, with only your die and gear to choose. Applies from the next climb.',
    AppLanguage.fr:
        'Le premier combat d’une ascension est ordinaire\u00a0: ni embuscade, ni Élite, ni affixe, ni événement. Une embuscade ensuite mène droit à son combat, seuls le dé et l’équipement à choisir. S’applique dès la prochaine ascension.',
  },
  'tower_foe_real_dice_setting_title': {
    AppLanguage.en: 'Tower: the foes roll their own dice',
    AppLanguage.fr: 'Tour\u00a0: les ennemis lancent leurs propres dés',
  },
  'tower_foe_real_dice_setting_desc': {
    AppLanguage.en:
        'Each foe throws its own die, as you do, and the face decides its turn: an attack, a skill, a guard or a heal. Applies from the next climb.',
    AppLanguage.fr:
        'Chaque ennemi lance son propre dé, comme vous, et la face décide de son tour\u00a0: une attaque, une compétence, une garde ou un soin. S’applique dès la prochaine ascension.',
  },
  'tower_clans_open_setting_title': {
    AppLanguage.en: 'Tower: clans from your hero (trial)',
    AppLanguage.fr: 'Tour\u00a0: les clans selon votre héros (essai)',
  },
  'tower_clans_open_setting_desc': {
    AppLanguage.en:
        'Every clan is open: a climb meets the clans behind your people and your calling, as in the story, and none is bought with marks. Applies from the next climb.',
    AppLanguage.fr:
        'Tous les clans sont ouverts\u00a0: une ascension rencontre les clans qui soutiennent votre peuple et votre vocation, comme dans l’histoire, et aucun ne s’achète avec des marques. S’applique dès la prochaine ascension.',
  },
  'tower_skill_face_setting_desc': {
    AppLanguage.en:
        'A new skill goes on the face of your die you choose; the skill it replaces is lost for the climb. Applies from the next climb.',
    AppLanguage.fr:
        'Une nouvelle compétence va sur la face de votre dé que vous choisissez\u00a0; celle qu’elle remplace est perdue pour l’ascension. S’applique dès la prochaine ascension.',
  },
  // The step "Place your new skill" (UX, 5 December 2026; English and French
  // drafts, Narrative has the final words).
  // The ribbon on the face the new skill goes on, at every size.
  'tower_place_new': {AppLanguage.en: 'NEW', AppLanguage.fr: 'NOUVELLE'},
  'tower_place_title': {
    AppLanguage.en: 'Place your new skill',
    AppLanguage.fr: 'Placez votre nouvelle compétence',
  },
  'tower_place_hint': {
    AppLanguage.en:
        'Tap a face to put it there. Locked faces keep their skill.',
    AppLanguage.fr:
        'Touchez une face pour l’y placer. Les faces verrouillées gardent leur compétence.',
  },
  'tower_place_confirm': {
    AppLanguage.en: 'Place it here',
    AppLanguage.fr: 'La placer ici',
  },
  'tower_place_decide': {
    AppLanguage.en: 'Let the die decide',
    AppLanguage.fr: 'Laisser le dé décider',
  },
  'tower_place_keep': {
    AppLanguage.en: 'Keep my die as it is',
    AppLanguage.fr: 'Garder mon dé tel quel',
  },
  'tower_place_keep_note': {
    AppLanguage.en: 'The new skill is lost too.',
    AppLanguage.fr: 'La nouvelle compétence est perdue aussi.',
  },
  'tower_place_replaced': {
    AppLanguage.en: 'Face {n} is replaced',
    AppLanguage.fr: 'La face {n} est remplacée',
  },
  'tower_place_lost': {
    AppLanguage.en: '{what} is lost for the rest of the climb.',
    AppLanguage.fr: 'Vous perdez {what} pour le reste de l’ascension.',
  },
  // A climb begun before TowerRun.dieKeeps: another skill the choice pushes off (#1795).
  'tower_place_pushed': {
    AppLanguage.en: 'Also off the die: {what}.',
    AppLanguage.fr: 'Quitte aussi le dé\u00a0: {what}.',
  },
  // After tower_place_lost when the face holds a Bastion Carver's Slam
  // (#1902): the face the Slam moves to.
  'tower_place_slam_moves': {
    AppLanguage.en: '{skill} moves to face {n}.',
    AppLanguage.fr: '{skill} passe sur la face {n}.',
  },
  // After tower_place_lost on a Guard or Mana face: the skill's power there.
  'tower_place_channeled': {
    AppLanguage.en: 'The skill works at {n}% here.',
    AppLanguage.fr: 'La compétence agit à {n}\u00a0% ici.',
  },
  'tower_place_open': {
    AppLanguage.en: 'Face {n} is open: nothing is lost.',
    AppLanguage.fr: 'La face {n} est libre\u00a0: rien n’est perdu.',
  },
  'tower_place_locked': {
    AppLanguage.en: 'Locked: the die’s own skill.',
    AppLanguage.fr: 'Verrouillée\u00a0: la compétence propre du dé.',
  },
  // Heat and coins earlier, two trial switches (Core, 4 December 2026;
  // English and French drafts, Narrative rewords).
  'tower_early_embers_setting_title': {
    AppLanguage.en: 'Tower: Embers sooner (trial)',
    AppLanguage.fr: 'Tour\u00a0: Braises plus tôt (essai)',
  },
  'tower_early_embers_setting_desc': {
    AppLanguage.en:
        'Beating the first boss opens Embers, the first Heat, and not only a win at the top. Applies from the next climb.',
    AppLanguage.fr:
        'Vaincre le premier boss ouvre les Braises, la première Chaleur, et pas seulement une victoire au sommet. S’applique dès la prochaine ascension.',
  },
  'tower_cheap_merchant_setting_title': {
    AppLanguage.en: 'Tower: cheaper early stalls (trial)',
    AppLanguage.fr: 'Tour\u00a0: étals moins chers au début (essai)',
  },
  'tower_cheap_merchant_setting_desc': {
    AppLanguage.en:
        'In the early floors, merchants sell salves and potions for much less. Applies from the next climb.',
    AppLanguage.fr:
        'Aux premiers étages, les marchands vendent baumes et potions bien moins cher. S’applique dès la prochaine ascension.',
  },
  // Fresher doors and Bargains, two trial switches (Core, 4 December 2026;
  // English and French drafts, Narrative rewords).
  'tower_fresh_bargains_setting_title': {
    AppLanguage.en: 'Tower: new Bargain characters (trial)',
    AppLanguage.fr: 'Tour\u00a0: nouveaux personnages de marché (essai)',
  },
  'tower_fresh_bargains_setting_desc': {
    AppLanguage.en:
        'A Bargain can be one of six characters, each with its own deal. Applies from the next climb.',
    AppLanguage.fr:
        'Un marché peut être conclu avec l’un de six personnages, chacun avec son propre marché. S’applique dès la prochaine ascension.',
  },
  'tower_fresh_doors_setting_title': {
    AppLanguage.en: 'Tower: fresher doors (trial)',
    AppLanguage.fr: 'Tour\u00a0: portes renouvelées (essai)',
  },
  'tower_fresh_doors_setting_desc': {
    AppLanguage.en:
        'Two new doors (the Shrine and the Cache), no Rest at full health, and more varied early forks. Applies from the next climb.',
    AppLanguage.fr:
        'Deux nouvelles portes (l’Oratoire et la Cachette), pas de Repos à pleine santé, et des premières bifurcations plus variées. S’applique dès la prochaine ascension.',
  },
  // Calling mastery (tower_mastery.dart): the trial's Settings row, then
  // Narrative's words (docs/proposals/tower-mastery-text.md): each calling's
  // titles (ranks 1 to 5), its sidegrade die and line (rank 2), its epithet
  // (rank 3), rank 4's look and the end screen's new-rank line.
  'tower_death_title': {
    AppLanguage.en: 'You died',
    AppLanguage.fr: 'Vous avez péri',
  },
  'tower_death_generic_1': {
    AppLanguage.en: 'The stair won. It usually does.',
    AppLanguage.fr: 'L’escalier a gagné. Il gagne souvent.',
  },
  'tower_death_generic_2': {
    AppLanguage.en: 'You will be remembered. Briefly. By the stair.',
    AppLanguage.fr: 'On se souviendra de vous. Un peu. L’escalier, surtout.',
  },
  'tower_death_generic_3': {
    AppLanguage.en: 'That was a choice. Not a good one.',
    AppLanguage.fr: 'C’était un choix. Pas le bon.',
  },
  'tower_death_generic_4': {
    AppLanguage.en: 'Somewhere, a landing sighs with relief.',
    AppLanguage.fr: 'Quelque part, un palier soupire de soulagement.',
  },
  'tower_death_generic_5': {
    AppLanguage.en: 'Death, unimpressed, files you under « again ».',
    AppLanguage.fr: 'La mort, blasée, vous range sous «\u00a0encore\u00a0».',
  },
  'tower_death_generic_6': {
    AppLanguage.en: 'You found the one thing the Tower always delivers.',
    AppLanguage.fr: 'Vous avez trouvé ce que la Tour livre toujours.',
  },
  'tower_death_person_1': {
    AppLanguage.en: 'A person did this. On purpose. Rude.',
    AppLanguage.fr: 'Quelqu’un l’a fait. Exprès. Quelle grossièreté.',
  },
  'tower_death_person_2': {
    AppLanguage.en: 'Outdone by someone who goes to work in a Tower.',
    AppLanguage.fr: 'Quelqu’un d’ici a eu raison de vous. Presque un collègue.',
  },
  'tower_death_beast_1': {
    AppLanguage.en: 'Eaten, to a fairly standard recipe.',
    AppLanguage.fr:
        'Une recette plutôt classique, et vous en étiez l’ingrédient.',
  },
  'tower_death_beast_2': {
    AppLanguage.en: 'Bested by something with fewer opinions than you.',
    AppLanguage.fr:
        'Une bête avec moins d’opinions que vous a eu le dernier mot.',
  },
  'tower_death_undead_1': {
    AppLanguage.en: 'The dead are patient. You were not.',
    AppLanguage.fr: 'Les morts sont patients. Vous, non.',
  },
  'tower_death_undead_2': {
    AppLanguage.en: 'Now you queue with the rest of the dead.',
    AppLanguage.fr: 'Voilà\u00a0: vous faites la queue avec les morts.',
  },
  'tower_death_construct_1': {
    AppLanguage.en: 'Beaten by something that never lived. Insult added.',
    AppLanguage.fr:
        'Ce qui n’a jamais vécu a eu raison de vous\u00a0: l’injure en prime.',
  },
  'tower_death_void_1': {
    AppLanguage.en: 'The Void took you, and did not even say thanks.',
    AppLanguage.fr: 'Le Néant a pris, sans même un merci.',
  },
  'tower_death_angel_1': {
    AppLanguage.en: 'Smitten, politely, from above.',
    AppLanguage.fr: 'Un châtiment poli, venu d’en haut.',
  },
  'tower_death_demon_1': {
    AppLanguage.en: 'Felled by the Pit. It will tell its friends.',
    AppLanguage.fr: 'La Fosse a eu raison de vous. Elle le dira à ses amis.',
  },
  'tower_death_giant_1': {
    AppLanguage.en: 'It was large. You were in the way.',
    AppLanguage.fr: 'Il était grand. Vous étiez sur son chemin.',
  },
  'tower_death_fire_1': {
    AppLanguage.en: 'Cooked, and not to anyone’s taste.',
    AppLanguage.fr: 'La cuisson était à point. Personne n’en voulait.',
  },
  'tower_death_ice_1': {
    AppLanguage.en: 'Chilled to a stop. The stair was cold anyway.',
    AppLanguage.fr:
        'Le froid a eu le dernier mot, sur un escalier déjà glacial.',
  },
  'tower_death_water_1': {
    AppLanguage.en: 'Drowning on a staircase: almost an achievement.',
    AppLanguage.fr: 'Se noyer dans un escalier\u00a0: presque un exploit.',
  },
  'tower_death_earth_1': {
    AppLanguage.en: 'A stone. That was all it took.',
    AppLanguage.fr: 'Un caillou. C’est tout ce qu’il a fallu.',
  },
  'tower_death_wind_1': {
    AppLanguage.en: 'The wind struck you from the stair like a bad idea.',
    AppLanguage.fr:
        'Le vent a rayé votre nom de l’escalier, comme une mauvaise idée.',
  },
  'tower_death_light_1': {
    AppLanguage.en: 'Far too bright an end for the Tower.',
    AppLanguage.fr: 'Une fin bien trop lumineuse pour la Tour.',
  },
  'tower_death_voidel_1': {
    AppLanguage.en: 'The Void is tidy: nothing left to sweep.',
    AppLanguage.fr: 'Le Néant est ordonné\u00a0: il n’y a rien à balayer.',
  },
  'tower_death_electric_1': {
    AppLanguage.en: 'A spark, a jump, and nothing.',
    AppLanguage.fr: 'Une étincelle, un sursaut, puis plus rien.',
  },
  'tower_death_physical_1': {
    AppLanguage.en: 'Nothing exotic: a good old blow.',
    AppLanguage.fr: 'Rien d’exotique\u00a0: un bon vieux coup.',
  },
  'tower_death_poison_1': {
    AppLanguage.en: 'The poison took its time. So did you, to notice.',
    AppLanguage.fr: 'Le poison a pris son temps. Vous aussi, pour comprendre.',
  },
  'tower_death_hex_1': {
    AppLanguage.en: 'A Hex did the rest, in no hurry.',
    AppLanguage.fr: 'Un mauvais sort a fait le reste, sans se presser.',
  },
  'tower_death_early_1': {
    AppLanguage.en: 'So low in the Tower the stair felt embarrassed for you.',
    AppLanguage.fr: 'Si bas dans la Tour que l’escalier a eu honte pour vous.',
  },
  'tower_death_early_2': {
    AppLanguage.en: 'The Tower had barely started. So had you.',
    AppLanguage.fr: 'La Tour commençait à peine. Vous aussi.',
  },
  'tower_death_early_3': {
    AppLanguage.en: 'A short climb, but a sincere one.',
    AppLanguage.fr: 'Une courte ascension, mais sincère.',
  },
  'tower_death_mid_1': {
    AppLanguage.en: 'Halfway to something. Not quite anything.',
    AppLanguage.fr: 'À mi-chemin de quelque chose. Pas tout à fait.',
  },
  'tower_death_mid_2': {
    AppLanguage.en: 'The Middle Halls keep their guests.',
    AppLanguage.fr: 'Les Salles du milieu gardent leurs hôtes.',
  },
  'tower_death_top_1': {
    AppLanguage.en: 'So close to the Crown you could smell the draught.',
    AppLanguage.fr: 'Si près de la Couronne qu’on en sentait le courant d’air.',
  },
  'tower_death_top_2': {
    AppLanguage.en: 'The view up here is wonderful. For the stair.',
    AppLanguage.fr: 'De là-haut, la vue est superbe. Pour l’escalier.',
  },
  'tower_death_warden_1': {
    AppLanguage.en: 'The warden did what wardens do. Professionally.',
    AppLanguage.fr: 'Le gardien a fait son métier. Proprement.',
  },
  'tower_death_warden_2': {
    AppLanguage.en: 'Wardens ask for a word. You offered a die.',
    AppLanguage.fr: 'Les gardiens demandent un mot. Vous avez offert un dé.',
  },
  'tower_death_boss_1': {
    AppLanguage.en: 'What stood between you and the top had the last word.',
    AppLanguage.fr:
        'Ce qui se tenait entre vous et le sommet a eu le dernier mot.',
  },
  'tower_death_boss_2': {
    AppLanguage.en: 'The Crown asked you to leave. Firmly.',
    AppLanguage.fr: 'La Couronne vous a demandé de partir. Fermement.',
  },
  'tower_mastery_setting_title': {
    AppLanguage.en: 'Tower: calling mastery (trial)',
    AppLanguage.fr: 'Tour\u00a0: maîtrise de la vocation (essai)',
  },
  'tower_clan_rank_setting_title': {
    AppLanguage.en: 'Tower: clan rank (trial)',
    AppLanguage.fr: 'Tour\u00a0: rang de clan (essai)',
  },
  'tower_clan_rank_setting_desc': {
    AppLanguage.en:
        'Each clan’s favour gives it a rank: its people greet you, its guardian listens, its Bargain costs less, and you may start sworn to it. Favour is counted even while this is off. Applies from the next climb.',
    AppLanguage.fr:
        'La faveur de chaque clan lui donne un rang\u00a0: ses gens vous saluent, son gardien vous écoute, son marché coûte moins cher, et vous pouvez commencer en lui ayant juré fidélité. La faveur compte même quand ceci est désactivé. S’applique dès la prochaine ascension.',
  },
  'tower_mastery_setting_desc': {
    AppLanguage.en:
        'Each calling earns mastery as it climbs; its ranks open titles and, at rank 2, a second die. Mastery is counted even while this is off. Applies from the next climb.',
    AppLanguage.fr:
        'Chaque vocation gagne de la maîtrise en grimpant ; ses rangs ouvrent des titres et, au rang 2, un second dé. La maîtrise compte même quand ceci est désactivé. S’applique dès la prochaine ascension.',
  },
  'tower_mastery_title_warrior_1': {
    AppLanguage.en: 'Sword-hand',
    AppLanguage.fr: 'Main d’épée',
  },
  'tower_mastery_title_warrior_2': {
    AppLanguage.en: 'Shield-bearer',
    AppLanguage.fr: 'Porte-bouclier',
  },
  'tower_mastery_title_warrior_3': {
    AppLanguage.en: 'Blade of the Stair',
    AppLanguage.fr: 'Lame de l’escalier',
  },
  'tower_mastery_title_warrior_4': {
    AppLanguage.en: 'Wall of the Landing',
    AppLanguage.fr: 'Rempart du palier',
  },
  'tower_mastery_title_warrior_5': {
    AppLanguage.en: 'The Unbroken',
    AppLanguage.fr: 'L’Inébranlable',
  },
  'tower_mastery_title_mage_1': {
    AppLanguage.en: 'Spark-bearer',
    AppLanguage.fr: 'Porte-étincelle',
  },
  'tower_mastery_title_mage_2': {
    AppLanguage.en: 'Voice of Ash',
    AppLanguage.fr: 'Voix de cendre',
  },
  'tower_mastery_title_mage_3': {
    AppLanguage.en: 'Flame-weaver',
    AppLanguage.fr: 'Tisse-flamme',
  },
  'tower_mastery_title_mage_4': {
    AppLanguage.en: 'Scribe of Embers',
    AppLanguage.fr: 'Scribe des braises',
  },
  'tower_mastery_title_mage_5': {
    AppLanguage.en: 'Keeper of the Last Flame',
    AppLanguage.fr: 'Garde de la dernière flamme',
  },
  'tower_mastery_title_rogue_1': {
    AppLanguage.en: 'Light Fingers',
    AppLanguage.fr: 'Doigts légers',
  },
  'tower_mastery_title_rogue_2': {
    AppLanguage.en: 'Shadow-step',
    AppLanguage.fr: 'Pas d’ombre',
  },
  'tower_mastery_title_rogue_3': {
    AppLanguage.en: 'Staircase Wit',
    AppLanguage.fr: 'Esprit d’escalier',
  },
  'tower_mastery_title_rogue_4': {
    AppLanguage.en: 'Knife in the Dark',
    AppLanguage.fr: 'Lame dans le noir',
  },
  'tower_mastery_title_rogue_5': {
    AppLanguage.en: 'Ghost of the Stair',
    AppLanguage.fr: 'Fantôme de l’escalier',
  },
  'tower_mastery_title_cleric_1': {
    AppLanguage.en: 'Lamp-bearer',
    AppLanguage.fr: 'Porte-lumignon',
  },
  'tower_mastery_title_cleric_2': {
    AppLanguage.en: 'Hand of Mending',
    AppLanguage.fr: 'Main de guérison',
  },
  'tower_mastery_title_cleric_3': {
    AppLanguage.en: 'Voice of the Quiet Hours',
    AppLanguage.fr: 'Voix des heures calmes',
  },
  'tower_mastery_title_cleric_4': {
    AppLanguage.en: 'Refuge of the Faint',
    AppLanguage.fr: 'Refuge des faibles',
  },
  'tower_mastery_title_cleric_5': {
    AppLanguage.en: 'Light of the Stair',
    AppLanguage.fr: 'Lumière de l’escalier',
  },
  'tower_mastery_title_ranger_1': {
    AppLanguage.en: 'Eye of the Trail',
    AppLanguage.fr: 'Œil de la piste',
  },
  'tower_mastery_title_ranger_2': {
    AppLanguage.en: 'Waymarker',
    AppLanguage.fr: 'Pose-jalons',
  },
  'tower_mastery_title_ranger_3': {
    AppLanguage.en: 'Arrow of the Stair',
    AppLanguage.fr: 'Flèche de l’escalier',
  },
  'tower_mastery_title_ranger_4': {
    AppLanguage.en: 'Long Sight',
    AppLanguage.fr: 'Longue-vue',
  },
  'tower_mastery_title_ranger_5': {
    AppLanguage.en: 'Hawk of the Heights',
    AppLanguage.fr: 'Faucon des cimes',
  },
  'tower_mastery_die_warrior': {
    AppLanguage.en: 'Edge Die',
    AppLanguage.fr: 'Dé du tranchant',
  },
  'tower_mastery_die_warrior_line': {
    AppLanguage.en:
        'Fewer guards, more edge: the same weight, cut another way.',
    AppLanguage.fr:
        'Moins de gardes, plus de tranchant\u00a0: même poids, taillé autrement.',
  },
  'tower_mastery_die_mage': {
    AppLanguage.en: 'Inkwell Die',
    AppLanguage.fr: 'Dé de l’encrier',
  },
  'tower_mastery_die_mage_line': {
    AppLanguage.en: 'The apprentice’s die, dipped: less ward, more spark.',
    AppLanguage.fr:
        'Le dé de l’apprenti, trempé\u00a0: moins de garde, plus d’étincelle.',
  },
  'tower_mastery_die_rogue': {
    AppLanguage.en: 'Loaded Die',
    AppLanguage.fr: 'Dé pipé',
  },
  'tower_mastery_die_rogue_line': {
    AppLanguage.en:
        'It lands where you meant it to, more often than the table likes.',
    AppLanguage.fr:
        'Il tombe où vous l’aviez voulu, plus souvent que la table ne l’aime.',
  },
  'tower_mastery_die_cleric': {
    AppLanguage.en: 'Censer Die',
    AppLanguage.fr: 'Dé de l’encensoir',
  },
  'tower_mastery_die_cleric_line': {
    AppLanguage.en: 'Smoke before blows: warding first, strikes after.',
    AppLanguage.fr:
        'La fumée avant les coups\u00a0: parer d’abord, frapper ensuite.',
  },
  'tower_mastery_die_ranger': {
    AppLanguage.en: 'Waymark Die',
    AppLanguage.fr: 'Dé du jalon',
  },
  'tower_mastery_die_ranger_line': {
    AppLanguage.en: 'It marks the way: a steadier throw for a longer road.',
    AppLanguage.fr:
        'Il marque le chemin\u00a0: un jet plus sûr pour une route plus longue.',
  },
  'tower_mastery_epithet_warrior': {
    AppLanguage.en: 'Who held the landing',
    AppLanguage.fr: 'Qui a tenu le palier',
  },
  'tower_mastery_epithet_mage': {
    AppLanguage.en: 'Who kept a flame',
    AppLanguage.fr: 'Qui a gardé une flamme',
  },
  'tower_mastery_epithet_rogue': {
    AppLanguage.en: 'Who left no trace',
    AppLanguage.fr: 'Qui n’a laissé aucune trace',
  },
  'tower_mastery_epithet_cleric': {
    AppLanguage.en: 'Who sat with the faint',
    AppLanguage.fr: 'Qui a veillé les faibles',
  },
  'tower_mastery_epithet_ranger': {
    AppLanguage.en: 'Who read the trail',
    AppLanguage.fr: 'Qui a lu la piste',
  },
  // v2.10.157: the mastery screens' own lines (drafts; Narrative rewords).
  'tower_mastery_tab': {
    AppLanguage.en: '{calling} mastery',
    AppLanguage.fr: 'Maîtrise\u00a0: {calling}',
  },
  'tower_mastery_earned': {
    AppLanguage.en: '+{n} mastery points',
    AppLanguage.fr: '+{n} points de maîtrise',
  },
  'tower_mastery_earned_one': {
    AppLanguage.en: '+1 mastery point',
    AppLanguage.fr: '+1 point de maîtrise',
  },
  'tower_mastery_seal': {
    AppLanguage.en: 'Rank {n}',
    AppLanguage.fr: 'Rang {n}',
  },
  'tower_mastery_next': {
    AppLanguage.en: 'Next: rank {n}  ·  {have} / {need}',
    AppLanguage.fr: 'Suivant\u00a0: rang {n}  ·  {have} / {need}',
  },
  'tower_mastery_top': {
    AppLanguage.en: 'The top rank',
    AppLanguage.fr: 'Le rang suprême',
  },
  'tower_mastery_strip': {
    AppLanguage.en: 'RANK {n}  ·  {title}',
    AppLanguage.fr: 'RANG {n}  ·  {title}',
  },
  'tower_mastery_strip_none': {
    AppLanguage.en: 'NO RANK YET',
    AppLanguage.fr: 'AUCUN RANG POUR L’INSTANT',
  },
  'tower_mastery_die_won': {
    AppLanguage.en: 'A second starting die opens: the {name}.',
    AppLanguage.fr: 'Un second dé de départ s’ouvre\u00a0: le {name}.',
  },
  'tower_mastery_die_heading': {
    AppLanguage.en: 'Starting die',
    AppLanguage.fr: 'Dé de départ',
  },
  'tower_mastery_die_in_bag': {
    AppLanguage.en: 'In your bag from the first floor.',
    AppLanguage.fr: 'Dans votre sac dès le premier étage.',
  },
  'tower_mastery_die_locked': {
    AppLanguage.en: 'Rank {n}  ·  {pts} points',
    AppLanguage.fr: 'Rang {n}  ·  {pts} points',
  },
  'tower_mastery_look_locked': {
    AppLanguage.en: 'Weapon accent  ·  rank {n}  ·  {pts} points',
    AppLanguage.fr: 'Éclat d’arme  ·  rang {n}  ·  {pts} points',
  },
  'tower_mastery_look_open': {
    AppLanguage.en: 'Weapon accent',
    AppLanguage.fr: 'Éclat d’arme',
  },
  'tower_mastery_look_unlocked': {
    AppLanguage.en: 'A new look is yours: weapon and banner.',
    AppLanguage.fr: 'Un nouvel aspect est à vous\u00a0: arme et bannière.',
  },
  'tower_mastery_rank_line': {
    AppLanguage.en: '{calling}: {title}',
    AppLanguage.fr: '{calling}\u00a0: {title}',
  },
  // Clan rank (Narrative's words, docs/proposals/tower-mastery-text.md part 2):
  // read by the clan rank PR.
  'tower_clan_rank_1': {
    AppLanguage.en: 'Known Face',
    AppLanguage.fr: 'Visage connu',
  },
  'tower_clan_rank_2': {
    AppLanguage.en: 'Trusted Hand',
    AppLanguage.fr: 'Main sûre',
  },
  'tower_clan_rank_3': {
    AppLanguage.en: 'Friend',
    AppLanguage.fr: 'Proche',
  },
  'tower_clan_rank_4': {
    AppLanguage.en: 'Kin',
    AppLanguage.fr: 'Des nôtres',
  },
  'tower_clan_rank_5': {
    AppLanguage.en: 'Honoured Guest',
    AppLanguage.fr: 'Hôte d’honneur',
  },
  'tower_clan_title_dominion': {
    AppLanguage.en: 'Hand of the Lantern',
    AppLanguage.fr: 'Main de la Lanterne',
  },
  'tower_clan_title_vigil': {
    AppLanguage.en: 'Open Eye',
    AppLanguage.fr: 'Œil ouvert',
  },
  'tower_clan_title_compact': {
    AppLanguage.en: 'Asked-For Blade',
    AppLanguage.fr: 'Lame demandée',
  },
  'tower_clan_title_mire': {
    AppLanguage.en: 'Guest of the Fen',
    AppLanguage.fr: 'Hôte du marais',
  },
  'tower_clan_title_crows': {
    AppLanguage.en: 'Keyholder',
    AppLanguage.fr: 'Porte-clefs',
  },
  'tower_clan_title_penitents': {
    AppLanguage.en: 'Bearer of Ash',
    AppLanguage.fr: 'Porte-cendre',
  },
  // The clans' full two-word names, their mottos and the card type words
  // (user decisions of 6 December 2026; Narrative; docs/proposals/tower-clan-names.md).
  'tower_clan_full_dominion': {
    AppLanguage.en: 'Lantern Dominion',
    AppLanguage.fr: 'Domaine de la Lanterne',
  },
  'tower_clan_full_vigil': {
    AppLanguage.en: 'Grey Vigil',
    AppLanguage.fr: 'Veille grise',
  },
  'tower_clan_full_compact': {
    AppLanguage.en: 'Cinder Compact',
    AppLanguage.fr: 'Pacte des cendres',
  },
  'tower_clan_full_mire': {
    AppLanguage.en: 'Mire Courts',
    AppLanguage.fr: 'Cours du marais',
  },
  'tower_clan_full_crows': {
    AppLanguage.en: 'Salt Crows',
    AppLanguage.fr: 'Corneilles de sel',
  },
  'tower_clan_full_penitents': {
    AppLanguage.en: 'Ashen Penitents',
    AppLanguage.fr: 'Pénitents de cendre',
  },
  'tower_clan_motto_dominion': {
    AppLanguage.en: 'One flame, one law',
    AppLanguage.fr: 'Une flamme, une loi',
  },
  'tower_clan_motto_vigil': {
    AppLanguage.en: 'We do not look away',
    AppLanguage.fr: 'Nous ne détournons pas le regard',
  },
  'tower_clan_motto_compact': {
    AppLanguage.en: 'Asked for, and why',
    AppLanguage.fr: 'Demandé, et pourquoi',
  },
  'tower_clan_motto_mire': {
    AppLanguage.en: 'Courtesy first',
    AppLanguage.fr: 'La courtoisie d’abord',
  },
  'tower_clan_motto_crows': {
    AppLanguage.en: 'Every door has a price',
    AppLanguage.fr: 'Chaque porte a son prix',
  },
  'tower_clan_motto_penitents': {
    AppLanguage.en: 'Carry what you must',
    AppLanguage.fr: 'Portez ce qu’il faut',
  },
  'tower_card_type_skill': {
    AppLanguage.en: 'Skill',
    AppLanguage.fr: 'Compétence',
  },
  'tower_card_type_upgrade': {
    AppLanguage.en: 'Upgrade',
    AppLanguage.fr: 'Amélioration',
  },
  'tower_card_type_die': {
    AppLanguage.en: 'Die',
    AppLanguage.fr: 'Dé',
  },
  'tower_card_type_sign': {
    AppLanguage.en: 'Sign',
    AppLanguage.fr: 'Signe',
  },
  'tower_card_type_object': {
    AppLanguage.en: 'Object',
    AppLanguage.fr: 'Objet',
  },
  'tower_card_type_title': {
    AppLanguage.en: 'Title',
    AppLanguage.fr: 'Titre',
  },
  'tower_card_type_stat': {
    AppLanguage.en: 'Stat',
    AppLanguage.fr: 'Stat',
  },
  'tower_greet_dominion_merchant_1': {
    AppLanguage.en:
        'The Lamp knows your face. Browse; the law is the same for all.',
    AppLanguage.fr:
        'La Lanterne connaît votre visage. Regardez\u00a0: la loi est la même pour tous.',
  },
  'tower_greet_dominion_merchant_3': {
    AppLanguage.en:
        'The Lamp counts you among its own. I keep the clean cloth for you.',
    AppLanguage.fr:
        'La Lanterne vous compte parmi les siens. Je garde le linge propre pour vous.',
  },
  'tower_greet_dominion_merchant_5': {
    AppLanguage.en:
        'The Lantern’s honoured guest. Take what you need; the Ledger will understand.',
    AppLanguage.fr:
        'L’hôte d’honneur de la Lanterne. Prenez ce qu’il vous faut\u00a0; le Registre comprendra.',
  },
  'tower_greet_dominion_guardian_1': {
    AppLanguage.en: 'I know you. Speak, and keep it short.',
    AppLanguage.fr: 'Je vous connais. Parlez, et faites court.',
  },
  'tower_greet_dominion_guardian_3': {
    AppLanguage.en: 'You carry the Lamp’s good word. Say what brings you.',
    AppLanguage.fr:
        'Vous portez la bonne parole de la Lanterne. Dites ce qui vous amène.',
  },
  'tower_greet_dominion_guardian_5': {
    AppLanguage.en:
        'Pass, honoured guest. The stair is yours, and the Writ with it.',
    AppLanguage.fr:
        'Passez, hôte d’honneur. L’escalier est à vous, et le Mandat avec.',
  },
  'tower_greet_dominion_bargain_1': {
    AppLanguage.en: 'Your page is in the ledger. It is a short one.',
    AppLanguage.fr: 'Votre page est dans le registre. Elle est courte.',
  },
  'tower_greet_dominion_bargain_3': {
    AppLanguage.en: 'Your page grows. I rule the lines gently for you.',
    AppLanguage.fr: 'Votre page s’allonge. Je tire les lignes avec douceur.',
  },
  'tower_greet_dominion_bargain_5': {
    AppLanguage.en:
        'Yours is the page I keep open. I enter nothing without asking.',
    AppLanguage.fr:
        'Votre page est celle que je garde ouverte. Je n’y inscris rien sans demander.',
  },
  'tower_greet_vigil_merchant_1': {
    AppLanguage.en: 'The Watch saw you pass. Take your time; we are awake.',
    AppLanguage.fr:
        'La Veille vous a vu passer. Prenez votre temps\u00a0; nous sommes éveillés.',
  },
  'tower_greet_vigil_merchant_3': {
    AppLanguage.en:
        'Friends of the Watch pay what they can. Rest your eyes here.',
    AppLanguage.fr:
        'Les proches de la Veille paient ce qu’ils peuvent. Reposez vos yeux ici.',
  },
  'tower_greet_vigil_merchant_5': {
    AppLanguage.en:
        'The Watch’s honoured guest. Nothing here is counted against you.',
    AppLanguage.fr:
        'L’hôte d’honneur de la Veille. Rien ici n’est compté contre vous.',
  },
  'tower_greet_vigil_guardian_1': {
    AppLanguage.en: 'We do not look away. State your business.',
    AppLanguage.fr:
        'Nous ne détournons pas le regard. Dites ce qui vous amène.',
  },
  'tower_greet_vigil_guardian_3': {
    AppLanguage.en: 'The Watch has your measure. Speak freely.',
    AppLanguage.fr: 'La Veille a pris votre mesure. Parlez librement.',
  },
  'tower_greet_vigil_guardian_5': {
    AppLanguage.en: 'Pass. The long watch is yours as much as ours.',
    AppLanguage.fr:
        'Passez. La longue veille est la vôtre autant que la nôtre.',
  },
  'tower_greet_compact_merchant_1': {
    AppLanguage.en: 'A blade is asked for here, not sold. What do you ask?',
    AppLanguage.fr:
        'On demande une lame ici, on ne l’achète pas. Que demandez-vous\u00a0?',
  },
  'tower_greet_compact_merchant_3': {
    AppLanguage.en: 'We know your hands. Ask, and ask again.',
    AppLanguage.fr: 'Nous connaissons vos mains. Demandez, et demandez encore.',
  },
  'tower_greet_compact_merchant_5': {
    AppLanguage.en:
        'The Compact has asked your name. Take what you ask; no one will ask why.',
    AppLanguage.fr:
        'Le Pacte a demandé votre nom. Prenez ce que vous demandez\u00a0; personne ne demandera pourquoi.',
  },
  'tower_greet_compact_guardian_1': {
    AppLanguage.en: 'Why should I let you by?',
    AppLanguage.fr: 'Pourquoi vous laisserais-je passer\u00a0?',
  },
  'tower_greet_compact_guardian_3': {
    AppLanguage.en: 'You have asked well. Ask me again; I will answer.',
    AppLanguage.fr:
        'Vous avez bien demandé. Demandez-moi encore\u00a0; je répondrai.',
  },
  'tower_greet_compact_guardian_5': {
    AppLanguage.en: 'No one asks why you pass. Go on.',
    AppLanguage.fr: 'Personne ne demande pourquoi vous passez. Allez.',
  },
  'tower_greet_compact_bargain_1': {
    AppLanguage.en: 'He signs: I know your hand.',
    AppLanguage.fr: 'Il signe\u00a0: je connais votre main.',
  },
  'tower_greet_compact_bargain_3': {
    AppLanguage.en: 'He signs: your hand is steady. Ask what you will.',
    AppLanguage.fr:
        'Il signe\u00a0: votre main est sûre. Demandez ce que vous voulez.',
  },
  'tower_greet_compact_bargain_5': {
    AppLanguage.en: 'He signs a word for you, and it is the word for anvil.',
    AppLanguage.fr: 'Il signe un mot pour vous, et c’est celui de l’enclume.',
  },
  'tower_greet_mire_merchant_1': {
    AppLanguage.en: 'The fen remembers a visitor. Sit; I will pour.',
    AppLanguage.fr:
        'Le marais se souvient des visiteurs. Asseyez-vous\u00a0; je vous sers.',
  },
  'tower_greet_mire_merchant_3': {
    AppLanguage.en:
        'You have kept faith with the fen. The price is only courtesy.',
    AppLanguage.fr:
        'Vous avez tenu parole envers le marais. Le prix n’est que de la courtoisie.',
  },
  'tower_greet_mire_merchant_5': {
    AppLanguage.en:
        'A guest of the Courts. The fen returns what it took, and a little more.',
    AppLanguage.fr:
        'L’hôte des Cours du Marais. Le marais rend ce qu’il a pris, et un peu plus.',
  },
  'tower_greet_mire_guardian_1': {
    AppLanguage.en: 'Courtesy first. Then your business, if it is brief.',
    AppLanguage.fr:
        'La courtoisie d’abord. Puis vos affaires, si elles sont brèves.',
  },
  'tower_greet_mire_guardian_3': {
    AppLanguage.en:
        'The Courts know you. Speak; I will not be the first to break a word.',
    AppLanguage.fr:
        'Les Cours vous connaissent. Parlez\u00a0; je ne serai pas le premier à rompre ma parole.',
  },
  'tower_greet_mire_guardian_5': {
    AppLanguage.en: 'The Courts keep a chair for you. Pass, and be well.',
    AppLanguage.fr:
        'Les Cours gardent un siège pour vous. Passez, et portez-vous bien.',
  },
  'tower_greet_mire_bargain_1': {
    AppLanguage.en: 'A face I was told of. Delighted.',
    AppLanguage.fr: 'Un visage dont on m’a parlé. Enchanté.',
  },
  'tower_greet_mire_bargain_3': {
    AppLanguage.en: 'Our arrangements are older than your name. I enjoy them.',
    AppLanguage.fr:
        'Nos arrangements sont plus anciens que votre nom. J’y prends plaisir.',
  },
  'tower_greet_mire_bargain_5': {
    AppLanguage.en: 'For you I write in my second-finest hand.',
    AppLanguage.fr: 'Pour vous, j’écris de ma seconde plus belle main.',
  },
  'tower_greet_crows_merchant_1': {
    AppLanguage.en: 'A face I can price. Welcome.',
    AppLanguage.fr: 'Un visage que je sais chiffrer. Bienvenue.',
  },
  'tower_greet_crows_merchant_3': {
    AppLanguage.en:
        'For the house’s friends: the second price, and the first smile.',
    AppLanguage.fr:
        'Pour les proches de la maison\u00a0: le second prix, et le premier sourire.',
  },
  'tower_greet_crows_merchant_5': {
    AppLanguage.en: 'A key of your own, and the good shelf. Nothing is owed.',
    AppLanguage.fr: 'Une clef à vous, et le bon rayon. Rien n’est dû.',
  },
  'tower_greet_crows_guardian_1': {
    AppLanguage.en: 'Every door has a price. Yours I have not set.',
    AppLanguage.fr: 'Chaque porte a son prix. Le vôtre, je ne l’ai pas fixé.',
  },
  'tower_greet_crows_guardian_3': {
    AppLanguage.en: 'We have done business. Name it.',
    AppLanguage.fr: 'Nous avons fait affaire. Nommez-le.',
  },
  'tower_greet_crows_guardian_5': {
    AppLanguage.en:
        'The door is open. You are paid up, and no one will ask for more.',
    AppLanguage.fr:
        'La porte est ouverte. Vous êtes quitte, et personne ne réclamera davantage.',
  },
  'tower_greet_crows_bargain_1': {
    AppLanguage.en: 'I have your measure, to the cup.',
    AppLanguage.fr: 'J’ai votre mesure, à la coupe près.',
  },
  'tower_greet_crows_bargain_3': {
    AppLanguage.en: 'For you I fill the cup to the brim, and say nothing.',
    AppLanguage.fr:
        'Pour vous, je remplis la coupe à ras bord, et je ne dis rien.',
  },
  'tower_greet_crows_bargain_5': {
    AppLanguage.en: 'Take the ladle. I will keep the ledger honest.',
    AppLanguage.fr: 'Prenez la louche. Je tiendrai le registre honnête.',
  },
  'tower_greet_penitents_merchant_1': {
    AppLanguage.en: 'The ash knows you. Take what helps; carry what you must.',
    AppLanguage.fr:
        'La cendre vous connaît. Prenez ce qui aide\u00a0; portez ce qu’il faut.',
  },
  'tower_greet_penitents_merchant_3': {
    AppLanguage.en: 'You carry well. I will lighten the price.',
    AppLanguage.fr: 'Vous portez bien. J’allège le prix.',
  },
  'tower_greet_penitents_merchant_5': {
    AppLanguage.en: 'An honoured guest of the Ash. Here the burden is shared.',
    AppLanguage.fr:
        'Un hôte d’honneur de la Cendre. Ici, le fardeau se partage.',
  },
  'tower_greet_penitents_guardian_1': {
    AppLanguage.en: 'Say what you carry, and I will tell you what it weighs.',
    AppLanguage.fr:
        'Dites ce que vous portez, et je vous dirai ce que cela pèse.',
  },
  'tower_greet_penitents_guardian_3': {
    AppLanguage.en: 'I have seen you carry. Speak; I will listen.',
    AppLanguage.fr: 'Je vous ai vu porter. Parlez\u00a0; j’écouterai.',
  },
  'tower_greet_penitents_guardian_5': {
    AppLanguage.en: 'Pass. What you carry, we carry too.',
    AppLanguage.fr: 'Passez. Ce que vous portez, nous le portons aussi.',
  },
  'tower_greet_penitents_bargain_1': {
    AppLanguage.en: 'Come to the brazier. I know the cold that follows you.',
    AppLanguage.fr: 'Venez au brasero. Je connais le froid qui vous suit.',
  },
  'tower_greet_penitents_bargain_3': {
    AppLanguage.en: 'Your penance moves, they say. Warm yourself.',
    AppLanguage.fr: 'Votre pénitence avance, dit-on. Réchauffez-vous.',
  },
  'tower_greet_penitents_bargain_5': {
    AppLanguage.en: 'The brazier is yours tonight. I will keep the basin warm.',
    AppLanguage.fr: 'Le brasero est à vous ce soir. Je garde le bassin tiède.',
  },
  'tower_clan_rank_line': {
    AppLanguage.en: '{clan}: {rank}',
    AppLanguage.fr: '{clan}\u00a0: {rank}',
  },
  'tower_clan_parley_edge': {
    AppLanguage.en: 'They know your word: +{n}',
    AppLanguage.fr: 'On connaît votre parole\u00a0: +{n}',
  },
  'tower_clan_bargain_edge': {
    AppLanguage.en: 'A friend’s price: the cost is lower.',
    AppLanguage.fr: 'Prix de faveur\u00a0: le coût baisse.',
  },
  'tower_auto_roll_setting_title': {
    AppLanguage.en: 'Tower: roll for me',
    AppLanguage.fr: 'Tour\u00a0: lancer pour moi',
  },
  'tower_auto_roll_setting_desc': {
    AppLanguage.en:
        'Each round of a Tower fight opens with the dice rolled: keep them or reroll. Applies from the next climb.',
    AppLanguage.fr:
        'Chaque manche d’un combat de la Tour s’ouvre dés lancés\u00a0: gardez-les ou relancez. S’applique dès la prochaine ascension.',
  },
  'round_tip': {
    AppLanguage.en:
        'The round of the fight. From round {n} the Tide rises and every blow hits harder, the longer it lasts.',
    AppLanguage.fr:
        'La manche du combat. À partir de la manche {n}, la Marée monte et chaque coup frappe plus fort, plus le combat dure.',
  },
  'roll_hint': {
    AppLanguage.en: 'Roll the party’s dice, then keep or reroll.',
    AppLanguage.fr: 'Lancez les dés du groupe, puis gardez ou relancez.',
  },
  'die_keep_hint': {
    AppLanguage.en: 'Tap the die to keep it through a reroll.',
    AppLanguage.fr: 'Touchez le dé pour le garder à la relance.',
  },
  'lock_hint': {
    AppLanguage.en:
        'Tap a die to keep it through a reroll. Long-press for details.',
    AppLanguage.fr:
        'Touchez un dé pour le garder à la relance. Appui long pour les détails.',
  },
  'confirm_hint': {
    AppLanguage.en: 'Last roll: these faces resolve when you confirm.',
    AppLanguage.fr:
        'Dernier lancer\u00a0: ces faces s’appliquent à la confirmation.',
  },
  'preview_against_prefix': {
    AppLanguage.en: 'Against',
    AppLanguage.fr: 'Contre'
  },
  'preview_left_suffix': {AppLanguage.en: 'left', AppLanguage.fr: 'restants'},
  'preview_lethal_label': {AppLanguage.en: 'KO', AppLanguage.fr: 'KO'},
  'nobody_can_act_label': {
    AppLanguage.en: 'Nobody can act this round.',
    AppLanguage.fr: 'Personne ne peut agir ce tour-ci.',
  },
  'die_faces_label': {
    AppLanguage.en: 'Every face of this die',
    AppLanguage.fr: 'Toutes les faces de ce dé',
  },
  'intent_unknown_label': {
    AppLanguage.en: 'Intent unknown',
    AppLanguage.fr: 'Intention inconnue',
  },
  'intent_unknown_short': {
    AppLanguage.en: 'Unknown',
    AppLanguage.fr: 'Inconnue',
  },
  'intent_label': {
    AppLanguage.en: 'Next move',
    AppLanguage.fr: 'Prochain coup'
  },
  'intent_unknown_desc': {
    AppLanguage.en:
        'The party cannot read this enemy yet. More Perception than its Guile reveals who it will hit, then what with.',
    AppLanguage.fr:
        'Le groupe ne peut pas encore lire cet ennemi. Plus de Perception que sa Ruse révèle qui il frappera, puis avec quoi.',
  },
  'intent_target_you': {
    AppLanguage.en: 'It is about to go for you',
    AppLanguage.fr: 'Il s’apprête à vous viser',
  },
  'intent_target_prefix': {
    AppLanguage.en: 'It is about to go for',
    AppLanguage.fr: 'Il s’apprête à viser',
  },
  'fled_label': {AppLanguage.en: 'Fled', AppLanguage.fr: 'En fuite'},
  'battle_log_title': {
    AppLanguage.en: 'Battle log',
    AppLanguage.fr: 'Journal du combat',
  },
  'battle_log_empty': {
    AppLanguage.en: 'Nothing yet.',
    AppLanguage.fr: 'Rien pour l’instant.',
  },
  'hero_next_hits': {
    AppLanguage.en: 'Next hits',
    AppLanguage.fr: 'Prochains coups',
  },
  'no_spells_hint': {
    AppLanguage.en: 'No spells known -- spellbooks are sold in shops.',
    AppLanguage.fr: 'Aucun sort connu -- les grimoires se vendent en boutique.',
  },
  'no_spells_hint_mage': {
    AppLanguage.en: 'No spells known -- folios are sold in shops.',
    AppLanguage.fr: 'Aucun sort connu -- les folios se vendent en boutique.',
  },
  'cast_prefix': {AppLanguage.en: 'You cast', AppLanguage.fr: 'Vous lancez'},
  'recovers_word': {AppLanguage.en: 'recovers', AppLanguage.fr: 'récupère'},
  'gains_block_word': {AppLanguage.en: 'gains', AppLanguage.fr: 'gagne'},
  'cleansed_suffix': {
    AppLanguage.en: 'is cleansed of every affliction.',
    AppLanguage.fr: 'est purifié de toute affliction.',
  },
  'choose_target_title': {
    AppLanguage.en: 'Choose a target',
    AppLanguage.fr: 'Choisissez une cible',
  },
  'spell_effect_damage': {AppLanguage.en: 'Damage', AppLanguage.fr: 'Dégâts'},
  'spell_effect_heal': {AppLanguage.en: 'Heals', AppLanguage.fr: 'Soigne'},
  'spell_effect_block': {AppLanguage.en: 'Block', AppLanguage.fr: 'Blocage'},
  'spell_effect_status': {
    AppLanguage.en: 'Afflicts',
    AppLanguage.fr: 'Afflige'
  },
  'spell_effect_cleanse': {
    AppLanguage.en: 'Cleanses',
    AppLanguage.fr: 'Purifie'
  },
  'spell_target_enemy': {
    AppLanguage.en: 'one enemy',
    AppLanguage.fr: 'un ennemi'
  },
  'spell_target_all_enemies': {
    AppLanguage.en: 'every enemy',
    AppLanguage.fr: 'tous les ennemis'
  },
  'spell_target_ally': {
    AppLanguage.en: 'one party member',
    AppLanguage.fr: 'un membre du groupe'
  },
  'spell_target_party': {
    AppLanguage.en: 'the whole party',
    AppLanguage.fr: 'tout le groupe'
  },
  'spell_target_self': {
    AppLanguage.en: 'yourself',
    AppLanguage.fr: 'vous-même'
  },
  'cast_in_battle_hint': {
    AppLanguage.en:
        'Cast from the action bar during your turn in battle, like a potion.',
    AppLanguage.fr:
        "Lancés depuis la barre d’action pendant votre tour au combat, comme une potion.",
  },
  'known_label': {AppLanguage.en: 'Known', AppLanguage.fr: 'Connu'},
  'not_learned_label': {
    AppLanguage.en: 'Not learned yet',
    AppLanguage.fr: 'Pas encore appris',
  },
  'spellbook_sold_at_prefix': {
    AppLanguage.en: 'Spellbook sold at',
    AppLanguage.fr: 'Grimoire vendu à',
  },
  'spellbook_sold_at_prefix_mage': {
    AppLanguage.en: 'Folio sold at ',
    AppLanguage.fr: 'Folio vendu à',
  },
  'spellbook_not_sold': {
    AppLanguage.en: 'No shop sells this spellbook yet',
    AppLanguage.fr: 'Aucune boutique ne vend encore ce grimoire',
  },
  'spellbook_not_sold_mage': {
    AppLanguage.en: 'No shop sells this folio yet',
    AppLanguage.fr: 'Aucune boutique ne vend encore ce folio',
  },
  'effect_label': {AppLanguage.en: 'Effect', AppLanguage.fr: 'Effet'},
  'target_label': {AppLanguage.en: 'Target', AppLanguage.fr: 'Cible'},
  'right_now_label': {
    AppLanguage.en: 'Right now',
    AppLanguage.fr: 'Actuellement'
  },
  'where_to_learn_label': {
    AppLanguage.en: 'Where to learn',
    AppLanguage.fr: 'Où l’apprendre'
  },
  'mana_pool_label': {
    AppLanguage.en: 'Mana pool',
    AppLanguage.fr: 'Réserve de mana'
  },
  // The Drawer's own word (callingLabelKeys).
  'mana_pool_label_mage': {
    AppLanguage.en: 'Ink well',
    AppLanguage.fr: 'Encrier',
  },
  'mana_pool_desc': {
    AppLanguage.en:
        '4 plus half of your Intelligence or Wisdom, whichever is higher.',
    AppLanguage.fr:
        '4 plus la moitié de votre Intelligence ou de votre Sagesse, la plus haute des deux.',
  },
  // The Drawer's own word (callingLabelKeys).
  'mana_pool_desc_mage': {
    AppLanguage.en:
        '4 drops, plus half of your Intelligence or Wisdom, whichever is higher.',
    AppLanguage.fr:
        '4 gouttes, plus la moitié de votre Intelligence ou de votre Sagesse, la plus haute des deux.',
  },
  'status_poison_label': {AppLanguage.en: 'Poison', AppLanguage.fr: 'Poison'},
  'status_burn_label': {AppLanguage.en: 'Burn', AppLanguage.fr: 'Brûlure'},
  'status_chill_label': {AppLanguage.en: 'Chill', AppLanguage.fr: 'Froid'},
  'status_shock_label': {AppLanguage.en: 'Charge', AppLanguage.fr: 'Charge'},
  'status_frozen_label': {AppLanguage.en: 'Frozen', AppLanguage.fr: 'Gel'},
  'chill_tip': {
    AppLanguage.en:
        'Chilled ({n}): its hits are weaker. Enough chill freezes it, and it loses a turn; the chill fades a little each turn; Fire melts it.',
    AppLanguage.fr:
        'Transi ({n})\u00a0: ses coups sont plus faibles. Assez de froid le gèle et lui fait perdre un tour\u00a0; le froid s’atténue à chaque tour\u00a0; le Feu le fait fondre.',
  },
  'shock_tip': {
    AppLanguage.en:
        'Charged ({n}): once the charge is full it discharges, and it loses a turn; the charge fades a little each turn.',
    AppLanguage.fr:
        'Chargé ({n})\u00a0: quand la charge est pleine, elle se décharge et il perd un tour\u00a0; elle s’atténue à chaque tour.',
  },
  'frozen_tip': {
    AppLanguage.en:
        'Frozen: it loses its next turn. A physical blow shatters the ice and lands as a critical.',
    AppLanguage.fr:
        'Gelé\u00a0: il perd son prochain tour. Un coup physique brise la glace et frappe en critique.',
  },
  'status_shocked_label': {
    AppLanguage.en: 'Shocked',
    AppLanguage.fr: 'Électrisé'
  },
  'status_stun_phrase_one': {
    AppLanguage.en: 'stuns {n} turn',
    AppLanguage.fr: 'étourdit {n} tour'
  },
  'status_stun_phrase_many': {
    AppLanguage.en: 'stuns {n} turns',
    AppLanguage.fr: 'étourdit {n} tours'
  },
  'status_stun_label': {
    AppLanguage.en: 'Stun',
    AppLanguage.fr: 'Étourdissement'
  },
  'status_weaken_label': {
    AppLanguage.en: 'Weaken',
    AppLanguage.fr: 'Affaiblissement'
  },
  'mana_face_split_tip': {
    AppLanguage.en:
        '+{now} into the pool now, +{rest} more at confirm (your Wisdom, or a critical).',
    AppLanguage.fr:
        '+{now} dans la réserve tout de suite, +{rest} de plus à la confirmation (votre Sagesse, ou un critique).',
  },
  'mana_faces_note': {
    AppLanguage.en:
        'Mana faces on your dice refill the pool mid-fight; resting refills it fully.',
    AppLanguage.fr:
        'Les faces Mana de vos dés remplissent la réserve en combat\u00a0; le repos la remplit entièrement.',
  },
  'mana_faces_note_mage': {
    AppLanguage.en:
        'Ink faces on your dice refill the well mid-fight; resting refills it fully.',
    AppLanguage.fr:
        'Les faces Encre de vos dés remplissent l’encrier en combat\u00a0; le repos le remplit entièrement.',
  },
  'antidote_button_prefix': {
    AppLanguage.en: 'Antidote',
    AppLanguage.fr: 'Antidote',
  },
  'vfx_dodge_label': {
    AppLanguage.en: 'Dodge!',
    AppLanguage.fr: 'Esquive\u00a0!',
  },
  'vfx_gallery_title': {
    AppLanguage.en: 'Effects gallery',
    AppLanguage.fr: 'Galerie des effets',
  },
  'vfx_gallery_intro': {
    AppLanguage.en:
        'Plays each skill effect at each power. In a fight, the power comes from the skill: its rarity, its upgrades, how much of the target\'s health it takes, a critical, a boss. A mighty blow also shakes the screen.',
    AppLanguage.fr:
        'Joue chaque effet de compétence à chaque puissance. En combat, la puissance vient de la compétence\u00a0: sa rareté, ses améliorations, la part de vie de la cible qu’elle emporte, un critique, un boss. Un coup dévastateur fait aussi trembler l’écran.',
  },
  'vfx_gallery_hero': {
    AppLanguage.en: 'Hero',
    AppLanguage.fr: 'Héros',
  },
  'vfx_gallery_foe': {
    AppLanguage.en: 'Foe',
    AppLanguage.fr: 'Ennemi',
  },
  'vfx_gallery_power': {
    AppLanguage.en: 'Power',
    AppLanguage.fr: 'Puissance',
  },
  'vfx_gallery_particles': {
    AppLanguage.en: 'particles',
    AppLanguage.fr: 'particules',
  },
  'vfx_gallery_play': {
    AppLanguage.en: 'Play',
    AppLanguage.fr: 'Jouer',
  },
  'vfx_gallery_play_all': {
    AppLanguage.en: 'All four',
    AppLanguage.fr: 'Les quatre',
  },
  'vfx_gallery_element': {
    AppLanguage.en: 'Element',
    AppLanguage.fr: 'Élément',
  },
  'vfx_gallery_style': {
    AppLanguage.en: 'Style (tap to play)',
    AppLanguage.fr: 'Style (touchez pour jouer)',
  },
  'vfx_gallery_skill': {
    AppLanguage.en: 'A real skill',
    AppLanguage.fr: 'Une vraie compétence',
  },
  'vfx_gallery_no_skill': {
    AppLanguage.en: 'None: pick a style and a power below',
    AppLanguage.fr:
        'Aucune\u00a0: choisissez un style et une puissance plus bas',
  },
  'vfx_gallery_upgrades': {
    AppLanguage.en: 'Upgrades',
    AppLanguage.fr: 'Améliorations',
  },
  'vfx_gallery_share': {
    AppLanguage.en: 'Share of the foe\'s health it takes',
    AppLanguage.fr: 'Part de la vie de l’ennemi qu’elle emporte',
  },
  'vfx_gallery_critical': {
    AppLanguage.en: 'Critical hit',
    AppLanguage.fr: 'Coup critique',
  },
  'vfx_gallery_play_skill': {
    AppLanguage.en: 'Play this skill',
    AppLanguage.fr: 'Jouer cette compétence',
  },
  'vfx_tier_light': {
    AppLanguage.en: 'Light',
    AppLanguage.fr: 'Léger',
  },
  'vfx_tier_normal': {
    AppLanguage.en: 'Normal',
    AppLanguage.fr: 'Normal',
  },
  'vfx_tier_strong': {
    AppLanguage.en: 'Strong',
    AppLanguage.fr: 'Fort',
  },
  'vfx_tier_mighty': {
    AppLanguage.en: 'Mighty',
    AppLanguage.fr: 'Dévastateur',
  },
  'fight_lab_effects': {
    AppLanguage.en: 'Effects gallery',
    AppLanguage.fr: 'Galerie des effets',
  },
  'fight_lab_effects_desc': {
    AppLanguage.en: 'Every skill effect, from a light touch to a mighty blow',
    AppLanguage.fr:
        'Chaque effet de compétence, du coup léger au coup dévastateur',
  },
  'fight_lab_city': {
    AppLanguage.en: 'City chart (preview)',
    AppLanguage.fr: 'Plan de ville (aperçu)',
  },
  'fight_lab_city_desc': {
    AppLanguage.en: 'Saltmouth from above: zoom in and out, tap a district',
    AppLanguage.fr:
        'Bouche-de-Sel vue d\u2019en haut\u00a0: zoomez, touchez un quartier',
  },
  'city_chart_title': {
    AppLanguage.en: 'Saltmouth',
    AppLanguage.fr: 'Bouche-de-Sel'
  },
  'city_fog_toggle': {
    AppLanguage.en: 'Fog over districts not found',
    AppLanguage.fr: 'Brume sur les quartiers non trouvés',
  },
  'city_whole': {
    AppLanguage.en: 'Whole city',
    AppLanguage.fr: 'Toute la ville'
  },
  'city_unexplored': {
    AppLanguage.en: 'Not explored yet',
    AppLanguage.fr: 'Pas encore exploré',
  },
  'city_go': {AppLanguage.en: 'Go', AppLanguage.fr: 'Y aller'},
  'city_walk': {
    AppLanguage.en: 'Walk here',
    AppLanguage.fr: 'Y aller à pied',
  },
  'city_plan_tooltip': {
    AppLanguage.en: 'City plan',
    AppLanguage.fr: 'Plan de la ville',
  },
  'city_here': {
    AppLanguage.en: 'You are here',
    AppLanguage.fr: 'Vous êtes ici'
  },
  'city_zoom_in': {AppLanguage.en: 'Zoom in', AppLanguage.fr: 'Zoomer'},
  'city_zoom_out': {AppLanguage.en: 'Zoom out', AppLanguage.fr: 'Dézoomer'},
  'city_ways_one': {AppLanguage.en: '1 way', AppLanguage.fr: '1 chemin'},
  'city_ways_many': {AppLanguage.en: '{n} ways', AppLanguage.fr: '{n} chemins'},
  'city_kind_quest': {AppLanguage.en: 'Quest', AppLanguage.fr: 'Quête'},
  'city_kind_fight': {AppLanguage.en: 'Fight', AppLanguage.fr: 'Combat'},
  'city_kind_check': {AppLanguage.en: 'Check', AppLanguage.fr: 'Épreuve'},
  'city_kind_shop': {AppLanguage.en: 'Shop', AppLanguage.fr: 'Boutique'},
  'city_kind_road': {AppLanguage.en: 'Road', AppLanguage.fr: 'Route'},
  'combat_effects_setting_title': {
    AppLanguage.en: 'Combat effects',
    AppLanguage.fr: 'Effets de combat',
  },
  'combat_effects_setting_desc': {
    AppLanguage.en:
        'Draws each skill\'s and spell\'s effect on screen in fights, bigger for a stronger one, with floating damage and healing numbers.',
    AppLanguage.fr:
        "Affiche l’effet de chaque compétence et de chaque sort pendant les combats, plus grand pour les plus puissants, avec les dégâts et soins flottants.",
  },
  'tremble_setting_title': {
    AppLanguage.en: 'Screen tremble on hit',
    AppLanguage.fr: "Tremblement d’écran à l’impact",
  },
  'tremble_setting_desc': {
    AppLanguage.en:
        'Shakes the screen briefly when you take damage in combat, and when a mighty blow lands (with a vibration).',
    AppLanguage.fr:
        "Fait légèrement trembler l’écran lorsque vous subissez des dégâts au combat, et quand un coup dévastateur porte (avec une vibration).",
  },
  'language_coverage_note': {
    AppLanguage.en:
        'Applies to the whole app — navigation, the full story (reader and map), '
            'the Legend, and every gameplay screen. Game data tables, field names, and IDs '
            'stay in English.',
    AppLanguage.fr:
        "S’applique à toute l’application — navigation, l’histoire complète "
            '(lecteur et carte), la Légende, et tous les écrans de jeu. Les tables de données, '
            'les noms de champs et les identifiants restent en anglais.',
  },
  'show_api_key_tooltip': {
    AppLanguage.en: 'Show API key',
    AppLanguage.fr: 'Afficher la clé API'
  },
  'hide_api_key_tooltip': {
    AppLanguage.en: 'Hide API key',
    AppLanguage.fr: 'Masquer la clé API'
  },
  'api_key_saved': {
    AppLanguage.en: 'API key saved.',
    AppLanguage.fr: 'Clé API enregistrée.'
  },
  'api_key_removed': {
    AppLanguage.en: 'API key removed.',
    AppLanguage.fr: 'Clé API supprimée.'
  },
  'clear_button': {AppLanguage.en: 'Clear', AppLanguage.fr: 'Effacer'},
  'palette_section_title': {
    AppLanguage.en: 'Colour Palette',
    AppLanguage.fr: 'Palette de couleurs'
  },
  'palette_section_desc': {
    AppLanguage.en: 'Choose an accent palette for the whole app.',
    AppLanguage.fr:
        "Choisissez une palette d’accentuation pour toute l’application.",
  },
  'palette_stitched_ink': {
    AppLanguage.en: 'Stitched Ink',
    AppLanguage.fr: 'Encre cousue'
  },
  'palette_deep_purple': {
    AppLanguage.en: 'Deep Purple',
    AppLanguage.fr: 'Violet profond'
  },
  'palette_weathered_earth': {
    AppLanguage.en: 'Weathered Earth',
    AppLanguage.fr: 'Terre patinée'
  },
  'palette_autumn_meadow': {
    AppLanguage.en: 'Autumn Meadow',
    AppLanguage.fr: 'Prairie automnale'
  },
  'palette_dusk_horizon': {
    AppLanguage.en: 'Dusk Horizon',
    AppLanguage.fr: 'Horizon crépusculaire',
  },
  'palette_aurora_dusk': {
    AppLanguage.en: 'Aurora Dusk',
    AppLanguage.fr: 'Aurore crépusculaire'
  },
  'palette_rose_noir': {
    AppLanguage.en: 'Rose Noir',
    AppLanguage.fr: 'Rose et noir'
  },
  'palette_mist_slate': {
    AppLanguage.en: 'Mist Slate',
    AppLanguage.fr: "Brume d’ardoise"
  },
  'combat_section_title': {AppLanguage.en: 'Combat', AppLanguage.fr: 'Combat'},
  'what_happens_next_label': {
    AppLanguage.en: 'What happens next?',
    AppLanguage.fr: 'Que se passe-t-il ensuite\u00a0?',
  },
  'generating_label': {
    AppLanguage.en: 'Generating...',
    AppLanguage.fr: 'Génération en cours...'
  },
  'close_button': {AppLanguage.en: 'Close', AppLanguage.fr: 'Fermer'},
  'flags_count_label': {AppLanguage.en: 'flags', AppLanguage.fr: 'drapeaux'},
  'alignment_good': {AppLanguage.en: 'Good', AppLanguage.fr: 'Bon'},
  'alignment_neutral': {AppLanguage.en: 'Neutral', AppLanguage.fr: 'Neutre'},
  'alignment_evil': {AppLanguage.en: 'Evil', AppLanguage.fr: 'Mauvais'},
  'main_story_title': {
    AppLanguage.en: 'Main Story',
    AppLanguage.fr: 'Histoire principale'
  },
  'chapter_label': {AppLanguage.en: 'Chapter', AppLanguage.fr: 'Chapitre'},
  'missing_node_label': {
    AppLanguage.en: '(missing node)',
    AppLanguage.fr: '(nœud manquant)'
  },
  'node_activated': {
    AppLanguage.en: 'Node activated — jumped to it in the story.',
    AppLanguage.fr: "Nœud activé — vous y avez été téléporté dans l’histoire.",
  },
  'you_deal_prefix': {
    AppLanguage.en: 'you deal',
    AppLanguage.fr: 'vous infligez'
  },
  'you_brace_prefix': {
    AppLanguage.en: 'you brace for',
    AppLanguage.fr: 'vous vous préparez à bloquer',
  },
  'block_word': {AppLanguage.en: 'block', AppLanguage.fr: 'blocage'},
  'blows_word': {AppLanguage.en: 'blows', AppLanguage.fr: 'coups'},
  'skill_blow_lands': {
    AppLanguage.en: 'Blow {i}: {n} damage.',
    AppLanguage.fr: 'Coup {i} : {n} dégâts.',
  },
  'skill_chain_hits': {
    AppLanguage.en: 'The strike leaps to {name}: {n} damage.',
    AppLanguage.fr: 'Le coup bondit sur {name} : {n} dégâts.',
  },
  'skill_ward_bites': {
    AppLanguage.en: 'The ward strikes back at {name}.',
    AppLanguage.fr: 'La protection se retourne contre {name}.',
  },
  'skill_cleansed': {
    AppLanguage.en: '{name} is cleansed.',
    AppLanguage.fr: '{name} est purifié.',
  },
  'skill_party_mended': {
    AppLanguage.en: '{name} recovers {n} HP.',
    AppLanguage.fr: '{name} récupère {n} PV.',
  },
  'skill_bonus_roll': {
    AppLanguage.en: 'The wind lends a free reroll next round.',
    AppLanguage.fr: 'Le vent offre un relancer gratuit au prochain tour.',
  },
  'redirected_hit_prefix': {
    AppLanguage.en: 'That one was already down — the blow lands on',
    AppLanguage.fr: 'Celui-là était déjà à terre — le coup atteint',
  },
  'braced_suffix': {
    AppLanguage.en: 'braces for the telegraphed blow — block doubled',
    AppLanguage.fr: 'se prépare au coup annoncé — blocage doublé',
  },
  'skill_fizzles': {
    AppLanguage.en: 'The skill fizzles.',
    AppLanguage.fr: 'La compétence échoue.',
  },
  'you_recover_prefix': {
    AppLanguage.en: 'you recover',
    AppLanguage.fr: 'vous récupérez'
  },
  'miss_label': {AppLanguage.en: 'Miss', AppLanguage.fr: 'Raté'},
  'nothing_happens': {
    AppLanguage.en: 'nothing happens.',
    AppLanguage.fr: 'il ne se passe rien.',
  },
  'attacks_suffix': {
    AppLanguage.en: 'attacks!',
    AppLanguage.fr: 'attaque\u00a0!'
  },
  // v1.162: the camp's bounty board (see contracts.dart).
  'bounty_board_section': {
    AppLanguage.en: 'Bounty board',
    AppLanguage.fr: 'Tableau des contrats',
  },
  'contract_hunt': {
    AppLanguage.en: 'Put down {n} × {enemy}',
    AppLanguage.fr: 'Abattre {n} × {enemy}',
  },
  'contract_packs': {
    AppLanguage.en: 'Win {n} fights against a pack',
    AppLanguage.fr: 'Gagner {n} combats contre une meute',
  },
  'contract_flawless': {
    AppLanguage.en: 'Win {n} fights with nobody down and no potion drunk',
    AppLanguage.fr:
        'Gagner {n} combats sans que personne ne tombe et sans boire de potion',
  },
  'contract_breaker': {
    AppLanguage.en: 'Break {n} enemy wind-ups',
    AppLanguage.fr: 'Briser l’élan ennemi {n} fois',
  },
  'contract_weakness': {
    AppLanguage.en: 'Hit an enemy weakness {n} times',
    AppLanguage.fr: 'Frapper un point faible ennemi {n} fois',
  },
  'contract_marked': {
    AppLanguage.en: 'Beat {n} marked foes (an affix or an Elite)',
    AppLanguage.fr: 'Vaincre {n} ennemis marqués (un trait ou une élite)',
  },
  'contract_claim': {AppLanguage.en: 'Claim', AppLanguage.fr: 'Réclamer'},
  'contract_paid': {AppLanguage.en: 'PAID', AppLanguage.fr: 'PAYÉ'},
  'contract_progress_of': {
    AppLanguage.en: '{a} of {b}',
    AppLanguage.fr: '{a} sur {b}',
  },
  'board_header_claim': {
    AppLanguage.en: 'Chapter {n} · {k} to claim',
    AppLanguage.fr: 'Chapitre {n} · {k} à réclamer',
  },
  'board_header_open': {
    AppLanguage.en: 'Chapter {n} · {k} notices up',
    AppLanguage.fr: 'Chapitre {n} · {k} affiches',
  },
  'contract_claimed': {
    AppLanguage.en: 'Contract paid:',
    AppLanguage.fr: 'Contrat payé\u00a0:',
  },
  'contract_essence_label': {
    AppLanguage.en: 'essence',
    AppLanguage.fr: 'essence',
  },
  'contracts_posting': {
    AppLanguage.en: 'A fresh notice is going up on the board…',
    AppLanguage.fr: 'Une nouvelle affiche est placardée sur le tableau…',
  },
  'contracts_hint': {
    AppLanguage.en:
        'Fights anywhere count. A new board goes up once these are claimed or the chapter turns.',
    AppLanguage.fr:
        'Tous les combats comptent. Un nouveau tableau apparaît quand ceux-ci sont réclamés ou au chapitre suivant.',
  },
  // v1.163: level-up perks.
  'perk_choose_title': {
    AppLanguage.en: 'Choose a perk',
    AppLanguage.fr: 'Choisissez un atout',
  },
  'perk_section': {
    AppLanguage.en: 'Perks',
    AppLanguage.fr: 'Atouts',
  },
  'perk_pending': {
    AppLanguage.en: '{n} perk(s) to choose',
    AppLanguage.fr: '{n} atout(s) à choisir',
  },
  'perk_rank': {
    AppLanguage.en: 'Rank {n}/{max}',
    AppLanguage.fr: 'Rang {n}/{max}',
  },
  'perks_none': {
    AppLanguage.en:
        'No perks yet. The Wayfarer brings them in the clans’ offers.',
    AppLanguage.fr:
        'Aucun atout pour l’instant. Le Voyageur en apporte dans les offres des clans.',
  },
  'perk_steadyHands': {
    AppLanguage.en: 'Steady Hands',
    AppLanguage.fr: 'Mains sûres',
  },
  'perk_steadyHands_desc': {
    AppLanguage.en: 'One more roll each round in fights.',
    AppLanguage.fr: 'Un lancer de plus par tour en combat.',
  },
  'perk_apothecary': {
    AppLanguage.en: 'Apothecary',
    AppLanguage.fr: 'Apothicaire',
  },
  'perk_apothecary_desc': {
    AppLanguage.en: 'Potions heal 2 more.',
    AppLanguage.fr: 'Les potions soignent 2 de plus.',
  },
  'perk_keenEye': {
    AppLanguage.en: 'Keen Eye',
    AppLanguage.fr: 'Œil perçant',
  },
  'perk_keenEye_desc': {
    AppLanguage.en: '+5% chance of a critical hit.',
    AppLanguage.fr: '+5\u00a0% de chances de coup critique.',
  },
  'perk_lightFeet': {
    AppLanguage.en: 'Light Feet',
    AppLanguage.fr: 'Pas léger',
  },
  'perk_lightFeet_desc': {
    AppLanguage.en: '+4% chance to dodge.',
    AppLanguage.fr: '+4\u00a0% de chances d’esquive.',
  },
  'perk_heavyHand': {
    AppLanguage.en: 'Heavy Hand',
    AppLanguage.fr: 'Main lourde',
  },
  'perk_heavyHand_desc': {
    AppLanguage.en: '+1 damage on every attack.',
    AppLanguage.fr: '+1 dégât à chaque attaque.',
  },
  'perk_ironHide': {
    AppLanguage.en: 'Iron Hide',
    AppLanguage.fr: 'Cuir de fer',
  },
  'perk_ironHide_desc': {
    AppLanguage.en: '+10% chance to block a blow (it loses half).',
    AppLanguage.fr:
        '+10\u00a0% de chances de bloquer un coup (il perd la moitié).',
  },
  'perk_vigor': {
    AppLanguage.en: 'Vigour',
    AppLanguage.fr: 'Vigueur',
  },
  'perk_vigor_desc': {
    AppLanguage.en: '+3 max health.',
    AppLanguage.fr: '+3 de santé maximale.',
  },
  'perk_battleRhythm': {
    AppLanguage.en: 'Battle Rhythm',
    AppLanguage.fr: 'Rythme du combat',
  },
  'perk_battleRhythm_desc': {
    AppLanguage.en: 'Momentum surges after 2 hits instead of 3.',
    AppLanguage.fr: 'L’élan se déclenche après 2 coups au lieu de 3.',
  },
  'perk_plunderer': {
    AppLanguage.en: 'Plunderer',
    AppLanguage.fr: 'Pillage',
  },
  'perk_plunderer_desc': {
    AppLanguage.en: '+10% gold from fights.',
    AppLanguage.fr: '+10\u00a0% d’or gagné en combat.',
  },
  'perk_quickStudy': {
    AppLanguage.en: 'Quick Study',
    AppLanguage.fr: 'Apprentissage rapide',
  },
  'perk_quickStudy_desc': {
    AppLanguage.en: '+10% XP from fights.',
    AppLanguage.fr: '+10\u00a0% d’XP gagnée en combat.',
  },
  'perk_leader': {
    AppLanguage.en: 'Leader',
    AppLanguage.fr: 'Commandement',
  },
  'perk_leader_desc': {
    AppLanguage.en: 'Companions deal +5% damage.',
    AppLanguage.fr: 'Les membres du groupe infligent +5\u00a0% de dégâts.',
  },
  'perk_deepWell': {
    AppLanguage.en: 'Deep Well',
    AppLanguage.fr: 'Puits profond',
  },
  'perk_deepWell_desc': {
    AppLanguage.en: '+2 max mana.',
    AppLanguage.fr: '+2 de mana maximal.',
  },
  'perk_deepWell_desc_mage': {
    AppLanguage.en: '+2 max ink.',
    AppLanguage.fr: '+2 d’encre maximale.',
  },
  'perk_lastStand': {
    AppLanguage.en: 'Last Stand',
    AppLanguage.fr: 'Dernier rempart',
  },
  'perk_lastStand_desc': {
    AppLanguage.en:
        'Once a fight, a killing blow leaves you at 1 health instead.',
    AppLanguage.fr:
        'Une fois par combat, un coup fatal vous laisse à 1 point de vie.',
  },
  // v1.163: sea choices.
  'ship_log_paid': {
    AppLanguage.en: 'Paid {n} gold; the raider sheers off',
    AppLanguage.fr: '{n} pièces d’or versées\u00a0; le pillard s’écarte',
  },
  'ship_log_outran': {
    AppLanguage.en: 'The Eel outruns them',
    AppLanguage.fr: 'Le Rusty Eel les distance',
  },
  'ship_log_beast_outran': {
    AppLanguage.en: 'The Eel outruns {ship}',
    AppLanguage.fr: 'Le Rusty Eel distance {ship}',
  },
  'ship_log_outrun_failed': {
    AppLanguage.en: 'They catch the Eel and rake her: −{n} hull',
    AppLanguage.fr:
        'Ils rattrapent le Rusty Eel et le mitraillent\u00a0: −{n} points de coque',
  },
  'ship_log_pushed_through': {
    AppLanguage.en: 'Through the storm with nothing lost',
    AppLanguage.fr: 'La tempête est passée sans rien perdre',
  },
  'ship_log_push_failed': {
    AppLanguage.en: 'The storm punishes the gamble: −{n} hull',
    AppLanguage.fr: 'La tempête punit le pari\u00a0: −{n} points de coque',
  },
  'ship_log_sheltered': {
    AppLanguage.en: 'Sheltered in a cove; the crossing takes a day longer',
    AppLanguage.fr:
        'À l’abri dans une crique\u00a0; la traversée prend un jour de plus',
  },
  'ship_log_boarded': {
    AppLanguage.en: 'Found {n} gold in the hold',
    AppLanguage.fr: '{n} pièces d’or trouvées dans la cale',
  },
  'ship_log_board_holed': {
    AppLanguage.en:
        'The hulk rolled against the Eel as she was grappled: {n} hull lost',
    AppLanguage.fr:
        'L’épave a roulé contre la Rusty Eel pendant l’abordage\u00a0: {n} points de coque perdus',
  },
  'ship_log_passed_by': {
    AppLanguage.en: 'The derelict drifts astern',
    AppLanguage.fr: 'L’épave dérive derrière vous',
  },
  'ship_log_rested': {
    AppLanguage.en: 'The crew rests: {n} health back',
    AppLanguage.fr: 'L’équipage se repose\u00a0: {n} points de vie récupérés',
  },
  'sea_choice_cost': {
    AppLanguage.en: '{n} gold',
    AppLanguage.fr: '{n} or',
  },
  // v1.163: quest turn-in choices.
  'turn_in_choice_title': {
    AppLanguage.en: 'How do you settle it?',
    AppLanguage.fr: 'Comment réglez-vous l’affaire\u00a0?',
  },
  'turn_in_gold_varies': {
    AppLanguage.en: '{min}–{max} gold, by how you settle it',
    AppLanguage.fr: '{min} à {max} or, selon votre décision',
  },
  // v1.163: companion approval.
  'approval_label': {
    AppLanguage.en: 'Approval',
    AppLanguage.fr: 'Estime',
  },
  'approval_devoted': {
    AppLanguage.en: 'Devoted',
    AppLanguage.fr: 'Dévouement',
  },
  'approval_friendly': {
    AppLanguage.en: 'Friendly',
    AppLanguage.fr: 'Amitié',
  },
  'approval_neutral': {
    AppLanguage.en: 'Neutral',
    AppLanguage.fr: 'Neutralité',
  },
  'approval_wary': {
    AppLanguage.en: 'Wary',
    AppLanguage.fr: 'Méfiance',
  },
  'approval_estranged': {
    AppLanguage.en: 'Estranged',
    AppLanguage.fr: 'Rupture',
  },
  'approval_effect_devoted': {
    AppLanguage.en: '+10% damage and health in fights',
    AppLanguage.fr: '+10\u00a0% de dégâts et de santé en combat',
  },
  'approval_effect_friendly': {
    AppLanguage.en: '+5% damage in fights',
    AppLanguage.fr: '+5\u00a0% de dégâts en combat',
  },
  'approval_effect_wary': {
    AppLanguage.en: '−10% damage in fights; leaves if pushed further',
    AppLanguage.fr:
        '−10\u00a0% de dégâts en combat\u00a0; part si cela continue',
  },
  'approval_likes': {
    AppLanguage.en: 'Likes',
    AppLanguage.fr: 'Apprécie',
  },
  'approval_dislikes': {
    AppLanguage.en: 'Dislikes',
    AppLanguage.fr: 'Réprouve',
  },
  'deed_good': {
    AppLanguage.en: 'kindness',
    AppLanguage.fr: 'la bonté',
  },
  'deed_evil': {
    AppLanguage.en: 'cruelty',
    AppLanguage.fr: 'la cruauté',
  },
  'deed_profit': {
    AppLanguage.en: 'profit',
    AppLanguage.fr: 'le profit',
  },
  'approval_approves': {
    AppLanguage.en: '{name} approves.',
    AppLanguage.fr: '{name} approuve.',
  },
  'approval_disapproves': {
    AppLanguage.en: '{name} disapproves.',
    AppLanguage.fr: '{name} désapprouve.',
  },
  'approval_devoted_notice': {
    AppLanguage.en: '{name} trusts you completely now.',
    AppLanguage.fr: '{name} vous accorde désormais toute sa confiance.',
  },
  'approval_wary_notice': {
    AppLanguage.en: '{name} is losing patience with you.',
    AppLanguage.fr: '{name} perd patience avec vous.',
  },
  'approval_leaves_notice': {
    AppLanguage.en: '{name} leaves the party for good.',
    AppLanguage.fr: '{name} quitte le groupe pour de bon.',
  },
  'choice_work_ahead': {
    AppLanguage.en: 'Work on offer',
    AppLanguage.fr: 'Du travail proposé',
  },
  'approval_replaced_notice': {
    AppLanguage.en: '{name} takes {left}’s place in the party.',
    AppLanguage.fr: '{name} prend la place de {left} dans le groupe.',
  },
  'share_drink_button': {
    AppLanguage.en: 'Share a drink ({cost} gold)',
    AppLanguage.fr: 'Partager un verre ({cost} or)',
  },
  'share_drink_done': {
    AppLanguage.en: 'Drink shared this chapter',
    AppLanguage.fr: 'Verre partagé ce chapitre',
  },
  'share_drink_notice': {
    AppLanguage.en: '{name} warms to you.',
    AppLanguage.fr: '{name} vous apprécie un peu plus.',
  },
  // v1.162: enemy intents, weaknesses, taunt.
  'telegraph_category_guard': {
    AppLanguage.en: 'Guard',
    AppLanguage.fr: 'Garde',
  },
  'telegraph_category_charge': {
    AppLanguage.en: 'Wind-up',
    AppLanguage.fr: 'Préparation',
  },
  'telegraph_category_rally': {
    AppLanguage.en: 'Rallying cry',
    AppLanguage.fr: 'Cri de ralliement',
  },
  'charge_release_suffix': {
    AppLanguage.en: 'unleashes the blow it wound up!',
    AppLanguage.fr: ': le coup préparé s’abat\u00a0!',
  },
  'charge_broken_suffix': {
    AppLanguage.en: 'is knocked off balance: the wind-up is broken!',
    AppLanguage.fr: 'perd l’équilibre\u00a0: son élan est brisé\u00a0!',
  },
  'staggered_skip_turn_suffix': {
    AppLanguage.en: 'is still reeling and loses the turn.',
    AppLanguage.fr: 'chancelle encore et perd son tour.',
  },
  'weak_to_suffix': {
    AppLanguage.en: 'is weak to',
    AppLanguage.fr: '— point faible\u00a0:',
  },
  'resists_suffix': {
    AppLanguage.en: 'resists',
    AppLanguage.fr: '— résistance\u00a0:',
  },
  'dice_weak_hint': {
    AppLanguage.en: 'Your picked die is weak against {foe}: aim it there, ×3.',
    AppLanguage.fr:
        'Votre dé choisi touche {foe} en point faible\u00a0: visez-le, ×3.',
  },
  'weak_to_label': {
    AppLanguage.en: 'Weak to',
    AppLanguage.fr: 'Point faible\u00a0:',
  },
  'resists_label': {
    AppLanguage.en: 'Resists',
    AppLanguage.fr: 'Résistance\u00a0:',
  },
  'guard_soaks_suffix': {
    AppLanguage.en: '— the guard soaks',
    AppLanguage.fr: '— la garde absorbe',
  },
  // The groups of the enemies of no faction (lib/data/enemy_groups.dart),
  // the names of their fight blocks' looks.
  'enemy_group_hollow_court': {
    AppLanguage.en: 'The Hollow Court',
    AppLanguage.fr: 'La Cour Creuse',
  },
  'enemy_group_turned': {
    AppLanguage.en: 'The Turned',
    AppLanguage.fr: 'Les Retournés',
  },
  'enemy_group_claimants': {
    AppLanguage.en: 'The Claimants',
    AppLanguage.fr: 'Les Prétendants',
  },
  'enemy_group_champions': {
    AppLanguage.en: 'The Champions',
    AppLanguage.fr: 'Les Champions',
  },
  'enemy_group_void_cults': {
    AppLanguage.en: 'The Void Cults',
    AppLanguage.fr: 'Les cultes du Néant',
  },
  'enemy_group_common_folk': {
    AppLanguage.en: 'Common Folk',
    AppLanguage.fr: 'Le petit peuple',
  },
  'enemy_group_choir': {
    AppLanguage.en: 'The Choir',
    AppLanguage.fr: 'Le Chœur',
  },
  'enemy_group_pit': {
    AppLanguage.en: 'The Pit',
    AppLanguage.fr: 'La Fosse',
  },
  'enemy_group_giants': {
    AppLanguage.en: 'The Giants',
    AppLanguage.fr: 'Les géants',
  },
  'enemy_group_tidekin': {
    AppLanguage.en: 'The Tide-Kin',
    AppLanguage.fr: 'Les Gens de la Marée',
  },
  'enemy_group_undead': {
    AppLanguage.en: 'The Dead',
    AppLanguage.fr: 'Les morts',
  },
  'enemy_group_void': {
    AppLanguage.en: 'The Void',
    AppLanguage.fr: 'Le Néant',
  },
  'enemy_group_beast': {
    AppLanguage.en: 'Beasts',
    AppLanguage.fr: 'Les bêtes',
  },
  'enemy_group_construct': {
    AppLanguage.en: 'Constructs',
    AppLanguage.fr: 'Les constructions',
  },
  'enemy_group_people': {
    AppLanguage.en: 'People of no clan',
    AppLanguage.fr: 'Les sans-clan',
  },
  'enemy_recovers_word': {
    AppLanguage.en: 'recovers',
    AppLanguage.fr: 'récupère',
  },
  'enemy_guards_word': {
    AppLanguage.en: 'raises a guard of',
    AppLanguage.fr: 'lève sa garde\u00a0:',
  },
  'enemy_winds_up_suffix': {
    AppLanguage.en: 'is winding up a heavy blow. Break it before it lands!',
    AppLanguage.fr:
        'prépare un coup puissant. Brisez son élan avant qu’il ne frappe\u00a0!',
  },
  'enemy_rallies_message': {
    AppLanguage.en: 'The enemy presses harder',
    AppLanguage.fr: 'L’ennemi redouble d’ardeur',
  },
  'rally_spent_message': {
    AppLanguage.en: 'The pack is already roused to the full.',
    AppLanguage.fr: 'La meute est déjà à son comble.',
  },
  'draws_attacks_suffix': {
    AppLanguage.en: "stands guard and draws the enemy's attacks.",
    AppLanguage.fr: 'monte la garde et attire les coups de l’ennemi.',
  },
  'enemy_guard_tooltip': {
    AppLanguage.en: 'Raised guard: soaks your next hits',
    AppLanguage.fr: 'Garde levée\u00a0: absorbe vos prochains coups',
  },
  'winding_up_label': {
    AppLanguage.en: 'Winding up',
    AppLanguage.fr: 'Prépare un coup',
  },
  'winding_up_tooltip': {
    AppLanguage.en:
        'Winding up a double-strength blow. Deal a quarter of its health this round, stun it or hit its weakness to break it.',
    AppLanguage.fr:
        'Prépare un coup de double force. Infligez un quart de ses PV ce tour-ci, étourdissez l’ennemi ou frappez son point faible pour briser l’élan.',
  },
  'staggered_label': {
    AppLanguage.en: 'Staggered',
    AppLanguage.fr: 'Déséquilibre',
  },
  'rallied_label': {
    AppLanguage.en: 'Rallied',
    AppLanguage.fr: 'Ardeur',
  },
  'intent_staggered_label': {
    AppLanguage.en: 'Staggered: loses its next turn',
    AppLanguage.fr: 'Déséquilibre\u00a0: perd son prochain tour',
  },
  'intent_charged_label': {
    AppLanguage.en: 'Charged blow incoming!',
    AppLanguage.fr: 'Coup chargé imminent\u00a0!',
  },
  'defend_draws_attacks_hint': {
    AppLanguage.en: 'draws attacks',
    AppLanguage.fr: 'attire les coups',
  },
  'element_name_fire': {AppLanguage.en: 'Fire', AppLanguage.fr: 'Feu'},
  'element_name_ice': {AppLanguage.en: 'Ice', AppLanguage.fr: 'Glace'},
  'element_name_void': {AppLanguage.en: 'Void', AppLanguage.fr: 'Vide'},
  'element_name_wind': {AppLanguage.en: 'Wind', AppLanguage.fr: 'Vent'},
  'element_name_water': {AppLanguage.en: 'Water', AppLanguage.fr: 'Eau'},
  'element_name_earth': {AppLanguage.en: 'Earth', AppLanguage.fr: 'Terre'},
  'element_name_electricity': {
    AppLanguage.en: 'Lightning',
    AppLanguage.fr: 'Foudre',
  },
  'element_name_light': {AppLanguage.en: 'Light', AppLanguage.fr: 'Lumière'},
  'telegraph_category_attack': {
    AppLanguage.en: 'Attack',
    AppLanguage.fr: 'Attaque',
  },
  'telegraph_category_heal': {
    AppLanguage.en: 'Self-heal',
    AppLanguage.fr: 'Soin',
  },
  'telegraph_category_debuff': {
    AppLanguage.en: 'Debuff',
    AppLanguage.fr: 'Affaiblissement',
  },
  'the_enemy_label': {AppLanguage.en: 'The enemy', AppLanguage.fr: "L’ennemi"},
  'elite_prefix': {AppLanguage.en: 'Elite', AppLanguage.fr: 'Élite'},
  // Elite after a French name (enemy_title.dart); English puts elite_prefix
  // before it.
  'elite_suffix': {AppLanguage.en: 'Elite', AppLanguage.fr: 'd’élite'},
  'critical_hit_suffix': {
    AppLanguage.en: '(Critical Hit!)',
    AppLanguage.fr: '(Coup Critique\u00a0!)',
  },
  'you_dodge_suffix': {
    AppLanguage.en: 'you dodge it!',
    AppLanguage.fr: 'vous esquivez\u00a0!',
  },
  'dodges_suffix': {
    AppLanguage.en: 'dodges it!',
    AppLanguage.fr: 'esquive\u00a0!',
  },
  'updates_section': {
    AppLanguage.en: 'Updates',
    AppLanguage.fr: 'Mises à jour'
  },
  'current_version_label': {
    AppLanguage.en: 'Current version',
    AppLanguage.fr: 'Version actuelle',
  },
  'check_for_updates_button': {
    AppLanguage.en: 'Check for Updates',
    AppLanguage.fr: 'Rechercher des mises à jour',
  },
  'updates_elsewhere_note': {
    AppLanguage.en: "On this device, get new versions from the project's "
        'releases on GitHub.',
    AppLanguage.fr: 'Sur cet appareil, les nouvelles versions se récupèrent '
        'dans les versions publiées du projet sur GitHub.',
  },
  'update_available_suffix_ios': {
    AppLanguage.en: 'is available. Download it now?',
    AppLanguage.fr: 'est disponible. La télécharger maintenant\u00a0?',
  },
  'ios_update_hint': {
    AppLanguage.en: 'An iPhone installs it through AltStore or SideStore: '
        'in the screen that opens, use Share to open it in one of them. '
        'Or save it to Files and install it from a computer with '
        'Sideloadly.',
    AppLanguage.fr:
        "Un iPhone l’installe avec AltStore ou SideStore\u00a0: dans "
            "l’écran qui s’ouvre, utilisez Partager pour l’ouvrir dans l’une de "
            "ces applications. Ou enregistrez-le dans Fichiers et installez-le "
            'depuis un ordinateur avec Sideloadly.',
  },
  'download_open_button': {
    AppLanguage.en: 'Download & Open',
    AppLanguage.fr: 'Télécharger et ouvrir',
  },
  'ios_open_failed': {
    AppLanguage.en: "Couldn't open the downloaded file. It is also in the "
        'latest release on GitHub.',
    AppLanguage.fr: "Impossible d’ouvrir le fichier téléchargé. Il se trouve "
        'aussi dans la dernière version publiée sur GitHub.',
  },
  'checking_for_updates': {
    AppLanguage.en: 'Checking…',
    AppLanguage.fr: 'Recherche en cours…'
  },
  'up_to_date_message': {
    AppLanguage.en: "You're up to date.",
    AppLanguage.fr: 'Vous êtes à jour.'
  },
  'update_check_failed': {
    AppLanguage.en: 'Could not check for updates. Try again later.',
    AppLanguage.fr:
        'Impossible de vérifier les mises à jour. Réessayez plus tard.',
  },
  'update_check_needs_token': {
    AppLanguage.en: 'This repository is private — set a GitHub Personal '
        'Access Token below (in Edit mode) to check for updates.',
    AppLanguage.fr: 'Ce dépôt est privé — définissez un jeton d’accès '
        'personnel GitHub ci-dessous (en mode Édition) pour rechercher '
        'des mises à jour.',
  },
  'update_available_title': {
    AppLanguage.en: 'Update available',
    AppLanguage.fr: 'Mise à jour disponible',
  },
  'update_available_prefix': {
    AppLanguage.en: 'Version',
    AppLanguage.fr: 'La version'
  },
  'update_available_suffix': {
    AppLanguage.en: 'is available. Download and install it now?',
    AppLanguage.fr:
        "est disponible. La télécharger et l’installer maintenant\u00a0?",
  },
  'download_install_button': {
    AppLanguage.en: 'Download & Install',
    AppLanguage.fr: 'Télécharger et installer',
  },
  'downloading_label': {
    AppLanguage.en: 'Downloading…',
    AppLanguage.fr: 'Téléchargement…'
  },
  'download_failed': {
    AppLanguage.en: 'Download failed. Try again later.',
    AppLanguage.fr: 'Échec du téléchargement. Réessayez plus tard.',
  },
  'install_failed': {
    AppLanguage.en: "Couldn't start the installer. If prompted, allow this "
        'app to install unknown apps, then try again.',
    AppLanguage.fr: "Impossible de lancer l’installation. Si demandé, "
        'autorisez cette application à installer des applications inconnues, '
        'puis réessayez.',
  },
  'theme_mode_section': {
    AppLanguage.en: 'Appearance',
    AppLanguage.fr: 'Apparence'
  },
  'theme_mode_system': {AppLanguage.en: 'System', AppLanguage.fr: 'Système'},
  'theme_mode_light': {AppLanguage.en: 'Light', AppLanguage.fr: 'Clair'},
  'theme_mode_dark': {AppLanguage.en: 'Dark', AppLanguage.fr: 'Sombre'},
  'your_stats_label': {
    AppLanguage.en: 'Your Stats',
    AppLanguage.fr: 'Vos statistiques'
  },
  'enemy_stats_label': {
    AppLanguage.en: 'Enemy Stats',
    AppLanguage.fr: "Statistiques de l’ennemi"
  },
  'permadeath_setting_title': {
    AppLanguage.en: 'Permadeath',
    AppLanguage.fr: 'Mort permanente'
  },
  'permadeath_setting_desc': {
    AppLanguage.en:
        'When enabled, losing a fight sends the same character back to the '
            'beginning of the story. You keep your level, stats, gold and '
            'companions, but lose all items and your skills return to your '
            'class basics. Ironman: saved games can’t be loaded, and a death '
            'deletes them.',
    AppLanguage.fr: 'Une fois activée, perdre un combat renvoie le même personnage au début de '
        "l’histoire. Vous conservez votre niveau, vos statistiques, votre or et vos compagnons, "
        'mais perdez tous vos objets et vos compétences reviennent aux bases de votre classe. '
        'Mode Ironman\u00a0: les sauvegardes ne peuvent pas être chargées, et une mort les efface.',
  },
  'you_died_title': {
    AppLanguage.en: 'You Died',
    AppLanguage.fr: 'Vous avez péri'
  },
  'you_died_message': {
    AppLanguage.en:
        'The story starts over with you. You keep your level, stats, gold '
            'and companions; your pack is empty and your skills are back to '
            'your class basics. Your saved games are gone with the rest.',
    AppLanguage.fr:
        "L’histoire recommence avec vous. Vous conservez votre niveau, vos statistiques, "
            'votre or et vos compagnons\u00a0; votre sac est vide et vos compétences '
            'reviennent aux bases de votre classe. Vos sauvegardes sont parties avec le reste.',
  },
  'items_lost_label': {
    AppLanguage.en: 'Items lost',
    AppLanguage.fr: 'Objets perdus'
  },
  'return_to_start_button': {
    AppLanguage.en: 'Return to the Beginning',
    AppLanguage.fr: 'Retourner au début',
  },
  'dev_tools_section': {
    AppLanguage.en: 'Developer Tools',
    AppLanguage.fr: 'Outils de développement',
  },
  'auto_playthrough_button': {
    AppLanguage.en: 'Simulate a Playthrough',
    AppLanguage.fr: 'Simuler une partie',
  },
  'simulating_label': {
    AppLanguage.en: 'Simulating…',
    AppLanguage.fr: 'Simulation en cours…'
  },
  'structural_audit_button': {
    AppLanguage.en: 'Audit Graph Structure',
    AppLanguage.fr: 'Auditer la structure du graphe',
  },
  'structural_audit_clean_title': {
    AppLanguage.en: 'Graph is structurally clean',
    AppLanguage.fr: 'Le graphe est structurellement propre',
  },
  'structural_audit_issues_title': {
    AppLanguage.en: 'Graph issues found',
    AppLanguage.fr: 'Problèmes de graphe détectés',
  },
  'structural_audit_endings_label': {
    AppLanguage.en: 'Reachable endings',
    AppLanguage.fr: 'Fins atteignables',
  },
  'structural_audit_unreachable_label': {
    AppLanguage.en: 'Unreachable nodes',
    AppLanguage.fr: 'Nœuds inaccessibles',
  },
  'structural_audit_dead_ends_label': {
    AppLanguage.en: 'Dead ends',
    AppLanguage.fr: 'Impasses',
  },
  'structural_audit_broken_links_label': {
    AppLanguage.en: 'Broken links',
    AppLanguage.fr: 'Liens rompus',
  },
  'playthrough_recap_title': {
    AppLanguage.en: 'Playthrough Recap',
    AppLanguage.fr: 'Récapitulatif de la partie',
  },
  'ending_reached_label': {
    AppLanguage.en: 'Ending reached',
    AppLanguage.fr: 'Fin atteinte'
  },
  'nodes_visited_label': {
    AppLanguage.en: 'Nodes visited',
    AppLanguage.fr: 'Nœuds visités'
  },
  'final_level_label': {
    AppLanguage.en: 'Final level',
    AppLanguage.fr: 'Niveau final'
  },
  'final_gold_label': {
    AppLanguage.en: 'Final gold',
    AppLanguage.fr: 'Or final'
  },
  'final_alignment_label': {
    AppLanguage.en: 'Final alignment',
    AppLanguage.fr: 'Alignement final',
  },
  'quests_completed_label': {
    AppLanguage.en: 'Quests completed',
    AppLanguage.fr: 'Quêtes terminées',
  },
  'path_summary_label': {
    AppLanguage.en: 'Your Journey',
    AppLanguage.fr: 'Votre parcours'
  },
  'discovery_title': {
    AppLanguage.en: 'Discovered!',
    AppLanguage.fr: 'Découverte\u00a0!'
  },
  'shop_discovered_message': {
    AppLanguage.en: 'A new shop is available:',
    AppLanguage.fr: 'Une nouvelle boutique est disponible\u00a0:',
  },
  'quest_discovered_message': {
    AppLanguage.en: 'A new quest is available:',
    AppLanguage.fr: 'Une nouvelle quête est disponible\u00a0:',
  },
  'open_shop_button': {
    AppLanguage.en: 'Open Shop',
    AppLanguage.fr: 'Ouvrir la boutique'
  },
  'view_quest_button': {
    AppLanguage.en: 'View Quest',
    AppLanguage.fr: 'Voir la quête'
  },
  'maybe_later_button': {
    AppLanguage.en: 'Maybe Later',
    AppLanguage.fr: 'Plus tard'
  },
  'shops_discovered_label': {
    AppLanguage.en: 'Shops discovered',
    AppLanguage.fr: 'Boutiques découvertes',
  },
  'quests_discovered_label': {
    AppLanguage.en: 'Quests discovered',
    AppLanguage.fr: 'Quêtes découvertes',
  },
  'combat_encounters_label': {
    AppLanguage.en: 'Combat encounters',
    AppLanguage.fr: 'Rencontres de combat',
  },
  'fixed_face_label': {AppLanguage.en: 'Fixed', AppLanguage.fr: 'Fixe'},
  'only_suffix': {AppLanguage.en: 'only', AppLanguage.fr: 'seulement'},
  'xp_earned_label': {
    AppLanguage.en: 'XP earned this run',
    AppLanguage.fr: 'XP gagnée cette partie'
  },
  'equip_button': {AppLanguage.en: 'Equip', AppLanguage.fr: 'Équiper'},
  'sold_out_label': {AppLanguage.en: 'Sold out', AppLanguage.fr: 'Épuisé'},
  'left_suffix': {AppLanguage.en: 'left', AppLanguage.fr: 'restant(s)'},
  'compare_button': {AppLanguage.en: 'Compare', AppLanguage.fr: 'Comparer'},
  'compare_hint_items': {
    AppLanguage.en: 'Tap two items to compare them.',
    AppLanguage.fr: 'Touchez deux objets pour les comparer.',
  },
  'compare_first_selected': {
    AppLanguage.en: 'Selected. Now tap a second one to compare.',
    AppLanguage.fr: 'Sélectionné. Touchez-en un second pour comparer.',
  },
  'category_label': {AppLanguage.en: 'Category', AppLanguage.fr: 'Catégorie'},
  'required_gold_label': {
    AppLanguage.en: 'Required Gold',
    AppLanguage.fr: 'Or requis'
  },
  'required_flags_label': {
    AppLanguage.en: 'Requires',
    AppLanguage.fr: 'Nécessite'
  },
  'reward_gold_label': {
    AppLanguage.en: 'Reward Gold',
    AppLanguage.fr: 'Récompense (or)'
  },
  'reward_xp_label': {
    AppLanguage.en: 'Reward XP',
    AppLanguage.fr: 'Récompense (XP)'
  },
  'reward_item_label': {
    AppLanguage.en: 'Reward Item',
    AppLanguage.fr: 'Récompense (objet)'
  },
  'reward_dice_label': {
    AppLanguage.en: 'Reward Die',
    AppLanguage.fr: 'Récompense (dé)'
  },
  'github_sync_title': {
    AppLanguage.en: 'GitHub Sync',
    AppLanguage.fr: 'Synchronisation GitHub'
  },
  'github_sync_desc': {
    AppLanguage.en:
        'Edits made in the Data tab and Story editor stay on this device until '
            'you push them to GitHub as a branch. Needs a Personal Access Token with '
            'Contents: Read and write on this repo. Stored only on this device.',
    AppLanguage.fr:
        "Les modifications faites dans l’onglet Données et l’éditeur d’histoire "
            "restent sur cet appareil tant qu’elles ne sont pas envoyées sur GitHub sous forme "
            "de branche. Nécessite un jeton d’accès personnel avec accès Contents: Read and "
            "write sur ce dépôt. Stocké uniquement sur cet appareil.",
  },
  'github_token_label': {
    AppLanguage.en: 'GitHub Personal Access Token',
    AppLanguage.fr: "Jeton d’accès personnel GitHub",
  },
  'show_token_tooltip': {
    AppLanguage.en: 'Show token',
    AppLanguage.fr: 'Afficher le jeton'
  },
  'hide_token_tooltip': {
    AppLanguage.en: 'Hide token',
    AppLanguage.fr: 'Masquer le jeton'
  },
  'github_token_saved': {
    AppLanguage.en: 'Token saved.',
    AppLanguage.fr: 'Jeton enregistré.'
  },
  'github_token_removed': {
    AppLanguage.en: 'Token removed.',
    AppLanguage.fr: 'Jeton supprimé.'
  },
  'push_edits_button': {
    AppLanguage.en: 'Push Local Edits to GitHub',
    AppLanguage.fr: 'Envoyer les modifications vers GitHub',
  },
  'no_local_edits_message': {
    AppLanguage.en:
        'No local edits to push — the Data tab and story editor are unchanged from the bundled defaults.',
    AppLanguage.fr:
        "Aucune modification locale à envoyer — l’onglet Données et l’éditeur "
            "d’histoire sont inchangés par rapport aux valeurs par défaut.",
  },
  'set_github_token_first_message': {
    AppLanguage.en: 'Set your GitHub token above first.',
    AppLanguage.fr: "Renseignez d’abord votre jeton GitHub ci-dessus.",
  },
  'push_confirm_title': {
    AppLanguage.en: 'Push to GitHub?',
    AppLanguage.fr: 'Envoyer vers GitHub\u00a0?'
  },
  'push_confirm_message': {
    AppLanguage.en:
        'This will push the following changed files to a new branch:',
    AppLanguage.fr:
        'Cela enverra les fichiers modifiés suivants vers une nouvelle branche\u00a0:',
  },
  'branch_name_label': {
    AppLanguage.en: 'Branch name',
    AppLanguage.fr: 'Nom de la branche'
  },
  'pushing_label': {
    AppLanguage.en: 'Pushing…',
    AppLanguage.fr: 'Envoi en cours…'
  },
  'push_success_title': {
    AppLanguage.en: 'Pushed!',
    AppLanguage.fr: 'Envoyé\u00a0!'
  },
  'push_success_message': {
    AppLanguage.en:
        'Your edits are now on a new branch. Open a pull request to bring them into the game.',
    AppLanguage.fr:
        'Vos modifications sont maintenant sur une nouvelle branche. Ouvrez une '
            'pull request pour les intégrer au jeu.',
  },
  'copy_link_button': {
    AppLanguage.en: 'Copy Link',
    AppLanguage.fr: 'Copier le lien'
  },
  'link_copied_message': {
    AppLanguage.en: 'Link copied.',
    AppLanguage.fr: 'Lien copié.'
  },
  'push_failed_prefix': {
    AppLanguage.en: 'Push failed',
    AppLanguage.fr: "Échec de l’envoi"
  },
  'push_button': {AppLanguage.en: 'Push', AppLanguage.fr: 'Envoyer'},
  'strategy_label': {AppLanguage.en: 'Strategy', AppLanguage.fr: 'Stratégie'},
  'play_to_chapter_title': {
    AppLanguage.en: 'Play to Chapter',
    AppLanguage.fr: 'Jouer jusqu’au chapitre',
  },
  'play_to_chapter_subtitle': {
    AppLanguage.en: 'Plays real choices forward using the strategy above, '
        'earning true gold/alignment/flags/combat along the way, then '
        'hands control back to you in Story view once the chapter is '
        'reached. A run that is lost on the way is undone and played '
        'again until one gets there.',
    AppLanguage.fr:
        "Enchaîne de vrais choix selon la stratégie ci-dessus, avec de "
            "l’or, un alignement, des drapeaux et des combats réellement "
            "gagnés, puis vous redonne la main dans la vue Histoire une "
            'fois le chapitre atteint. Une partie perdue en chemin est '
            'annulée et rejouée jusqu’à ce qu’une y parvienne.',
  },
  'play_to_chapter_button': {
    AppLanguage.en: 'Play to Chapter',
    AppLanguage.fr: 'Jouer jusqu’au chapitre',
  },
  'ptc_new_game': {
    AppLanguage.en: 'Start a new game',
    AppLanguage.fr: 'Commencer une nouvelle partie',
  },
  'ptc_new_game_hint': {
    AppLanguage.en: 'Race and profession apply to a new character only.',
    AppLanguage.fr:
        'La race et la profession ne valent que pour un nouveau personnage.',
  },
  'ptc_random': {
    AppLanguage.en: 'Random',
    AppLanguage.fr: 'Au hasard',
  },
  'ptc_seed_label': {
    AppLanguage.en: 'Seed (empty: random)',
    AppLanguage.fr: 'Graine (vide\u00a0: au hasard)',
  },
  'ptc_summary_title': {
    AppLanguage.en: 'Where the walk left you',
    AppLanguage.fr: 'Où la marche vous a laissé',
  },
  'ptc_tab_state': {
    AppLanguage.en: 'State',
    AppLanguage.fr: 'État',
  },
  'ptc_tab_choices': {
    AppLanguage.en: 'Choices',
    AppLanguage.fr: 'Choix',
  },
  'ptc_tab_items': {
    AppLanguage.en: 'Items',
    AppLanguage.fr: 'Objets',
  },
  'ptc_tab_banners': {
    AppLanguage.en: 'Banners',
    AppLanguage.fr: 'Bannières',
  },
  'ptc_tab_fights': {
    AppLanguage.en: 'Fights',
    AppLanguage.fr: 'Combats',
  },
  'ptc_tab_companions': {
    AppLanguage.en: 'Companions',
    AppLanguage.fr: 'Compagnons',
  },
  'ptc_level': {
    AppLanguage.en: 'Level',
    AppLanguage.fr: 'Niveau',
  },
  'ptc_gold': {
    AppLanguage.en: 'Gold',
    AppLanguage.fr: 'Or',
  },
  'ptc_chapter': {
    AppLanguage.en: 'Chapter',
    AppLanguage.fr: 'Chapitre',
  },
  'ptc_scene': {
    AppLanguage.en: 'Scene',
    AppLanguage.fr: 'Scène',
  },
  'ptc_standings': {
    AppLanguage.en: 'Standing with the clans',
    AppLanguage.fr: 'Réputation auprès des clans',
  },
  'ptc_gained': {
    AppLanguage.en: 'Came into the pack',
    AppLanguage.fr: 'Entré dans le sac',
  },
  'ptc_lost': {
    AppLanguage.en: 'Left the pack (sold or spent)',
    AppLanguage.fr: 'Sorti du sac (vendu ou dépensé)',
  },
  'ptc_equipped': {
    AppLanguage.en: 'Equipped',
    AppLanguage.fr: 'Équipé',
  },
  'ptc_carried_banner': {
    AppLanguage.en: 'The banner you carry',
    AppLanguage.fr: 'La bannière que vous portez',
  },
  'ptc_offers_waiting': {
    AppLanguage.en: 'Offers still waiting (the clans are not met yet)',
    AppLanguage.fr:
        'Offres encore en attente (les clans ne sont pas encore rencontrés)',
  },
  'ptc_won': {
    AppLanguage.en: 'won',
    AppLanguage.fr: 'gagné',
  },
  'ptc_lost_fight': {
    AppLanguage.en: 'lost',
    AppLanguage.fr: 'perdu',
  },
  'ptc_forced': {
    AppLanguage.en: 'pushed through',
    AppLanguage.fr: 'forcé',
  },
  'ptc_seated': {
    AppLanguage.en: 'In the party',
    AppLanguage.fr: 'Dans le groupe',
  },
  'ptc_recruited': {
    AppLanguage.en: 'Recruited',
    AppLanguage.fr: 'Recrutés',
  },
  'ptc_none': {
    AppLanguage.en: 'None.',
    AppLanguage.fr: 'Aucun.',
  },
  'ptc_close': {
    AppLanguage.en: 'Close',
    AppLanguage.fr: 'Fermer',
  },
  'sim_character_label': {
    AppLanguage.en: 'Character',
    AppLanguage.fr: 'Personnage'
  },
  'sim_fights_label': {
    AppLanguage.en: 'Fights won / lost',
    AppLanguage.fr: 'Combats gagnés / perdus'
  },
  'sim_spells_cast_label': {
    AppLanguage.en: 'Spells cast',
    AppLanguage.fr: 'Sorts lancés'
  },
  'sim_mana_from_dice_label': {
    AppLanguage.en: 'Mana from dice',
    AppLanguage.fr: 'Mana gagné aux dés'
  },
  'sim_by_profession_label': {
    AppLanguage.en: 'By profession',
    AppLanguage.fr: 'Par classe'
  },
  'sim_no_spells_cast': {
    AppLanguage.en: 'No spells cast',
    AppLanguage.fr: 'Aucun sort lancé'
  },
  'sim_fight_won_label': {AppLanguage.en: 'won', AppLanguage.fr: 'gagné'},
  'sim_fight_lost_label': {AppLanguage.en: 'lost', AppLanguage.fr: 'perdu'},
  'sim_attempts_label': {
    AppLanguage.en: 'attempts',
    AppLanguage.fr: 'tentatives'
  },
  'sim_runs_casting_label': {
    AppLanguage.en: 'runs casting',
    AppLanguage.fr: 'parties l’ayant lancé'
  },
  'sim_combat_model_note': {
    AppLanguage.en:
        'Fights: a solo character of a random race and profession, the real dice, enemy moves, statuses, chapter curve and spells; no companions, affixes or conditions. Shops are visited once when unlocked; a new chapter counts as a rest.',
    AppLanguage.fr:
        "Combats\u00a0: un personnage seul de race et classe aléatoires, les vrais dés, coups ennemis, statuts, courbe de chapitre et sorts\u00a0; sans compagnons, affixes ni conditions. Chaque boutique est visitée une fois au déblocage\u00a0; un nouveau chapitre vaut un repos.",
  },
  'sim_strategy_random': {
    AppLanguage.en: 'Random',
    AppLanguage.fr: 'Aléatoire'
  },
  'sim_strategy_favor_good': {
    AppLanguage.en: 'Favour Good',
    AppLanguage.fr: 'Favoriser le bien'
  },
  'sim_strategy_favor_evil': {
    AppLanguage.en: 'Favour Evil',
    AppLanguage.fr: 'Favoriser le mal'
  },
  'sim_strategy_maximize_gold': {
    AppLanguage.en: 'Maximize Gold',
    AppLanguage.fr: "Maximiser l’or",
  },
  'sim_strategy_explore': {
    AppLanguage.en: 'Explore every branch',
    AppLanguage.fr: 'Explorer toutes les branches',
  },
  'sim_strategy_completionist': {
    AppLanguage.en: 'Thorough (every beat and quest)',
    AppLanguage.fr: 'Minutieux (chaque scène et chaque quête)',
  },
  'runs_label': {AppLanguage.en: 'Runs', AppLanguage.fr: 'Parties'},
  'clear_all_button': {
    AppLanguage.en: 'Clear All',
    AppLanguage.fr: 'Tout effacer'
  },
  'no_batches_yet_message': {
    AppLanguage.en: 'Run a simulation to see results here.',
    AppLanguage.fr: 'Lancez une simulation pour voir les résultats ici.',
  },
  'endings_label': {AppLanguage.en: 'Endings', AppLanguage.fr: 'Fins'},
  'companions_encountered_label': {
    AppLanguage.en: 'Companions encountered',
    AppLanguage.fr: 'Compagnons rencontrés',
  },
  'individual_runs_label': {
    AppLanguage.en: 'Individual Runs',
    AppLanguage.fr: 'Parties individuelles'
  },
  'exceeded_step_cap_label': {
    AppLanguage.en: 'did not reach an ending (hit the step limit)',
    AppLanguage.fr: "n’ont pas atteint de fin (limite de pas atteinte)",
  },
  'furthest_chapter_label': {
    AppLanguage.en: 'Furthest chapter reached',
    AppLanguage.fr: 'Chapitre le plus avancé atteint',
  },
  'unique_nodes_visited_label': {
    AppLanguage.en: 'Unique nodes visited',
    AppLanguage.fr: 'Nœuds uniques visités',
  },
  'total_steps_label': {
    AppLanguage.en: 'total steps',
    AppLanguage.fr: 'pas au total'
  },
  'flags_collected_label': {
    AppLanguage.en: 'Flags collected',
    AppLanguage.fr: 'Drapeaux collectés'
  },
  'chapter_breakdown_label': {
    AppLanguage.en: 'By Chapter',
    AppLanguage.fr: 'Par chapitre'
  },
  'by_location_label': {
    AppLanguage.en: 'By Location',
    AppLanguage.fr: 'Par lieu'
  },
  'by_mood_label': {AppLanguage.en: 'By Mood', AppLanguage.fr: 'Par ambiance'},
  'filter_runs_label': {
    AppLanguage.en: 'Filter runs',
    AppLanguage.fr: 'Filtrer les parties'
  },
  'ending_filter_all': {
    AppLanguage.en: 'All endings',
    AppLanguage.fr: 'Toutes les fins'
  },
  'min_chapter_filter_label': {
    AppLanguage.en: 'Min. chapter',
    AppLanguage.fr: 'Chapitre min.'
  },
  'any_label': {AppLanguage.en: 'Any', AppLanguage.fr: 'Tous'},
  'stuck_only_filter': {
    AppLanguage.en: 'Stuck only',
    AppLanguage.fr: 'Bloquées seulement'
  },
  'no_runs_match_filter': {
    AppLanguage.en: 'No runs match this filter.',
    AppLanguage.fr: 'Aucune partie ne correspond à ce filtre.',
  },
  'show_all_runs_label': {
    AppLanguage.en: 'Show all',
    AppLanguage.fr: 'Tout afficher'
  },
  'show_less_label': {
    AppLanguage.en: 'Show less',
    AppLanguage.fr: 'Afficher moins'
  },
  'collapse_batch_label': {
    AppLanguage.en: 'Collapse',
    AppLanguage.fr: 'Réduire'
  },
  'expand_batch_label': {
    AppLanguage.en: 'Expand',
    AppLanguage.fr: 'Développer'
  },
  'hide_options_tooltip': {
    AppLanguage.en: 'Hide options',
    AppLanguage.fr: 'Masquer les options'
  },
  'export_button': {AppLanguage.en: 'Export', AppLanguage.fr: 'Exporter'},
  'copy_button': {AppLanguage.en: 'Copy', AppLanguage.fr: 'Copier'},
  'export_all_runs_button': {
    AppLanguage.en: 'Export all runs',
    AppLanguage.fr: 'Exporter toutes les parties',
  },
  'export_as_text': {
    AppLanguage.en: 'Export as text (.txt)',
    AppLanguage.fr: 'Exporter en texte (.txt)',
  },
  'export_as_csv': {
    AppLanguage.en: 'Export as spreadsheet (.csv)',
    AppLanguage.fr: 'Exporter en tableur (.csv)',
  },
  'export_as_json': {
    AppLanguage.en: 'Export as data (.json)',
    AppLanguage.fr: 'Exporter en données (.json)',
  },
  'transcript_copied_message': {
    AppLanguage.en: 'Transcript copied to clipboard.',
    AppLanguage.fr: 'Transcription copiée dans le presse-papiers.',
  },
  'export_failed_prefix': {
    AppLanguage.en: 'Export failed',
    AppLanguage.fr: "Échec de l’export"
  },
  'chapter_filter_all_label': {AppLanguage.en: 'All', AppLanguage.fr: 'Tout'},
  'prologue_label': {AppLanguage.en: 'Prologue', AppLanguage.fr: 'Prologue'},
  'read_aloud_tooltip': {
    AppLanguage.en: 'Read aloud',
    AppLanguage.fr: 'Lire à voix haute'
  },
  'stop_reading_tooltip': {
    AppLanguage.en: 'Stop reading',
    AppLanguage.fr: 'Arrêter la lecture'
  },
  'loading_voice_tooltip': {
    AppLanguage.en: 'Loading voice…',
    AppLanguage.fr: 'Chargement de la voix…',
  },
  'app_mode_section_title': {
    AppLanguage.en: 'App Mode',
    AppLanguage.fr: "Mode de l’application"
  },
  'app_mode_section_desc': {
    AppLanguage.en:
        'Edit mode has the full toolset (Map, Generate, Data, node editing, dev '
            'tools). In-Game mode hides all of that for a clean, player-only experience — just '
            'Story and Play.',
    AppLanguage.fr:
        'Le mode Édition donne accès à tous les outils (Carte, Générer, Données, '
            'édition des nœuds, outils de développement). Le mode En jeu masque tout cela pour '
            'une expérience réservée au joueur — seulement Histoire et Jouer.',
  },
  'edit_mode_label': {AppLanguage.en: 'Edit', AppLanguage.fr: 'Édition'},
  'in_game_mode_label': {AppLanguage.en: 'In-Game', AppLanguage.fr: 'En jeu'},
  'tutorial_setting_title': {
    AppLanguage.en: 'Tutorials',
    AppLanguage.fr: 'Tutoriels',
  },
  'tutorial_setting_desc': {
    AppLanguage.en:
        'Your companion shows you each feature the first time you find it.',
    AppLanguage.fr:
        'Votre compagnon vous présente chaque fonctionnalité la première fois que vous la découvrez.',
  },
  'tutorial_replay_button': {
    AppLanguage.en: 'Show all tutorials again',
    AppLanguage.fr: 'Revoir tous les tutoriels',
  },
  'tutorial_reset_notice': {
    AppLanguage.en: 'Each tutorial will play again the next time you reach it.',
    AppLanguage.fr:
        'Chaque tutoriel sera rejoué la prochaine fois que vous y arriverez.',
  },
  'tutorials_section': {
    AppLanguage.en: 'Tutorials',
    AppLanguage.fr: 'Tutoriels',
  },
  'tutorials_section_hint': {
    AppLanguage.en: 'Replay a tour of any feature.',
    AppLanguage.fr: "Revoir la visite d’une fonctionnalité.",
  },
  'tut_seen_label': {
    AppLanguage.en: 'Seen',
    AppLanguage.fr: 'Vu',
  },
  'tut_new_label': {
    AppLanguage.en: 'New',
    AppLanguage.fr: 'Nouveau',
  },
  'tut_skip': {
    AppLanguage.en: 'Skip',
    AppLanguage.fr: 'Passer',
  },
  'tut_next': {
    AppLanguage.en: 'Next',
    AppLanguage.fr: 'Suivant',
  },
  'tut_done': {
    AppLanguage.en: 'Got it!',
    AppLanguage.fr: 'Compris\u00a0!',
  },
  'remark_done': {
    AppLanguage.en: 'Go on',
    AppLanguage.fr: 'Continuer',
  },
  'tut_voice_on': {
    AppLanguage.en: 'Read aloud',
    AppLanguage.fr: 'Lire à voix haute',
  },
  'tut_voice_off': {
    AppLanguage.en: 'Stop reading aloud',
    AppLanguage.fr: 'Arrêter la lecture',
  },
  'tut_guide_default_name': {
    AppLanguage.en: 'Your companion',
    AppLanguage.fr: 'Votre compagnon',
  },
  'tut_story_title': {
    AppLanguage.en: 'The story',
    AppLanguage.fr: "L’histoire",
  },
  'tut_character_title': {
    AppLanguage.en: 'Your character',
    AppLanguage.fr: 'Votre personnage',
  },
  'tut_camp_title': {
    AppLanguage.en: 'The camp',
    AppLanguage.fr: 'Le camp',
  },
  'tut_other_title': {
    AppLanguage.en: 'The Other tab',
    AppLanguage.fr: "L’onglet Autre",
  },
  'tut_map_title': {
    AppLanguage.en: 'The world map',
    AppLanguage.fr: 'La carte du monde',
  },
  'tut_skills_title': {
    AppLanguage.en: 'Skills',
    AppLanguage.fr: 'Compétences',
  },
  'tut_dice_title': {
    AppLanguage.en: 'Dice',
    AppLanguage.fr: 'Dés',
  },
  'tut_inventory_title': {
    AppLanguage.en: 'Inventory',
    AppLanguage.fr: 'Inventaire',
  },
  'tut_levelUp_title': {
    AppLanguage.en: 'Level up',
    AppLanguage.fr: 'Montée de niveau',
  },
  'tut_fight_title': {
    AppLanguage.en: 'Dice combat',
    AppLanguage.fr: 'Combat aux dés',
  },
  'tut_skillChallenge_title': {
    AppLanguage.en: 'Skill challenges',
    AppLanguage.fr: 'Épreuves de compétence',
  },
  'tut_boat_title': {
    AppLanguage.en: 'The Harbour',
    AppLanguage.fr: 'Le port',
  },
  'tut_landCrossing_title': {
    AppLanguage.en: 'Land crossings',
    AppLanguage.fr: 'Traversées par la terre',
  },
  'tut_voyage_title': {
    AppLanguage.en: 'Voyages',
    AppLanguage.fr: 'Traversées',
  },
  'tut_shipBattle_title': {
    AppLanguage.en: 'Ship battles',
    AppLanguage.fr: 'Batailles navales',
  },
  'tut_expedition_title': {
    AppLanguage.en: 'Expeditions',
    AppLanguage.fr: 'Expéditions',
  },
  'tut_town_title': {
    AppLanguage.en: 'Towns and ports',
    AppLanguage.fr: 'Villes et ports',
  },
  'tut_shop_title': {
    AppLanguage.en: 'Shops',
    AppLanguage.fr: 'Boutiques',
  },
  'tut_journal_title': {
    AppLanguage.en: 'The journal',
    AppLanguage.fr: 'Le journal',
  },
  'tut_achievements_title': {
    AppLanguage.en: 'Achievements',
    AppLanguage.fr: 'Succès',
  },
  'tut_story_1': {
    AppLanguage.en:
        "Woof! I’ll be your guide. The first time you find something new, I’ll show you around. Tap anywhere to go on, or Skip whenever you like.",
    AppLanguage.fr:
        "Wouf\u00a0! Je serai votre guide. La première fois que vous découvrez quelque chose, je vous fais visiter. Touchez l’écran pour continuer, ou Passer quand vous voulez.",
  },
  'tut_story_2': {
    AppLanguage.en: 'This is the chapter you are in.',
    AppLanguage.fr: 'Voici le chapitre en cours.',
  },
  'tut_story_3': {
    AppLanguage.en:
        'Your level, health, mana and gold. Tap them for alignment, quests and more. The book opens your journal; the speaker reads the page aloud.',
    AppLanguage.fr:
        "Votre niveau, votre santé, votre mana et votre or. Touchez-les pour l’alignement, les quêtes et plus encore. Le livre ouvre le journal\u00a0; le haut-parleur lit la page.",
  },
  'tut_story_3_mage': {
    AppLanguage.en:
        'Your level, health, ink and gold. Tap them for alignment, quests and more. The book opens your journal; the speaker reads the page aloud.',
    AppLanguage.fr:
        'Votre niveau, votre santé, votre encre et votre or. Touchez-les pour l’alignement, les quêtes et plus encore. Le livre ouvre le journal\u00a0; le haut-parleur lit la page.',
  },
  'tut_story_4': {
    AppLanguage.en:
        'The story itself. Scroll to read on, or double-tap the text to read it full screen.',
    AppLanguage.fr:
        "L’histoire elle-même. Faites défiler pour lire la suite, ou touchez deux fois le texte pour le lire en plein écran.",
  },
  'tut_story_5': {
    AppLanguage.en:
        "Choose what you do. Tags show what a choice costs or brings. A padlock means you can’t take it yet.",
    AppLanguage.fr:
        'Choisissez ce que vous faites. Les étiquettes montrent ce que coûte ou rapporte un choix. Un cadenas\u00a0: pas encore possible.',
  },
  'tut_story_7': {
    AppLanguage.en: 'The map shows every place the story has reached.',
    AppLanguage.fr: "La carte montre chaque lieu atteint par l’histoire.",
  },
  'tut_journey_title': {
    AppLanguage.en: 'The Journey',
    AppLanguage.fr: 'Le Parcours',
  },
  'tut_journey_1': {
    AppLanguage.en:
        'This is the Journey: the story told on a map, so you can see where each way leads before you take it.',
    AppLanguage.fr:
        'Voici le Parcours\u00a0: l’histoire racontée sur une carte, pour voir où mène chaque chemin avant de le prendre.',
  },
  'tut_journey_2': {
    AppLanguage.en:
        'Read opens the scene you are in full screen; the map button brings the map back.',
    AppLanguage.fr:
        'Lire ouvre la scène où vous êtes en plein écran\u00a0; le bouton carte ramène la carte.',
  },
  'tut_journey_3': {
    AppLanguage.en:
        'The District view: your mark is where the party stands; each pin holds ways to take, listed under the map too. Take one, and your mark walks to its pin. The road behind you is below.',
    AppLanguage.fr:
        'La vue Quartier\u00a0: votre repère est là où se tient le groupe\u00a0; chaque épingle porte des chemins, listés aussi sous la carte. Prenez-en un, et le repère marche jusqu’à son épingle. Plus bas, la route parcourue.',
  },
  'tut_journey_4': {
    AppLanguage.en:
        'Tap a step to see what it costs or brings. Go, or a second tap on the step, walks the party there.',
    AppLanguage.fr:
        'Touchez une étape pour voir ce qu’elle coûte ou rapporte. «\u00a0Go\u00a0», ou un second toucher sur l’étape, y mène le groupe.',
  },
  'tut_journey_5': {
    AppLanguage.en:
        'Each choice opens its scene full screen; Continue brings you back to the map. The story so far is a tap away, top right.',
    AppLanguage.fr:
        'Chaque choix ouvre sa scène en plein écran\u00a0; Continuer ramène à la carte. L’histoire jusqu’ici est à portée de main, en haut à droite.',
  },
  'tut_story_8': {
    AppLanguage.en:
        'Your character, your camp and everything else live down here. A dot means something is waiting for you.',
    AppLanguage.fr:
        'Votre personnage, votre camp et tout le reste sont ici. Un point signale que quelque chose vous attend.',
  },
  'tut_camp_5': {
    AppLanguage.en:
        'Sea: the Rusty Eel, the Harbour, and the chart. Sail to a port for its expeditions.',
    AppLanguage.fr:
        'Mer\u00a0: le Rusty Eel, le port et la carte. Faites voile vers un port pour ses expéditions.',
  },
  'tut_character_1': {
    AppLanguage.en: 'This is you: level and experience, health, mana and gold.',
    AppLanguage.fr:
        "C’est vous\u00a0: niveau et expérience, santé, mana et or.",
  },
  'tut_character_1_mage': {
    AppLanguage.en: 'This is you: level and experience, health, ink and gold.',
    AppLanguage.fr:
        'C’est vous\u00a0: niveau et expérience, santé, encre et or.',
  },
  'tut_character_2': {
    AppLanguage.en:
        'Your choices tip you toward Good or Evil. Past either mark, the story changes, and so do I.',
    AppLanguage.fr:
        "Vos choix vous font pencher vers le Bien ou le Mal. Au-delà d’une marque, l’histoire change, et moi aussi.",
  },
  'tut_character_3': {
    AppLanguage.en:
        'Your eight abilities. They back story checks and fights. Hold one to see its full name.',
    AppLanguage.fr:
        'Vos huit caractéristiques. Elles servent aux épreuves et aux combats. Maintenez-en une pour voir son nom.',
  },
  'tut_character_4': {
    AppLanguage.en:
        'Three tabs. Overview is this page. Gifts holds your titles, perks and signs, with a red dot when a choice waits. Pages leads to your gear, skills, level-up points and dice.',
    AppLanguage.fr:
        "Trois onglets. Aperçu est cette page. Dons réunit vos titres, atouts et signes, avec un point rouge quand un choix attend. Pages mène à votre équipement, vos compétences, vos points de niveau et vos dés.",
  },
  'map_full_title': {
    AppLanguage.en: 'The map',
    AppLanguage.fr: 'La carte',
  },
  'map_full_open': {
    AppLanguage.en: 'Full map',
    AppLanguage.fr: 'Carte entière',
  },
  'map_on_map': {
    AppLanguage.en: 'On the map',
    AppLanguage.fr: 'Sur la carte',
  },
  'map_legend': {
    AppLanguage.en: 'Legend',
    AppLanguage.fr: 'Légende',
  },
  'map_story': {
    AppLanguage.en: 'The story',
    AppLanguage.fr: 'L’histoire',
  },
  'map_journeys': {
    AppLanguage.en: 'Journeys',
    AppLanguage.fr: 'Voyages',
  },
  'map_legend_title': {
    AppLanguage.en: 'What the map shows',
    AppLanguage.fr: 'Ce que montre la carte',
  },
  'map_leg_here': {
    AppLanguage.en: 'Where the party stands',
    AppLanguage.fr: 'Où se tient la compagnie',
  },
  'map_leg_place': {
    AppLanguage.en: 'A place the story has reached',
    AppLanguage.fr: 'Un lieu que l’histoire a atteint',
  },
  'map_leg_sea_place': {
    AppLanguage.en: 'A place at sea',
    AppLanguage.fr: 'Un lieu en mer',
  },
  'map_leg_road': {
    AppLanguage.en: 'The road the party walked',
    AppLanguage.fr: 'La route parcourue par la compagnie',
  },
  'map_leg_sea_road': {
    AppLanguage.en: 'A crossing by sea',
    AppLanguage.fr: 'Une traversée en mer',
  },
  'map_leg_ahead': {
    AppLanguage.en: 'The way on, to the next place',
    AppLanguage.fr: 'La suite du chemin, vers le prochain lieu',
  },
  'map_leg_chapters': {
    AppLanguage.en: 'Road and place colours: one colour per chapter',
    AppLanguage.fr: 'Couleurs des routes et des lieux\u00a0: une par chapitre',
  },
  'map_leg_fog': {
    AppLanguage.en: 'Uncharted: the story has not reached it',
    AppLanguage.fr: 'Inexploré\u00a0: l’histoire n’y est pas encore allée',
  },
  'map_leg_shop': {
    AppLanguage.en: 'A shop (Shops & camps layer)',
    AppLanguage.fr: 'Une boutique (calque Échoppes et camps)',
  },
  'map_leg_camp': {
    AppLanguage.en: 'A camp where the party can rest',
    AppLanguage.fr: 'Un camp où la compagnie peut se reposer',
  },
  'map_journeys_title': {
    AppLanguage.en: 'Your journeys',
    AppLanguage.fr: 'Vos voyages',
  },
  'map_journeys_empty': {
    AppLanguage.en: 'No road walked yet.',
    AppLanguage.fr: 'Aucune route parcourue pour l’instant.',
  },
  'map_journey_foot': {
    AppLanguage.en: 'on foot',
    AppLanguage.fr: 'à pied',
  },
  'map_journey_sea': {
    AppLanguage.en: 'by sea',
    AppLanguage.fr: 'par mer',
  },
  'map_here': {
    AppLanguage.en: 'The party is here.',
    AppLanguage.fr: 'La compagnie est ici.',
  },
  'map_travel_here': {
    AppLanguage.en: 'Travel here',
    AppLanguage.fr: 'Y aller',
  },
  'map_no_road': {
    AppLanguage.en: 'The party cannot set out for this place from here.',
    AppLanguage.fr: 'La compagnie ne peut pas partir d’ici pour cet endroit.',
  },
  'map_busy': {
    AppLanguage.en: 'Not while a fight or an expedition is under way.',
    AppLanguage.fr: 'Pas pendant un combat ou une expédition.',
  },
  'help_replay_guide': {
    AppLanguage.en: 'Replay the guide for this page',
    AppLanguage.fr: 'Rejouer le guide de cette page',
  },
  'gifts_waiting_label': {
    AppLanguage.en: 'A gift is waiting',
    AppLanguage.fr: 'Un don vous attend',
  },
  'tut_camp_1': {
    AppLanguage.en:
        'Town: your cliff town. Every house you build climbs the cliff, and its shops open here.',
    AppLanguage.fr:
        'Ville\u00a0: votre ville sur la falaise. Chaque maison bâtie grimpe la falaise, et ses boutiques ouvrent ici.',
  },
  'tut_camp_2': {
    AppLanguage.en:
        'Pick a house or an addition to see where it would go, then build it with gold.',
    AppLanguage.fr:
        "Choisissez une maison ou un ajout pour voir où il irait, puis construisez-le avec de l’or.",
  },
  'tut_camp_3': {
    AppLanguage.en:
        'The Harbour, once you build it. Your boat is refitted there.',
    AppLanguage.fr:
        'Le port, une fois construit. On y remet votre bateau en état.',
  },
  'tut_camp_4': {
    AppLanguage.en:
        'Party: companions you recruit rest here. Choose who fights at your side.',
    AppLanguage.fr:
        'Groupe\u00a0: vos compagnons se reposent ici. Choisissez qui combat à vos côtés.',
  },
  'tut_other_1': {
    AppLanguage.en: 'Save your game here, or load another one.',
    AppLanguage.fr: 'Sauvegardez ici, ou chargez une autre partie.',
  },
  'tut_other_2': {
    AppLanguage.en:
        "The achievements you’ve earned, and the ones still waiting.",
    AppLanguage.fr: 'Les succès obtenus, et ceux qui vous attendent.',
  },
  'tut_other_3': {
    AppLanguage.en:
        "Quests, shops, the bestiary and the people you’ve met. New entries get a count.",
    AppLanguage.fr:
        'Quêtes, boutiques, bestiaire et personnes rencontrées. Les nouveautés sont comptées.',
  },
  'tut_other_4': {
    AppLanguage.en:
        'And here you can replay any of my tours, whenever you like.',
    AppLanguage.fr:
        "Et ici, vous pouvez revoir n’importe laquelle de mes visites.",
  },
  'tut_map_1': {
    AppLanguage.en:
        'The chart of your journey. Places appear as the story reaches them. Tap one to read about it; pinch to zoom.',
    AppLanguage.fr:
        "La carte de votre voyage. Les lieux apparaissent quand l’histoire les atteint. Touchez-en un pour le découvrir\u00a0; pincez pour zoomer.",
  },
  'tut_map_2': {
    AppLanguage.en:
        'Zoom, find where you stand, or walk the whole journey again. The switches change how the chart looks and the shape of the land.',
    AppLanguage.fr:
        'Zoomez, retrouvez où vous êtes, ou refaites tout le voyage. Les boutons changent le style de la carte et la forme des terres.',
  },
  'tut_map_3': {
    AppLanguage.en: 'Each chapter has its colour. Tap one to see its places.',
    AppLanguage.fr:
        'Chaque chapitre a sa couleur. Touchez-en un pour voir ses lieux.',
  },
  'tut_skills_1': {
    AppLanguage.en:
        'The clans offer your skills: each branch is sponsored by one, deeper as it trusts you more. Essence, earned with XP, raises the skills you know a tier, and masters a whole branch.',
    AppLanguage.fr:
        'Les clans vous offrent vos compétences\u00a0: chaque branche est parrainée par l’un d’eux, plus profonde à mesure qu’il vous fait confiance. L’essence, gagnée avec l’XP, fait monter d’un rang celles que vous connaissez, et maîtrise une branche entière.',
  },
  'tut_skills_2': {
    AppLanguage.en:
        'Each branch is learned from the top down; a gold ring is known, a lit one is ready. Tap any skill to see what it does, learn it or raise it.',
    AppLanguage.fr:
        'Chaque branche s’apprend de haut en bas\u00a0; un anneau doré est acquis, un anneau lumineux est prêt. Touchez une compétence pour voir ce qu’elle fait, l’apprendre ou la monter.',
  },
  'tut_skills_5': {
    AppLanguage.en:
        'Tree to learn, My skills to raise tiers and craft, Spells for your magic.',
    AppLanguage.fr:
        'Arbre pour apprendre, Mes compétences pour monter les rangs et fusionner, Sorts pour votre magie.',
  },
  'tut_skills_5_mage': {
    AppLanguage.en:
        'Tree to learn, My skills to raise tiers and craft, Spells for your ink.',
    AppLanguage.fr:
        'Arbre pour apprendre, Mes compétences pour monter les rangs et fusionner, Sorts pour votre encre.',
  },
  'tut_skills_3': {
    AppLanguage.en:
        'In My skills, raise tiers with essence, and fuse two skills you know into a new one.',
    AppLanguage.fr:
        'Dans Mes compétences, montez les rangs avec l’essence et fusionnez deux compétences connues en une nouvelle.',
  },
  'tut_dice_1': {
    AppLanguage.en: 'Pick the die you want to set up.',
    AppLanguage.fr: 'Choisissez le dé à préparer.',
  },
  'tut_dice_2': {
    AppLanguage.en:
        'Its faces: attack, defend, heal and skill. In a fight, one lands at random.',
    AppLanguage.fr:
        'Ses faces\u00a0: attaque, défense, soin et compétence. En combat, l’une tombe au hasard.',
  },
  'tut_dice_3': {
    AppLanguage.en:
        'Your skills. Drag one onto an open face, or tap an open face to choose.',
    AppLanguage.fr:
        'Vos compétences. Glissez-en une sur une face libre, ou touchez une face libre pour choisir.',
  },
  'tut_inventory_1': {
    AppLanguage.en:
        'Your gear. Tap an item to equip it or use it. Rarer items have a coloured edge.',
    AppLanguage.fr:
        'Votre équipement. Touchez un objet pour l’équiper ou l’utiliser. Les objets rares ont un bord coloré.',
  },
  'tut_inventory_2': {
    AppLanguage.en: 'Compare two items before you choose.',
    AppLanguage.fr: 'Comparez deux objets avant de choisir.',
  },
  'tut_levelUp_1': {
    AppLanguage.en: 'Each level gives you points to spend.',
    AppLanguage.fr: 'Chaque niveau vous donne des points à dépenser.',
  },
  'tut_levelUp_2': {
    AppLanguage.en:
        'Tap +1 Point to raise what you use most. Hold a line to learn what it does.',
    AppLanguage.fr:
        'Touchez +1 point pour améliorer ce que vous utilisez le plus. Maintenez une ligne pour savoir à quoi elle sert.',
  },
  'tut_fight_1': {
    AppLanguage.en:
        "A fight! Your die decides it. Here’s how dice combat works.",
    AppLanguage.fr:
        'Un combat\u00a0! Votre dé en décide. Voici comment marche le combat aux dés.',
  },
  'tut_fight_2': {
    AppLanguage.en:
        'Each of your fighters rolls a die. Tap a die to keep it, then reroll the others. Hold one to see all its faces.',
    AppLanguage.fr:
        'Chacun de vos combattants lance un dé. Touchez un dé pour le garder, puis relancez les autres. Maintenez-le pour voir ses faces.',
  },
  'tut_fight_3': {
    AppLanguage.en:
        'Your foes. With enough Perception you can see what they will do next.',
    AppLanguage.fr:
        'Vos ennemis. Avec assez de Perception, vous voyez ce qu’ils vont faire.',
  },
  'tut_fight_4': {
    AppLanguage.en: 'Your side: health, shields and effects.',
    AppLanguage.fr: 'Votre camp\u00a0: santé, boucliers et effets.',
  },
  'tut_fight_5': {
    AppLanguage.en:
        'Roll, then confirm to play the faces you landed. Spells and items are here too.',
    AppLanguage.fr:
        'Lancez, puis confirmez pour jouer les faces obtenues. Les sorts et les objets sont ici aussi.',
  },
  'tut_fight_5_mage': {
    AppLanguage.en:
        'Roll, then confirm to play the faces you landed. Spells and items are here too.',
    AppLanguage.fr:
        'Lancez, puis confirmez pour jouer les faces obtenues. Les sorts et les objets sont ici aussi.',
  },
  'tut_fight_6': {
    AppLanguage.en:
        'The round and the battlefield. Momentum builds as you fight; when it is full, you can surge.',
    AppLanguage.fr:
        'Le tour et le champ de bataille. L’élan monte au fil du combat\u00a0; plein, il permet un déferlement.',
  },
  'tut_skillChallenge_1': {
    AppLanguage.en:
        'A skill challenge: roll the d20 and add your ability. Meet the number to succeed.',
    AppLanguage.fr:
        'Une épreuve\u00a0: lancez le d20 et ajoutez votre caractéristique. Atteignez le seuil pour réussir.',
  },
  'tut_skillChallenge_2': {
    AppLanguage.en: 'Get enough successes before too many failures.',
    AppLanguage.fr: "Obtenez assez de succès avant trop d’échecs.",
  },
  'tut_boat_1': {
    AppLanguage.en: 'The Rusty Eel on her slipway. Mend her hull here.',
    AppLanguage.fr: 'Le Rusty Eel sur sa cale. Réparez sa coque ici.',
  },
  'tut_boat_2': {
    AppLanguage.en:
        "Fit the shipwright’s parts into her slots to make her stronger for the sea.",
    AppLanguage.fr:
        'Installez les pièces du charpentier dans ses emplacements pour le renforcer en mer.',
  },
  'tut_landCrossing_1': {
    AppLanguage.en:
        'A long road is crossed a day at a time, and each day brings something: a storm, a well, a spring, raiders.',
    AppLanguage.fr:
        'Une longue route se traverse jour après jour, et chaque jour apporte quelque chose : une tempête, un puits, une source, des pillards.',
  },
  'tut_landCrossing_2': {
    AppLanguage.en:
        'Your health is what the road wears down. Run out and you are carried back to where you set out, wounded.',
    AppLanguage.fr:
        'C’est votre santé que la route use. Si elle s’épuise, on vous ramène à votre point de départ, à bout de forces.',
  },
  'tut_voyage_1': {
    AppLanguage.en:
        'A crossing takes a few days at sea, and each day brings something: a calm, a storm, a wreck or raiders.',
    AppLanguage.fr:
        'Une traversée dure quelques jours en mer, et chaque jour apporte quelque chose\u00a0: un calme plat, une tempête, une épave ou des pillards.',
  },
  'tut_voyage_2': {
    AppLanguage.en:
        'Watch the hull. Storms and raiders wear it down, calm days let you mend it. If it gives out, the Rusty Eel limps back to the port she left.',
    AppLanguage.fr:
        'Surveillez la coque. Les tempêtes et les pillards l’usent, les jours calmes permettent de la réparer. Si elle cède, le Rusty Eel regagne tant bien que mal son port de départ.',
  },
  'tut_voyage_3': {
    AppLanguage.en:
        'Each day, choose what the crew does. Some choices roll one of your stats, named on the button: pushing through a storm, boarding a wreck, outrunning raiders.',
    AppLanguage.fr:
        'Chaque jour, choisissez ce que fait l’équipage. Certains choix lancent l’une de vos caractéristiques, indiquée sur le bouton\u00a0: forcer le passage dans une tempête, fouiller une épave, distancer des pillards.',
  },
  'tut_voyage_4': {
    AppLanguage.en:
        'Raiders can be paid off or outrun. Fight them and it becomes a ship battle, with your party crewing the stations.',
    AppLanguage.fr:
        'Les pillards peuvent être payés ou distancés. Si vous les combattez, c’est une bataille navale\u00a0: votre groupe tient les postes.',
  },
  'tut_shipBattle_1': {
    AppLanguage.en:
        'A ship battle is fought room by room. Each ship has four: the helm dodges, the guns charge the weapons, the bulwark raises shields and the hold repairs the hull.',
    AppLanguage.fr:
        'Une bataille navale se joue salle par salle. Chaque navire en a quatre\u00a0: la barre esquive, les canons chargent les armes, le pavois lève les boucliers et la cale répare la coque.',
  },
  'tut_shipBattle_2': {
    AppLanguage.en:
        'Tap a crew member, then a room, to post them there. A hand at a post makes the room work better, repairs it and fights its fires.',
    AppLanguage.fr:
        'Touchez un membre d’équipage, puis une salle, pour l’y poster. Une personne à son poste fait mieux fonctionner la salle, la répare et y combat le feu.',
  },
  'tut_shipBattle_3': {
    AppLanguage.en:
        'When a weapon is charged, tap it, then the enemy room to hit: the shot costs them hull and weakens that room. Hold the room instead to take aim, unless aiming is off in Settings.',
    AppLanguage.fr:
        'Quand une arme est chargée, touchez-la, puis la salle ennemie à frapper\u00a0: le tir leur coûte de la coque et affaiblit cette salle. Maintenez plutôt la salle pour viser, sauf si la visée est désactivée dans les réglages.',
  },
  'tut_shipBattle_4': {
    AppLanguage.en:
        'Close in or pull away, and give each hand’s one order. Each gun fires the shot it was fitted with at the Harbour. Side by side with their rail open, you can board them.',
    AppLanguage.fr:
        'Approchez ou éloignez-vous, et donnez l’ordre unique de chaque personne. Chaque arme tire la munition avec laquelle le port l’a montée. Bord à bord, leur bastingage ouvert, vous pouvez les aborder.',
  },
  'tut_shipBattle_5': {
    AppLanguage.en:
        'Under its name the enemy shows its next move, unless the fog hides it. Once a turn, the bolt pushes one of your rooms past its limit, at a risk to that room. Then end the turn and they answer.',
    AppLanguage.fr:
        'Sous son nom, l’ennemi montre son prochain coup, sauf si le brouillard le cache. Une fois par tour, l’éclair force une de vos salles au-delà de ses limites, au risque de l’abîmer. Terminez ensuite le tour, et l’ennemi répond.',
  },
  'tut_shipBattle_6': {
    AppLanguage.en:
        'Sink them or take their deck to win; if the Rusty Eel’s hull gives out, she limps back to the port she left. The detailed tips will show again, one at a time, in your next ship battle.',
    AppLanguage.fr:
        'Coulez-le ou prenez son pont pour gagner\u00a0; si la coque du Rusty Eel cède, il regagne tant bien que mal son port de départ. Les conseils détaillés s’afficheront de nouveau, un par un, lors de votre prochaine bataille navale.',
  },
  'tut_expedition_1': {
    AppLanguage.en:
        'An expedition is a chain of events in one zone. Clear them all to win its reward.',
    AppLanguage.fr:
        "Une expédition est une suite d’événements dans une zone. Terminez-les tous pour gagner sa récompense.",
  },
  'tut_expedition_2': {
    AppLanguage.en:
        'You can turn back between events. You keep what you found, but not the final reward.',
    AppLanguage.fr:
        'Vous pouvez rebrousser chemin entre deux événements. Vous gardez vos trouvailles, mais pas la récompense finale.',
  },
  'tut_town_1': {
    AppLanguage.en:
        'A port of call: rest, trade in its shops and set out on the expeditions nearby. The Rusty Eel takes you on to the next port.',
    AppLanguage.fr:
        'Une escale\u00a0: reposez-vous, commercez et partez pour les expéditions voisines. Le Rusty Eel vous emmène au port suivant.',
  },
  'tut_shop_1': {
    AppLanguage.en: 'Spend your gold on what the merchant sells.',
    AppLanguage.fr: 'Dépensez votre or pour ce que vend le marchand.',
  },
  'tut_shop_2': {
    AppLanguage.en:
        'You can sell what you carry too: the tag at the top opens the sale.',
    AppLanguage.fr:
        'Vous pouvez aussi vendre ce que vous portez\u00a0: l’étiquette en haut ouvre la vente.',
  },
  'tut_journal_1': {
    AppLanguage.en:
        'The story so far, newest first: each scene and the choice that left it.',
    AppLanguage.fr:
        "L’histoire jusqu’ici, la plus récente d’abord\u00a0: chaque scène et le choix qui l’a conclue.",
  },
  'tut_achievements_1': {
    AppLanguage.en:
        'Every achievement. The ones you have earned are lit; the rest are waiting.',
    AppLanguage.fr:
        'Tous les succès. Ceux obtenus sont allumés\u00a0; les autres vous attendent.',
  },
  'hub_shops_section': {AppLanguage.en: 'Shops', AppLanguage.fr: 'Commerces'},
  'hub_challenges_section': {
    AppLanguage.en: 'Challenges',
    AppLanguage.fr: 'Défis',
  },
  'hub_people_section': {AppLanguage.en: 'People', AppLanguage.fr: 'Habitants'},
  'authoring_comment_label': {
    AppLanguage.en: 'Reviewer comment',
    AppLanguage.fr: 'Commentaire de relecture',
  },
  'authoring_comment_hint': {
    AppLanguage.en: 'A private note about this node, never shown to players',
    AppLanguage.fr: 'Une note privée sur ce nœud, jamais visible des joueurs',
  },
  'review_comments_title': {
    AppLanguage.en: 'Review Comments',
    AppLanguage.fr: 'Commentaires de relecture',
  },
  'level_stats_detail': {
    AppLanguage.en: 'Detail',
    AppLanguage.fr: 'Détail',
  },
  'hold_stat_for_details_hint': {
    AppLanguage.en: 'Hold a stat to see what it does',
    AppLanguage.fr: 'Maintenez une statistique pour voir son effet',
  },
  'no_review_comments_message': {
    AppLanguage.en:
        'No nodes have a reviewer comment yet. Open a node in Edit Mode to leave one.',
    AppLanguage.fr:
        "Aucun nœud n’a de commentaire pour l’instant. Ouvrez un nœud en mode édition pour en laisser un.",
  },
  'export_as_text_option': {
    AppLanguage.en: 'Export as text (.txt)',
    AppLanguage.fr: 'Exporter en texte (.txt)',
  },
  'export_as_json_option': {
    AppLanguage.en: 'Export as JSON (.json)',
    AppLanguage.fr: 'Exporter en JSON (.json)',
  },
  // --- Spoils chest, affixes, battlefield conditions, momentum, charms ---
  'spoils_title': {AppLanguage.en: 'Spoils', AppLanguage.fr: 'Butin'},
  'chest_tier_wooden': {
    AppLanguage.en: 'Wooden Chest',
    AppLanguage.fr: 'Coffre en bois',
  },
  'chest_tier_iron': {
    AppLanguage.en: 'Iron Chest',
    AppLanguage.fr: 'Coffre en fer',
  },
  'chest_tier_silver': {
    AppLanguage.en: 'Silver Chest',
    AppLanguage.fr: "Coffre d’argent",
  },
  'chest_tier_gold': {
    AppLanguage.en: 'Gold Chest',
    AppLanguage.fr: "Coffre d’or",
  },
  'chest_tier_void': {
    AppLanguage.en: 'Void Chest',
    AppLanguage.fr: 'Coffre du Néant',
  },
  'chest_tap_hint': {
    AppLanguage.en: 'Tap the chest to open it.',
    AppLanguage.fr: "Touchez le coffre pour l’ouvrir.",
  },
  'chest_slot_hint': {
    AppLanguage.en: 'Tap each slot to see what you found.',
    AppLanguage.fr: 'Touchez chaque case pour voir ce que vous avez trouvé.',
  },
  'chest_all_revealed_hint': {
    AppLanguage.en: 'Everything is yours.',
    AppLanguage.fr: 'Tout est à vous.',
  },
  'chest_take_button': {AppLanguage.en: 'Take', AppLanguage.fr: 'Prendre'},
  'chest_take_all_button': {
    AppLanguage.en: 'Take all',
    AppLanguage.fr: 'Tout prendre',
  },
  'chest_extra_slot_note': {
    AppLanguage.en: 'Your keen eye found a hidden pouch (+1 slot).',
    AppLanguage.fr: 'Votre œil perçant a trouvé une bourse cachée (+1 case).',
  },
  'fortune_roll_label': {
    AppLanguage.en: 'Fortune roll',
    AppLanguage.fr: 'Jet de fortune',
  },
  'fortune_floor_label': {
    AppLanguage.en: 'Guaranteed at least',
    AppLanguage.fr: 'Garanti au moins',
  },
  'fortune_luck': {AppLanguage.en: 'Luck', AppLanguage.fr: 'Chance'},
  'fortune_elite': {AppLanguage.en: 'Elite', AppLanguage.fr: 'Élite'},
  'fortune_pack': {AppLanguage.en: 'Pack', AppLanguage.fr: 'Meute'},
  'fortune_flawless': {
    AppLanguage.en: 'Flawless',
    AppLanguage.fr: 'Sans faute',
  },
  'fortune_swift': {AppLanguage.en: 'Swift', AppLanguage.fr: 'Rapide'},
  'fortune_critical_finish': {
    AppLanguage.en: 'Critical finish',
    AppLanguage.fr: 'Coup de grâce critique',
  },
  'fortune_affixes': {
    AppLanguage.en: 'Affixed foes',
    AppLanguage.fr: 'Ennemis affixés',
  },
  'fortune_condition': {
    AppLanguage.en: 'Battlefield',
    AppLanguage.fr: 'Terrain',
  },
  'fortune_pity': {
    AppLanguage.en: 'Overdue luck',
    AppLanguage.fr: 'Chance due',
  },
  'chest_auto_open_setting_title': {
    AppLanguage.en: 'Open spoils chests automatically',
    AppLanguage.fr: 'Ouvrir les coffres de butin automatiquement',
  },
  'chest_auto_open_setting_desc': {
    AppLanguage.en:
        'Skips the tap-to-open and reveals every slot at once after a fight.',
    AppLanguage.fr:
        "Saute l’ouverture au toucher et révèle toutes les cases d’un coup après un combat.",
  },
  'alignment_hunters_setting_title': {
    AppLanguage.en: 'Alignment has consequences',
    AppLanguage.fr: "L’alignement a des conséquences",
  },
  'alignment_hunters_setting_desc': {
    AppLanguage.en:
        'Angels hunt the wicked, demons hunt the righteous, and both court the undecided.',
    AppLanguage.fr:
        'Les anges traquent les méchants, les démons traquent les justes, et les deux courtisent les indécis.',
  },
  'affix_venomous': {AppLanguage.en: 'Venomous', AppLanguage.fr: 'Venimeux'},
  // The labels agreed with a feminine French name (enemy_title.dart).
  'affix_venomous_f': {AppLanguage.en: 'Venomous', AppLanguage.fr: 'Venimeuse'},
  'affix_venomous_desc': {
    AppLanguage.en: 'Its attacks poison whoever they hit.',
    AppLanguage.fr: 'Ses attaques empoisonnent leur cible.',
  },
  'affix_armored': {AppLanguage.en: 'Armoured', AppLanguage.fr: 'Cuirassé'},
  'affix_armored_f': {AppLanguage.en: 'Armoured', AppLanguage.fr: 'Cuirassée'},
  'affix_armored_desc': {
    AppLanguage.en:
        'Shrugs off 1 damage from every Attack face. Skills cut through.',
    AppLanguage.fr:
        'Encaisse 1 dégât de chaque face Attaque. Les compétences passent.',
  },
  'affix_skittish': {AppLanguage.en: 'Skittish', AppLanguage.fr: 'Craintif'},
  'affix_skittish_f': {AppLanguage.en: 'Skittish', AppLanguage.fr: 'Craintive'},
  'affix_skittish_desc': {
    AppLanguage.en:
        'Runs below a quarter health, and takes part of the loot with it.',
    AppLanguage.fr:
        "Fuit sous un quart de sa santé, et emporte une partie du butin.",
  },
  'affix_frenzied': {AppLanguage.en: 'Frenzied', AppLanguage.fr: 'Enragé'},
  'affix_frenzied_f': {AppLanguage.en: 'Frenzied', AppLanguage.fr: 'Enragée'},
  'affix_frenzied_desc': {
    AppLanguage.en: 'Hits much harder once below half health.',
    AppLanguage.fr: 'Frappe bien plus fort sous la moitié de sa vie.',
  },
  'affix_pack_leader': {
    AppLanguage.en: 'Pack Leader',
    AppLanguage.fr: 'Chef de meute',
  },
  'affix_pack_leader_desc': {
    AppLanguage.en:
        'While it stands, the rest of the pack hits harder. Kill it first.',
    AppLanguage.fr:
        "Tant qu’il tient debout, le reste de la meute frappe plus fort. Abattez-le en premier.",
  },
  'armored_absorbs_suffix': {
    AppLanguage.en: 'shrugs off part of the blow (armoured).',
    AppLanguage.fr: 'encaisse une partie du coup (cuirassé).',
  },
  'goal_label': {
    AppLanguage.en: 'Goal',
    AppLanguage.fr: 'Objectif',
  },
  'goal_hold': {
    AppLanguage.en: 'Hold the line',
    AppLanguage.fr: 'Tenir la ligne',
  },
  'goal_hold_desc': {
    AppLanguage.en:
        'Survive {n} of their turns. You win whoever still stands, and the pay is better.',
    AppLanguage.fr:
        'Survivez à {n} de leurs tours. Vous gagnez, quoi qu’il reste debout, et la paie est meilleure.',
  },
  'goal_rout': {
    AppLanguage.en: 'Rout',
    AppLanguage.fr: 'Déroute',
  },
  'goal_rout_desc': {
    AppLanguage.en: 'Bring down their captain and the rest flee.',
    AppLanguage.fr: 'Abattez leur capitaine et les autres s’enfuient.',
  },
  'goal_subdue': {
    AppLanguage.en: 'Subdue',
    AppLanguage.fr: 'Maîtriser',
  },
  'goal_subdue_desc': {
    AppLanguage.en:
        'Bring them under {pct} % health and they yield and pay a ransom. Kill them outright and you get only the usual spoils.',
    AppLanguage.fr:
        'Amenez-les sous {pct} % de vie et ils se rendent et paient une rançon. Tuez-les d’un coup et vous n’avez que le butin habituel.',
  },
  'goal_chip_hold': {
    AppLanguage.en: 'Hold {r}/{n}',
    AppLanguage.fr: 'Tenir {r}/{n}',
  },
  'goal_captain': {
    AppLanguage.en: 'Captain',
    AppLanguage.fr: 'Capitaine',
  },
  'goal_won_hold_log': {
    AppLanguage.en: 'You held the line.',
    AppLanguage.fr: 'Vous avez tenu la ligne.',
  },
  'goal_won_rout_log': {
    AppLanguage.en: 'The captain falls and the rest scatter.',
    AppLanguage.fr: 'Le capitaine tombe et les autres se dispersent.',
  },
  'goal_yield_log': {
    AppLanguage.en: '{name} yields.',
    AppLanguage.fr: '{name} se rend.',
  },
  'doctrine_label': {
    AppLanguage.en: 'Doctrine',
    AppLanguage.fr: 'Doctrine',
  },
  'doctrine_dominion': {
    AppLanguage.en: 'The Writ',
    AppLanguage.fr: 'L’Édit',
  },
  'doctrine_dominion_desc': {
    AppLanguage.en:
        'Every third round, your skill faces fall silent. Its soldiers favour heavy armour.',
    AppLanguage.fr:
        'Tous les trois tours, vos faces de compétence se taisent. Ses soldats préfèrent les lourdes armures.',
  },
  'doctrine_crows': {
    AppLanguage.en: 'The Short Con',
    AppLanguage.fr: 'La Combine',
  },
  'doctrine_crows_desc': {
    AppLanguage.en:
        'Each hit they land lifts gold, and what a Crow still carries at the end is missing from the spoils. They would rather run than die.',
    AppLanguage.fr:
        'Chaque coup qu’elles portent prend de l’or, et ce qu’une Corneille porte encore à la fin manque au butin. Elles préfèrent fuir que mourir.',
  },
  'doctrine_penitents': {
    AppLanguage.en: 'Zeal',
    AppLanguage.fr: 'La Ferveur',
  },
  'doctrine_penitents_desc': {
    AppLanguage.en: 'They fight harder the more they bleed.',
    AppLanguage.fr: 'Ils frappent plus fort à mesure qu’ils saignent.',
  },
  'doctrine_choir': {
    AppLanguage.en: 'Judgement',
    AppLanguage.fr: 'Le Jugement',
  },
  'doctrine_choir_desc': {
    AppLanguage.en: 'Sentinels in shining plate shrug off light blows.',
    AppLanguage.fr:
        'Des sentinelles en armure étincelante encaissent les coups légers.',
  },
  'doctrine_pit': {
    AppLanguage.en: 'Corruption',
    AppLanguage.fr: 'La Souillure',
  },
  'doctrine_pit_desc': {
    AppLanguage.en: 'The Pit’s things foul every wound they deal.',
    AppLanguage.fr:
        'Les créatures de la Fosse souillent chaque blessure qu’elles infligent.',
  },
  'doctrine_giants': {
    AppLanguage.en: 'Stone-Skin',
    AppLanguage.fr: 'La Peau de pierre',
  },
  'doctrine_giants_desc': {
    AppLanguage.en:
        'The giants of Highhearth wear their hills: light blows barely mark them.',
    AppLanguage.fr:
        'Les géants de Haut-Âtre portent leurs collines : les coups légers les marquent à peine.',
  },
  'doctrine_tidekin': {
    AppLanguage.en: 'Ebb and Flow',
    AppLanguage.fr: 'Flux et reflux',
  },
  'doctrine_tidekin_desc': {
    AppLanguage.en: 'They give ground when hurt and return with the tide.',
    AppLanguage.fr:
        'Ils cèdent du terrain quand ils sont blessés et reviennent avec la marée.',
  },
  'writ_log': {
    AppLanguage.en: 'The Writ falls: your skill faces fall silent this round.',
    AppLanguage.fr:
        'L’Édit tombe : vos faces de compétence se taisent ce tour.',
  },
  'plunder_hit_log': {
    AppLanguage.en: '{name} lifts {n} gold.',
    AppLanguage.fr: '{name} vous prend {n} or.',
  },
  'plunder_loss_log': {
    AppLanguage.en: 'Thieves slip away with {n} gold.',
    AppLanguage.fr: 'Des voleurs s’échappent avec {n} or.',
  },
  'plunder_stash_chip': {
    AppLanguage.en: 'Carries {n} gold',
    AppLanguage.fr: 'Porte {n} or',
  },
  'quick_resolve_button': {
    AppLanguage.en: 'Quick resolve',
    AppLanguage.fr: 'Résolution rapide',
  },
  'quick_resolve_hint': {
    AppLanguage.en:
        'You have beaten these before. The dice roll themselves; stop whenever you like.',
    AppLanguage.fr:
        'Vous les avez déjà battus. Les dés se lancent seuls ; arrêtez quand vous voulez.',
  },
  'quick_resolve_running': {
    AppLanguage.en: 'Quick resolve…',
    AppLanguage.fr: 'Résolution rapide…',
  },
  'quick_resolve_stop': {
    AppLanguage.en: 'Stop',
    AppLanguage.fr: 'Arrêter',
  },
  'quick_resolve_paused': {
    AppLanguage.en: 'Quick resolve stops: the party is hurt.',
    AppLanguage.fr: 'La résolution rapide s’arrête : le groupe est blessé.',
  },
  'loadout_title': {
    AppLanguage.en: 'Die for this fight',
    AppLanguage.fr: 'Dé pour ce combat',
  },
  'loadout_known_weak': {
    AppLanguage.en: 'Known weaknesses: {e}',
    AppLanguage.fr: 'Faiblesses connues : {e}',
  },
  'loadout_die_hits': {
    AppLanguage.en: 'This die hits: {e}',
    AppLanguage.fr: 'Ce dé frappe : {e}',
  },
  'loadout_die_misses': {
    AppLanguage.en: 'This die hits none of them',
    AppLanguage.fr: 'Ce dé n’en frappe aucune',
  },
  'parry_off': {
    AppLanguage.en: 'Parry…',
    AppLanguage.fr: 'Parer…',
  },
  'parry_on': {
    AppLanguage.en: 'Parry {name}',
    AppLanguage.fr: 'Parer {name}',
  },
  'parry_tip': {
    AppLanguage.en:
        'Set this guard on one enemy’s coming blow: it counts half again, and a blow it stops is answered.',
    AppLanguage.fr:
        'Placez cette garde sur le prochain coup d’un ennemi : elle compte une fois et demie, et un coup arrêté net reçoit une riposte.',
  },
  'parry_set_log': {
    AppLanguage.en: '{name} readies a parry against {enemy} ({n}).',
    AppLanguage.fr: '{name} prépare une parade contre {enemy} ({n}).',
  },
  'parry_stopped_log': {
    AppLanguage.en: '{enemy}’s blow is turned aside and answered for {n}.',
    AppLanguage.fr:
        'Le coup de {enemy} est détourné et reçoit une riposte de {n}.',
  },
  'parry_soaks_log': {
    AppLanguage.en: 'The parry soaks {n} of {enemy}’s blow.',
    AppLanguage.fr: 'La parade absorbe {n} du coup de {enemy}.',
  },
  'reaction_conduct': {
    AppLanguage.en: 'Conduct',
    AppLanguage.fr: 'Conduction',
  },
  'reaction_conduct_desc': {
    AppLanguage.en:
        'Water and Lightning: the hit does half again, and arcs to the others.',
    AppLanguage.fr:
        'Eau et Foudre : le coup fait moitié plus et se propage aux autres.',
  },
  'reaction_shatter': {
    AppLanguage.en: 'Shatter',
    AppLanguage.fr: 'Éclatement',
  },
  'reaction_shatter_desc': {
    AppLanguage.en:
        'Fire and Ice: the hit does much more and breaks the guard.',
    AppLanguage.fr: 'Feu et Glace : le coup fait bien plus et brise la garde.',
  },
  'reaction_firestorm': {
    AppLanguage.en: 'Firestorm',
    AppLanguage.fr: 'Tempête de feu',
  },
  'reaction_firestorm_desc': {
    AppLanguage.en: 'Fire and Wind: the blaze catches every other enemy.',
    AppLanguage.fr: 'Feu et Vent : le brasier gagne tous les autres ennemis.',
  },
  'reaction_freeze': {
    AppLanguage.en: 'Freeze',
    AppLanguage.fr: 'Gel',
  },
  'reaction_freeze_desc': {
    AppLanguage.en: 'Water and Ice: the enemy is stunned for a turn.',
    AppLanguage.fr: 'Eau et Glace : l’ennemi est étourdi pour un tour.',
  },
  'reaction_sandblast': {
    AppLanguage.en: 'Sandblast',
    AppLanguage.fr: 'Tempête de sable',
  },
  'reaction_sandblast_desc': {
    AppLanguage.en: 'Earth and Wind: the enemy is weakened.',
    AppLanguage.fr: 'Terre et Vent : l’ennemi est affaibli.',
  },
  'reaction_eclipse': {
    AppLanguage.en: 'Eclipse',
    AppLanguage.fr: 'Éclipse',
  },
  'reaction_eclipse_desc': {
    AppLanguage.en: 'Light and Void: the hit does double.',
    AppLanguage.fr: 'Lumière et Néant : le coup fait le double.',
  },
  'reaction_log': {
    AppLanguage.en: '{reaction}! {name} is caught in it.',
    AppLanguage.fr: '{reaction} ! {name} est pris dedans.',
  },
  'reaction_log_bonus': {
    AppLanguage.en: '{reaction}! {name} takes {n} more.',
    AppLanguage.fr: '{reaction} ! {name} subit {n} de plus.',
  },
  'reaction_freeze_resisted': {
    AppLanguage.en: '{name} shrugs off the freeze.',
    AppLanguage.fr: '{name} ignore le gel.',
  },
  'reaction_primed_tip': {
    AppLanguage.en: 'Primed by {e}. Strike it with {p} to spring a reaction.',
    AppLanguage.fr:
        'Amorcé par {e}. Frappez-le avec {p} pour provoquer une réaction.',
  },
  'squad_healer': {
    AppLanguage.en: 'Healer',
    AppLanguage.fr: 'Soigneur',
  },
  'squad_healer_desc': {
    AppLanguage.en:
        'Mends its most wounded friend each turn, but hits weaker. Kill it first.',
    AppLanguage.fr:
        'Soigne chaque tour son allié le plus blessé, mais frappe plus faiblement. Tuez-le en premier.',
  },
  'squad_guard': {
    AppLanguage.en: 'Guard',
    AppLanguage.fr: 'Garde',
  },
  'squad_guard_desc': {
    AppLanguage.en:
        'While it stands, blows on the others are cut by a quarter. A Pierce goes through.',
    AppLanguage.fr:
        'Tant qu’il tient, les coups portés aux autres sont réduits d’un quart. Une Perforation passe.',
  },
  'squad_striker': {
    AppLanguage.en: 'Striker',
    AppLanguage.fr: 'Frappeur',
  },
  'squad_striker_desc': {
    AppLanguage.en: 'Hits harder on less health. It dies fast if it is hit.',
    AppLanguage.fr:
        'Frappe plus fort avec moins de vie. Il tombe vite s’il est touché.',
  },
  'squad_healer_mends': {
    AppLanguage.en: '{healer} mends {name} for {n}.',
    AppLanguage.fr: '{healer} soigne {name} de {n}.',
  },
  'squad_guard_covers': {
    AppLanguage.en: 'The guard covers {name}: {n} less.',
    AppLanguage.fr: 'Le garde couvre {name} : {n} de moins.',
  },
  'response_provoked': {
    AppLanguage.en: '{name} is provoked by the heavy blow.',
    AppLanguage.fr: '{name} est provoqué par ce coup violent.',
  },
  'response_pressing': {
    AppLanguage.en: '{name} presses: nobody struck back.',
    AppLanguage.fr: '{name} presse son avantage : personne n’a riposté.',
  },
  'response_hunts': {
    AppLanguage.en: '{name} turns on {target}.',
    AppLanguage.fr: '{name} se tourne vers {target}.',
  },
  'response_provoked_chip': {
    AppLanguage.en: 'Provoked',
    AppLanguage.fr: 'Provoqué',
  },
  'response_pressing_chip': {
    AppLanguage.en: 'Pressing',
    AppLanguage.fr: 'Presse',
  },
  'flees_suffix': {
    AppLanguage.en: 'breaks and flees the fight!',
    AppLanguage.fr: 'panique et fuit le combat\u00a0!',
  },
  // A foe that flees says so on the board (foe_flight.dart).
  'foe_flees_word': {AppLanguage.en: 'Flees!', AppLanguage.fr: 'Fuit\u00a0!'},
  'foe_fled_tag': {AppLanguage.en: 'Fled', AppLanguage.fr: 'En fuite'},
  // The fight-length rules (fight_length.dart).
  'execute_log': {
    AppLanguage.en: '{name} is struck down where it staggers.',
    AppLanguage.fr: '{name} est abattu là où il chancelle.',
  },
  'pack_breaks_log': {
    AppLanguage.en: 'Their leader is down, and the pack breaks.',
    AppLanguage.fr: 'Leur chef est à terre, et la meute se disperse.',
  },
  'tide_turns_log': {
    AppLanguage.en:
        'The tide of the fight turns: your blows land {party}% harder, theirs {enemies}%.',
    AppLanguage.fr:
        'Le combat bascule\u00a0: vos coups portent {party}\u00a0% plus fort, les leurs {enemies}\u00a0%.',
  },
  // The professions' cores (profession_cores.dart).
  'fury_full_log': {
    AppLanguage.en: 'Your fury is full: the next blow lands heavy.',
    AppLanguage.fr:
        'Votre fureur est à son comble\u00a0: le prochain coup portera lourd.',
  },
  'fury_heavy_log': {
    AppLanguage.en: 'Fury breaks loose: a heavy blow!',
    AppLanguage.fr: 'La fureur se déchaîne\u00a0: un coup lourd\u00a0!',
  },
  'flurry_log': {
    AppLanguage.en: 'A flurry: two quick strikes.',
    AppLanguage.fr: 'Une rafale\u00a0: deux coups rapides.',
  },
  'watchfire_burn_log': {
    AppLanguage.en: 'The Watchfire burns {name} for {n}.',
    AppLanguage.fr: 'Le Feu de veille brûle {name} de {n}.',
  },
  'watchfire_round_log': {
    AppLanguage.en: 'What is left of the Watchfire burns {name} for {n}.',
    AppLanguage.fr: 'Ce qui reste du Feu de veille brûle {name} de {n}.',
  },
  'spec_verdict_log': {
    AppLanguage.en: 'The Verdict: the last face of the run strikes double.',
    AppLanguage.fr:
        'Le Verdict\u00a0: la dernière face de la série frappe double.',
  },
  'spec_vanguard_heal_log': {
    AppLanguage.en: 'The lantern\'s fire against the dark heals you {n} HP.',
    AppLanguage.fr:
        'Le feu de la lanterne contre les ténèbres vous rend {n} PV.',
  },
  'spec_rot_log': {
    AppLanguage.en: 'The Rot spreads in {name}: {n} a turn.',
    AppLanguage.fr: 'La Pourriture gagne {name}\u00a0: {n} par tour.',
  },
  'spec_ashen_log': {
    AppLanguage.en:
        'The fire gives back: 1 mana, a little health, an affliction lifted.',
    AppLanguage.fr:
        'Le feu rend\u00a0: 1 de mana, un peu de vie, une affliction levée.',
  },
  'spec_ashen_log_mage': {
    AppLanguage.en:
        'The fire gives back: 1 ink, a little health, an affliction lifted.',
    AppLanguage.fr:
        'Le feu rend\u00a0: 1 d’encre, un peu de vie, une affliction levée.',
  },
  'spec_vigil_log': {
    AppLanguage.en: 'The long vigil mends you {n} HP.',
    AppLanguage.fr: 'La longue veille vous refait {n} PV.',
  },
  'spec_censer_log': {
    AppLanguage.en: 'Mana spills from the censer and burns {name} for {n}.',
    AppLanguage.fr: 'Le mana déborde de l’encensoir et brûle {name} de {n}.',
  },
  'spec_censer_log_mage': {
    AppLanguage.en: 'Ink spills from the censer and burns {name} for {n}.',
    AppLanguage.fr: 'L’encre déborde de l’encensoir et brûle {name} de {n}.',
  },
  'spec_toll_log': {
    AppLanguage.en: 'The storm collects its toll: {n} HP back.',
    AppLanguage.fr: 'L’orage perçoit son péage\u00a0: {n} PV repris.',
  },
  'spec_halved_log': {
    AppLanguage.en:
        '{clan}, turned against you: {spec} plays only every other round.',
    AppLanguage.fr:
        '{clan} : en froid avec vous, {spec} ne joue qu’un tour sur deux.',
  },
  'spec_asleep_log': {
    AppLanguage.en: '{clan}, hunting you: {spec} sleeps.',
    AppLanguage.fr: '{clan} : la traque est ouverte, {spec} sommeille.',
  },
  'spec_stitch_log': {
    AppLanguage.en:
        'Stitch-Thrust: what heals past full strikes {name} for {n}.',
    AppLanguage.fr:
        'Point de couture\u00a0: le soin en trop frappe {name} pour {n}.',
  },
  'spec_broadside_log': {
    AppLanguage.en:
        'Second Broadside: the face goes back to the bottom of the run, and you draw again.',
    AppLanguage.fr:
        'Seconde bordée\u00a0: la face retourne au fond de la série, et vous tirez de nouveau.',
  },
  // Mercy for a rival's hunter (v1.387, hunter_mercy.dart). Placeholder
  // words, for Narrative.
  'mercy_title': {
    AppLanguage.en: '{name} drops the weapon.',
    AppLanguage.fr: '{name} lâche son arme.',
  },
  'mercy_body': {
    AppLanguage.en:
        'The blade is down, and the choice is yours: show mercy, and see what comes of it, or finish it and take the spoils.',
    AppLanguage.fr:
        'L’arme est à terre, et le choix est à vous\u00a0: faire grâce, et voir ce qui en naîtra\u00a0; ou achever, et prendre le butin.',
  },
  'mercy_read_good': {
    AppLanguage.en:
        'A glance is enough (Perception): a heart that holds to what is good',
    AppLanguage.fr:
        'Un regard suffit (Perception)\u00a0: un cœur qui tient au bien',
  },
  'mercy_read_neutral': {
    AppLanguage.en:
        'A glance is enough (Perception): a heart that leans neither way',
    AppLanguage.fr:
        'Un regard suffit (Perception)\u00a0: un cœur qui ne penche d’aucun côté',
  },
  'mercy_read_evil': {
    AppLanguage.en:
        'A glance is enough (Perception): a heart with little good left in it',
    AppLanguage.fr:
        'Un regard suffit (Perception)\u00a0: un cœur où il reste peu de bien',
  },
  'mercy_read_close': {
    AppLanguage.en: ', and not far from your own.',
    AppLanguage.fr: ', pas si loin du vôtre.',
  },
  'mercy_read_far': {
    AppLanguage.en: ', and far from your own.',
    AppLanguage.fr: ', loin du vôtre.',
  },
  'mercy_spare_button': {
    AppLanguage.en: 'Show mercy',
    AppLanguage.fr: 'Faire grâce',
  },
  'mercy_finish_button': {
    AppLanguage.en: 'Finish it',
    AppLanguage.fr: 'Achever',
  },
  'mercy_spare_sub': {
    AppLanguage.en: '{clan} {n} · no gold, no loot',
    AppLanguage.fr: '{clan} {n} · ni or, ni butin',
  },
  'mercy_finish_sub': {
    AppLanguage.en: '{clan} {n} · the spoils are yours',
    AppLanguage.fr: '{clan} {n} · le butin est à vous',
  },
  'mercy_spared_log': {
    AppLanguage.en: '{name} looks at you a long moment, then goes.',
    AppLanguage.fr: '{name} vous regarde un long moment, puis s’en va.',
  },
  'mercy_finished_log': {
    AppLanguage.en: 'It is quick. {name} will hunt no one again.',
    AppLanguage.fr: 'C’est vite fait. {name} ne traquera plus personne.',
  },
  'spec_tribunal_log': {
    AppLanguage.en:
        'The Tribunal hears the case once: the Well refills by a third.',
    AppLanguage.fr:
        'Le Tribunal entend l’affaire une fois\u00a0: le Puits se remplit d’un tiers.',
  },
  'spec_briar_log': {
    AppLanguage.en: 'The briar bites back: {name} takes {n}.',
    AppLanguage.fr: 'La ronce rend le coup\u00a0: {name} subit {n}.',
  },
  'trail_ahead_log': {
    AppLanguage.en: 'On the trail ahead: {face}.',
    AppLanguage.fr: 'Sur la piste, à venir\u00a0: {face}.',
  },
  'tide_rises_log': {
    AppLanguage.en: 'The tide rises: yours +{party}%, theirs +{enemies}%.',
    AppLanguage.fr:
        'La marée monte\u00a0: les vôtres +{party}\u00a0%, les leurs +{enemies}\u00a0%.',
  },
  // The place's rule over a fight (v5.2 step 4, context_rules.dart).
  // What the foe is (foe_kind.dart). Placeholder words, for Narrative.
  'foe_tiring_log': {
    AppLanguage.en: '{name} is tiring: its blows land softer.',
    AppLanguage.fr: '{name} se fatigue\u00a0: ses coups portent moins.',
  },
  'reinforce_allies_log': {
    AppLanguage.en: 'The people {of} join the fight: {n} to each foe.',
    AppLanguage.fr:
        'Les gens {of} se joignent au combat\u00a0: {n} à chaque ennemi.',
  },
  'reinforce_foes_log': {
    AppLanguage.en: 'The people {of} fall on you: {n} to each of you.',
    AppLanguage.fr:
        'Les gens {of} vous tombent dessus\u00a0: {n} à chacun de vous.',
  },
  'foe_crumbles_log': {
    AppLanguage.en: '{name} crumbles ({n}).',
    AppLanguage.fr: '{name} s’effrite ({n}).',
  },
  'boss_enraged_log': {
    AppLanguage.en: 'Something snaps: the boss fights like a cornered thing.',
    AppLanguage.fr:
        'Quelque chose cède\u00a0: le boss se bat comme une bête acculée.',
  },
  'context_mist_mark': {AppLanguage.en: 'Mist', AppLanguage.fr: 'Brume'},
  'context_mist_omen_mark': {
    AppLanguage.en: 'Mist next round',
    AppLanguage.fr: 'Brume au prochain tour',
  },
  'context_mist_tip': {
    AppLanguage.en:
        'Marsh mist: each round, both sides lose {a}% of their health a level. It never finishes anyone.',
    AppLanguage.fr:
        'Brume du marais\u00a0: à chaque tour, les deux camps perdent {a}\u00a0% de leur santé par niveau. Elle n’achève personne.',
  },
  'context_heat_mark': {AppLanguage.en: 'Heat', AppLanguage.fr: 'Chaleur'},
  'context_heat_omen_mark': {
    AppLanguage.en: 'Heat next round',
    AppLanguage.fr: 'Chaleur au prochain tour',
  },
  'context_heat_tip': {
    AppLanguage.en:
        'Desert heat: each round, both sides lose {a}% of their health a level, and heal {b}% less. It never finishes anyone.',
    AppLanguage.fr:
        'Chaleur du désert\u00a0: à chaque tour, les deux camps perdent {a}\u00a0% de leur santé par niveau et soignent {b}\u00a0% de moins. Elle n’achève personne.',
  },
  'context_water_mark': {AppLanguage.en: 'Water', AppLanguage.fr: 'Eau'},
  'context_water_omen_mark': {
    AppLanguage.en: 'Water next round',
    AppLanguage.fr: 'Eau au prochain tour',
  },
  'context_water_tip': {
    AppLanguage.en:
        'Rising water: a level more each round (three at most). Your blows and your healing grow {a}% a level, the enemies\u2019 blows {b}%.',
    AppLanguage.fr:
        'Eau qui monte\u00a0: un niveau de plus à chaque tour (trois au plus). Vos coups et vos soins gagnent {a}\u00a0% par niveau, les coups ennemis {b}\u00a0%.',
  },
  'context_holy_mark': {
    AppLanguage.en: 'Holy ground',
    AppLanguage.fr: 'Sol sacré',
  },
  'context_holy_omen_mark': {
    AppLanguage.en: 'Holy ground stirs next round',
    AppLanguage.fr: 'Le sol sacré s’éveille au prochain tour',
  },
  'context_holy_tip': {
    AppLanguage.en:
        'Sanctified ground: each level, healing fades {a}% and Light strikes {b}% harder.',
    AppLanguage.fr:
        'Sol sanctifié\u00a0: à chaque niveau, les soins faiblissent de {a}\u00a0% et la Lumière frappe {b}\u00a0% plus fort.',
  },
  'context_guards_mark': {
    AppLanguage.en: 'The watch',
    AppLanguage.fr: 'Le guet'
  },
  'context_guards_omen_mark': {
    AppLanguage.en: 'Whistle: the watch next round',
    AppLanguage.fr: 'Sifflet\u00a0: le guet au prochain tour',
  },
  'context_guards_tip': {
    AppLanguage.en:
        'The watch breaks fights up in the streets: from round {a}, whoever is ahead on health wins; if neither is, both walk away.',
    AppLanguage.fr:
        'Le guet sépare les combats dans les rues\u00a0: à partir du tour {a}, celui qui mène en santé gagne\u00a0; sinon, chacun s’en va.',
  },
  'boss_enraged_mark': {AppLanguage.en: 'Enraged', AppLanguage.fr: 'Enragé'},
  'boss_enraged_tip': {
    AppLanguage.en: 'The tide has turned: the boss strikes harder every round.',
    AppLanguage.fr:
        'La marée a tourné\u00a0: le boss frappe plus fort à chaque tour.',
  },
  'context_mist_omen': {
    AppLanguage.en:
        'A green haze lifts from the reeds, and the air tastes of rot.',
    AppLanguage.fr:
        'Une brume verte se lève des roseaux, et l’air a un goût de pourriture.',
  },
  'context_mist_log': {
    AppLanguage.en: 'The marsh mist thickens ({n}): it eats at both sides.',
    AppLanguage.fr:
        'La brume du marais s’épaissit ({n})\u00a0: elle ronge les deux camps.',
  },
  'context_heat_omen': {
    AppLanguage.en:
        'The air begins to shimmer, and the ground gives back the heat.',
    AppLanguage.fr: 'L’air se met à trembler, et le sol rend la chaleur.',
  },
  'context_heat_log': {
    AppLanguage.en:
        'The heat climbs ({n}): it wears both sides down, and wounds close slower.',
    AppLanguage.fr:
        'La chaleur monte ({n})\u00a0: elle use les deux camps, et les plaies se ferment moins bien.',
  },
  'context_water_omen': {
    AppLanguage.en:
        'Water seeps in round your feet; dust sifts down from the vault.',
    AppLanguage.fr:
        'L’eau s’infiltre autour de vos pieds\u00a0; la poussière tombe de la voûte.',
  },
  'context_water_log': {
    AppLanguage.en:
        'The ground gives way ({n}): every blow lands harder, yours most.',
    AppLanguage.fr:
        'Le sol cède ({n})\u00a0: chaque coup porte plus fort, les vôtres surtout.',
  },
  'context_holy_omen': {
    AppLanguage.en: 'The candles of this place gutter, though no wind moves.',
    AppLanguage.fr:
        'Les cierges de ce lieu vacillent, bien que nul vent ne souffle.',
  },
  'context_holy_log': {
    AppLanguage.en:
        'The holy ground stirs ({n}): healing fades, and Light strikes harder.',
    AppLanguage.fr:
        'Le sol sacré s’éveille ({n})\u00a0: les soins faiblissent, et la Lumière frappe plus fort.',
  },
  'context_guards_omen': {
    AppLanguage.en:
        'A whistle down the street, then boots: the watch is coming.',
    AppLanguage.fr:
        'Un sifflet dans la rue, puis des bottes\u00a0: le guet arrive.',
  },
  'context_guards_log': {
    AppLanguage.en:
        'The watch breaks the fight up. Both sides walk away; nothing is won.',
    AppLanguage.fr:
        'Le guet sépare les combattants. Chacun s’en va\u00a0; rien n’est gagné.',
  },
  'context_guards_won_log': {
    AppLanguage.en:
        'The watch breaks the fight up, and your foes, the worse for it, scatter.',
    AppLanguage.fr:
        'Le guet sépare les combattants, et vos ennemis, les plus mal en point, se dispersent.',
  },
  // The fight screen's marks for those rules (v1.368).
  'tide_mark': {AppLanguage.en: 'Tide ×{n}', AppLanguage.fr: 'Marée ×{n}'},
  'tide_soon_mark': {
    AppLanguage.en: 'Tide in {n}',
    AppLanguage.fr: 'Marée dans {n}',
  },
  'tide_mark_tip': {
    AppLanguage.en:
        'The fight drags on: every blow grows, yours too. Yours +{party}%, theirs +{enemies}%, and more each round.',
    AppLanguage.fr:
        'Le combat s’éternise\u00a0: chaque coup grossit, les vôtres aussi. Les vôtres +{party}\u00a0%, les leurs +{enemies}\u00a0%, et davantage à chaque manche.',
  },
  'tide_soon_tip': {
    AppLanguage.en:
        'The fight will drag on: from round {round} every blow grows, yours too. Yours {party}% a round, theirs {enemies}%.',
    AppLanguage.fr:
        'Le combat va s’éterniser\u00a0: dès la manche {round}, chaque coup grossit, les vôtres aussi. Les vôtres {party}\u00a0% par manche, les leurs {enemies}\u00a0%.',
  },
  'execute_tick_tip': {
    AppLanguage.en: 'Struck below this line, it falls.',
    AppLanguage.fr: 'Frappé sous ce trait, il tombe.',
  },
  'wavering_label': {AppLanguage.en: 'Wavering', AppLanguage.fr: 'Hésitant'},
  'wavering_tip': {
    AppLanguage.en: 'Under a quarter of its health: it may flee each round.',
    AppLanguage.fr:
        'Sous le quart de sa santé\u00a0: il peut fuir à chaque manche.',
  },
  'wavering_tip_tower': {
    AppLanguage.en:
        'Low on health: it may flee each round. Charisma raises the line.',
    AppLanguage.fr:
        'Peu de santé\u00a0: il peut fuir à chaque manche. Le Charisme relève ce seuil.',
  },
  'chill_tip_mage': {
    AppLanguage.en:
        'Chilled ({n}): its hits are weaker. Enough chill freezes it, and it loses a turn. The chill holds (a boss\u2019s fades); a blot, or Fire, melts it.',
    AppLanguage.fr:
        'Transi ({n})\u00a0: ses coups sont plus faibles. Assez de froid le gèle et lui fait perdre un tour. Le froid tient (celui d\u2019un boss s\u2019atténue)\u00a0; un pâté, ou le Feu, le fait fondre.',
  },
  'frozen_tip_mage': {
    AppLanguage.en:
        'Frozen: it loses its next turn. A physical blow lands as a critical, and the ice holds.',
    AppLanguage.fr:
        'Gelé\u00a0: il perd son prochain tour. Un coup physique frappe en critique, et la glace tient.',
  },
  'heal_fatigue_tip': {
    AppLanguage.en: 'Healing fatigue: this heal gives {pct}% of its worth.',
    AppLanguage.fr:
        'Fatigue des soins\u00a0: ce soin ne donne que {pct}\u00a0% de sa valeur.',
  },
  'fury_heavy': {AppLanguage.en: 'HEAVY', AppLanguage.fr: 'LOURD'},
  'fury_over': {AppLanguage.en: 'OVER', AppLanguage.fr: 'TROP'},
  'fury_delays_heavy': {
    AppLanguage.en: 'delays the heavy blow',
    AppLanguage.fr: 'retarde le coup lourd',
  },
  'fury_costs': {AppLanguage.en: 'Costs', AppLanguage.fr: 'Coûte'},
  'fury_once_round': {
    AppLanguage.en: 'Once a round, between rolls.',
    AppLanguage.fr: 'Une fois par tour, entre deux lancers.',
  },
  'fury_blood_price': {
    AppLanguage.en: 'Blood Price',
    AppLanguage.fr: 'Prix du sang'
  },
  'fury_blood_price_tip': {
    AppLanguage.en:
        'Once a round, at 4 Fury, pay 8% of your max health for the 5th notch.',
    AppLanguage.fr:
        'Une fois par tour, à 4 Fureur, payez 8\u00a0% de votre santé max pour la 5e encoche.',
  },
  // Why a Fury art is dimmed (bastionArtDud, v2.10.474; Narrative's words).
  'bastion_dud_shoulder': {
    AppLanguage.en: 'Not enough armour to lean on.',
    AppLanguage.fr: 'Pas assez d\u2019armure pour s\u2019y appuyer.',
  },
  'bastion_dud_brace': {
    AppLanguage.en: 'Your armour is already full.',
    AppLanguage.fr: 'Votre armure est déjà pleine.',
  },
  'bastion_dud_ram': {
    AppLanguage.en: 'No armour to ram with.',
    AppLanguage.fr: 'Pas d\u2019armure pour le Bélier.',
  },
  'fury_art_brace': {AppLanguage.en: 'Brace', AppLanguage.fr: 'Arc-boutement'},
  'fury_art_brace_tip': {
    AppLanguage.en: 'Raises your armour meter by 3 (up to its cap).',
    AppLanguage.fr: 'Élève votre jauge d’armure de 3 (jusqu’à son plafond).',
  },
  'fury_art_shoulder_in': {
    AppLanguage.en: 'Shoulder In',
    AppLanguage.fr: 'Coup d’épaule'
  },
  'fury_art_shoulder_in_tip': {
    AppLanguage.en:
        'Your strike this round adds a quarter of the armour meter (at most 6). Wasted if your die doesn’t strike this round.',
    AppLanguage.fr:
        'Votre coup de ce tour ajoute le quart de la jauge d’armure (6 au plus). Perdu si votre dé ne frappe pas ce tour.',
  },
  'fury_art_ram': {AppLanguage.en: 'Ram', AppLanguage.fr: 'Bélier'},
  'fury_art_ram_tip': {
    AppLanguage.en:
        'Your strike this round adds the whole armour meter as damage; the meter then falls to half. Wasted if your die doesn’t strike this round.',
    AppLanguage.fr:
        'Votre coup de ce tour ajoute toute la jauge d’armure en dégâts\u00a0; la jauge tombe ensuite à la moitié. Perdu si votre dé ne frappe pas ce tour.',
  },
  'starter_locked': {
    AppLanguage.en: 'opens on floor {n}',
    AppLanguage.fr: 's’ouvre à l’étage {n}',
  },
  'starter_rogue_quick': {
    AppLanguage.en: 'Quick Hands',
    AppLanguage.fr: 'Mains lestes',
  },
  'starter_rogue_quick_tip': {
    AppLanguage.en:
        'Once a round, a face rolled away that does not strike carves 1 Edge too.',
    AppLanguage.fr:
        'Une fois par tour, une face écartée qui ne frappe pas grave aussi 1 Fil.',
  },
  'starter_rogue_twist': {
    AppLanguage.en: 'Twist the Knife',
    AppLanguage.fr: 'Retourner la lame',
  },
  'starter_rogue_twist_tip': {
    AppLanguage.en:
        'An Edge strike on a foe below half its health hits 2 harder.',
    AppLanguage.fr:
        'Un coup de Fil sur un ennemi sous la moitié de sa santé frappe 2 de plus.',
  },
  'starter_rogue_lowblow': {
    AppLanguage.en: 'Low Blow',
    AppLanguage.fr: 'Coup bas',
  },
  'starter_rogue_lowblow_tip': {
    AppLanguage.en: 'An Edge strike Weakens its target 10% for a turn.',
    AppLanguage.fr: 'Un coup de Fil affaiblit sa cible de 10 % pour un tour.',
  },
  'starter_cleric_ward': {
    AppLanguage.en: 'Ember Ward',
    AppLanguage.fr: 'Garde de braise',
  },
  'starter_cleric_ward_tip': {
    AppLanguage.en:
        'Once a round, a Defend face rolled away kindles the fire too.',
    AppLanguage.fr:
        'Une fois par tour, une face de défense écartée attise aussi le feu.',
  },
  'starter_cleric_coals': {
    AppLanguage.en: 'Bank the Coals',
    AppLanguage.fr: 'Garder la braise',
  },
  'starter_cleric_coals_tip': {
    AppLanguage.en: 'A quarter of the fire stays after the round’s burn.',
    AppLanguage.fr: 'Un quart du feu reste après la brûlure du tour.',
  },
  'starter_cleric_sanctuary': {
    AppLanguage.en: 'Sanctuary',
    AppLanguage.fr: 'Sanctuaire',
  },
  'starter_cleric_sanctuary_tip': {
    AppLanguage.en: 'When the round’s fire burns, it heals you 1.',
    AppLanguage.fr: 'Quand le feu du tour brûle, il vous soigne de 1.',
  },
  'starter_ranger_breath': {
    AppLanguage.en: 'Steady Breath',
    AppLanguage.fr: 'Souffle posé',
  },
  'starter_ranger_breath_tip': {
    AppLanguage.en:
        'Once a round, a face that does not strike carves 1 Aim too.',
    AppLanguage.fr:
        'Une fois par tour, une face qui ne frappe pas grave aussi 1 de Visée.',
  },
  'starter_ranger_hobble': {
    AppLanguage.en: 'Hobble',
    AppLanguage.fr: 'Entrave',
  },
  'starter_ranger_hobble_tip': {
    AppLanguage.en: 'A Called Shot slows its target for a turn.',
    AppLanguage.fr: 'Un tir visé ralentit sa cible pour un tour.',
  },
  'starter_ranger_patience': {
    AppLanguage.en: 'Patience',
    AppLanguage.fr: 'Patience',
  },
  'starter_ranger_patience_tip': {
    AppLanguage.en: 'Once a fight, a scatter keeps half your Aim.',
    AppLanguage.fr:
        'Une fois par combat, une dispersion garde la moitié de votre Visée.',
  },
  'starters_ready': {AppLanguage.en: 'Ready', AppLanguage.fr: 'Prêts'},
  'fire_hint': {
    AppLanguage.en: 'takes the foes’ blows first, then burns the foe',
    AppLanguage.fr: 'encaisse les coups d’abord, puis brûle l’ennemi',
  },
  // The Tower's practice fight (lib/tutorial/practice_fight.dart): Core's
  // first wording; Narrative's to reword.
  'practice_coach_name': {
    AppLanguage.en: 'Vica',
    AppLanguage.fr: 'Vica',
  },
  'practice_dummy_name': {
    AppLanguage.en: 'Practice dummy',
    AppLanguage.fr: 'Mannequin d’entraînement',
  },
  'practice_next': {
    AppLanguage.en: 'Next',
    AppLanguage.fr: 'Suivant',
  },
  'practice_end': {
    AppLanguage.en: 'End practice',
    AppLanguage.fr: 'Finir l’entraînement',
  },
  'practice_mute': {
    AppLanguage.en: 'Don’t ask again',
    AppLanguage.fr: 'Ne plus demander',
  },
  'practice_play': {
    AppLanguage.en: 'Practice',
    AppLanguage.fr: 'S’entraîner',
  },
  'practice_skip': {
    AppLanguage.en: 'Skip',
    AppLanguage.fr: 'Passer',
  },
  'practice_offer_title': {
    AppLanguage.en: 'Practice with Vica first?',
    AppLanguage.fr: 'Un entraînement avec Vica d’abord\u00a0?',
  },
  'practice_offer_body': {
    AppLanguage.en:
        'A short fight against a dummy that shows how your calling plays: rolling, rerolling, your meter and your first skills. Nothing in it counts: you can\'t lose, and it gives nothing.',
    AppLanguage.fr:
        'Un court combat contre un mannequin qui montre comment joue votre vocation : lancer, relancer, votre jauge et vos premières compétences. Rien n’y compte : vous ne pouvez pas perdre, et il ne rapporte rien.',
  },
  'practice_counter': {
    AppLanguage.en: '{n} of {total}',
    AppLanguage.fr: '{n} sur {total}',
  },
  'practice_offer_body_mage': {
    AppLanguage.en:
        'Woof! A short fight against a dummy, and I will show you how your calling plays: rolling, rerolling, your ink, your Spells button and your first spells. Nothing counts: you cannot lose.',
    AppLanguage.fr:
        'Wouf\u00a0! Un court combat contre un mannequin, et je vous montre comment joue votre vocation\u00a0: lancer, relancer, votre encre, le bouton Sorts et vos premiers sorts. Rien ne compte\u00a0: vous ne pouvez pas perdre.',
  },
  'practice_offer_body_warrior': {
    AppLanguage.en:
        'Woof! A short fight against a dummy, and I will show you how your calling plays: rolling, rerolling, your Fury and your first skills. Nothing counts: you cannot lose.',
    AppLanguage.fr:
        'Wouf\u00a0! Un court combat contre un mannequin, et je vous montre comment joue votre vocation\u00a0: lancer, relancer, votre Fureur et vos premières compétences. Rien ne compte\u00a0: vous ne pouvez pas perdre.',
  },
  'practice_offer_body_rogue': {
    AppLanguage.en:
        'Woof! A short fight against a dummy, and I will show you how your calling plays: rolling, rerolling, your Edge and your first skills. Nothing counts: you cannot lose.',
    AppLanguage.fr:
        'Wouf\u00a0! Un court combat contre un mannequin, et je vous montre comment joue votre vocation\u00a0: lancer, relancer, votre Fil et vos premières compétences. Rien ne compte\u00a0: vous ne pouvez pas perdre.',
  },
  'practice_offer_body_cleric': {
    AppLanguage.en:
        'Woof! A short fight against a dummy, and I will show you how your calling plays: rolling, rerolling, your Watchfire and your first skills. Nothing counts: you cannot lose.',
    AppLanguage.fr:
        'Wouf\u00a0! Un court combat contre un mannequin, et je vous montre comment joue votre vocation\u00a0: lancer, relancer, votre Feu de veille et vos premières compétences. Rien ne compte\u00a0: vous ne pouvez pas perdre.',
  },
  'practice_offer_body_ranger': {
    AppLanguage.en:
        'Woof! A short fight against a dummy, and I will show you how your calling plays: rolling, rerolling, your Aim and your first skills. Nothing counts: you cannot lose.',
    AppLanguage.fr:
        'Wouf\u00a0! Un court combat contre un mannequin, et je vous montre comment joue votre vocation\u00a0: lancer, relancer, votre Visée et vos premières compétences. Rien ne compte\u00a0: vous ne pouvez pas perdre.',
  },
  'practice_again_title': {
    AppLanguage.en: 'Practice with Vica again?',
    AppLanguage.fr: 'S’entraîner encore avec Vica\u00a0?',
  },
  'practice_again_body': {
    AppLanguage.en:
        'Woof! The practice fight for this calling, before you climb. Nothing in it counts.',
    AppLanguage.fr:
        'Wouf\u00a0! Le combat d’entraînement de cette vocation, avant de grimper. Rien n’y compte.',
  },
  'practice_intro': {
    AppLanguage.en:
        'Woof! Vica here. It is only practice: the dummy hits like a pup and nothing is kept. Come on, I will show you.',
    AppLanguage.fr:
        'Wouf\u00a0! C’est Vica. Ce n’est qu’un entraînement\u00a0: le mannequin tape comme un chiot et rien n’est gardé. Venez, je vous montre.',
  },
  // The practice on the new fight page (#1747): one short line each, at the
  // top of the scene, the part it speaks of lit (Narrative rewords).
  'practice_new_roll': {
    AppLanguage.en: 'Woof! Tap “Roll Dice” to throw your die.',
    AppLanguage.fr: 'Wouf\u00a0! Touchez “Lancer le dé” pour jeter votre dé.',
  },
  'practice_new_face': {
    AppLanguage.en:
        'Woof! The face on top is your move this round: strike, guard, heal or mana.',
    AppLanguage.fr:
        'La face du dessus, c\u2019est votre action de la manche\u00a0: frappe, garde, soin ou mana.',
  },
  'practice_new_reroll': {
    AppLanguage.en: 'Not the face you want? Tap “Reroll”: you get two a round.',
    AppLanguage.fr:
        'Pas la bonne face\u00a0? Touchez “Relancer”\u00a0: vous en avez deux par manche.',
  },
  'practice_new_foe': {
    AppLanguage.en:
        'Up there, the dummy: its health and its next blow. Down here, your health.',
    AppLanguage.fr:
        'En haut, le mannequin\u00a0: sa santé et son prochain coup. En bas, la vôtre.',
  },
  'practice_new_confirm': {
    AppLanguage.en:
        'Happy with it? Tap “Confirm”: your blow lands, then the dummy\u2019s.',
    AppLanguage.fr:
        'Elle vous va\u00a0? Touchez “Confirmer”\u00a0: votre coup, puis celui du mannequin.',
  },
  'practice_roll': {
    AppLanguage.en: 'Roll your die. Go on, I will wait.',
    AppLanguage.fr: 'Lancez votre dé. Allez, je vous attends.',
  },
  'practice_face': {
    AppLanguage.en:
        'That face is what you do this round: a strike, a guard, a heal, or mana. Hold the die to read it.',
    AppLanguage.fr:
        'Cette face, c’est ce que vous faites ce tour\u00a0: une frappe, une garde, un soin ou du mana. Maintenez le dé pour le lire.',
  },
  'practice_face_mage': {
    AppLanguage.en:
        'That face is what you do this round: a strike, a guard, a heal, or ink. Tap the die and I will tell you what it does.',
    AppLanguage.fr:
        'Cette face, c’est ce que vous faites ce tour\u00a0: une frappe, une garde, un soin ou de l’encre. Touchez le dé et je vous dis ce qu’elle fait.',
  },
  'practice_reroll': {
    AppLanguage.en:
        'Not the face you wanted? Reroll it, twice a round. Tap a die to keep it, and it stays put. Try one now!',
    AppLanguage.fr:
        'Pas la face voulue\u00a0? Relancez-la, deux fois par tour. Touchez un dé pour le garder\u00a0: il reste en place. Essayez\u00a0!',
  },
  'practice_confirm': {
    AppLanguage.en: 'Happy with it? Confirm: it plays, then the dummy answers.',
    AppLanguage.fr:
        'La face vous convient\u00a0? Confirmez\u00a0: elle se joue, puis le mannequin répond.',
  },
  'practice_intent': {
    AppLanguage.en:
        'Up there is the dummy: its health, and the blow it will answer with. Yours is just below.',
    AppLanguage.fr:
        'En haut, le mannequin\u00a0: sa santé, et le coup qu’il va rendre. La vôtre est juste en dessous.',
  },
  'practice_mage_meter': {
    AppLanguage.en:
        'That is your ink, the well every spell draws from. An Ink face pours in the moment it lands, even on a reroll, and what poured stays. Reroll to fish for more!',
    AppLanguage.fr:
        'Voilà votre encre, l’encrier où puise chaque sort. Une face d’encre s’y verse dès qu’elle tombe, même relancée, et ce qui est versé reste. Relancez pour en pêcher davantage\u00a0!',
  },
  'practice_mage_spell': {
    AppLanguage.en:
        'Now cast a spell, between rolls, before you confirm. Use the ink you poured!',
    AppLanguage.fr:
        'Lancez un sort maintenant, entre deux jets, avant de confirmer. Servez-vous de l’encre versée\u00a0!',
  },
  'practice_mage_starters': {
    AppLanguage.en:
        'Your first spells, by the bar. Full Nib works from floor 1, Both Hands from floor 5, Open Nib from floor 10. Tap (i) to read them.',
    AppLanguage.fr:
        'Vos premiers sorts, près de la jauge. Plume pleine dès l’étage 1, Les deux mains dès l’étage 5, Plume ouverte dès l’étage 10. Touchez (i) pour les lire.',
  },
  'practice_warrior_meter': {
    AppLanguage.en:
        'That is your Fury. Each striking face carves 1 the moment it lands, rerolls too, and a face you reroll still counts.',
    AppLanguage.fr:
        'Voilà votre Fureur. Chaque face qui frappe en grave 1 dès qu’elle tombe, relances comprises, et une face relancée compte quand même.',
  },
  'practice_warrior_full': {
    AppLanguage.en:
        'Fill the Fury to 5: roll and reroll striking faces. You can do it!',
    AppLanguage.fr:
        'Remplissez la Fureur jusqu’à 5\u00a0: lancez et relancez des faces qui frappent. Vous allez y arriver\u00a0!',
  },
  'practice_warrior_strike': {
    AppLanguage.en:
        'At 5, your next damaging face is a heavy blow, and it spends all the Fury. Confirm it!',
    AppLanguage.fr:
        'À 5, votre prochaine face de dégâts est un coup lourd, et elle dépense toute la Fureur. Confirmez-la\u00a0!',
  },
  'practice_warrior_starters': {
    AppLanguage.en:
        'Your first skills. Set Your Feet works from floor 1, True Edge from floor 5, Blood Price from floor 10. Your Bastion arts join the bar as you climb.',
    AppLanguage.fr:
        'Vos premières compétences. Prendre appui dès l’étage 1, Vrai tranchant dès l’étage 5, Prix du sang dès l’étage 10. Vos arts du Bastion rejoignent la jauge en montant.',
  },
  'practice_rogue_meter': {
    AppLanguage.en:
        'That is your Edge. Each striking face adds 1 the moment it lands, rerolls too, and it carries from round to round.',
    AppLanguage.fr:
        'Voilà votre Fil. Chaque face qui frappe ajoute 1 dès qu’elle tombe, relances comprises, et il passe d’un tour à l’autre.',
  },
  'practice_rogue_full': {
    AppLanguage.en:
        'Fill the Edge to 5: keep your striking faces, the Edge fills as you strike.',
    AppLanguage.fr:
        'Remplissez le Fil jusqu’à 5\u00a0: gardez vos faces qui frappent, le Fil se remplit en frappant.',
  },
  'practice_rogue_strike': {
    AppLanguage.en:
        'At 5, your strike is an Edge strike: both of its two hits are sure criticals, and the Edge is spent. Sneaky!',
    AppLanguage.fr:
        'À 5, votre frappe est une frappe de Fil\u00a0: ses deux coups sont des critiques sûrs, et le Fil est dépensé. Sournois\u00a0!',
  },
  'practice_rogue_starters': {
    AppLanguage.en:
        'Your first skills. Quick Hands works from floor 1, Twist the Knife from floor 5, Low Blow from floor 10. Tap (i) to read them.',
    AppLanguage.fr:
        'Vos premières compétences. Mains lestes dès l’étage 1, Retourner la lame dès l’étage 5, Coup bas dès l’étage 10. Touchez (i) pour les lire.',
  },
  'practice_cleric_meter': {
    AppLanguage.en:
        'That is your Watchfire. A Mana face, one that heals or gives mana, or a spell you cast, adds 1 fire as it lands, rerolls too. With Ember Ward, a Ward you roll away kindles it as well.',
    AppLanguage.fr:
        'Voilà votre Feu de veille. Une face de mana, une face qui soigne ou donne du mana, ou un sort lancé, ajoute 1 feu dès qu’elle tombe, relances comprises. Avec Garde de braise, une Garde relancée l’attise aussi.',
  },
  'practice_cleric_burn': {
    AppLanguage.en:
        'The fire takes the dummy’s blow before you do, and when the round ends it burns the dummy with what is left. I like it: it is warm.',
    AppLanguage.fr:
        'Le feu encaisse le coup du mannequin avant vous, et à la fin du tour il brûle le mannequin de ce qui reste. Je l’aime bien\u00a0: il est chaud.',
  },
  'practice_cleric_starters': {
    AppLanguage.en:
        'Your first skills. Ember Ward works from floor 1, Bank the Coals from floor 5, Sanctuary from floor 10. Tap (i) to read them.',
    AppLanguage.fr:
        'Vos premières compétences. Garde de braise dès l’étage 1, Garder la braise dès l’étage 5, Sanctuaire dès l’étage 10. Touchez (i) pour les lire.',
  },
  'practice_ranger_meter': {
    AppLanguage.en:
        'That is your Aim. Each striking face adds 1 the moment it lands, rerolls too. At 5, confirm a strike: a big hit!',
    AppLanguage.fr:
        'Voilà votre Visée. Chaque face qui frappe ajoute 1 dès qu’elle tombe, relances comprises. À 5, confirmez une frappe\u00a0: gros coup\u00a0!',
  },
  'practice_ranger_full': {
    AppLanguage.en: 'Fill the Aim to 5: roll and reroll striking faces.',
    AppLanguage.fr:
        'Remplissez la Visée jusqu’à 5\u00a0: lancez et relancez des faces qui frappent.',
  },
  'practice_ranger_scatter': {
    AppLanguage.en:
        'Careful: at 5, a striking face that lands scatters all your Aim. The Trail shows your next face, and the bar warns you when a reroll would scatter it.',
    AppLanguage.fr:
        'Attention\u00a0: à 5, une face qui frappe en tombant disperse toute votre Visée. La Piste montre votre prochaine face, et la jauge vous prévient quand une relance la disperserait.',
  },
  'practice_ranger_shot': {
    AppLanguage.en:
        'At 5, the strike you confirm is a Called Shot: ×1.5, and it pierces. At the top, confirm rather than reroll!',
    AppLanguage.fr:
        'À 5, la frappe que vous confirmez est un Tir visé\u00a0: ×1,5, et il perce. Au sommet, confirmez plutôt que de relancer\u00a0!',
  },
  'practice_ranger_starters': {
    AppLanguage.en:
        'Your first skills. Steady Breath works from floor 1, Hobble from floor 5, Patience from floor 10. Tap (i) to read them.',
    AppLanguage.fr:
        'Vos premières compétences. Souffle posé dès l’étage 1, Entrave dès l’étage 5, Patience dès l’étage 10. Touchez (i) pour les lire.',
  },
  'practice_close': {
    AppLanguage.en:
        'That is the fight! The rest is the climb: the harder climbs, the doors, the merchant by the fire (I hope for bread). Finish the dummy, or end the practice.',
    AppLanguage.fr:
        'Voilà le combat\u00a0! Le reste, c’est l’ascension\u00a0: les ascensions plus dures, les portes, le marchand au coin du feu (j’espère du pain). Achevez le mannequin, ou finissez l’entraînement.',
  },
  // The new fight page's last step: a sheet over the dice, so no "finish
  // the dummy" there (Narrative rewords).
  'practice_close_page': {
    AppLanguage.en:
        'That is the fight! The rest is the climb: harder floors, the doors, the merchant by the fire (I hope for bread). End the practice when you like.',
    AppLanguage.fr:
        'Voilà le combat\u00a0! Le reste, c’est l’ascension\u00a0: des étages plus durs, les portes, le marchand au coin du feu (j’espère du pain). Finissez l’entraînement quand vous voulez.',
  },
  'edge_label': {AppLanguage.en: 'Edge', AppLanguage.fr: 'Fil'},
  'edge_ready': {
    AppLanguage.en: 'EDGE ×2 crit',
    AppLanguage.fr: 'FIL ×2 crit.',
  },
  'fire_label': {AppLanguage.en: 'Fire', AppLanguage.fr: 'Feu'},
  'fire_full': {AppLanguage.en: 'FULL', AppLanguage.fr: 'PLEIN'},
  'aim_label': {AppLanguage.en: 'Aim', AppLanguage.fr: 'Visée'},
  // The core asleep in the Green Descent (towerCoreSleepsOf, v2.10.470):
  // the slot takes the Edge's or the Aim's label (Narrative's words).
  'core_sleeps_line': {
    AppLanguage.en: 'Your {core} has no effect in the Descent.',
    AppLanguage.fr: 'Votre {core} ne sert à rien dans la Descente.',
  },
  'aim_called_shot': {
    AppLanguage.en: 'CALLED SHOT ×1.5 · pierces',
    AppLanguage.fr: 'TIR VISÉ ×1,5 · perce',
  },
  'aim_scatter_warn': {
    AppLanguage.en: 'a reroll scatters your Aim',
    AppLanguage.fr: 'relancer disperse votre visée',
  },
  'fury_label': {AppLanguage.en: 'Fury', AppLanguage.fr: 'Fureur'},
  'fury_tip': {
    AppLanguage.en:
        'Each hit you land, and each blow that reaches you, adds 1. At 5 the next damaging face is a heavy blow ×2.5.',
    AppLanguage.fr:
        'Chaque coup porté, et chaque coup reçu, en ajoute 1. À 5, la prochaine face offensive est un coup lourd ×2,5.',
  },
  // The effect icons' pop-ins (combat redesign A', texts by Core,
  // docs/proposals/fight-effect-tips.md).
  'burn_tip': {
    AppLanguage.en:
        'Takes {n} damage at the start of each of its turns, for {turns} more turns. Another Fire hit keeps the bigger burn and starts the turns again; Water or Ice puts it out.',
    AppLanguage.fr:
        'Subit {n} dégâts au début de chacun de ses tours, pendant encore {turns}\u00a0tours. Un autre coup de Feu garde la plus forte brûlure et relance les tours\u00a0; l’Eau ou la Glace l’éteint.',
  },
  'poison_tip': {
    AppLanguage.en:
        'Takes {n} damage at the start of each of its turns, for {turns} more turns. A new poison replaces the old one; poisons don’t add up.',
    AppLanguage.fr:
        'Subit {n} dégâts au début de chacun de ses tours, encore {turns} tours. Un nouveau poison remplace l’ancien\u00a0; les poisons ne s’additionnent pas.',
  },
  'stun_tip': {
    AppLanguage.en:
        'Loses its next turn: a stunned hero sits out the roll, a stunned enemy makes no move and drops a blow it was winding up. Lasts {turns} turn(s).',
    AppLanguage.fr:
        'Perd son prochain tour\u00a0: un héros étourdi ne lance pas son dé, un ennemi étourdi n’agit pas et perd le coup qu’il préparait. Dure {turns} tour(s).',
  },
  'weaken_tip': {
    AppLanguage.en:
        'Its hits deal {n}% less damage, for {turns} more turns. A new weaken replaces the old one.',
    AppLanguage.fr:
        'Ses coups infligent {n}\u00a0% de dégâts en moins, encore {turns} tours. Un nouvel affaiblissement remplace l’ancien.',
  },
  'block_tip': {
    AppLanguage.en:
        'Stops {n} damage of the next blow that reaches this fighter; that blow uses it up. It is doubled against the blow an enemy has announced on this fighter. It lasts until the party’s next roll.',
    AppLanguage.fr:
        'Arrête {n} dégâts du prochain coup qui atteint ce combattant\u00a0; ce coup l’épuise. Il est doublé contre le coup qu’un ennemi a annoncé sur ce combattant. Il dure jusqu’au prochain lancer du groupe.',
  },
  'effects_popin_title': {
    AppLanguage.en: '{name} · {n} effects',
    AppLanguage.fr: '{name} · {n} effets',
  },
  'effect_block_label': {AppLanguage.en: 'Block', AppLanguage.fr: 'Blocage'},
  'effect_shelter_label': {AppLanguage.en: 'Shelter', AppLanguage.fr: 'Abri'},
  'effect_target_label': {AppLanguage.en: 'Targeted', AppLanguage.fr: 'Visé'},
  'effect_target_tip': {
    AppLanguage.en: 'An enemy’s next blow is aimed at this fighter.',
    AppLanguage.fr: 'Le prochain coup d’un ennemi vise ce combattant.',
  },
  'effect_guard_label': {AppLanguage.en: 'Guard', AppLanguage.fr: 'Garde'},
  'effect_windup_label': {
    AppLanguage.en: 'Winding up',
    AppLanguage.fr: 'Coup préparé',
  },
  'effect_flee_label': {AppLanguage.en: 'Wavering', AppLanguage.fr: 'Vacille'},
  'effect_more_label': {AppLanguage.en: 'Details', AppLanguage.fr: 'Détails'},
  'effect_popin_sub': {
    AppLanguage.en: '{name} · {turns} turns left',
    AppLanguage.fr: '{name} · encore {turns} tours',
  },
  'effect_popin_close': {
    AppLanguage.en: 'Tap anywhere to close.',
    AppLanguage.fr: 'Touchez ailleurs pour fermer.',
  },
  // The fight effects' glossary (562): name, one line, the detail. Words by
  // Narrative (docs/proposals/effects-glossary.md), rules by Core; the
  // figures are filled from the live rules.
  'glossary_poison': {
    AppLanguage.en: 'Poison',
    AppLanguage.fr: 'Poison',
  },
  'glossary_poison_line': {
    AppLanguage.en: 'Loses health at the start of its turn.',
    AppLanguage.fr: 'Perd de la santé au début de son tour.',
  },
  'glossary_poison_detail': {
    AppLanguage.en:
        'Takes damage at the start of each of its turns, for a few turns. One poison at a time: a new one replaces the old. The Mire’s oath adds to it. A cleanse or an Antidote ends it.',
    AppLanguage.fr:
        'Subit des dégâts au début de chacun de ses tours, pendant quelques tours. Un seul poison à la fois : un nouveau remplace l’ancien. Le serment des Cours s’y ajoute. Un remède ou un antidote le fait cesser.',
  },
  'glossary_burn': {
    AppLanguage.en: 'Burn',
    AppLanguage.fr: 'Brûlure',
  },
  'glossary_burn_line': {
    AppLanguage.en: 'Fire damage at the start of its turn.',
    AppLanguage.fr: 'Dégâts de feu au début de son tour.',
  },
  'glossary_burn_detail': {
    AppLanguage.en:
        'Takes fire damage at the start of each of its turns. A new burn never cools a bigger one: the stronger and the longer is kept. Water or Ice puts it out.',
    AppLanguage.fr:
        'Subit des dégâts de feu au début de chacun de ses tours. Une nouvelle brûlure ne refroidit jamais une plus forte : la plus forte et la plus longue est gardée. L’eau ou la glace l’éteint.',
  },
  'glossary_stun': {
    AppLanguage.en: 'Stun',
    AppLanguage.fr: 'Étourdissement',
  },
  'glossary_stun_line': {
    AppLanguage.en: 'Loses its next turn.',
    AppLanguage.fr: 'Perd son prochain tour.',
  },
  'glossary_stun_detail': {
    AppLanguage.en:
        'A stunned hero does not roll. A stunned enemy makes no move and drops a blow it was winding up. It lasts one turn.',
    AppLanguage.fr:
        'Un héros étourdi ne lance pas son dé. Un ennemi étourdi n’agit pas et perd le coup qu’il préparait. Cela dure un tour.',
  },
  'glossary_weaken': {
    AppLanguage.en: 'Weaken',
    AppLanguage.fr: 'Affaiblissement',
  },
  'glossary_weaken_line': {
    AppLanguage.en: 'Its hits deal less damage.',
    AppLanguage.fr: 'Ses coups font moins de dégâts.',
  },
  'glossary_weaken_detail': {
    AppLanguage.en:
        'Cuts every hit it deals by a share, for a few turns. A new weaken replaces the old one. Several sources of weakness add up.',
    AppLanguage.fr:
        'Réduit d’une part chaque coup qu’il inflige, pendant quelques tours. Un nouvel affaiblissement remplace l’ancien. Plusieurs sources de faiblesse s’additionnent.',
  },
  'glossary_frozen': {
    AppLanguage.en: 'Frozen',
    AppLanguage.fr: 'Gel',
  },
  'glossary_frozen_line': {
    AppLanguage.en: 'Loses its next turn, and shatters.',
    AppLanguage.fr: 'Perd son prochain tour, et se brise.',
  },
  'glossary_frozen_detail': {
    AppLanguage.en:
        'A frozen fighter loses its next turn. A blow with no element shatters the ice and lands as a sure critical. Fire melts it.',
    AppLanguage.fr:
        'Un combattant gelé perd son prochain tour. Un coup sans élément brise la glace et frappe en critique assuré. Le feu la fait fondre.',
  },
  'glossary_shrugged': {
    AppLanguage.en: 'Quick recovery',
    AppLanguage.fr: 'Remise sur pied',
  },
  'glossary_shrugged_line': {
    AppLanguage.en: 'A long stun costs you one round only.',
    AppLanguage.fr: 'Un long étourdissement ne vous coûte qu’une manche.',
  },
  'glossary_shrugged_detail': {
    AppLanguage.en:
        'In the Tower and the Descent, a hero who lost the last round and is still stunned or frozen gets back up: the second turn is not lost. Foes and companions do not. The fight log says “No effect!” when it happens.',
    AppLanguage.fr:
        'Dans la Tour et la Descente, un héros qui a perdu la manche précédente et reste étourdi ou gelé se relève : le second tour n’est pas perdu. Les ennemis et les compagnons n’en profitent pas. Le journal du combat dit « Sans effet ! » quand cela arrive.',
  },
  'glossary_chill': {
    AppLanguage.en: 'Chill',
    AppLanguage.fr: 'Froid',
  },
  'glossary_chill_line': {
    AppLanguage.en: 'Ice builds Chill. Enough freezes.',
    AppLanguage.fr: 'La glace donne du Froid. Assez, et ça gèle.',
  },
  'glossary_chill_detail': {
    AppLanguage.en:
        'Each Ice hit adds a stack, and each stack cuts the carrier’s hits. At {n} stacks it freezes and the stacks clear. It loses one stack each turn, and a Fire hit melts it.',
    AppLanguage.fr:
        'Chaque coup de glace ajoute un cumul, et chaque cumul réduit les coups de la cible. À {n} cumuls elle gèle et les cumuls disparaissent. Elle perd un cumul par tour, et un coup de feu le fait fondre.',
  },
  'glossary_charge': {
    AppLanguage.en: 'Charge',
    AppLanguage.fr: 'Charge',
  },
  'glossary_charge_line': {
    AppLanguage.en: 'Lightning builds Charge. Enough stuns.',
    AppLanguage.fr: 'La foudre donne de la Charge. Assez, et ça étourdit.',
  },
  'glossary_charge_detail': {
    AppLanguage.en:
        'Each Lightning hit adds a stack. At {n} stacks the charge goes off and the carrier is shocked: it loses a turn. It loses one stack each turn.',
    AppLanguage.fr:
        'Chaque coup de foudre ajoute un cumul. À {n} cumuls la charge se décharge et la cible est électrisée : elle perd un tour. Elle perd un cumul par tour.',
  },
  'glossary_shocked': {
    AppLanguage.en: 'Shocked',
    AppLanguage.fr: 'Électrisé',
  },
  'glossary_shocked_line': {
    AppLanguage.en: 'A discharged Charge: it loses a turn.',
    AppLanguage.fr: 'Une Charge déchargée : un tour perdu.',
  },
  'glossary_shocked_detail': {
    AppLanguage.en:
        'Charge that went off. The carrier loses its next turn, like a stun. A boss or a foe in phases resists it.',
    AppLanguage.fr:
        'Une Charge qui s’est déchargée. La cible perd son prochain tour, comme un étourdissement. Un boss ou un ennemi à phases y résiste.',
  },
  'glossary_conduct': {
    AppLanguage.en: 'Conduct (Water + Lightning)',
    AppLanguage.fr: 'Conduction (eau + foudre)',
  },
  'glossary_conduct_line': {
    AppLanguage.en: 'Water then Lightning: a bigger hit that chains.',
    AppLanguage.fr: 'Eau puis foudre : un coup plus fort, qui se propage.',
  },
  'glossary_conduct_detail': {
    AppLanguage.en:
        'A foe marked by one element is hit by its partner. The hit gains a share, and part of it jumps to the other foes. The mark is used up.',
    AppLanguage.fr:
        'Un ennemi marqué par un élément reçoit son partenaire. Le coup gagne une part, et une partie passe aux autres ennemis. La marque est consommée.',
  },
  'glossary_shatter': {
    AppLanguage.en: 'Shatter (Fire + Ice)',
    AppLanguage.fr: 'Éclatement (feu + glace)',
  },
  'glossary_shatter_line': {
    AppLanguage.en: 'Fire and Ice: a bigger hit, and its guard breaks.',
    AppLanguage.fr: 'Feu et glace : un coup plus fort, la garde brisée.',
  },
  'glossary_shatter_detail': {
    AppLanguage.en:
        'A foe marked by Fire or Ice is hit by the other. The hit gains a share and the foe’s guard breaks. The mark is used up.',
    AppLanguage.fr:
        'Un ennemi marqué par le feu ou la glace reçoit l’autre. Le coup gagne une part et la garde de l’ennemi se brise. La marque est consommée.',
  },
  'glossary_firestorm': {
    AppLanguage.en: 'Firestorm (Fire + Wind)',
    AppLanguage.fr: 'Tempête de feu (feu + vent)',
  },
  'glossary_firestorm_line': {
    AppLanguage.en: 'Fire and Wind: a bigger hit that spreads.',
    AppLanguage.fr: 'Feu et vent : un coup plus fort qui s’étend.',
  },
  'glossary_firestorm_detail': {
    AppLanguage.en:
        'The partner element lands in the same round or the next. The hit gains a share and half of it splashes to every other foe.',
    AppLanguage.fr:
        'L’élément partenaire arrive dans la même manche ou la suivante. Le coup gagne une part, et la moitié éclabousse tous les autres ennemis.',
  },
  'glossary_freeze': {
    AppLanguage.en: 'Freeze (Water + Ice)',
    AppLanguage.fr: 'Gel (eau + glace)',
  },
  'glossary_freeze_line': {
    AppLanguage.en: 'Water and Ice: the foe loses a turn.',
    AppLanguage.fr: 'Eau et glace : l’ennemi perd un tour.',
  },
  'glossary_freeze_detail': {
    AppLanguage.en:
        'The partner element lands in time and the foe is stunned for a turn. A boss or a foe in phases resists.',
    AppLanguage.fr:
        'L’élément partenaire arrive à temps et l’ennemi est étourdi un tour. Un boss ou un ennemi à phases y résiste.',
  },
  'glossary_sandblast': {
    AppLanguage.en: 'Sandblast (Earth + Wind)',
    AppLanguage.fr: 'Tempête de sable (terre + vent)',
  },
  'glossary_sandblast_line': {
    AppLanguage.en: 'Earth and Wind: the foe hits less.',
    AppLanguage.fr: 'Terre et vent : l’ennemi frappe moins fort.',
  },
  'glossary_sandblast_detail': {
    AppLanguage.en:
        'The partner element lands in time and the foe is weakened for a couple of turns.',
    AppLanguage.fr:
        'L’élément partenaire arrive à temps et l’ennemi est affaibli pendant deux tours.',
  },
  'glossary_eclipse': {
    AppLanguage.en: 'Eclipse (Light + Void)',
    AppLanguage.fr: 'Éclipse (lumière + vide)',
  },
  'glossary_eclipse_line': {
    AppLanguage.en: 'Light and Void: a much bigger hit.',
    AppLanguage.fr: 'Lumière et vide : un coup bien plus fort.',
  },
  'glossary_eclipse_detail': {
    AppLanguage.en:
        'The partner element lands in time and the hit doubles. The mark is used up.',
    AppLanguage.fr:
        'L’élément partenaire arrive à temps et le coup double. La marque est consommée.',
  },
  'glossary_momentum': {
    AppLanguage.en: 'Momentum',
    AppLanguage.fr: 'Élan',
  },
  'glossary_momentum_line': {
    AppLanguage.en: 'Each hit builds it; full, a sure critical.',
    AppLanguage.fr: 'Chaque coup le fait monter ; plein, un critique sûr.',
  },
  'glossary_momentum_detail': {
    AppLanguage.en:
        'Every hit you land adds one, spells too. When it is full, the next strike is a sure critical and Momentum falls to nothing. A blow that hurts you takes one away.',
    AppLanguage.fr:
        'Chaque coup que vous portez en ajoute un, les sorts aussi. Quand il est plein, le prochain coup est un critique sûr et l’Élan retombe à zéro. Un coup qui vous blesse en retire un.',
  },
  'glossary_block': {
    AppLanguage.en: 'Block',
    AppLanguage.fr: 'Blocage',
  },
  'glossary_block_line': {
    AppLanguage.en: 'Goes into your armour meter.',
    AppLanguage.fr: 'Va dans votre jauge d’armure.',
  },
  'glossary_block_detail': {
    AppLanguage.en:
        'Your block goes into your armour meter, and what is left stays there for the fight. It counts double against a blow a foe is winding up.',
    AppLanguage.fr:
        'Votre blocage va dans votre jauge d’armure, et ce qui reste y demeure pour le combat. Il compte double contre un coup qu’un ennemi prépare.',
  },
  'glossary_armour_meter': {
    AppLanguage.en: 'Armour meter',
    AppLanguage.fr: 'Jauge d’armure',
  },
  'glossary_armour_meter_line': {
    AppLanguage.en: 'Your armour soaks blows before health.',
    AppLanguage.fr: 'L’armure absorbe les coups avant la santé.',
  },
  'glossary_armour_meter_detail': {
    AppLanguage.en:
        'In the Tower it fills from armour and from the round’s block. Each blow drains the meter first. It lasts the whole fight.',
    AppLanguage.fr:
        'Dans la Tour, elle se remplit avec l’armure et le blocage de la manche. Chaque coup vide d’abord la jauge. Elle dure tout le combat.',
  },
  'glossary_fury': {
    AppLanguage.en: 'Fury',
    AppLanguage.fr: 'Fureur',
  },
  'glossary_fury_line': {
    AppLanguage.en: 'Fills as you hit. Full, the next blow is huge.',
    AppLanguage.fr: 'Monte à chaque coup. Pleine, le prochain est énorme.',
  },
  'glossary_fury_detail': {
    AppLanguage.en:
        'The Carver. It fills as damaging faces land, and when a foe’s blow gets through. When it is full, the next damaging face is a heavy blow and Fury empties. It lasts the fight.',
    AppLanguage.fr:
        'Le Graveur. Elle monte quand une face qui frappe est jouée, et quand le coup d’un ennemi passe. Pleine, la prochaine face qui frappe est un coup lourd et la Fureur se vide. Elle dure le combat.',
  },
  'glossary_edge': {
    AppLanguage.en: 'Edge',
    AppLanguage.fr: 'Fil',
  },
  'glossary_edge_line': {
    AppLanguage.en: 'Fills as you strike. Full, two sure crits.',
    AppLanguage.fr: 'Monte à chaque frappe. Plein, deux critiques sûrs.',
  },
  'glossary_edge_detail': {
    AppLanguage.en:
        'The Inker. Every blow strikes twice. Edge fills as strikes land. When it is full, both hits of the next strike are sure critical hits and Edge empties.',
    AppLanguage.fr:
        'L’Encreur. Chaque coup frappe deux fois. Le Fil monte à chaque frappe. Plein, les deux touches de la prochaine frappe sont des critiques sûrs et le Fil se vide.',
  },
  'glossary_aim': {
    AppLanguage.en: 'Aim',
    AppLanguage.fr: 'Visée',
  },
  'glossary_aim_line': {
    AppLanguage.en: 'Fills as you strike. Full, a Called Shot.',
    AppLanguage.fr: 'Monte à chaque frappe. Pleine, un tir visé.',
  },
  'glossary_aim_detail': {
    AppLanguage.en:
        'The Tracker. You see the die’s next face. Aim fills as strikes land. When it is full, the next strike is a Called Shot that pierces armour. One strike too many scatters it.',
    AppLanguage.fr:
        'Le Pisteur. Vous voyez la prochaine face du dé. La Visée monte à chaque frappe. Pleine, la prochaine frappe est un tir visé qui perce l’armure. Une frappe de trop la disperse.',
  },
  'glossary_ink': {
    AppLanguage.en: 'Ink',
    AppLanguage.fr: 'Encre',
  },
  'glossary_ink_line': {
    AppLanguage.en: 'Mana faces fill it. Spells spend it.',
    AppLanguage.fr: 'Les faces de mana la remplissent. Les sorts la dépensent.',
  },
  'glossary_ink_detail': {
    AppLanguage.en:
        'The Drawer. A mana face pours ink into the pool as it lands, even on a reroll. Spells are cast from it between rolls. Ink past the top is lost.',
    AppLanguage.fr:
        'Le Dessinateur. Une face de mana verse de l’encre dans la réserve dès qu’elle tombe, même relancée. Les sorts se lancent avec elle entre deux lancers. L’encre au-delà du plafond est perdue.',
  },
  'glossary_brittle_page': {
    AppLanguage.en: 'Brittle Page',
    AppLanguage.fr: 'Page cassante',
  },
  'glossary_brittle_page_line': {
    AppLanguage.en: 'A frozen foe takes more from you.',
    AppLanguage.fr: 'Un ennemi gelé subit plus de vos coups.',
  },
  'glossary_brittle_page_detail': {
    AppLanguage.en:
        'The Drawer’s passive. A foe frozen by Chill takes more damage from your hits and spells.',
    AppLanguage.fr:
        'Passif du Dessinateur. Un ennemi gelé par le Froid subit plus de dégâts de vos coups et de vos sorts.',
  },
  'glossary_watchfire': {
    AppLanguage.en: 'Watchfire',
    AppLanguage.fr: 'Feu de veille',
  },
  'glossary_watchfire_line': {
    AppLanguage.en: 'Heals past full feed a fire that soaks blows.',
    AppLanguage.fr: 'Un soin en trop nourrit un feu qui absorbe les coups.',
  },
  'glossary_watchfire_detail': {
    AppLanguage.en:
        'The Kindler. Healing past full feeds the fire. The fire soaks foes’ blows, and at the end of the round what is left burns the foe.',
    AppLanguage.fr:
        'L’Attiseur. Le soin au-delà du maximum nourrit le feu. Le feu absorbe les coups des ennemis, et à la fin de la manche ce qui reste brûle l’ennemi.',
  },
  'glossary_oath_dominion': {
    AppLanguage.en: 'Dominion’s oath',
    AppLanguage.fr: 'Serment du Domaine',
  },
  'glossary_oath_dominion_line': {
    AppLanguage.en: 'Hit harder, roll less.',
    AppLanguage.fr: 'Frappez plus fort, lancez moins.',
  },
  'glossary_oath_dominion_detail': {
    AppLanguage.en:
        'Attacks and skills hit harder. You get one roll fewer each round. It grows after the guardians of floors {a} and {b}.',
    AppLanguage.fr:
        'Les attaques et les compétences frappent plus fort. Vous avez un lancer de moins par manche. Il grandit après les gardiens des étages {a} et {b}.',
  },
  'glossary_oath_dominion_detail_descent': {
    AppLanguage.en:
        'Attacks and skills hit harder. You get one roll fewer each round. It grows after the guardians of depths {a} and {b}.',
    AppLanguage.fr:
        'Les attaques et les compétences frappent plus fort. Vous avez un lancer de moins par manche. Il grandit après les gardiens des profondeurs {a} et {b}.',
  },
  'glossary_oath_vigil': {
    AppLanguage.en: 'Vigil’s oath',
    AppLanguage.fr: 'Serment de la Veille',
  },
  'glossary_oath_vigil_line': {
    AppLanguage.en: 'Heal each round, hit less.',
    AppLanguage.fr: 'Soin à chaque manche, coups moins forts.',
  },
  'glossary_oath_vigil_detail': {
    AppLanguage.en:
        'You heal a little as each round opens. Your hits deal less. It grows after the guardians of floors {a} and {b}.',
    AppLanguage.fr:
        'Vous vous soignez un peu à chaque début de manche. Vos coups infligent moins. Il grandit après les gardiens des étages {a} et {b}.',
  },
  'glossary_oath_vigil_detail_descent': {
    AppLanguage.en:
        'You heal a little as each round opens. Your hits deal less. It grows after the guardians of depths {a} and {b}.',
    AppLanguage.fr:
        'Vous vous soignez un peu à chaque début de manche. Vos coups infligent moins. Il grandit après les gardiens des profondeurs {a} et {b}.',
  },
  'glossary_oath_compact': {
    AppLanguage.en: 'Compact’s oath: Riposte',
    AppLanguage.fr: 'Serment du Pacte : Riposte',
  },
  'glossary_oath_compact_line': {
    AppLanguage.en: 'What you block, you strike back with.',
    AppLanguage.fr: 'Ce que vous bloquez, vous le rendez.',
  },
  'glossary_oath_compact_detail': {
    AppLanguage.en:
        'A share of what your block and armour meter stop is stored. It is added to your next hit that lands. Your hits deal less.',
    AppLanguage.fr:
        'Une part de ce que votre blocage et votre jauge d’armure arrêtent est mise en réserve. Elle s’ajoute à votre prochain coup qui porte. Vos coups infligent moins.',
  },
  'glossary_oath_mire': {
    AppLanguage.en: 'Mire’s oath',
    AppLanguage.fr: 'Serment des Cours',
  },
  'glossary_oath_mire_line': {
    AppLanguage.en: 'Your hits poison, you start poisoned.',
    AppLanguage.fr: 'Vos coups empoisonnent, vous commencez empoisonné.',
  },
  'glossary_oath_mire_detail': {
    AppLanguage.en:
        'Each hit you land adds poison to the foe, up to a cap. Each fight opens with poison on you.',
    AppLanguage.fr:
        'Chaque coup que vous portez ajoute du poison à l’ennemi, jusqu’à un plafond. Chaque combat commence avec du poison sur vous.',
  },
  'glossary_oath_crows': {
    AppLanguage.en: 'Crows’ oath',
    AppLanguage.fr: 'Serment des Corneilles',
  },
  'glossary_oath_crows_line': {
    AppLanguage.en: 'Momentum builds fast, then breaks.',
    AppLanguage.fr: 'L’Élan monte vite, puis se brise.',
  },
  'glossary_oath_crows_detail': {
    AppLanguage.en:
        'Momentum builds twice as fast and survives the first hits you take each fight. After those, a hit empties it.',
    AppLanguage.fr:
        'L’Élan monte deux fois plus vite et survit aux premiers coups reçus à chaque combat. Ensuite, un coup le vide.',
  },
  'glossary_sky_rain': {
    AppLanguage.en: 'Rain',
    AppLanguage.fr: 'Pluie',
  },
  'glossary_sky_rain_line': {
    AppLanguage.en: 'You heal more. Fire burns less.',
    AppLanguage.fr: 'Vous soignez plus. Le feu brûle moins.',
  },
  'glossary_sky_rain_detail': {
    AppLanguage.en:
        'Healing is stronger. Fire, burns included, is weaker, and Charge stuns one stack sooner. It holds for its stretch of floors.',
    AppLanguage.fr:
        'Les soins sont plus forts. Le feu, brûlure comprise, est plus faible, et la Charge étourdit un cumul plus tôt. Elle dure toute sa série d’étages.',
  },
  'glossary_sky_fog': {
    AppLanguage.en: 'Fog',
    AppLanguage.fr: 'Brouillard',
  },
  'glossary_sky_fog_line': {
    AppLanguage.en: 'Foes hit a little less, but are hidden.',
    AppLanguage.fr: 'Les ennemis frappent un peu moins, mais cachés.',
  },
  'glossary_sky_fog_detail': {
    AppLanguage.en:
        'Foes’ blows are a little weaker. Their intentions are hidden, and a keen enough eye reads through.',
    AppLanguage.fr:
        'Les coups des ennemis sont un peu plus faibles. Leurs intentions sont cachées, et un œil assez vif les perce.',
  },
  'glossary_sky_dust': {
    AppLanguage.en: 'Dust',
    AppLanguage.fr: 'Poussière',
  },
  'glossary_sky_dust_line': {
    AppLanguage.en: 'You hit harder, so do they.',
    AppLanguage.fr: 'Vous frappez plus fort, eux aussi.',
  },
  'glossary_sky_dust_detail': {
    AppLanguage.en:
        'Your strikes are stronger. Foes’ blows are stronger too, a little less.',
    AppLanguage.fr:
        'Vos frappes sont plus fortes. Les coups des ennemis le sont aussi, un peu moins.',
  },
  'glossary_sky_ash': {
    AppLanguage.en: 'Ash',
    AppLanguage.fr: 'Cendre',
  },
  'glossary_sky_ash_line': {
    AppLanguage.en: 'You hit harder, but heal less.',
    AppLanguage.fr: 'Vous frappez plus fort, mais soignez moins.',
  },
  'glossary_sky_ash_detail': {
    AppLanguage.en: 'Your strikes are stronger. Your healing is weaker.',
    AppLanguage.fr:
        'Vos frappes sont plus fortes. Vos soins sont plus faibles.',
  },
  'glossary_sky_snow': {
    AppLanguage.en: 'Snow',
    AppLanguage.fr: 'Neige',
  },
  'glossary_sky_snow_line': {
    AppLanguage.en: 'Foes hit less, you hit less, Chill is quick.',
    AppLanguage.fr: 'Les ennemis frappent moins, vous aussi. Le Froid va vite.',
  },
  'glossary_sky_snow_detail': {
    AppLanguage.en:
        'Foes’ blows and your strikes are weaker. Chill freezes one stack sooner.',
    AppLanguage.fr:
        'Les coups des ennemis et vos frappes sont plus faibles. Le Froid gèle un cumul plus tôt.',
  },
  'glossary_storm_thunder': {
    AppLanguage.en: 'Thunderstorm',
    AppLanguage.fr: 'Orage',
  },
  'glossary_storm_thunder_line': {
    AppLanguage.en: 'A bolt falls on one side each round.',
    AppLanguage.fr: 'La foudre tombe sur un camp à chaque manche.',
  },
  'glossary_storm_thunder_detail': {
    AppLanguage.en:
        'Lightning is stronger, Fire weaker, for both sides. It falls on one side, and each storm round one fighter there loses health, never to the last point. It plays rounds two to four.',
    AppLanguage.fr:
        'La foudre est plus forte, le feu plus faible, pour les deux camps. Elle tombe sur un camp ; chaque manche d’orage, un combattant de ce camp perd de la santé, jamais jusqu’au dernier point. Il dure de la deuxième à la quatrième manche.',
  },
  'glossary_storm_sand': {
    AppLanguage.en: 'Sandstorm',
    AppLanguage.fr: 'Tempête de sable',
  },
  'glossary_storm_sand_line': {
    AppLanguage.en: 'Everyone loses health, nobody sees well.',
    AppLanguage.fr: 'Tous perdent de la santé, personne ne voit bien.',
  },
  'glossary_storm_sand_detail': {
    AppLanguage.en:
        'Wind and Fire are stronger, Water weaker, for both sides, and Perception drops. Every fighter loses a little health each storm round, never to the last point.',
    AppLanguage.fr:
        'Le vent et le feu sont plus forts, l’eau plus faible, pour les deux camps, et la Perception baisse. Chaque combattant perd un peu de santé à chaque manche de tempête, jamais jusqu’au dernier point.',
  },
  'glossary_ground_ambush': {
    AppLanguage.en: 'Ambush',
    AppLanguage.fr: 'Embuscade',
  },
  'glossary_ground_ambush_line': {
    AppLanguage.en: 'Foes strike first, unseen.',
    AppLanguage.fr: 'Les ennemis frappent d’abord, sans être vus.',
  },
  'glossary_ground_ambush_detail': {
    AppLanguage.en:
        'The foes strike before your first roll. Their intentions cannot be read in the opening round.',
    AppLanguage.fr:
        'Les ennemis frappent avant votre premier lancer. Leurs intentions sont illisibles lors de la première manche.',
  },
  'glossary_ground_dark': {
    AppLanguage.en: 'Dark',
    AppLanguage.fr: 'Obscurité',
  },
  'glossary_ground_dark_line': {
    AppLanguage.en: 'Foes’ moves are hard to read.',
    AppLanguage.fr: 'Les coups des ennemis sont difficiles à lire.',
  },
  'glossary_ground_dark_detail': {
    AppLanguage.en:
        'Every warning about a foe’s next blow tells less. A keen enough eye sees through.',
    AppLanguage.fr:
        'Chaque avertissement sur le prochain coup d’un ennemi en dit moins. Un œil assez vif voit à travers.',
  },
  'glossary_ground_cramped': {
    AppLanguage.en: 'Cramped',
    AppLanguage.fr: 'À l’étroit',
  },
  'glossary_ground_cramped_line': {
    AppLanguage.en: 'Only two foes act each round.',
    AppLanguage.fr: 'Seuls deux ennemis agissent par manche.',
  },
  'glossary_ground_cramped_detail': {
    AppLanguage.en:
        'When three foes or more stand, only two act each round. The others wait their turn.',
    AppLanguage.fr:
        'Quand trois ennemis ou plus sont là, seuls deux agissent par manche. Les autres attendent leur tour.',
  },
  'glossary_ground_high': {
    AppLanguage.en: 'High ground',
    AppLanguage.fr: 'Hauteur',
  },
  'glossary_ground_high_line': {
    AppLanguage.en: 'Your guard blocks more.',
    AppLanguage.fr: 'Votre garde bloque davantage.',
  },
  'glossary_ground_high_detail': {
    AppLanguage.en: 'Every Defend face blocks more.',
    AppLanguage.fr: 'Chaque face de défense bloque davantage.',
  },
  'glossary_ground_shrine': {
    AppLanguage.en: 'Shrine',
    AppLanguage.fr: 'Sanctuaire',
  },
  'glossary_ground_shrine_line': {
    AppLanguage.en: 'Healing heals more.',
    AppLanguage.fr: 'Les soins soignent davantage.',
  },
  'glossary_ground_shrine_detail': {
    AppLanguage.en: 'Every Heal face and every potion heals more.',
    AppLanguage.fr: 'Chaque face de soin et chaque potion soignent davantage.',
  },
  'glossary_windup': {
    AppLanguage.en: 'Winding up',
    AppLanguage.fr: 'Coup préparé',
  },
  'glossary_windup_line': {
    AppLanguage.en: 'Its next blow lands much harder.',
    AppLanguage.fr: 'Son prochain coup sera bien plus fort.',
  },
  'glossary_windup_detail': {
    AppLanguage.en:
        'The foe prepares. Its next turn’s blow lands much harder. A big enough hit, a stun, or an element it is weak to breaks the wind-up: the blow is lost and the foe loses its next turn (staggered).',
    AppLanguage.fr:
        'L’ennemi se prépare. Le coup de son prochain tour sera bien plus fort. Un coup assez gros, un étourdissement ou un élément auquel il est faible casse la préparation : le coup est perdu et l’ennemi perd son prochain tour (il chancelle).',
  },
  'glossary_guard': {
    AppLanguage.en: 'Guard',
    AppLanguage.fr: 'Garde',
  },
  'glossary_guard_line': {
    AppLanguage.en: 'It soaks your hits until its next turn.',
    AppLanguage.fr: 'Elle absorbe vos coups jusqu’à son prochain tour.',
  },
  'glossary_guard_detail': {
    AppLanguage.en:
        'The foe blocks as much as it deals. It soaks your hits and wears down. Piercing blows ignore it, and a Shatter breaks it.',
    AppLanguage.fr:
        'L’ennemi bloque autant qu’il inflige. Elle absorbe vos coups et s’use. Les coups perçants l’ignorent, et un Éclatement la brise.',
  },
  'glossary_rally': {
    AppLanguage.en: 'Rally',
    AppLanguage.fr: 'Ralliement',
  },
  'glossary_rally_line': {
    AppLanguage.en: 'It and its pack hit harder.',
    AppLanguage.fr: 'Lui et sa meute frappent plus fort.',
  },
  'glossary_rally_detail': {
    AppLanguage.en:
        'The foe and the living members of its pack hit harder, up to twice, for the rest of the fight.',
    AppLanguage.fr:
        'L’ennemi et les membres vivants de sa meute frappent plus fort, jusqu’à deux fois, pour le reste du combat.',
  },
  'glossary_tamper': {
    AppLanguage.en: 'Tampering',
    AppLanguage.fr: 'Maléfice',
  },
  'glossary_tamper_line': {
    AppLanguage.en: 'It meddles with your dice.',
    AppLanguage.fr: 'Il touche à vos dés.',
  },
  'glossary_tamper_detail': {
    AppLanguage.en:
        'A foe may make your best die reroll next round (Hex), blank your skill faces next round (Silence), turn a face into a Pain face for the rest of the fight (Curse), or send your best blow back (Mirror).',
    AppLanguage.fr:
        'Un ennemi peut relancer votre meilleur dé à la prochaine manche (Maléfice), rendre vos faces de compétence vides à la prochaine manche (Silence), changer une face en face de douleur jusqu’à la fin du combat (Malédiction), ou vous renvoyer votre meilleur coup (Miroir).',
  },
  'glossary_venomous': {
    AppLanguage.en: 'Venomous',
    AppLanguage.fr: 'Venimeux',
  },
  'glossary_venomous_line': {
    AppLanguage.en: 'Its blows poison.',
    AppLanguage.fr: 'Ses coups empoisonnent.',
  },
  'glossary_venomous_detail': {
    AppLanguage.en: 'Its plain attacks poison you for a couple of turns.',
    AppLanguage.fr:
        'Ses attaques simples vous empoisonnent pendant quelques tours.',
  },
  'glossary_armoured': {
    AppLanguage.en: 'Armoured',
    AppLanguage.fr: 'Cuirassé',
  },
  'glossary_armoured_line': {
    AppLanguage.en: 'Your Attack faces hit it less.',
    AppLanguage.fr: 'Vos faces d’attaque le touchent moins.',
  },
  'glossary_armoured_detail': {
    AppLanguage.en:
        'Your Attack faces deal a little less to it. Skill faces go through whole.',
    AppLanguage.fr:
        'Vos faces d’attaque lui infligent un peu moins. Les faces de compétence passent entièrement.',
  },
  'glossary_skittish': {
    AppLanguage.en: 'Skittish',
    AppLanguage.fr: 'Craintif',
  },
  'glossary_skittish_line': {
    AppLanguage.en: 'Runs when weak, taking loot with it.',
    AppLanguage.fr: 'Il fuit quand il faiblit, avec une part du butin.',
  },
  'glossary_skittish_detail': {
    AppLanguage.en:
        'When badly hurt it may flee after your action, leaving only part of its spoils.',
    AppLanguage.fr:
        'Très blessé, il peut fuir après votre action, en ne laissant qu’une part de son butin.',
  },
  'glossary_frenzied': {
    AppLanguage.en: 'Frenzied',
    AppLanguage.fr: 'Frénétique',
  },
  'glossary_frenzied_line': {
    AppLanguage.en: 'Hits much harder when hurt.',
    AppLanguage.fr: 'Il frappe bien plus fort blessé.',
  },
  'glossary_frenzied_detail': {
    AppLanguage.en: 'When hurt, its blows hit much harder.',
    AppLanguage.fr: 'Blessé, ses coups frappent bien plus fort.',
  },
  'glossary_pack_leader': {
    AppLanguage.en: 'Pack Leader',
    AppLanguage.fr: 'Chef de meute',
  },
  'glossary_pack_leader_line': {
    AppLanguage.en: 'It strengthens its pack while it stands.',
    AppLanguage.fr: 'Il renforce sa meute tant qu’il tient.',
  },
  'glossary_pack_leader_detail': {
    AppLanguage.en:
        'It has more health. While it stands, the other living members of its pack hit harder. When it falls, they may flee.',
    AppLanguage.fr:
        'Il a plus de santé. Tant qu’il tient, les autres membres vivants de sa meute frappent plus fort. S’il tombe, ils peuvent fuir.',
  },
  'glossary_squad_roles': {
    AppLanguage.en: 'Healer, Guard, Striker',
    AppLanguage.fr: 'Soigneur, Garde, Frappeur',
  },
  'glossary_squad_roles_line': {
    AppLanguage.en: 'Some pack members have a job.',
    AppLanguage.fr: 'Certains membres de la meute ont un rôle.',
  },
  'glossary_squad_roles_detail': {
    AppLanguage.en:
        'A Healer heals its hurt packmates. A Guard cuts your hits on the others while it stands. A Striker hits hard but is frail.',
    AppLanguage.fr:
        'Un Soigneur soigne ses camarades blessés. Un Garde réduit vos coups sur les autres tant qu’il tient. Un Frappeur frappe fort mais résiste peu.',
  },
  'glossary_responses': {
    AppLanguage.en: 'Counter, Press, Hunt',
    AppLanguage.fr: 'Riposte, Pression, Chasse',
  },
  'glossary_responses_line': {
    AppLanguage.en: 'A foe’s answer to how you play (Tower only).',
    AppLanguage.fr: 'La réponse d’un ennemi à votre façon de jouer.',
  },
  'glossary_responses_detail': {
    AppLanguage.en:
        'A foe may counter after a heavy blow, press when you all defend, or hunt whoever healed most. Counter and press do not stack.',
    AppLanguage.fr:
        'Un ennemi peut riposter après un gros coup, presser quand vous défendez tous, ou chasser celui qui a le plus soigné. La riposte et la pression ne se cumulent pas.',
  },
  'glossary_elite': {
    AppLanguage.en: 'Elite',
    AppLanguage.fr: 'Élite',
  },
  'glossary_elite_line': {
    AppLanguage.en: 'A stronger foe.',
    AppLanguage.fr: 'Un ennemi plus fort.',
  },
  'glossary_elite_detail': {
    AppLanguage.en:
        'A lone foe with more health and a harder hit. It shows on the map and on the flag.',
    AppLanguage.fr:
        'Un ennemi seul, avec plus de santé et des coups plus durs. Elle se voit sur la carte et sur le drapeau.',
  },
  'glossary_boss_phase': {
    AppLanguage.en: 'Phase',
    AppLanguage.fr: 'Phase',
  },
  'glossary_boss_phase_line': {
    AppLanguage.en: 'A boss changes when hurt.',
    AppLanguage.fr: 'Un boss change quand il est blessé.',
  },
  'glossary_boss_phase_detail': {
    AppLanguage.en:
        'At set health marks a boss changes once. It hits harder from then on, and some phases cleanse and heal it.',
    AppLanguage.fr:
        'À certains seuils de santé, un boss change une fois. Il frappe plus fort ensuite, et certaines phases le purgent et le soignent.',
  },
  'glossary_kind_beast': {
    AppLanguage.en: 'Beast',
    AppLanguage.fr: 'Bête',
  },
  'glossary_kind_beast_line': {
    AppLanguage.en: 'It tires in long fights.',
    AppLanguage.fr: 'Elle se fatigue dans les longs combats.',
  },
  'glossary_kind_beast_detail': {
    AppLanguage.en:
        'After a few rounds its blows lose a little each round, down to a floor.',
    AppLanguage.fr:
        'Après quelques manches, ses coups perdent un peu à chaque manche, jusqu’à un plancher.',
  },
  'glossary_kind_undead': {
    AppLanguage.en: 'Undead',
    AppLanguage.fr: 'Mort-vivant',
  },
  'glossary_kind_undead_line': {
    AppLanguage.en: 'It crumbles in long fights.',
    AppLanguage.fr: 'Il s’effrite dans les longs combats.',
  },
  'glossary_kind_undead_detail': {
    AppLanguage.en:
        'After a few rounds it loses a little health each round, never the last point.',
    AppLanguage.fr:
        'Après quelques manches, il perd un peu de santé à chaque manche, jamais le dernier point.',
  },
  'glossary_tide': {
    AppLanguage.en: 'The Tide',
    AppLanguage.fr: 'La Marée',
  },
  'glossary_tide_line': {
    AppLanguage.en: 'Long fights get deadlier for all.',
    AppLanguage.fr: 'Les longs combats deviennent plus mortels.',
  },
  'glossary_tide_detail': {
    AppLanguage.en:
        'After many rounds, your blows and the foes’ grow each round. A boss fight turns enraged.',
    AppLanguage.fr:
        'Après de nombreuses manches, vos coups et ceux des ennemis grandissent à chaque manche. Un combat de boss s’enrage.',
  },
  'glossary_execute': {
    AppLanguage.en: 'Execute',
    AppLanguage.fr: 'Coup de grâce',
  },
  'glossary_execute_line': {
    AppLanguage.en: 'A weak foe falls at once.',
    AppLanguage.fr: 'Un ennemi faible tombe d’un coup.',
  },
  'glossary_execute_detail': {
    AppLanguage.en:
        'A foe that is not a boss falls when a blow leaves it almost dead.',
    AppLanguage.fr:
        'Un ennemi qui n’est pas un boss tombe quand un coup le laisse presque mort.',
  },
  'glossary_title': {
    AppLanguage.en: 'Fight effects',
    AppLanguage.fr: 'Effets en combat',
  },
  'glossary_in_play': {
    AppLanguage.en: 'In play now',
    AppLanguage.fr: 'En jeu',
  },
  'glossary_harmful': {
    AppLanguage.en: 'Harmful',
    AppLanguage.fr: 'Néfastes',
  },
  'glossary_helpful': {
    AppLanguage.en: 'Helpful',
    AppLanguage.fr: 'Favorables',
  },
  'glossary_elements': {
    AppLanguage.en: 'Elements',
    AppLanguage.fr: 'Éléments',
  },
  'glossary_yours': {
    AppLanguage.en: 'Your oath and calling',
    AppLanguage.fr: 'Votre serment et votre vocation',
  },
  'glossary_sky': {
    AppLanguage.en: 'Sky and ground',
    AppLanguage.fr: 'Ciel et terrain',
  },
  'glossary_foes': {
    AppLanguage.en: 'The foes',
    AppLanguage.fr: 'Les ennemis',
  },
  'glossary_back': {
    AppLanguage.en: 'Back',
    AppLanguage.fr: 'Retour',
  },
  'glossary_open': {
    AppLanguage.en: 'All fight effects',
    AppLanguage.fr: 'Tous les effets en combat',
  },
  'glossary_none': {
    AppLanguage.en: 'No effect',
    AppLanguage.fr: 'Aucun effet',
  },
  'glossary_turns': {
    AppLanguage.en: '{n} turns left',
    AppLanguage.fr: 'Encore {n} tours',
  },
  'glossary_turn': {
    AppLanguage.en: '1 turn left',
    AppLanguage.fr: 'Encore 1 tour',
  },
  'glossary_next_move': {
    AppLanguage.en: 'Its next move',
    AppLanguage.fr: 'Son prochain coup',
  },
  'glossary_coming': {
    AppLanguage.en: 'On its way: a foe’s next blow lays it.',
    AppLanguage.fr: 'À venir\u00a0: le prochain coup d’un ennemi l’inflige.',
  },
  // The hero's own panel speaks to the player (Narrative's hero versions).
  'glossary_poison_you': {
    AppLanguage.en: 'You lose health at the start of your turn.',
    AppLanguage.fr: 'Vous perdez de la santé au début de votre tour.',
  },
  'glossary_burn_you': {
    AppLanguage.en: 'You take fire damage at the start of your turn.',
    AppLanguage.fr: 'Vous subissez des dégâts de feu au début de votre tour.',
  },
  'glossary_stun_you': {
    AppLanguage.en: 'You lose your next turn.',
    AppLanguage.fr: 'Vous perdez votre prochain tour.',
  },
  'glossary_weaken_you': {
    AppLanguage.en: 'Your hits deal less damage.',
    AppLanguage.fr: 'Vos coups infligent moins de dégâts.',
  },
  'glossary_frozen_you': {
    AppLanguage.en: 'You are frozen: you lose your next turn.',
    AppLanguage.fr: 'Le gel vous prend : vous perdez votre prochain tour.',
  },
  'glossary_chill_you': {
    AppLanguage.en: 'Your hits weaken; enough Chill freezes you.',
    AppLanguage.fr: 'Vos coups faiblissent ; assez de Froid vous gèle.',
  },
  'glossary_charge_you': {
    AppLanguage.en: 'Enough Charge shocks you: you lose a turn.',
    AppLanguage.fr: 'Assez de Charge vous électrise : vous perdez un tour.',
  },
  'glossary_shocked_you': {
    AppLanguage.en: 'A Charge went off: you lose your next turn.',
    AppLanguage.fr:
        'Une Charge s’est déchargée : vous perdez votre prochain tour.',
  },
  // The peoples' signs on the fight page (2.10.565): drafts, Narrative's
  // words to come.
  'heritage_day': {
    AppLanguage.en: 'Day',
    AppLanguage.fr: 'Jour',
  },
  'heritage_night': {
    AppLanguage.en: 'Night',
    AppLanguage.fr: 'Nuit',
  },
  'heritage_rolls': {
    AppLanguage.en: '{n} rolls',
    AppLanguage.fr: '{n} lancers',
  },
  'heritage_day_line': {
    AppLanguage.en: 'Next turn, night: {n} rolls.',
    AppLanguage.fr: 'Au prochain tour, la nuit : {n} lancers.',
  },
  'heritage_night_line': {
    AppLanguage.en: 'Next turn, day: {n} rolls.',
    AppLanguage.fr: 'Au prochain tour, le jour : {n} lancers.',
  },
  'heritage_day_now': {
    AppLanguage.en: 'Your guards block {b} more.',
    AppLanguage.fr: 'Vos gardes bloquent {b} de plus.',
  },
  'heritage_night_now': {
    AppLanguage.en: 'Your strikes hit {b} harder.',
    AppLanguage.fr: 'Vos coups frappent {b} plus fort.',
  },
  'heritage_rolls_from_next': {
    AppLanguage.en: 'From next turn: {n} rolls.',
    AppLanguage.fr: 'Dès le prochain tour\u00a0: {n}\u00a0lancers.',
  },
  'heritage_sky_covered': {
    AppLanguage.en:
        'While a card covers the face, the sky turns as each turn opens.',
    AppLanguage.fr:
        'Tant qu’une carte couvre la face, le ciel tourne à l’ouverture de chaque tour.',
  },
  'heritage_sky_left': {
    AppLanguage.en: 'The sky turns by itself in {t} turns.',
    AppLanguage.fr: 'Le ciel tourne de lui-même dans {t} tours.',
  },
  'heritage_sky_left_one': {
    AppLanguage.en: 'The sky turns by itself next turn.',
    AppLanguage.fr: 'Le ciel tourne de lui-même au prochain tour.',
  },
  'heritage_goblin_version': {
    AppLanguage.en: 'Version {n}',
    AppLanguage.fr: 'Version {n}',
  },
  'heritage_goblin_line': {
    AppLanguage.en: 'The version your next use plays.',
    AppLanguage.fr: 'La version que jouera votre prochain usage.',
  },
  'heritage_goblin_line3': {
    AppLanguage.en:
        'Next time, but 1 chance in {c} it explodes: {n} to everyone, you too.',
    AppLanguage.fr:
        'La prochaine fois, mais 1 chance sur {c} qu’elle explose : {n} à tous, à vous aussi.',
  },
  'heritage_vow_name_warrior': {
    AppLanguage.en: '"I will strike"',
    AppLanguage.fr: '« Je frapperai »',
  },
  'heritage_vow_name_mage': {
    AppLanguage.en: '"I will speak"',
    AppLanguage.fr: '« Je parlerai »',
  },
  'heritage_vow_name_rogue': {
    AppLanguage.en: '"No one will touch me"',
    AppLanguage.fr: '« Personne ne me touchera »',
  },
  'heritage_vow_name_cleric': {
    AppLanguage.en: '"I will protect"',
    AppLanguage.fr: '« Je protégerai »',
  },
  'heritage_vow_name_ranger': {
    AppLanguage.en: '"It will be you"',
    AppLanguage.fr: '« Ce sera lui »',
  },
  'heritage_vow_act_warrior': {
    AppLanguage.en: 'Attack next turn: +{b}.',
    AppLanguage.fr: 'Attaquez au prochain tour : +{b}.',
  },
  'heritage_vow_act_mage': {
    AppLanguage.en: 'Cast a spell next turn: up to {b} ink back.',
    AppLanguage.fr:
        'Lancez un sort au prochain tour : jusqu’à {b} d’encre rendue.',
  },
  'heritage_vow_act_rogue': {
    AppLanguage.en:
        'Take no damage before your next turn: your next hit counts double.',
    AppLanguage.fr:
        'Ne subissez aucun dégât avant votre prochain tour : votre prochain coup compte double.',
  },
  'heritage_vow_act_cleric': {
    AppLanguage.en: 'Play a guard next turn: heal {b}.',
    AppLanguage.fr: 'Jouez une garde au prochain tour : soin de {b}.',
  },
  'heritage_vow_act_ranger': {
    AppLanguage.en: 'Hit the same enemy next turn: it is hit twice.',
    AppLanguage.fr:
        'Frappez le même ennemi au prochain tour : il est touché deux fois.',
  },
  // The peoples' powers (2.10.566, the user's yes of 1 January 2027;
  // Narrative's peoples-powers-words.md): the swell, the promise, the debt.
  'heritage_swell': {
    AppLanguage.en: 'Swell',
    AppLanguage.fr: 'Houle',
  },
  'heritage_swell_line': {
    AppLanguage.en:
        'Rises each turn. Keep this face: it breaks, stronger the higher it rose.',
    AppLanguage.fr:
        'Monte à chaque tour. Gardez cette face\u00a0: elle déferle, plus fort si elle est haute.',
  },
  'heritage_promise': {
    AppLanguage.en: 'Promise',
    AppLanguage.fr: 'Promesse',
  },
  'heritage_promise_line': {
    AppLanguage.en: 'Attack next turn to keep it.',
    AppLanguage.fr: 'Attaquez au prochain tour pour la tenir.',
  },
  // The ranger's and the rogue's promises (Narrative's
  // heritage-ranger-rogue-figures.md, the user's yes of 1 January 2027).
  'heritage_promise_act_ranger': {
    AppLanguage.en: 'Hit the named enemy next turn: +{b}.',
    AppLanguage.fr: 'Frappez l’ennemi désigné au prochain tour\u00a0: +{b}.',
  },
  'heritage_promise_act_rogue': {
    AppLanguage.en:
        'Lose 5 health or less before your next turn: your next strike +{b}.',
    AppLanguage.fr:
        'Perdez 5 de santé ou moins avant votre prochain tour\u00a0: votre prochain coup +{b}.',
  },
  // The cleric's and the mage's promises, the naga's swell for each and the
  // cleric voidkin's shared wound (rules 39, Core's 65076de8a; UX's words,
  // for Narrative to reword).
  'heritage_promise_act_cleric': {
    AppLanguage.en: 'Guard, heal or cast a spell next turn: +{b} to it.',
    AppLanguage.fr:
        'Protégez-vous, soignez ou lancez un sort au prochain tour\u00a0: +{b}.',
  },
  'heritage_promise_act_mage': {
    AppLanguage.en: 'Cast a spell within 2 turns: it gets +{b}.',
    AppLanguage.fr: 'Lancez un sort d’ici 2 tours\u00a0: il gagne +{b}.',
  },
  'heritage_swell_line_cleric': {
    AppLanguage.en: 'Rises each turn. Keep this face: it breaks and heals {n}.',
    AppLanguage.fr:
        'Monte à chaque tour. Gardez cette face\u00a0: elle déferle et soigne {n}.',
  },
  'heritage_swell_line_mage': {
    AppLanguage.en:
        'Rises each turn. Keep this face: it breaks and gives {n} ink.',
    AppLanguage.fr:
        'Monte à chaque tour. Gardez cette face\u00a0: elle déferle et donne {n} d’encre.',
  },
  // The mage's swell at its first level: no ink yet (0, 1, 2, 3).
  'heritage_swell_line_mage_none': {
    AppLanguage.en: 'Rises each turn. At level 1, no ink yet.',
    AppLanguage.fr: 'Monte à chaque tour. Au niveau 1, pas encore d’encre.',
  },
  'heritage_wound': {
    AppLanguage.en: 'Shared wound',
    AppLanguage.fr: 'Blessure partagée',
  },
  'heritage_wound_line': {
    AppLanguage.en:
        'What you lose, the marked enemy loses too (up to {n}) until your next turn.',
    AppLanguage.fr:
        'Ce que vous perdez, l’ennemi marqué le perd aussi (au plus {n}) jusqu’à votre prochain tour.',
  },
  // The promise's other moments, the goblin's third version and the debt by
  // calling (QA's play of the 25 powers; UX's words, for Narrative).
  'heritage_promise_none': {
    AppLanguage.en: 'No promise yet: play your people’s face to make one.',
    AppLanguage.fr:
        'Pas encore de promesse\u00a0: jouez la face de votre peuple pour en faire une.',
  },
  'heritage_promise_kept_line': {
    AppLanguage.en: 'Kept: +{b}.',
    AppLanguage.fr: 'Tenue\u00a0: +{b}.',
  },
  'heritage_promise_now_warrior': {
    AppLanguage.en: 'Attack this turn to keep it.',
    AppLanguage.fr: 'Attaquez ce tour-ci pour la tenir.',
  },
  'heritage_promise_now_ranger': {
    AppLanguage.en: 'Hit the named enemy this turn: +{b}.',
    AppLanguage.fr: 'Frappez l’ennemi désigné ce tour-ci\u00a0: +{b}.',
  },
  'heritage_promise_now_cleric': {
    AppLanguage.en: 'Guard, heal or cast a spell this turn: +{b} to it.',
    AppLanguage.fr:
        'Protégez-vous, soignez ou lancez un sort ce tour-ci\u00a0: +{b}.',
  },
  'heritage_promise_now_mage': {
    AppLanguage.en: 'Cast a spell this turn: it gets +{b}.',
    AppLanguage.fr: 'Lancez un sort ce tour-ci\u00a0: il gagne +{b}.',
  },
  'heritage_promise_now_mage_two': {
    AppLanguage.en: 'Cast a spell this turn or the next: it gets +{b}.',
    AppLanguage.fr:
        'Lancez un sort ce tour-ci ou le suivant\u00a0: il gagne +{b}.',
  },
  'heritage_goblin_line3_cleric': {
    AppLanguage.en:
        'Next time, but 1 chance in {c} it explodes: it heals everyone {n}, enemies too.',
    AppLanguage.fr:
        'La prochaine fois, mais 1 chance sur {c} qu’elle explose\u00a0: elle soigne tout le monde de {n}, les ennemis aussi.',
  },
  'people_blades_random': {
    AppLanguage.en: '{n} blades at random: {list}',
    AppLanguage.fr: '{n} lames au hasard\u00a0: {list}',
  },
  'heritage_goblin_line3_mage': {
    AppLanguage.en:
        'Next time, but 1 chance in {c} it explodes: {n} to everyone, you too, and you lose {i} ink.',
    AppLanguage.fr:
        'La prochaine fois, mais 1 chance sur {c} qu’elle explose\u00a0: {n} à tous, à vous aussi, et vous perdez {i} d’encre.',
  },
  'goblin_trigger': {AppLanguage.en: 'Trigger', AppLanguage.fr: 'Déclencher'},
  'goblin_buy': {
    AppLanguage.en: '+1 part, {n} coins',
    AppLanguage.fr: '+1 composant, {n} pièces'
  },
  'goblin_die_hit': {AppLanguage.en: 'Hit {n}', AppLanguage.fr: 'Frappe {n}'},
  'goblin_die_parts': {
    AppLanguage.en: '+{n} parts',
    AppLanguage.fr: '+{n} composants'
  },
  'goblin_die_part_one': {
    AppLanguage.en: '+{n} part',
    AppLanguage.fr: '+{n} composant'
  },
  'goblin_parts': {AppLanguage.en: 'Parts', AppLanguage.fr: 'Composants'},
  'goblin_parts_of': {
    AppLanguage.en: '{n} of {m}',
    AppLanguage.fr: '{n} sur {m}'
  },
  'goblin_part_one': {
    AppLanguage.en: '{n} part',
    AppLanguage.fr: '{n} composant'
  },
  'goblin_part_many': {
    AppLanguage.en: '{n} parts',
    AppLanguage.fr: '{n} composants'
  },
  'goblin_now': {AppLanguage.en: 'Trigger now', AppLanguage.fr: 'Maintenant'},
  'goblin_backfire_now': {
    AppLanguage.en: 'Backfire risk',
    AppLanguage.fr: 'Contrecoup'
  },
  'goblin_by_parts': {
    AppLanguage.en: 'by parts',
    AppLanguage.fr: 'par composants'
  },
  'goblin_bench_weapon_boom_hammer': {
    AppLanguage.en: 'Boom Hammer',
    AppLanguage.fr: 'Marteau-Boum'
  },
  'goblin_bench_weapon_auto_crossbow': {
    AppLanguage.en: 'Auto-Crossbow',
    AppLanguage.fr: 'Arbalète auto'
  },
  'goblin_bench_weapon_stink_bomb': {
    AppLanguage.en: 'Stink Bomb',
    AppLanguage.fr: 'Bombe puante'
  },
  'goblin_bench_weapon_healing_machine': {
    AppLanguage.en: 'Healing Machine',
    AppLanguage.fr: 'Machine à soigner'
  },
  'goblin_bench_weapon_ink_pump': {
    AppLanguage.en: 'Ink Pump',
    AppLanguage.fr: 'Pompe à encre'
  },
  'goblin_g_damage': {
    AppLanguage.en: '{n} damage',
    AppLanguage.fr: '{n} dégâts'
  },
  'goblin_g_arrows': {
    AppLanguage.en: '{n} arrows × {d}',
    AppLanguage.fr: '{n} flèches × {d}'
  },
  'goblin_g_poison': {
    AppLanguage.en: '{n} poison for {t} turns on all enemies',
    AppLanguage.fr: '{n} de poison pendant {t} tours sur tous les ennemis'
  },
  'goblin_g_damage_one': {
    AppLanguage.en: '1 damage',
    AppLanguage.fr: '1 dégât'
  },
  'goblin_g_arrows_one': {
    AppLanguage.en: '1 arrow × {d}',
    AppLanguage.fr: '1 flèche × {d}'
  },
  'goblin_g_poison_one': {
    AppLanguage.en: '{n} poison for 1 turn on all enemies',
    AppLanguage.fr: '{n} de poison pendant 1 tour sur tous les ennemis'
  },
  'goblin_nothing_yet': {
    AppLanguage.en: 'nothing yet',
    AppLanguage.fr: 'rien encore'
  },
  'goblin_x_sweep': {
    AppLanguage.en: '{n} to the other enemies',
    AppLanguage.fr: '{n} aux autres ennemis'
  },
  'goblin_c_ink_all': {
    AppLanguage.en: 'you lose all your ink',
    AppLanguage.fr: 'vous perdez toute votre encre'
  },
  'goblin_more_parts_many': {
    AppLanguage.en: '{n} more parts',
    AppLanguage.fr: '{n} composants de plus'
  },
  'goblin_g_heal': {AppLanguage.en: 'heals {n}', AppLanguage.fr: 'soigne {n}'},
  'goblin_g_ink': {AppLanguage.en: '{n} ink', AppLanguage.fr: '{n} d’encre'},
  'goblin_x_breaks_guard': {
    AppLanguage.en: 'breaks guard',
    AppLanguage.fr: 'brise la garde'
  },
  'goblin_x_stuns': {AppLanguage.en: 'stuns', AppLanguage.fr: 'étourdit'},
  'goblin_x_spills': {AppLanguage.en: 'spills over', AppLanguage.fr: 'déborde'},
  'goblin_x_pierces': {AppLanguage.en: 'pierces', AppLanguage.fr: 'transperce'},
  'goblin_x_weaken': {
    AppLanguage.en: 'weakens {n}%',
    AppLanguage.fr: 'affaiblit de {n} %'
  },
  'goblin_x_cleanses': {AppLanguage.en: 'cleanses', AppLanguage.fr: 'purifie'},
  'goblin_x_block': {
    AppLanguage.en: 'block {n}',
    AppLanguage.fr: 'blocage {n}'
  },
  'goblin_x_spell': {
    AppLanguage.en: 'next spell +{n}',
    AppLanguage.fr: 'prochain sort +{n}'
  },
  'goblin_x_stat': {AppLanguage.en: '{s} +{n}', AppLanguage.fr: '{s} +{n}'},
  'goblin_c_hurt': {
    AppLanguage.en: 'you lose {n} health',
    AppLanguage.fr: 'vous perdez {n} de santé'
  },
  'goblin_c_halves_guard': {
    AppLanguage.en: 'your next guard is halved',
    AppLanguage.fr: 'votre prochaine garde est réduite de moitié'
  },
  'goblin_c_aim': {
    AppLanguage.en: 'you lose {n} Aim',
    AppLanguage.fr: 'vous perdez {n} de Visée'
  },
  'goblin_c_self_poison': {
    AppLanguage.en: '{n} poison on you',
    AppLanguage.fr: '{n} de poison sur vous'
  },
  'goblin_c_foes_healed': {
    AppLanguage.en: 'enemies heal {n}',
    AppLanguage.fr: 'les ennemis se soignent de {n}'
  },
  'goblin_c_ink_lost': {
    AppLanguage.en: 'you lose {n} ink',
    AppLanguage.fr: 'vous perdez {n} d’encre'
  },
  'goblin_c_stat': {AppLanguage.en: '{s} −{n}', AppLanguage.fr: '{s} −{n}'},
  'goblin_h_damage': {AppLanguage.en: 'Damage', AppLanguage.fr: 'Dégâts'},
  'goblin_h_arrows': {AppLanguage.en: 'Damage', AppLanguage.fr: 'Dégâts'},
  'goblin_h_poison': {
    AppLanguage.en: 'Poison · turns',
    AppLanguage.fr: 'Poison · tours'
  },
  'goblin_h_heal': {AppLanguage.en: 'Heal', AppLanguage.fr: 'Soin'},
  'goblin_h_spell': {
    AppLanguage.en: 'Next spell',
    AppLanguage.fr: 'Prochain sort'
  },
  'goblin_g_spell': {
    AppLanguage.en: '+{n} on your next spell',
    AppLanguage.fr: '+{n} à votre prochain sort'
  },
  'goblin_more_parts': {
    AppLanguage.en: '{n} more part',
    AppLanguage.fr: '{n} composant de plus'
  },
  'goblin_h_ink': {AppLanguage.en: 'Ink', AppLanguage.fr: 'Encre'},
  'goblin_risk_word': {AppLanguage.en: 'Risk', AppLanguage.fr: 'Risque'},
  'heritage_debt_line_cleric': {
    AppLanguage.en:
        'You borrowed {d} health: the enemy you mark shares your wounds. Win the fight and the whole debt is repaid.',
    AppLanguage.fr:
        'Vous avez emprunté {d} de santé\u00a0: l’ennemi que vous marquez partage vos blessures. Gagnez le combat et toute la dette est remboursée.',
  },
  'heritage_debt_line_mage': {
    AppLanguage.en:
        'You borrowed {d} health: your next spell costs less. Win the fight to get {r} back.',
    AppLanguage.fr:
        'Vous avez emprunté {d} de santé\u00a0: votre prochain sort coûte moins cher. Gagnez le combat pour en récupérer {r}.',
  },

  'heritage_promise_kept_n': {
    AppLanguage.en: 'Kept {n} in a row.',
    AppLanguage.fr: 'Tenue {n} fois de suite.',
  },
  'heritage_promise_broken': {
    AppLanguage.en: 'Promise broken',
    AppLanguage.fr: 'Promesse brisée',
  },
  'heritage_promise_broken_line': {
    AppLanguage.en: 'You lost {p} health.',
    AppLanguage.fr: 'Vous avez perdu {p} de santé.',
  },
  'heritage_debt': {
    AppLanguage.en: 'Debt',
    AppLanguage.fr: 'Dette',
  },
  'heritage_debt_line': {
    AppLanguage.en:
        'You borrowed {d} health: your blow is stronger. Win the fight to get {r} back.',
    AppLanguage.fr:
        'Vous avez emprunté {d} de santé\u00a0: votre coup est plus fort. Gagnez le combat pour en récupérer {r}.',
  },

  // The Tower's peoples (2.10.565, Narrative's peoples-tower-texts.md): the
  // people card on a climb under the peoples' rules; the story keeps its own.
  'tower_people_goblin_name': {
    AppLanguage.en: 'Goblin',
    AppLanguage.fr: 'Gobelin',
  },
  'tower_people_goblin_tag': {
    AppLanguage.en: 'Tinkerer',
    AppLanguage.fr: 'Bricoleur',
  },
  'tower_people_goblin_playstyle': {
    AppLanguage.en: 'Tough little tinkerer: extra health and armour',
    AppLanguage.fr: 'Petit bricoleur coriace : plus de santé et d’armure',
  },
  'tower_people_goblin_desc': {
    AppLanguage.en:
        'Tireless inventors, curious about everything. They take the knocks and keep tinkering.',
    AppLanguage.fr:
        'Inventeurs infatigables, curieux de tout. Ils encaissent les coups et continuent de bricoler.',
  },
  'tower_people_troll_name': {
    AppLanguage.en: 'Troll',
    AppLanguage.fr: 'Troll',
  },
  'tower_people_troll_tag': {
    AppLanguage.en: 'Mighty',
    AppLanguage.fr: 'Puissant',
  },
  'tower_people_troll_playstyle': {
    AppLanguage.en: 'Strong and enduring, wise by nature',
    AppLanguage.fr: 'Fort et endurant, sage par nature',
  },
  'tower_people_troll_desc': {
    AppLanguage.en: 'Tattooed seers, strong and enduring, wise by nature.',
    AppLanguage.fr: 'Devins tatoués, forts et endurants, sages par nature.',
  },
  'tower_people_naga_name': {
    AppLanguage.en: 'Naga',
    AppLanguage.fr: 'Naga',
  },
  'tower_people_naga_tag': {
    AppLanguage.en: 'Quick',
    AppLanguage.fr: 'Vif',
  },
  'tower_people_naga_playstyle': {
    AppLanguage.en: 'Quick and lucky, reads the water; frail if caught',
    AppLanguage.fr: 'Vif et chanceux, lit l’eau ; fragile si on l’attrape',
  },
  'tower_people_naga_desc': {
    AppLanguage.en:
        'Calm sea folk who draw on water, ground and trees. Quick and sharp-eyed, but frail.',
    AppLanguage.fr:
        'Peuple calme de la mer, qui puise dans l’eau, la terre et les arbres. Vif et perspicace, mais frêle.',
  },
  'glossary_hero_sheet': {
    AppLanguage.en: 'Hero sheet',
    AppLanguage.fr: 'Fiche du héros',
  },
  // The dice board (combat redesign A'').
  'dice_pick_hint': {
    AppLanguage.en:
        'Drag a die onto a fighter, or tap it; tap again to keep it. Long-press for details.',
    AppLanguage.fr:
        'Glissez un dé sur un combattant, ou touchez-le\u00a0; touchez encore pour le garder. Appui long\u00a0: détails.',
  },
  'dice_picked_hint': {
    AppLanguage.en:
        'Drop the die or tap another fighter to aim there · tap the die to keep it.',
    AppLanguage.fr:
        'Lâchez le dé ou touchez un autre combattant · touchez le dé pour le garder.',
  },
  // The Tower fight's passive marks: the hero's odds, the party's read of a foe.
  // The stat a roll is made with, shown where it acts (a talk, a test).
  'stat_mark_tip': {
    AppLanguage.en: 'Your {ability} counts in this roll.',
    AppLanguage.fr: 'Votre {ability} compte dans ce jet.',
  },
  'fight_odds_dodge': {AppLanguage.en: 'Dodge', AppLanguage.fr: 'Esquive'},
  'fight_odds_crit': {AppLanguage.en: 'Crit', AppLanguage.fr: 'Critique'},
  'fight_odds_block': {AppLanguage.en: 'Block', AppLanguage.fr: 'Parade'},
  'fight_odds_dodge_tip': {
    AppLanguage.en: 'A blow misses you outright {n}% of the time.',
    AppLanguage.fr: 'Un coup vous manque tout à fait {n}\u00a0% du temps.',
  },
  'fight_odds_crit_tip': {
    AppLanguage.en:
        'Your damaging faces land a critical hit {n}% of the time (×1.5).',
    AppLanguage.fr:
        'Vos faces de dégâts portent un coup critique {n}\u00a0% du temps (×1,5).',
  },
  'fight_odds_block_tip': {
    AppLanguage.en: 'A blow that lands is halved {n}% of the time.',
    AppLanguage.fr:
        'Un coup qui porte est réduit de moitié {n}\u00a0% du temps.',
  },
  'fight_eye_none': {
    AppLanguage.en: 'Nothing of this foe\'s next blow is read.',
    AppLanguage.fr: 'Rien du prochain coup de cet adversaire ne se lit.',
  },
  'fight_eye_target': {
    AppLanguage.en: 'You read who this foe will strike.',
    AppLanguage.fr: 'Vous lisez qui cet adversaire va frapper.',
  },
  'fight_eye_category': {
    AppLanguage.en: 'You read who this foe will strike, and how.',
    AppLanguage.fr: 'Vous lisez qui cet adversaire va frapper, et comment.',
  },
  'fight_eye_full': {
    AppLanguage.en: 'You read this foe\'s whole next blow.',
    AppLanguage.fr: 'Vous lisez tout le prochain coup de cet adversaire.',
  },

  'dice_kept_label': {AppLanguage.en: 'Kept', AppLanguage.fr: 'Gardés'},
  'dice_kept_none': {
    AppLanguage.en: 'No die kept',
    AppLanguage.fr: 'Aucun dé gardé',
  },
  'dice_kept_return_hint': {
    AppLanguage.en: 'Double-tap a kept die to put it back.',
    AppLanguage.fr: 'Touchez deux fois un dé gardé pour le remettre.',
  },
  'dice_sealed_tip': {
    AppLanguage.en: 'Locked for this round: a new roll has been made.',
    AppLanguage.fr:
        'Verrouillé pour ce tour\u00a0: un nouveau lancer a eu lieu.',
  },
  'fury_ready_label': {
    AppLanguage.en: 'Heavy blow next',
    AppLanguage.fr: 'Coup lourd au prochain',
  },
  'watchfire_label': {
    AppLanguage.en: 'Watchfire',
    AppLanguage.fr: 'Feu de veille'
  },
  'watchfire_tip': {
    AppLanguage.en:
        'Healing past full feeds a fire that takes blows first; what is left at the round\u2019s turn burns the enemy for ×2.',
    AppLanguage.fr:
        'Les soins au-delà du plein nourrissent un feu qui encaisse les coups d\u2019abord\u00a0; ce qu\u2019il en reste à la fin de la manche brûle l\u2019ennemi ×2.',
  },
  // The Tower's own wording (towerRuleKeys): the Carver's Fury, the armour
  // meter, the Kindler's fire (fed by every kindling face and spell).
  'watchfire_tip_tower': {
    AppLanguage.en:
        'Each face that heals or gives mana, and each spell you cast, adds 1 fire; healing past full adds more. The fire takes blows first, and what is left at the round\u2019s end burns the enemy ×2.',
    AppLanguage.fr:
        'Chaque face qui soigne ou donne du mana, et chaque sort lancé, ajoute 1 feu\u00a0; les soins au-delà du plein en ajoutent davantage. Le feu encaisse les coups d\u2019abord, et ce qu\u2019il en reste à la fin de la manche brûle l\u2019ennemi ×2.',
  },
  // The Watchfire where the faces feed it but the spells do not (a Green
  // Descent's Kindler, #1876; Narrative's words).
  'watchfire_tip_tower_nospell': {
    AppLanguage.en:
        'Each face that heals or gives mana adds 1 fire; healing past full adds more. The fire takes blows first, and what is left at the round\u2019s end burns the enemy ×2.',
    AppLanguage.fr:
        'Chaque face qui soigne ou donne du mana ajoute 1 feu\u00a0; les soins au-delà du plein en ajoutent davantage. Le feu encaisse les coups d\u2019abord, et ce qu\u2019il en reste à la fin de la manche brûle l\u2019ennemi ×2.',
  },
  'fury_tip_tower': {
    AppLanguage.en:
        'Each striking face adds 1 as it lands, rerolls too. So does a blow that gets through, once a turn. At 5 the next damaging face is a heavy blow ×2.5.',
    AppLanguage.fr:
        'Chaque face qui frappe en ajoute 1 dès qu\u2019elle tombe, relances comprises. Un coup reçu aussi, une fois par tour. À 5, la prochaine face offensive est un coup lourd ×2,5.',
  },
  'block_tip_tower': {
    AppLanguage.en:
        'Adds {n} to your armour meter. Blows drain the meter first; it carries over from round to round, up to its cap, and is gone when the fight ends.',
    AppLanguage.fr:
        'Ajoute {n} à votre jauge d\u2019armure. Les coups vident la jauge d\u2019abord\u00a0; elle passe d\u2019une manche à l\u2019autre, jusqu\u2019à son plafond, et disparaît à la fin du combat.',
  },
  'face_tip_blocks_tower': {
    AppLanguage.en: 'Adds {n} armour',
    AppLanguage.fr: 'Ajoute {n} d\u2019armure',
  },
  'gloss_block_tower': {
    AppLanguage.en:
        'Fills the armour meter. Blows drain the meter first; it carries over from round to round, up to its cap, and is gone when the fight ends.',
    AppLanguage.fr:
        'Remplit la jauge d\u2019armure. Les coups la vident d\u2019abord\u00a0; elle passe d\u2019une manche à l\u2019autre, jusqu\u2019à son plafond, et disparaît à la fin du combat.',
  },
  'gloss_defend_tower': {
    AppLanguage.en: 'Fills the armour meter by the face\u2019s value.',
    AppLanguage.fr: 'Remplit la jauge d\u2019armure de la valeur de la face.',
  },
  'impact_block_tower': {
    AppLanguage.en: 'Adds {n} to the armour meter.',
    AppLanguage.fr: 'Ajoute {n} à la jauge d\u2019armure.',
  },
  'ash_well_label': {
    AppLanguage.en: 'Ash Well',
    AppLanguage.fr: 'Puits de cendres',
  },
  'ash_well_tip': {
    AppLanguage.en:
        'Starts each fight empty. Mana from the die comes ×2 and spells cost 1 less; what is left after a win heals you.',
    AppLanguage.fr:
        'Vide au début de chaque combat. Le mana du dé vient ×2 et les sorts coûtent 1 de moins\u00a0; ce qu\u2019il reste après une victoire vous soigne.',
  },
  'ash_well_tip_mage': {
    AppLanguage.en:
        'Starts each fight empty. What is left after a win heals you.',
    AppLanguage.fr:
        'Vide au début de chaque combat. Ce qu’il reste après une victoire vous soigne.',
  },
  'ash_well_empty': {AppLanguage.en: 'empty', AppLanguage.fr: 'vide'},
  'trail_next_label': {AppLanguage.en: 'Next', AppLanguage.fr: 'Ensuite'},
  'trail_next_tip': {
    AppLanguage.en: 'The Trail: the face the die deals next.',
    AppLanguage.fr: 'La Piste\u00a0: la face que le dé donnera ensuite.',
  },
  'flurry_tag_tip': {
    AppLanguage.en:
        'Flurry: two strikes at 55% each, each with its own critical.',
    AppLanguage.fr:
        'Rafale\u00a0: deux coups à 55\u00a0% chacun, chacun avec son critique.',
  },
  'holds_back_suffix': {
    AppLanguage.en: "can't reach you in the press and holds back.",
    AppLanguage.fr: 'ne peut vous atteindre dans la cohue et reste en retrait.',
  },
  'condition_ambush': {AppLanguage.en: 'Ambush', AppLanguage.fr: 'Embuscade'},
  'condition_ambush_desc': {
    AppLanguage.en:
        'They strike first, and nothing can be read off them this opening round.',
    AppLanguage.fr:
        "Ils frappent en premier, et rien ne peut être lu sur eux lors de ce premier tour.",
  },
  'condition_dark': {AppLanguage.en: 'Darkness', AppLanguage.fr: 'Ténèbres'},
  'condition_dark_desc': {
    AppLanguage.en: 'Every telegraph reads one tier worse.',
    AppLanguage.fr: 'Chaque anticipation se lit un niveau en dessous.',
  },
  'condition_cramped': {
    AppLanguage.en: 'Cramped',
    AppLanguage.fr: 'Exigu',
  },
  'condition_cramped_desc': {
    AppLanguage.en:
        'Only two enemies can reach you each round; the rest hold back.',
    AppLanguage.fr:
        'Seuls deux ennemis peuvent vous atteindre chaque tour\u00a0; les autres restent en retrait.',
  },
  'condition_high_ground': {
    AppLanguage.en: 'High Ground',
    AppLanguage.fr: 'Position dominante',
  },
  'condition_high_ground_desc': {
    AppLanguage.en: 'Every Defend face blocks half again as much.',
    AppLanguage.fr: 'Chaque face Défense bloque moitié plus.',
  },
  'condition_shrine': {AppLanguage.en: 'Shrine', AppLanguage.fr: 'Sanctuaire'},
  'condition_shrine_desc': {
    AppLanguage.en: 'Every Heal face and potion restores half again as much.',
    AppLanguage.fr: 'Chaque face Soin et chaque potion soigne moitié plus.',
  },
  // The conditions as the Tower's red tags tell them before the fight
  // (rules 28; Narrative's words, under 30 characters).
  'condition_ambush_tag': {
    AppLanguage.en: 'Foes strike first',
    AppLanguage.fr: 'Les ennemis frappent d’abord',
  },
  'condition_dark_tag': {
    AppLanguage.en: 'Foes harder to read',
    AppLanguage.fr: 'Ennemis plus durs à lire',
  },
  'condition_high_ground_tag': {
    AppLanguage.en: 'Your blocks +{n}%',
    AppLanguage.fr: 'Vos blocages +{n}\u00a0%',
  },
  'condition_shrine_tag': {
    AppLanguage.en: 'Your heals +{n}%',
    AppLanguage.fr: 'Vos soins +{n}\u00a0%',
  },
  'condition_cramped_tag': {
    AppLanguage.en: 'Only {n} foes reach you',
    AppLanguage.fr: '{n} ennemis vous atteignent',
  },
  // The eight newer stages' own anomalies (v1.688; Narrative may reword).
  'anomaly_crumbling_walls': {
    AppLanguage.en: 'Crumbling walls',
    AppLanguage.fr: 'Murs qui croulent',
  },
  'anomaly_deep_canopy': {
    AppLanguage.en: 'Deep canopy',
    AppLanguage.fr: 'Sous-bois profond',
  },
  'anomaly_rising_ford': {
    AppLanguage.en: 'Rising ford',
    AppLanguage.fr: 'Gué en crue',
  },
  'anomaly_smouldering_stubble': {
    AppLanguage.en: 'Smouldering stubble',
    AppLanguage.fr: 'Chaumes qui couvent',
  },
  'anomaly_cool_spring': {
    AppLanguage.en: 'Cool spring',
    AppLanguage.fr: 'Source fraîche',
  },
  'anomaly_dust_devils': {
    AppLanguage.en: 'Dust devils',
    AppLanguage.fr: 'Tourbillons de poussière',
  },
  'anomaly_slick_stones': {
    AppLanguage.en: 'Slick stones',
    AppLanguage.fr: 'Pavés glissants',
  },
  'anomaly_thin_air': {
    AppLanguage.en: 'Thin air',
    AppLanguage.fr: 'Air raréfié',
  },
  'anomaly_sandstorm': {
    AppLanguage.en: 'Sandstorm',
    AppLanguage.fr: 'Tempête de sable',
  },
  'anomaly_heatstroke': {
    AppLanguage.en: 'Killing heat',
    AppLanguage.fr: 'Fournaise',
  },
  'anomaly_salt_glare': {
    AppLanguage.en: 'Salt glare',
    AppLanguage.fr: 'Réverbération du sel',
  },
  'anomaly_brine_crust': {
    AppLanguage.en: 'Brine crust',
    AppLanguage.fr: 'Croûte de saumure',
  },
  'anomaly_sea_storm': {
    AppLanguage.en: 'Storm at sea',
    AppLanguage.fr: 'Tempête en mer',
  },
  'anomaly_fog_bank': {
    AppLanguage.en: 'Fog bank',
    AppLanguage.fr: 'Banc de brume',
  },
  'anomaly_racing_tide': {
    AppLanguage.en: 'Racing tide',
    AppLanguage.fr: 'Marée folle',
  },
  'anomaly_cliff_fall': {
    AppLanguage.en: 'Crumbling path',
    AppLanguage.fr: 'Sentier effondré',
  },
  'anomaly_ash_storm': {
    AppLanguage.en: 'Ash storm',
    AppLanguage.fr: 'Tempête de cendre',
  },
  'anomaly_ember_pits': {
    AppLanguage.en: 'Ember pits',
    AppLanguage.fr: 'Fosses de braises',
  },
  'anomaly_scalding_vent': {
    AppLanguage.en: 'Scalding vents',
    AppLanguage.fr: 'Évents brûlants',
  },
  'anomaly_rockslide': {
    AppLanguage.en: 'Rockslide',
    AppLanguage.fr: 'Éboulement',
  },
  'anomaly_flash_flood': {
    AppLanguage.en: 'Flash flood',
    AppLanguage.fr: 'Crue subite',
  },
  'anomaly_hailstorm': {
    AppLanguage.en: 'Hailstorm',
    AppLanguage.fr: 'Orage de grêle',
  },
  'anomaly_sinking_ground': {
    AppLanguage.en: 'Sinking ground',
    AppLanguage.fr: 'Fondrière',
  },
  'anomaly_marsh_lights': {
    AppLanguage.en: 'Lights in the reeds',
    AppLanguage.fr: 'Lumières dans les roseaux',
  },
  'anomaly_whiteout': {
    AppLanguage.en: 'Whiteout',
    AppLanguage.fr: 'Jour blanc',
  },
  'anomaly_black_ice': {
    AppLanguage.en: 'Black ice',
    AppLanguage.fr: 'Verglas',
  },
  'anomaly_glass_field': {
    AppLanguage.en: 'Field of glass',
    AppLanguage.fr: 'Champ de verre',
  },
  'anomaly_thunderstorm': {
    AppLanguage.en: 'Thunderstorm',
    AppLanguage.fr: 'Orage',
  },
  'anomaly_downpour': {
    AppLanguage.en: 'Downpour',
    AppLanguage.fr: 'Pluie battante',
  },
  'anomaly_tailwind': {
    AppLanguage.en: 'Rising wind',
    AppLanguage.fr: 'Vent porteur',
  },
  'anomaly_sunburst': {
    AppLanguage.en: 'Break in the clouds',
    AppLanguage.fr: 'Éclaircie',
  },
  'anomaly_wellspring': {
    AppLanguage.en: 'Wellspring',
    AppLanguage.fr: 'Source vive',
  },
  'anomaly_eclipse': {
    AppLanguage.en: 'Eclipse',
    AppLanguage.fr: 'Éclipse',
  },
  'anomaly_earth_break': {
    AppLanguage.en: 'Earth break',
    AppLanguage.fr: 'Terre fendue',
  },
  'anomaly_collapse': {
    AppLanguage.en: 'Falling masonry',
    AppLanguage.fr: 'Chute de pierres',
  },
  'anomaly_blaze': {
    AppLanguage.en: 'Burning rafters',
    AppLanguage.fr: 'Charpente en feu',
  },
  'stage_fields': {
    AppLanguage.en: 'Open country',
    AppLanguage.fr: 'Pleine campagne',
  },
  'stage_dunes': {
    AppLanguage.en: 'Dunes',
    AppLanguage.fr: 'Dunes',
  },
  'stage_saltFlats': {
    AppLanguage.en: 'Salt flats',
    AppLanguage.fr: 'Salines',
  },
  'stage_waves': {
    AppLanguage.en: 'The shore',
    AppLanguage.fr: 'Le rivage',
  },
  'stage_ash': {
    AppLanguage.en: 'Ashlands',
    AppLanguage.fr: 'Terres de cendre',
  },
  'stage_terraces': {
    AppLanguage.en: 'Volcanic terraces',
    AppLanguage.fr: 'Terrasses volcaniques',
  },
  'stage_cliffs': {
    AppLanguage.en: 'Sea cliffs',
    AppLanguage.fr: 'Falaises marines',
  },
  'stage_reeds': {
    AppLanguage.en: 'The fen',
    AppLanguage.fr: 'Le marais',
  },
  'stage_snow': {
    AppLanguage.en: 'Frozen waste',
    AppLanguage.fr: 'Étendue gelée',
  },
  'stage_glass': {
    AppLanguage.en: 'The glass shore',
    AppLanguage.fr: 'La grève de verre',
  },
  'stage_hall': {
    AppLanguage.en: 'Within walls',
    AppLanguage.fr: 'Entre quatre murs',
  },
  'stage_ruins': {
    AppLanguage.en: 'Ruins',
    AppLanguage.fr: 'Ruines',
  },
  'stage_woods': {
    AppLanguage.en: 'Woods',
    AppLanguage.fr: 'Sous-bois',
  },
  'stage_ford': {
    AppLanguage.en: 'The ford',
    AppLanguage.fr: 'Le gué',
  },
  'stage_burntFields': {
    AppLanguage.en: 'Burnt fields',
    AppLanguage.fr: 'Champs brûlés',
  },
  'stage_oasis': {
    AppLanguage.en: 'The oasis',
    AppLanguage.fr: 'L’oasis',
  },
  'stage_caravanRoad': {
    AppLanguage.en: 'Caravan road',
    AppLanguage.fr: 'Piste des caravanes',
  },
  'stage_quay': {
    AppLanguage.en: 'The quay',
    AppLanguage.fr: 'Le quai',
  },
  'stage_pass': {
    AppLanguage.en: 'Mountain pass',
    AppLanguage.fr: 'Col de montagne',
  },
  'stage_cityRoad': {
    AppLanguage.en: 'City road',
    AppLanguage.fr: 'Rue de la ville',
  },
  'stage_shipDeck': {
    AppLanguage.en: 'Ship deck',
    AppLanguage.fr: 'Pont du navire',
  },
  'anomaly_omen_storm': {
    AppLanguage.en: 'The air turns heavy: {name} is coming.',
    AppLanguage.fr: 'L’air s’alourdit\u00a0: {name} en vue.',
  },
  'anomaly_omen_ground': {
    AppLanguage.en: 'The ground shudders underfoot: {name} is near.',
    AppLanguage.fr: 'Le sol frémit sous vos pieds : {name} approche.',
  },
  'anomaly_omen_cold': {
    AppLanguage.en: 'The cold bites harder: {name} is coming.',
    AppLanguage.fr: 'Le froid mord plus fort : {name} approche.',
  },
  'anomaly_omen_heat': {
    AppLanguage.en: 'The heat thickens: {name} is coming.',
    AppLanguage.fr: 'La chaleur s’épaissit : {name} approche.',
  },
  'anomaly_omen_water': {
    AppLanguage.en: 'The water stirs: {name} is coming.',
    AppLanguage.fr: 'L’eau s’agite : {name} approche.',
  },
  'anomaly_omen_light': {
    AppLanguage.en: 'The light turns strange: {name} is coming.',
    AppLanguage.fr: 'La lumière tourne à l’étrange : {name} approche.',
  },
  'anomaly_for_party': {
    AppLanguage.en: 'That favours you.',
    AppLanguage.fr: 'Cela vous favorise.',
  },
  'anomaly_for_enemies': {
    AppLanguage.en: 'That favours the enemy.',
    AppLanguage.fr: 'Cela favorise l’ennemi.',
  },
  'anomaly_for_both': {
    AppLanguage.en: 'Neither side is spared.',
    AppLanguage.fr: 'Aucun camp n’est épargné.',
  },
  'anomaly_for_unknown': {
    AppLanguage.en: 'You cannot tell whom it will favour.',
    AppLanguage.fr: 'Impossible de dire qui cela favorisera.',
  },
  'anomaly_over': {
    AppLanguage.en: '{name} dies down.',
    AppLanguage.fr: '{name} s’apaise.',
  },
  'anomaly_soon': {
    AppLanguage.en: 'soon',
    AppLanguage.fr: 'bientôt',
  },
  'anomaly_rounds_left': {
    AppLanguage.en: ' rounds left',
    AppLanguage.fr: ' manches restantes',
  },
  'anomaly_who_party': {
    AppLanguage.en: 'Your side',
    AppLanguage.fr: 'Votre camp',
  },
  'anomaly_who_enemies': {
    AppLanguage.en: 'The enemy',
    AppLanguage.fr: 'L’ennemi',
  },
  'anomaly_who_both': {
    AppLanguage.en: 'Both sides',
    AppLanguage.fr: 'Les deux camps',
  },
  'anomaly_damage_word': {
    AppLanguage.en: 'damage',
    AppLanguage.fr: 'dégâts',
  },
  'ground_strike_note': {
    AppLanguage.en:
        'On your strikes, the percentage counts on your base damage only, not on the die or a skill. On spells and the enemy’s blows, it counts in full.',
    AppLanguage.fr:
        'Sur vos frappes, le pourcentage ne joue que sur vos dégâts de base, pas sur le dé ni sur une compétence. Sur vos sorts et les coups de l’ennemi, il joue en entier.',
  },
  'anomaly_health_round': {
    AppLanguage.en: 'health each round',
    AppLanguage.fr: 'de santé par manche',
  },
  'anomaly_one_suffix': {
    AppLanguage.en: ' (one at a time)',
    AppLanguage.fr: ' (un à la fois)',
  },
  'anomaly_hurts_line': {
    AppLanguage.en: '{name} strikes {who} for {n} damage.',
    AppLanguage.fr: '{name} frappe {who} : {n} dégâts.',
  },
  'anomaly_mends_line': {
    AppLanguage.en: '{name} mends {who} for {n} {hp}.',
    AppLanguage.fr: '{name} soigne {who} : {n} {hp}.',
  },
  'anomaly_lab_label': {
    AppLanguage.en: 'Ground anomaly',
    AppLanguage.fr: 'Anomalie du terrain',
  },
  'anomaly_lab_none': {
    AppLanguage.en: 'None',
    AppLanguage.fr: 'Aucune',
  },
  'stage_lab_label': {
    AppLanguage.en: 'Stage',
    AppLanguage.fr: 'Décor',
  },
  'stage_lab_place': {
    AppLanguage.en: 'The place\'s own',
    AppLanguage.fr: 'Celui du lieu',
  },
  'place_danger': {
    AppLanguage.en: 'Danger',
    AppLanguage.fr: 'Danger',
  },
  'place_danger_0': {
    AppLanguage.en: 'Safe',
    AppLanguage.fr: 'Sûr',
  },
  'place_danger_1': {
    AppLanguage.en: 'Ordinary',
    AppLanguage.fr: 'Ordinaire',
  },
  'place_danger_2': {
    AppLanguage.en: 'Dangerous',
    AppLanguage.fr: 'Dangereux',
  },
  'place_danger_3': {
    AppLanguage.en: 'Deadly',
    AppLanguage.fr: 'Mortel',
  },
  'place_light_day': {
    AppLanguage.en: 'Daylight',
    AppLanguage.fr: 'Plein jour',
  },
  'place_light_dusk': {
    AppLanguage.en: 'Dusk',
    AppLanguage.fr: 'Crépuscule',
  },
  'place_light_night': {
    AppLanguage.en: 'Night',
    AppLanguage.fr: 'Nuit',
  },
  'place_light_dark': {
    AppLanguage.en: 'Pitch dark',
    AppLanguage.fr: 'Noir complet',
  },
  'place_held_by': {
    AppLanguage.en: 'Held by {clan}',
    AppLanguage.fr: 'Tenu par\u00A0: {clan}',
  },
  'place_walk': {
    AppLanguage.en: 'A walk of {n} watches',
    AppLanguage.fr: 'Une marche de {n} quarts',
  },
  'place_tag_holy': {
    AppLanguage.en: 'Holy',
    AppLanguage.fr: 'Sacré',
  },
  'place_tag_haunted': {
    AppLanguage.en: 'Haunted',
    AppLanguage.fr: 'Hanté',
  },
  'place_tag_ruin': {
    AppLanguage.en: 'Ruin',
    AppLanguage.fr: 'Ruine',
  },
  'place_tag_underground': {
    AppLanguage.en: 'Underground',
    AppLanguage.fr: 'Souterrain',
  },
  'place_tag_market': {
    AppLanguage.en: 'Market',
    AppLanguage.fr: 'Marché',
  },
  'place_tag_sea': {
    AppLanguage.en: 'Sea',
    AppLanguage.fr: 'Mer',
  },
  'place_tag_wild': {
    AppLanguage.en: 'Wild',
    AppLanguage.fr: 'Sauvage',
  },
  'place_tag_stronghold': {
    AppLanguage.en: 'Stronghold',
    AppLanguage.fr: 'Place forte',
  },
  // The effect glossary and the live impact lines (v2.10.312): one rule per
  // effect, said the same everywhere; the impact line says what it does to
  // this fighter now.
  'gloss_attack': {
    AppLanguage.en: 'Deals damage to the foe it is aimed at.',
    AppLanguage.fr: 'Inflige des dégâts à l’adversaire visé.',
  },
  'gloss_defend': {
    AppLanguage.en:
        'Builds block: it stops damage from the next blow that reaches this fighter, doubled against a blow an enemy has announced.',
    AppLanguage.fr:
        'Construit un blocage\u00a0: il arrête les dégâts du prochain coup qui atteint ce combattant, doublé contre un coup annoncé par un ennemi.',
  },
  'gloss_heal': {
    AppLanguage.en: 'Restores health to an ally.',
    AppLanguage.fr: 'Rend de la santé à un allié.',
  },
  'gloss_mana': {
    AppLanguage.en: 'Restores mana, which spells spend.',
    AppLanguage.fr: 'Rend du mana, que dépensent les sorts.',
  },
  'gloss_mana_mage': {
    AppLanguage.en: 'Restores ink, which spells spend.',
    AppLanguage.fr: 'Rend de l’encre, que dépensent les sorts.',
  },
  'gloss_poison': {
    AppLanguage.en:
        'Loses health at the start of each of its turns, for a few turns. A new poison replaces the old one; poisons do not add up.',
    AppLanguage.fr:
        'Perd de la santé au début de chacun de ses tours, pendant quelques tours. Un nouveau poison remplace l’ancien\u00a0; les poisons ne s’additionnent pas.',
  },
  'gloss_burn': {
    AppLanguage.en:
        'Takes fire damage at the start of each of its turns, for a few turns.',
    AppLanguage.fr:
        'Subit des dégâts de feu au début de chacun de ses tours, pendant quelques tours.',
  },
  'gloss_stun': {
    AppLanguage.en:
        'Loses its next turn: a stunned hero does not roll, a stunned enemy makes no move and drops a blow it was winding up.',
    AppLanguage.fr:
        'Perd son prochain tour\u00a0: un héros étourdi ne lance pas son dé, un ennemi étourdi n’agit pas et perd le coup qu’il préparait.',
  },
  'gloss_shocked': {
    AppLanguage.en:
        'Three Charges discharged: it loses its next turn, like a stun. A hero does not roll, an enemy makes no move and drops a blow it was winding up.',
    AppLanguage.fr:
        'Trois Charges se sont déchargées : il perd son prochain tour, comme un étourdissement. Un héros ne lance pas son dé, un ennemi n’agit pas et perd le coup qu’il préparait.',
  },
  'gloss_weaken': {
    AppLanguage.en:
        'Its hits deal a share less damage for a few turns. A new weaken replaces the old one.',
    AppLanguage.fr:
        'Ses coups infligent une part de dégâts en moins pendant quelques tours. Un nouvel affaiblissement remplace l’ancien.',
  },
  'gloss_block': {
    AppLanguage.en:
        'Stops damage from the next blow that reaches this fighter, then is used up; doubled against a blow an enemy has announced. It lasts until the party’s next roll.',
    AppLanguage.fr:
        'Arrête les dégâts du prochain coup qui atteint ce combattant, puis s’épuise\u00a0; doublé contre un coup annoncé par un ennemi. Il dure jusqu’au prochain lancer du groupe.',
  },
  'impact_poison': {
    AppLanguage.en: 'Next turn: −{n} HP · {turns} turns left.',
    AppLanguage.fr: 'Au prochain tour\u00a0: −{n} PV · encore {turns} tours.',
  },
  'impact_burn': {
    AppLanguage.en: 'Next turn: −{n} HP (fire) · {turns} turns left.',
    AppLanguage.fr:
        'Au prochain tour\u00a0: −{n} PV (feu) · encore {turns} tours.',
  },
  'impact_burn_sky': {
    AppLanguage.en:
        'Next turn: −{from} → −{n} HP ({why}) · {turns} turns left.',
    AppLanguage.fr:
        'Au prochain tour\u00a0: −{from} → −{n} PV ({why}) · encore {turns} tours.',
  },
  'impact_burn_storm': {
    AppLanguage.en: 'The storm puts out every Burn after one tick.',
    AppLanguage.fr: 'L’orage éteint toute Brûlure après un tour.',
  },
  'word_crit': {AppLanguage.en: 'Critical!', AppLanguage.fr: 'Critique\u00a0!'},
  'word_burn': {AppLanguage.en: 'Burning!', AppLanguage.fr: 'Brûlure\u00a0!'},
  // After "Stunned!" or "Frozen!", in the die's place: the hero does not play
  // this round (#1842).
  'fight_round_lost': {
    AppLanguage.en: 'You lose this round.',
    AppLanguage.fr: 'Vous perdez cette manche.',
  },
  // The same two words said of the party (Narrative: nouns in French, no
  // gender to guess; the foes keep word_stun and word_frozen).
  'word_stun_party': {
    AppLanguage.en: 'Stunned!',
    AppLanguage.fr: 'Étourdissement\u00a0!',
  },
  'word_frozen_party': {
    AppLanguage.en: 'Frozen!',
    AppLanguage.fr: 'Gel\u00a0!',
  },
  'word_stun': {AppLanguage.en: 'Stunned!', AppLanguage.fr: 'Étourdi\u00a0!'},
  // A stun or a freeze that falls off: the hero lost the round before (the
  // Tower's stun rule, #1842).
  'word_backfire': {
    AppLanguage.en: 'Backfire!',
    AppLanguage.fr: 'Contrecoup\u00a0!'
  },
  'word_shrugged': {
    AppLanguage.en: 'No effect!',
    AppLanguage.fr: 'Sans effet\u00a0!'
  },
  'word_dodge': {AppLanguage.en: 'Dodge!', AppLanguage.fr: 'Esquive\u00a0!'},
  'word_parry': {AppLanguage.en: 'Parry!', AppLanguage.fr: 'Parade\u00a0!'},
  'word_momentum': {AppLanguage.en: 'Momentum!', AppLanguage.fr: 'Élan\u00a0!'},
  'word_charged': {AppLanguage.en: 'Charged!', AppLanguage.fr: 'Chargé\u00a0!'},
  'word_doused': {AppLanguage.en: 'Doused!', AppLanguage.fr: 'Trempé\u00a0!'},
  'word_poison': {
    AppLanguage.en: 'Poisoned!',
    AppLanguage.fr: 'Empoisonné\u00a0!'
  },
  'word_frozen': {AppLanguage.en: 'Frozen!', AppLanguage.fr: 'Gelé\u00a0!'},
  'word_shatter': {AppLanguage.en: 'Shatter!', AppLanguage.fr: 'Brisé\u00a0!'},
  'word_shocked': {
    AppLanguage.en: 'Shocked!',
    AppLanguage.fr: 'Électrisé\u00a0!'
  },
  'word_chain': {AppLanguage.en: 'Chain!', AppLanguage.fr: 'Chaîne\u00a0!'},
  'word_putout': {AppLanguage.en: 'Put out!', AppLanguage.fr: 'Éteint\u00a0!'},
  'word_resists': {
    AppLanguage.en: 'Resists',
    AppLanguage.fr: 'Résiste',
  },
  'impact_chill': {
    AppLanguage.en:
        '{n}/{max} chill: its hits do −{cut}%; at {max} it freezes.',
    AppLanguage.fr:
        '{n}/{max} de froid\u00a0: ses coups font −{cut}\u00a0%\u00a0; à {max} il gèle.',
  },
  'impact_chill_fades': {
    AppLanguage.en:
        '{n}/{max} chill: one point fades before its next hit; at {max} it freezes.',
    AppLanguage.fr:
        '{n}/{max} de froid\u00a0: un point s’efface avant son prochain coup\u00a0; à {max} il gèle.',
  },
  'impact_shock': {
    AppLanguage.en:
        '{n}/{max} charge: at {max} it discharges and loses its next turn.',
    AppLanguage.fr:
        '{n}/{max} de charge\u00a0: à {max} elle se décharge et il perd son prochain tour.',
  },
  'impact_frozen': {
    AppLanguage.en: 'Loses its next turn · {turns} turn(s) left.',
    AppLanguage.fr: 'Perd son prochain tour · encore {turns} tour(s).',
  },
  'impact_stun': {
    AppLanguage.en: 'Skips its next turn · {turns} turn(s) left.',
    AppLanguage.fr: 'Passe son prochain tour · encore {turns} tour(s).',
  },
  'impact_weaken': {
    AppLanguage.en: 'Its hits do −{n}% damage · {turns} turns left.',
    AppLanguage.fr:
        'Ses coups font −{n}\u00a0% de dégâts · encore {turns} tours.',
  },
  'impact_weaken_dmg': {
    AppLanguage.en: 'Its hits do −{d} damage (−{n}%) · {turns} turns left.',
    AppLanguage.fr:
        'Ses coups font −{d} de dégâts (−{n}\u00a0%) · encore {turns} tours.',
  },
  'impact_block': {
    AppLanguage.en: 'Blocks {n} damage of the next blow.',
    AppLanguage.fr: 'Bloque {n} dégâts du prochain coup.',
  },
  'mark_legend_title': {
    AppLanguage.en: 'What the marks mean',
    AppLanguage.fr: 'Ce que signifient les marques',
  },
  'mark_aim_brackets': {
    AppLanguage.en:
        'Gold corners: the die you picked is aimed at this fighter. Tap the fighter to confirm.',
    AppLanguage.fr:
        'Coins dorés\u00a0: le dé choisi vise ce combattant. Touchez le combattant pour confirmer.',
  },
  'mark_top_row': {
    AppLanguage.en:
        'The squares above the foe: its doctrine, the ground, your Momentum and the round. Tap one to read it.',
    AppLanguage.fr:
        'Les carrés au-dessus de l’adversaire\u00a0: sa doctrine, le terrain, votre élan et la manche. Touchez-en un pour le lire.',
  },
  'mark_rank_star': {
    AppLanguage.en: 'A star marks an Elite, a crown marks a Boss.',
    AppLanguage.fr: 'Une étoile marque un Élite, une couronne marque un Boss.',
  },
  'mark_foe_die': {
    AppLanguage.en:
        'The violet tile: the foe\u2019s die this round, a “?” until you read it. Tap it for details.',
    AppLanguage.fr:
        'La tuile violette\u00a0: le dé de l’adversaire ce tour, un «\u00a0?\u00a0» tant que vous ne l’avez pas lu. Touchez-la pour le détail.',
  },
  'mark_damage_popup': {
    AppLanguage.en: 'A red number over a fighter: the damage it just took.',
    AppLanguage.fr:
        'Un nombre rouge au-dessus d’un combattant\u00a0: les dégâts qu’il vient de subir.',
  },
  'momentum_label': {AppLanguage.en: 'Momentum', AppLanguage.fr: 'Élan'},
  'momentum_tip': {
    AppLanguage.en:
        'Each blow you land builds momentum; a blow you take sets it back. When it is full, your next strike is a sure critical.',
    AppLanguage.fr:
        'Chaque coup que vous portez fait monter l’élan\u00a0; un coup reçu le fait retomber. Quand il est plein, votre prochain coup est un critique assuré.',
  },
  'incoming_tip': {
    AppLanguage.en:
        'The blows aimed at {name} this round would take off about {n}, after armour and block.',
    AppLanguage.fr:
        'Les coups visant {name} ce tour retireraient environ {n}, armure et blocage déduits.',
  },
  'momentum_ready_label': {
    AppLanguage.en: 'Momentum: next strike crits!',
    AppLanguage.fr: 'Élan\u00a0: le prochain coup est critique\u00a0!',
  },
  'momentum_ready_message': {
    AppLanguage.en: 'Momentum builds -- the next strike is a sure critical.',
    AppLanguage.fr:
        "L’élan monte\u00a0: le prochain coup sera critique à coup sûr.",
  },
  'retreat_confirm_title': {
    AppLanguage.en: 'Get away from this fight?',
    AppLanguage.fr: 'Fuir ce combat\u00a0?',
  },
  'retreat_confirm_body': {
    AppLanguage.en:
        'You drop {gold} gold{potion} getting clear and keep the wounds you have. Nothing is won. A detour is left behind; a fight in the story waits where it was.',
    AppLanguage.fr:
        'Vous laissez tomber {gold} or{potion} en vous dégageant et gardez vos blessures. Rien n’est gagné. Un détour est abandonné\u00a0; un combat de l’histoire vous attend là où il était.',
  },
  'read_scroll_prefix': {
    AppLanguage.en: 'You read the',
    AppLanguage.fr: 'Vous lisez\u00a0:',
  },
  'surge_pick_label': {
    AppLanguage.en: 'Crit goes to:',
    AppLanguage.fr: 'Le critique pour\u00a0:',
  },
  'momentum_surge_message': {
    AppLanguage.en: 'Momentum surges into the blow!',
    AppLanguage.fr: "L’élan se déchaîne dans le coup\u00a0!",
  },
  'charms_label': {AppLanguage.en: 'Charms', AppLanguage.fr: 'Charmes'},
  'charms_hint': {
    AppLanguage.en: 'Pick charms to burn for this fight only.',
    AppLanguage.fr:
        'Choisissez les charmes à consumer pour ce combat seulement.',
  },
  'charm_used_prefix': {
    AppLanguage.en: 'Charm burned:',
    AppLanguage.fr: 'Charme consumé\u00a0:',
  },
  'charm_fourth_roll_desc': {
    AppLanguage.en: 'One extra reroll every round this fight.',
    AppLanguage.fr: 'Une relance supplémentaire à chaque tour de ce combat.',
  },
  'charm_lucky_coin_desc': {
    AppLanguage.en: 'Your critical-hit chance rises by 15% this fight.',
    AppLanguage.fr:
        'Votre chance de coup critique augmente de 15\u00a0% ce combat.',
  },
  'charm_iron_skin_desc': {
    AppLanguage.en: '+1 armour this fight.',
    AppLanguage.fr: '+1 armure ce combat.',
  },
  'charm_warding_desc': {
    AppLanguage.en: 'The first hit you take this fight is negated.',
    AppLanguage.fr: 'Le premier coup que vous subissez ce combat est annulé.',
  },
  'warding_absorbs_message': {
    AppLanguage.en: 'The warding knot unravels and the blow never lands.',
    AppLanguage.fr: 'Le nœud de garde se défait et le coup ne porte jamais.',
  },
  'hunt_fight_note': {
    AppLanguage.en:
        'A hunt: the quarry is tougher than its kind and carries two traits, but its lair holds a Gold chest at least.',
    AppLanguage.fr:
        "Une traque\u00a0: la proie est plus coriace que ses semblables et porte deux traits, mais son repaire recèle au moins un coffre d’or.",
  },
  'hunter_fight_note': {
    AppLanguage.en:
        'A hunter sent for you. It yields more than its kind, and never less than a Silver chest.',
    AppLanguage.fr:
        "Un chasseur envoyé pour vous. Il rapporte plus que ses semblables, et jamais moins qu’un coffre d’argent.",
  },
  'aligned_gear_label': {
    AppLanguage.en: 'Aligned',
    AppLanguage.fr: 'Aligné',
  },
  'alignment_rejects_label': {
    AppLanguage.en: 'Rejects your alignment',
    AppLanguage.fr: 'Rejette votre alignement',
  },
  'launch_zone_id': {
    AppLanguage.en: 'Launch zone (expedition cleared before continuing)',
    AppLanguage.fr: 'Zone lancée (expédition à terminer avant de continuer)',
  },
  'hide_if_flags': {
    AppLanguage.en: 'Hide once any of these flags is held (comma-separated)',
    AppLanguage.fr:
        'Masquer dès que l’un de ces drapeaux est détenu (séparés par des virgules)',
  },
  'zone_tier_label': {AppLanguage.en: 'Tier', AppLanguage.fr: 'Palier'},
  'zone_main_label': {
    AppLanguage.en: 'Main zone',
    AppLanguage.fr: 'Zone principale'
  },
  'zone_boss_prefix': {AppLanguage.en: 'Boss', AppLanguage.fr: 'Boss'},
  'zone_level_chip': {AppLanguage.en: 'Lv', AppLanguage.fr: 'Niv'},
  'requires_zone_prefix': {
    AppLanguage.en: 'Requires',
    AppLanguage.fr: 'Nécessite'
  },
  'zone_boss_face_prefix': {
    AppLanguage.en: 'Face',
    AppLanguage.fr: 'Affronter'
  },
  'expedition_boss_label': {
    AppLanguage.en: 'Zone boss',
    AppLanguage.fr: 'Boss de zone'
  },
  'zone_boss_fight_note': {
    AppLanguage.en:
        "The zone's master guards its reward. Win, and the spoils chest is never below Gold.",
    AppLanguage.fr:
        "Le maître de la zone garde sa récompense. Gagnez, et le coffre de butin ne sera jamais en dessous de l’or.",
  },
  'zone_flag_cinder_row_cleared': {
    AppLanguage.en: 'Cinder Row, cleared',
    AppLanguage.fr: 'La Rue des Braises, nettoyée',
  },
  'zone_flag_scaffold_yards_cleared': {
    AppLanguage.en: 'The Scaffold Yards, cleared',
    AppLanguage.fr: 'Les Chantiers aux Échafaudages, nettoyés',
  },
  'zone_flag_ossuary_galleries_cleared': {
    AppLanguage.en: 'The Ossuary Galleries, cleared',
    AppLanguage.fr: 'Les Galeries de l’Ossuaire, nettoyées',
  },
  'zone_flag_drowned_stair_cleared': {
    AppLanguage.en: 'The Drowned Stair, cleared',
    AppLanguage.fr: 'L’Escalier Noyé, nettoyé',
  },
  'zone_flag_dead_heart_cleared': {
    AppLanguage.en: 'The road to the Dead Heart, open',
    AppLanguage.fr: 'La route du Cœur Mort, ouverte',
  },
  'zone_flag_shroud_vigil_cleared': {
    AppLanguage.en: 'The Shroud’s vigil, kept',
    AppLanguage.fr: 'La Veillée du Linceul, tenue',
  },
  'zone_flag_glass_strand_cleared': {
    AppLanguage.en: 'The Glass Strand, crossed',
    AppLanguage.fr: 'La Grève de Verre, traversée',
  },
  'zone_flag_exorcists_road_cleared': {
    AppLanguage.en: 'The Exorcists’ Road, walked to the top',
    AppLanguage.fr: 'La Route des Exorcistes, gravie jusqu’en haut',
  },
  'zone_flag_salt_road_cleared': {
    AppLanguage.en: 'The Salt Road, the Wreckers’ lantern put out',
    AppLanguage.fr: 'La Route du Sel, la lanterne des Naufrageurs éteinte',
  },
  'zone_flag_fever_bark_delivered': {
    AppLanguage.en: 'Fever-Bark for the Wall, the chest delivered',
    AppLanguage.fr: 'L’Écorce pour le Mur, le coffre livré',
  },
  'zone_flag_bell_road_cleared': {
    AppLanguage.en: 'The Bell Road, the bells brought home',
    AppLanguage.fr: 'La Route des Cloches, les cloches ramenées',
  },
  'zone_flag_ember_run_delivered': {
    AppLanguage.en: 'The Ember Run, the hearths of Rimewell lit again',
    AppLanguage.fr:
        'La Course des Braises, les foyers de Puits-de-Givre rallumés',
  },
  'zone_flag_lantern_train_cleared': {
    AppLanguage.en: 'The Lantern Train, the oil brought up the hill',
    AppLanguage.fr: 'Le Convoi des Lanternes, l’huile montée sur les hauteurs',
  },
  'zone_flag_changeling_fen_cleared': {
    AppLanguage.en: 'The Changeling Fen, its rider unhorsed',
    AppLanguage.fr: 'Le Marais des Changelins, son cavalier désarçonné',
  },
  'zone_flag_frost_quarry_cleared': {
    AppLanguage.en: 'The Frost Quarry, its tally-stone read',
    AppLanguage.fr: 'La Carrière de Givre, sa pierre de compte lue',
  },
  'zone_flag_white_fleet_grave_cleared': {
    AppLanguage.en: 'The White Fleet’s grave, silent',
    AppLanguage.fr: 'Le Tombeau de la Flotte Blanche, silencieux',
  },
  'zone_flag_void_sovereign_fallen': {
    AppLanguage.en: 'The Sovereign, fallen',
    AppLanguage.fr: 'Le Souverain, tombé',
  },
  'boat_title': {
    AppLanguage.en: 'The Rusty Eel',
    AppLanguage.fr: 'Le Rusty Eel'
  },
  'boat_locked_subtitle': {
    AppLanguage.en: 'Opens once the camp is set up in chapter 3',
    AppLanguage.fr: 'S’ouvre une fois le campement installé au chapitre 3',
  },
  'boat_at_port_prefix': {
    AppLanguage.en: 'Moored at',
    AppLanguage.fr: 'Amarré à'
  },
  'hull_label': {AppLanguage.en: 'Hull', AppLanguage.fr: 'Coque'},
  'bulwark_label': {AppLanguage.en: 'Bulwark', AppLanguage.fr: 'Pavois'},
  'repair_ship_button': {AppLanguage.en: 'Repair', AppLanguage.fr: 'Réparer'},
  'ship_sound_label': {
    AppLanguage.en: 'Hull sound',
    AppLanguage.fr: 'Coque saine'
  },
  'shipwright_section': {
    AppLanguage.en: 'Shipwright',
    AppLanguage.fr: 'Charpentier de marine'
  },
  'install_button': {AppLanguage.en: 'Install', AppLanguage.fr: 'Installer'},
  'installed_label': {AppLanguage.en: 'Installed', AppLanguage.fr: 'Installé'},
  'slot_full_label': {
    AppLanguage.en: 'No free slot',
    AppLanguage.fr: 'Aucun emplacement libre'
  },
  'slot_weapon_label': {AppLanguage.en: 'Weapons', AppLanguage.fr: 'Armes'},
  'slot_shield_label': {AppLanguage.en: 'Bulwark', AppLanguage.fr: 'Pavois'},
  'slot_utility_label': {AppLanguage.en: 'Rigging', AppLanguage.fr: 'Gréement'},
  'slot_sail_label': {
    AppLanguage.en: 'Painted sail',
    AppLanguage.fr: 'Voile peinte',
  },
  'yard_title': {
    AppLanguage.en: 'The shipwright\'s yard',
    AppLanguage.fr: 'Le chantier naval',
  },
  'yard_hint': {
    AppLanguage.en:
        'The Eel as she would look: try a part or a look on her before you pay for it.',
    AppLanguage.fr:
        'L’Eel telle qu’elle serait : essayez une pièce ou une parure sur elle avant de payer.',
  },
  'looks_section': {
    AppLanguage.en: 'Paint, cloth, carving and flag',
    AppLanguage.fr: 'Peinture, toile, sculpture et pavillon',
  },
  'look_category_hull': {AppLanguage.en: 'Hull', AppLanguage.fr: 'Coque'},
  'look_category_sail': {AppLanguage.en: 'Cloth', AppLanguage.fr: 'Toile'},
  'look_category_figurehead': {
    AppLanguage.en: 'Figurehead',
    AppLanguage.fr: 'Figure de proue',
  },
  'look_category_ensign': {AppLanguage.en: 'Flag', AppLanguage.fr: 'Pavillon'},
  'look_worn_label': {AppLanguage.en: 'Worn', AppLanguage.fr: 'Portée'},
  'look_wear_button': {AppLanguage.en: 'Wear', AppLanguage.fr: 'Porter'},
  'look_buy_button': {
    AppLanguage.en: 'Buy and wear',
    AppLanguage.fr: 'Acheter et porter',
  },
  'look_worn_notice': {AppLanguage.en: 'Fitted', AppLanguage.fr: 'Posée'},
  'look_trophy_locked': {
    AppLanguage.en: 'A beast\'s trophy',
    AppLanguage.fr: 'Trophée d’une bête',
  },
  'look_trophy_note': {
    AppLanguage.en: 'Won from {beast}, once it is slain.',
    AppLanguage.fr: 'Prise sur {beast}, une fois la bête terrassée.',
  },
  'look_locked_note': {
    AppLanguage.en: 'From chapter {n}',
    AppLanguage.fr: 'Dès le chapitre {n}',
  },
  'part_try_button': {
    AppLanguage.en: 'Try on the ship',
    AppLanguage.fr: 'Essayer'
  },
  'part_try_clear': {
    AppLanguage.en: 'Stop trying',
    AppLanguage.fr: 'Annuler l’essai'
  },
  'part_trying_label': {
    AppLanguage.en: 'Trying {part}: not yet fitted.',
    AppLanguage.fr: 'Essai de {part} : pas encore posée.',
  },
  'part_locked_note': {
    AppLanguage.en: 'The shipwright sells it from chapter {n}.',
    AppLanguage.fr: 'Le charpentier la vend dès le chapitre {n}.',
  },
  'part_version_label': {
    AppLanguage.en: 'Version {n}',
    AppLanguage.fr: 'Version {n}',
  },
  'hull_bonus_label': {
    AppLanguage.en: '+{n} hull',
    AppLanguage.fr: '+{n} de coque',
  },
  'rarity_common': {AppLanguage.en: 'Common', AppLanguage.fr: 'Courante'},
  'rarity_uncommon': {
    AppLanguage.en: 'Uncommon',
    AppLanguage.fr: 'Peu courante'
  },
  'rarity_rare': {AppLanguage.en: 'Rare', AppLanguage.fr: 'Rare'},
  'rarity_epic': {AppLanguage.en: 'Epic', AppLanguage.fr: 'Épique'},
  'rarity_legendary': {
    AppLanguage.en: 'Legendary',
    AppLanguage.fr: 'Légendaire'
  },
  'hull_section': {AppLanguage.en: 'Hull', AppLanguage.fr: 'Coque'},
  'hull_hint': {
    AppLanguage.en:
        'Rebuild the Eel on another hull: her name, looks and crew stay. A hull is built once; going back to one is free.',
    AppLanguage.fr:
        'Rebâtir l’Eel sur une autre coque : son nom, ses parures et son équipage restent. Une coque se bâtit une fois ; y revenir ne coûte rien.',
  },
  'hull_aboard_label': {AppLanguage.en: 'Aboard', AppLanguage.fr: 'En service'},
  'hull_owned_note': {
    AppLanguage.en: 'Built before: back on her for nothing.',
    AppLanguage.fr: 'Déjà bâtie : on y revient sans frais.',
  },
  'hull_build_button': {AppLanguage.en: 'Build', AppLanguage.fr: 'Bâtir'},
  'hull_switch_button': {
    AppLanguage.en: 'Back on this hull',
    AppLanguage.fr: 'Revenir à cette coque',
  },
  'hull_flying_label': {AppLanguage.en: 'Flies', AppLanguage.fr: 'Vole'},
  'hull_confirm_title': {
    AppLanguage.en: 'Rebuild the Eel as a {hull}?',
    AppLanguage.fr: 'Rebâtir l’Eel en {hull} ?',
  },
  'hull_confirm_body': {
    AppLanguage.en:
        'No slot for {parts} on the new hull: they wait in the Harbour\'s store.',
    AppLanguage.fr:
        'Pas de place pour {parts} sur la nouvelle coque : elles attendent au dépôt du port.',
  },
  'hull_confirm_all_fit': {
    AppLanguage.en: 'Every part aboard has a slot on the new hull.',
    AppLanguage.fr: 'Chaque pièce à bord a sa place sur la nouvelle coque.',
  },
  'hull_confirm_yes': {AppLanguage.en: 'Rebuild', AppLanguage.fr: 'Rebâtir'},
  'hull_rebuilt_notice': {
    AppLanguage.en: 'The Eel is rebuilt: {hull}',
    AppLanguage.fr: 'L’Eel est rebâtie : {hull}',
  },
  'hull_trying_label': {
    AppLanguage.en: 'Trying the {hull} hull: not yet built.',
    AppLanguage.fr: 'Essai de la coque {hull} : pas encore bâtie.',
  },
  'sail_repaint_note': {
    AppLanguage.en: 'Painting the sail replaces the sigil already on it.',
    AppLanguage.fr: 'Peindre la voile remplace le sigil qui s’y trouve déjà.',
  },
  'sail_medium_match_label': {
    AppLanguage.en:
        'Painted your people\'s way: the sigil holds twice as strong',
    AppLanguage.fr:
        'Peint à la manière de votre peuple\u00a0: le sigil tient deux fois plus fort',
  },
  'sail_power_flight': {
    AppLanguage.en: 'Flight: storms and raiders pass beneath the keel',
    AppLanguage.fr: 'Vol\u00a0: tempêtes et pillards passent sous la quille',
  },
  'sail_power_foresight': {
    AppLanguage.en:
        'Foresight: tomorrow\'s weather shown, and where the enemy\'s guns are aimed',
    AppLanguage.fr:
        'Prescience\u00a0: le temps de demain annoncé, et où pointent les canons ennemis',
  },
  'sail_power_hearth': {
    AppLanguage.en:
        'Hearth: every day at sea heals the crew and mends the hull',
    AppLanguage.fr:
        'Foyer\u00a0: chaque jour en mer soigne l’équipage et répare la coque',
  },
  'sail_power_windknot': {
    AppLanguage.en: 'Wind-knot: a shorter crossing, and richer wrecks',
    AppLanguage.fr:
        'Nœud de vent\u00a0: une traversée plus courte, et des épaves plus riches',
  },
  'sail_power_voidmark': {
    AppLanguage.en:
        'Void mark: a void volley in battle, and storms that do not bite',
    AppLanguage.fr:
        'Marque du Néant\u00a0: une bordée de Néant au combat, et des tempêtes qui ne mordent plus',
  },
  'ship_log_lift': {
    AppLanguage.en:
        'The painted sail lifts the Eel clear of the weather: {n} bad days pass beneath her keel.',
    AppLanguage.fr:
        'La voile peinte soulève l’Eel au-dessus du temps\u00a0: {n} mauvais jours passent sous sa quille.',
  },
  'ship_log_foresight_prefix': {
    AppLanguage.en: 'The Kraken\'s Eye sees ahead',
    AppLanguage.fr: 'L’Œil du Kraken voit devant',
  },
  'ship_log_hearth': {
    AppLanguage.en:
        'The hearth-mark warms the crew: +{n} health, and the hull knits.',
    AppLanguage.fr:
        'La marque du foyer réchauffe l’équipage\u00a0: +{n} de santé, et la coque se ressoude.',
  },
  'ship_log_windknot': {
    AppLanguage.en:
        'The wind-knot finds the faster passage: {n} fewer days at sea.',
    AppLanguage.fr:
        'Le nœud de vent trouve le passage le plus rapide\u00a0: {n} jours de mer en moins.',
  },
  'ship_log_void_calm': {
    AppLanguage.en: 'The void mark takes the storm\'s teeth.',
    AppLanguage.fr: 'La marque du Néant ôte ses dents à la tempête.',
  },
  'sea_event_raider': {
    AppLanguage.en: 'a raider',
    AppLanguage.fr: 'un pillard'
  },
  'sea_event_storm': {AppLanguage.en: 'a storm', AppLanguage.fr: 'une tempête'},
  'sea_event_derelict': {
    AppLanguage.en: 'a derelict',
    AppLanguage.fr: 'une épave'
  },
  'sea_event_calm': {
    AppLanguage.en: 'calm water',
    AppLanguage.fr: 'une mer calme'
  },
  'sea_event_sighting': {
    AppLanguage.en: 'a sighting',
    AppLanguage.fr: 'une apparition'
  },
  'ports_section': {AppLanguage.en: 'Chart', AppLanguage.fr: 'Carte marine'},
  'sail_button': {AppLanguage.en: 'Set sail', AppLanguage.fr: "Lever l’ancre"},
  'moored_here_label': {
    AppLanguage.en: 'Moored here',
    AppLanguage.fr: 'Amarré ici'
  },
  'days_at_sea_label': {
    AppLanguage.en: 'days at sea',
    AppLanguage.fr: 'jours en mer'
  },
  'voyage_title': {AppLanguage.en: 'Voyage', AppLanguage.fr: 'Traversée'},
  'voyage_day_label': {AppLanguage.en: 'Day', AppLanguage.fr: 'Jour'},
  'voyage_arrived_title': {
    AppLanguage.en: 'Landfall',
    AppLanguage.fr: 'Terre en vue'
  },
  'voyage_failed_title': {
    AppLanguage.en: 'Limping home',
    AppLanguage.fr: 'Retour en boitant'
  },
  'voyage_failed_message': {
    AppLanguage.en:
        'The Rusty Eel took on too much water. You put back to the port you left, hull barely holding.',
    AppLanguage.fr:
        "Le Rusty Eel a embarqué trop d’eau. Vous regagnez le port que vous aviez quitté, la coque tenant à peine.",
  },
  'go_ashore_button': {
    AppLanguage.en: 'Go ashore',
    AppLanguage.fr: 'Descendre à terre'
  },
  'ship_fight_title': {
    AppLanguage.en: 'Ship battle',
    AppLanguage.fr: 'Bataille navale'
  },
  'ship_log_sunk': {
    AppLanguage.en: 'The {ship} goes down',
    AppLanguage.fr: '{ship} sombre',
  },
  'ship_log_storm': {
    AppLanguage.en: 'The storm costs {n} hull',
    AppLanguage.fr: 'La tempête coûte {n} points de coque',
  },
  'ship_log_calm': {
    AppLanguage.en: 'Repairs restore {n} hull',
    AppLanguage.fr: 'Les réparations rendent {n} points de coque',
  },
  'ship_log_salvage': {
    AppLanguage.en: 'Salvaged {n} gold',
    AppLanguage.fr: '{n} pièces d’or récupérées',
  },
  'ship_fight_won_prefix': {
    AppLanguage.en: 'Prize taken',
    AppLanguage.fr: 'Prise capturée'
  },
  // --- The room-by-room ship battle (see ship_combat.dart) ---
  'ship_room_helm_title': {AppLanguage.en: 'Helm', AppLanguage.fr: 'Barre'},
  'ship_room_guns_title': {AppLanguage.en: 'Guns', AppLanguage.fr: 'Canons'},
  'ship_room_bulwark_title': {
    AppLanguage.en: 'Bulwark',
    AppLanguage.fr: 'Pavois'
  },
  'ship_room_hold_title': {AppLanguage.en: 'Hold', AppLanguage.fr: 'Cale'},
  'ship_room_helm': {AppLanguage.en: 'helm', AppLanguage.fr: 'la barre'},
  'ship_room_guns': {AppLanguage.en: 'guns', AppLanguage.fr: 'les canons'},
  'ship_room_bulwark': {AppLanguage.en: 'bulwark', AppLanguage.fr: 'le pavois'},
  'ship_room_hold': {AppLanguage.en: 'hold', AppLanguage.fr: 'la cale'},
  'ship_room_helm_hint': {
    AppLanguage.en: 'Evasion: 8% per pip. A helmsman adds their own.',
    AppLanguage.fr:
        'Esquive\u00a0: 8\u00a0% par cran. Un barreur ajoute la sienne.',
  },
  'ship_room_guns_hint': {
    AppLanguage.en:
        'Weapons charge here. Extra pips and a gunner speed the heaviest gun.',
    AppLanguage.fr:
        'Les armes se chargent ici. Les crans en plus et un canonnier hâtent la plus lourde.',
  },
  'ship_room_bulwark_hint': {
    AppLanguage.en:
        'One shield layer per pip, one back each round (two with a hand here). Each shot it stops cracks a pip and still shakes the hull; a shot at the bulwark itself, or a heavy one, strips more layers; a perfect aim finds the gap.',
    AppLanguage.fr:
        'Une couche de bouclier par cran, une qui revient chaque tour (deux avec une main ici). Chaque tir arrêté fêle un cran et ébranle tout de même la coque\u00a0; un tir sur le pavois lui-même, ou un tir lourd, arrache plus de couches\u00a0; une visée parfaite trouve la brèche.',
  },
  'ship_room_hold_hint': {
    AppLanguage.en:
        'A hand here patches the hull every turn, and meets boarders at the rail (they come in weakened).',
    AppLanguage.fr:
        'Une main ici colmate la coque à chaque tour, et reçoit les assaillants au bastingage (ils arrivent affaiblis).',
  },
  'ship_room_bulwark_open_hint': {
    AppLanguage.en: 'The bulwark is down: the rail is open to boarders.',
    AppLanguage.fr:
        'Le pavois est à terre\u00a0: le bastingage est ouvert aux assaillants.',
  },
  'ship_board_button': {
    AppLanguage.en: 'Board them',
    AppLanguage.fr: 'À l’abordage'
  },
  'ship_board_hint': {
    AppLanguage.en:
        'Side by side with their rail open: board and fight {crew} at the rail (their helm may slip the grapples; it ends the turn).',
    AppLanguage.fr:
        'Bord à bord, leur bastingage ouvert\u00a0: abordez et affrontez {crew} au bastingage (leur barre peut esquiver les grappins\u00a0; cela termine le tour).',
  },
  'ship_order_here': {
    AppLanguage.en: 'at the {room}',
    AppLanguage.fr: 'au poste\u00a0: {room}',
  },
  'ship_order_go': {
    AppLanguage.en: 'goes to the {room}',
    AppLanguage.fr: 'va au poste\u00a0: {room}',
  },
  'ship_order_anywhere': {
    AppLanguage.en: 'from anywhere',
    AppLanguage.fr: 'depuis n’importe où',
  },
  'ship_order_from_label': {
    AppLanguage.en: 'Given from:',
    AppLanguage.fr: 'Donné depuis\u00a0:',
  },
  'ship_order_now_label': {
    AppLanguage.en: 'now at:',
    AppLanguage.fr: 'actuellement\u00a0:',
  },
  'ship_order_once_label': {
    AppLanguage.en: 'Once a battle. Tap the die to give it.',
    AppLanguage.fr: 'Une fois par bataille. Touchez le dé pour le donner.',
  },
  'ship_order_spent': {
    AppLanguage.en: 'given',
    AppLanguage.fr: 'donné',
  },
  'ship_place_title': {
    AppLanguage.en: 'Stations!',
    AppLanguage.fr: 'À vos postes\u00a0!',
  },
  'ship_place_intro': {
    AppLanguage.en:
        'The {ship} comes on. Set each hand where they will fight: an order is given from its own rooms.',
    AppLanguage.fr:
        '{ship} approche. Placez chacun là où il se battra\u00a0: un ordre se donne depuis ses propres postes.',
  },
  'ship_place_hint': {
    AppLanguage.en:
        'Drag a hand onto a room, or tap them then the room. Gold: their order can be given from where they stand.',
    AppLanguage.fr:
        'Glissez un membre sur une salle, ou touchez-le puis la salle. En or\u00a0: son ordre peut être donné d’où il se tient.',
  },
  'ship_place_skills': {
    AppLanguage.en: 'By orders',
    AppLanguage.fr: 'Selon les ordres',
  },
  'ship_place_start': {
    AppLanguage.en: 'Battle!',
    AppLanguage.fr: 'Au combat\u00a0!',
  },
  'ship_auto_station_button': {
    AppLanguage.en: 'Auto-station',
    AppLanguage.fr: 'Postes auto'
  },
  'ship_log_boarding_start': {
    AppLanguage.en: 'You board the {ship}',
    AppLanguage.fr: 'Vous abordez {ship}',
  },
  'ship_log_boarding_won': {
    AppLanguage.en: 'The {ship} is yours: her crew is cut down at the rail',
    AppLanguage.fr:
        '{ship} est à vous\u00a0: son équipage est taillé en pièces au bastingage',
  },
  'ship_log_boarding_repelled': {
    AppLanguage.en: 'Thrown back to the Eel, -{n} hull; the {ship} fights on',
    AppLanguage.fr:
        'Repoussés vers l’Eel, -{n} de coque\u00a0; {ship} poursuit le combat',
  },
  'ship_log_boarding_abandoned': {
    AppLanguage.en:
        'The boarding party falls back to the Eel and cuts the grapples; the {ship} fights on',
    AppLanguage.fr:
        'L’équipe d’abordage regagne l’Eel et tranche les grappins\u00a0; {ship} poursuit le combat',
  },
  'ship_log_grapple_slipped': {
    AppLanguage.en: 'The {ship} slips the grapples; the turn is lost',
    AppLanguage.fr: '{ship} esquive les grappins\u00a0; le tour est perdu',
  },
  'ship_log_boarders': {
    AppLanguage.en:
        'Boarders from the {ship} come over the rail into the hold!',
    AppLanguage.fr:
        'Des assaillants de {ship} franchissent le bastingage jusqu’à la cale\u00a0!',
  },
  'ship_log_boarders_repelled': {
    AppLanguage.en: 'The boarders are thrown into the sea',
    AppLanguage.fr: 'Les assaillants sont jetés à la mer',
  },
  'ship_log_boarders_won': {
    AppLanguage.en:
        'The boarders wreck the hold before they are driven off, -{n} hull',
    AppLanguage.fr:
        'Les assaillants saccagent la cale avant d’être repoussés, -{n} de coque',
  },
  'ship_log_prize_part': {
    AppLanguage.en: 'Prize: {weapon} taken aboard',
    AppLanguage.fr: 'Prise\u00a0: {weapon} embarqué',
  },
  'ship_log_prize_gold': {
    AppLanguage.en: 'Prize: {n} gold from the hold',
    AppLanguage.fr: 'Prise\u00a0: {n} pièces d’or de la cale',
  },
  'ship_layers_label': {AppLanguage.en: 'Layers', AppLanguage.fr: 'Couches'},
  'charge_turns_label': {
    AppLanguage.en: 'charge',
    AppLanguage.fr: 'chargement'
  },
  'room_damage_label': {
    AppLanguage.en: 'room damage',
    AppLanguage.fr: 'dégâts de salle'
  },
  'pierces_shield_label': {
    AppLanguage.en: 'pierces the bulwark',
    AppLanguage.fr: 'perce le pavois'
  },
  'sets_fire_label': {AppLanguage.en: 'sets fire', AppLanguage.fr: 'incendie'},
  'ship_evasion_label': {AppLanguage.en: 'Evasion', AppLanguage.fr: 'Esquive'},
  'ship_weapons_label': {AppLanguage.en: 'Weapons', AppLanguage.fr: 'Armes'},
  'ship_crew_label': {AppLanguage.en: 'Crew', AppLanguage.fr: 'Équipage'},
  'ship_weapon_ready_label': {AppLanguage.en: 'ready', AppLanguage.fr: 'prête'},
  'ship_turn_seconds': {AppLanguage.en: '{n} s', AppLanguage.fr: '{n} s'},
  'ship_log_time_up': {
    AppLanguage.en: 'Time runs out: the turn ends.',
    AppLanguage.fr: 'Le temps est écoulé\u00a0: le tour se termine.',
  },
  'ship_log_time_up_held': {
    AppLanguage.en:
        'Time runs out: {ship} holds her fire; her guns keep their charge.',
    AppLanguage.fr:
        'Le temps est écoulé\u00a0: {ship} retient son tir\u00a0; ses armes gardent leur charge.',
  },
  'turn_seconds_bonus_label': {
    AppLanguage.en: '+{n} s per turn of a timed battle',
    AppLanguage.fr: '+{n} s par tour de bataille chronométrée',
  },
  'ship_turn_timer_setting_title': {
    AppLanguage.en: 'Timed ship battles',
    AppLanguage.fr: 'Batailles navales chronométrées',
  },
  'ship_turn_timer_setting_desc': {
    AppLanguage.en:
        'Each turn of a ship battle has a time limit (20 s, more with a Speaking Tube). When it runs out, the turn ends as it stands; a turn ended with half the time left is quick orders, +10% evasion.',
    AppLanguage.fr:
        'Chaque tour de bataille navale a une limite de temps (20 s, davantage avec un Porte-voix). Quand elle est écoulée, le tour se termine en l’état\u00a0; un tour terminé avec la moitié du temps restant donne des ordres rapides, +10\u00a0% d’esquive.',
  },
  'ship_end_turn_button': {
    AppLanguage.en: 'End turn',
    AppLanguage.fr: 'Fin du tour'
  },
  'ship_fire_hint_no_aim': {
    AppLanguage.en: 'Tap a ready weapon, then the room to hit.',
    AppLanguage.fr: 'Touchez une arme prête, puis la salle à frapper.',
  },
  'slow_frames_setting_title': {
    AppLanguage.en: 'Show slow frames',
    AppLanguage.fr: 'Afficher les images lentes',
  },
  'slow_frames_setting_desc': {
    AppLanguage.en:
        'A small counter while you play, to find what stutters. Off, nothing runs.',
    AppLanguage.fr:
        'Un petit compteur pendant le jeu, pour trouver ce qui saccade. Éteint, rien ne tourne.',
  },
  'slow_frames_copy': {
    AppLanguage.en: 'Copy report',
    AppLanguage.fr: 'Copier le rapport',
  },
  'slow_frames_reset': {
    AppLanguage.en: 'Reset',
    AppLanguage.fr: 'Remettre à zéro',
  },
  'slow_frames_copied': {
    AppLanguage.en: 'Report copied',
    AppLanguage.fr: 'Rapport copié',
  },
  'slow_frames_chip': {
    AppLanguage.en: 'slow {n} / {total} · worst {ms} ms',
    AppLanguage.fr: 'lentes {n} / {total} · pire {ms} ms',
  },
  'fight_speed_title': {
    AppLanguage.en: 'Fight speed',
    AppLanguage.fr: 'Vitesse des combats',
  },
  'fight_speed_desc': {
    AppLanguage.en:
        'How long the dice, the turns and the effects take. ×2 and ×4 throw the dice in half and a quarter of the time.',
    AppLanguage.fr:
        'Le temps que prennent les dés, les tours et les effets. ×2 et ×4 lancent les dés en deux fois et quatre fois moins de temps.',
  },
  'fight_speed_slow': {AppLanguage.en: 'Slow', AppLanguage.fr: 'Lent'},
  'fight_speed_normal': {AppLanguage.en: 'Normal', AppLanguage.fr: 'Normal'},
  'fight_speed_fast': {AppLanguage.en: 'Fast', AppLanguage.fr: 'Rapide'},
  'fight_speed_faster': {
    AppLanguage.en: '×2',
    AppLanguage.fr: '×2',
  },
  'fight_speed_fastest': {
    AppLanguage.en: '×4',
    AppLanguage.fr: '×4',
  },
  'aimed_shots_setting_title': {
    AppLanguage.en: 'Aimed shots in ship battles',
    AppLanguage.fr: 'Tirs visés en bataille navale',
  },
  'aimed_shots_setting_desc': {
    AppLanguage.en:
        'Hold an enemy room to aim: stop the marker in the middle for a critical. Slow gives the marker more time; off makes every shot a plain one.',
    AppLanguage.fr:
        'Maintenez une salle ennemie pour viser\u00a0: arrêtez le curseur au milieu pour un critique. Lent laisse plus de temps au curseur\u00a0; désactivé, chaque tir est un tir simple.',
  },
  'aimed_shots_normal': {AppLanguage.en: 'Normal', AppLanguage.fr: 'Normal'},
  'aimed_shots_slow': {AppLanguage.en: 'Slow', AppLanguage.fr: 'Lent'},
  'aimed_shots_off': {AppLanguage.en: 'Off', AppLanguage.fr: 'Désactivé'},
  'tower_motion_setting_title': {
    AppLanguage.en: 'Tower transitions',
    AppLanguage.fr: 'Transitions de la Tour',
  },
  'tower_motion_setting_desc': {
    AppLanguage.en:
        'Doors that open, packets that unfold, cards that fly to their tab. Short is a quick fade. Off keeps the plain cuts. The phone\'s Reduce Motion counts as Short.',
    AppLanguage.fr:
        'Portes qui s’ouvrent, paquets qui se déplient, cartes qui volent vers leur onglet. Court est un fondu rapide. Aucun garde les coupes nettes. «\u00a0Réduire les animations\u00a0» du téléphone compte comme Court.',
  },
  'tower_door_rest_fills': {
    AppLanguage.en: 'Health fills to {n} / {max}',
    AppLanguage.fr: 'La santé remonte à {n} / {max}',
  },
  'tower_bm_bag': {
    AppLanguage.en: 'Potions ×{t} · antidotes ×{a}',
    AppLanguage.fr: 'Potions ×{t} · antidotes ×{a}',
  },
  // A tap on the bag's potion box: where the next fight's potions come from.
  'tower_bm_potions': {
    AppLanguage.en: 'Flask {f}, refilled each fight · bag {p}/{cap}',
    AppLanguage.fr: 'Fiole {f}, remplie à chaque combat · sac {p}/{cap}',
  },
  'tower_inv_bag': {AppLanguage.en: 'Bag', AppLanguage.fr: 'Sac'},
  'tower_inv_bag_aside': {
    AppLanguage.en: 'Bag · set aside',
    AppLanguage.fr: 'Sac · mis de côté',
  },
  'tower_inv_hint': {
    AppLanguage.en: 'Double-tap your hero: I will show you what you carry.',
    AppLanguage.fr:
        'Touchez deux fois votre héros\u00a0: je vous montre ce que vous portez.',
  },
  // Fire B: the tabs behind the bag by the hero; Vica points at it.
  'tower_bag_hint': {
    AppLanguage.en: 'Double-tap your hero: I will show you what you carry.',
    AppLanguage.fr:
        'Touchez deux fois votre héros\u00a0: je vous montre ce que vous portez.',
  },
  // The hero's panel (2.10.555): what a screen reader says on the hero and
  // the portrait.
  'tower_hero_open': {
    AppLanguage.en: 'Your hero: stats, gear, dice and spells',
    AppLanguage.fr:
        'Votre héros\u00a0: caractéristiques, équipement, dés et sorts',
  },
  'tower_motion_full': {AppLanguage.en: 'Full', AppLanguage.fr: 'Complet'},
  'tower_motion_short': {AppLanguage.en: 'Short', AppLanguage.fr: 'Court'},
  'tower_motion_off': {AppLanguage.en: 'Off', AppLanguage.fr: 'Aucun'},
  'tip_got_it': {AppLanguage.en: 'Got it', AppLanguage.fr: 'Compris'},
  'tip_ship_range': {
    AppLanguage.en:
        'The ships start at medium range. Once a turn the helm can close in or pull away: far off, both ships are harder to hit; side by side, easier. Some weapons reach only so far.',
    AppLanguage.fr:
        'Les navires commencent à moyenne portée. Une fois par tour, la barre peut se rapprocher ou s’éloigner\u00a0: de loin, les deux navires sont plus durs à toucher\u00a0; bord à bord, plus faciles. Certaines armes ne portent pas partout.',
  },
  'tip_ship_habit': {
    AppLanguage.en: 'How {ship} fights:',
    AppLanguage.fr: 'Comment {ship} se bat\u00a0:',
  },
  'tip_ship_weather': {
    AppLanguage.en:
        'The weather turns every round, and the next round’s shows ahead. Wind throws the aim, rain puts fires out, fog hides where the enemy is aiming.',
    AppLanguage.fr:
        'Le temps change à chaque tour, et celui du tour suivant s’affiche d’avance. Le vent dévie les tirs, la pluie éteint les feux, le brouillard cache où l’ennemi vise.',
  },
  'tip_ship_aim': {
    AppLanguage.en:
        'Tap a room to fire, or hold it to take aim: stop the marker in the middle for a critical that cannot be slipped; at the edges the shot goes wide. Settings can slow the marker or turn aiming off.',
    AppLanguage.fr:
        'Touchez une salle pour tirer, ou maintenez-la pour viser\u00a0: arrêtez le curseur au milieu pour un critique impossible à esquiver\u00a0; aux bords, le tir part à côté. Les réglages peuvent ralentir le curseur ou désactiver la visée.',
  },
  'tip_ship_orders': {
    AppLanguage.en:
        'Each hand aboard can give one order a battle, from the right room: tap their die under the sea and they go there and give it; hold it to read it. Drag a hand onto a room to move them.',
    AppLanguage.fr:
        'Chaque membre de l’équipage peut donner un ordre par bataille, depuis le bon poste\u00a0: touchez son dé sous la mer, il s’y rend et le donne\u00a0; maintenez-le pour le lire. Glissez un membre sur une salle pour le déplacer.',
  },
  'tip_ship_fire': {
    AppLanguage.en:
        'Fire aboard: a burning room loses a pip and 3 hull every round. The hand at that station puts it out at the start of the turn.',
    AppLanguage.fr:
        'Le feu à bord\u00a0: une salle en flammes perd un cran et 3 points de coque à chaque tour. La personne à ce poste l’éteint au début du tour.',
  },
  'tip_ship_leak': {
    AppLanguage.en:
        'A leak: the sea is in the hold and costs hull every round until the hand in the hold bails it.',
    AppLanguage.fr:
        'Une voie d’eau\u00a0: la mer entre dans la cale et coûte de la coque à chaque tour, jusqu’à ce que la personne en cale l’écope.',
  },
  'tip_ship_boarding': {
    AppLanguage.en:
        'Their rail is open and the ships lie side by side: you can board them. The deck is fought on the dice; winning it wins the battle and their hold.',
    AppLanguage.fr:
        'Leur bastingage est ouvert et les navires sont bord à bord\u00a0: vous pouvez les aborder. Le pont se dispute aux dés\u00a0; le gagner vous donne la victoire et leur cale.',
  },
  'tip_ship_sea': {
    AppLanguage.en:
        'The sea has its own say: now and then a rogue wave, a sea creature or a drifting wreck changes the round.',
    AppLanguage.fr:
        'La mer a son mot à dire\u00a0: de temps en temps, une lame de fond, une créature marine ou une épave à la dérive change le tour.',
  },
  // One-time fight tips (fight_tips.dart): the first fight that shows a
  // goal, a doctrine or a situation explains it. A hold's tip takes its
  // turns, a subdue's its health line.
  'tip_fight_next': {AppLanguage.en: 'Next', AppLanguage.fr: 'Suivant'},
  'tip_fight_goal_hold': {
    AppLanguage.en:
        'Survive {n} of their turns and you win, even if they are still standing. They press harder, since they need not fall, but the pay is better.',
    AppLanguage.fr:
        'Survivez à {n} de leurs tours et vous gagnez, même s’ils sont encore debout. Ils frappent plus fort, puisqu’ils n’ont pas à tomber, mais la paie est meilleure.',
  },
  'tip_fight_goal_rout': {
    AppLanguage.en:
        'Their sturdiest fighter is the Captain. Bring the Captain down and the rest flee: you win, though those who ran leave only part of their spoils. The pay is a little better.',
    AppLanguage.fr:
        'Leur combattant le plus robuste est le Capitaine. Abattez le Capitaine et les autres s’enfuient\u00a0: vous gagnez, mais les fuyards ne laissent qu’une partie de leur butin. La paie est un peu meilleure.',
  },
  'tip_fight_goal_subdue': {
    AppLanguage.en:
        'Wear them down below {pct}% health and they yield and pay a ransom, more gold than their usual reward. A blow that kills outright leaves only the usual spoils.',
    AppLanguage.fr:
        'Usez-les jusque sous {pct} % de vie et ils se rendent et paient une rançon\u00a0: plus d’or que leur récompense habituelle. Un coup qui les tue net ne laisse que le butin habituel.',
  },
  'tip_fight_doctrine_dominion': {
    AppLanguage.en:
        'Every third round (the 3rd, the 6th…) the Writ silences your skill faces: count on plain Attack and Defend then. The Dominion’s soldiers are often Armoured and shrug off a little of each Attack hit; skills cut through.',
    AppLanguage.fr:
        'Tous les trois tours (le 3e, le 6e…), l’Édit fait taire vos faces de compétence\u00a0: comptez alors sur l’Attaque et la Défense simples. Les soldats du Domaine sont souvent Cuirassés et encaissent un peu de chaque coup d’Attaque\u00a0; les compétences passent.',
  },
  'tip_fight_doctrine_crows': {
    AppLanguage.en:
        'Each hit a Salt Crow lands lifts some of your gold, and the Crow keeps it on itself (its card shows how much). Defeat it to win the gold back; whatever a Crow still carries when the fight ends, or takes when it runs, is lost.',
    AppLanguage.fr:
        'Chaque coup que porte une Corneille de Sel vous prend un peu d’or, qu’elle garde sur elle (sa carte montre combien). Battez-la pour le récupérer\u00a0: ce qu’une Corneille porte encore à la fin du combat, ou emporte en fuyant, est perdu.',
  },
  'tip_fight_doctrine_penitents': {
    AppLanguage.en:
        'The Ashen Penitents are often Frenzied: once below half health they hit much harder. Finish a wounded one quickly.',
    AppLanguage.fr:
        'Les Pénitents de Cendre sont souvent Enragés\u00a0: sous la moitié de leur vie, ils frappent bien plus fort. Achevez vite un blessé.',
  },
  'tip_fight_doctrine_choir': {
    AppLanguage.en:
        'The Choir’s sentinels are often Armoured: they shrug off a little of each Attack hit, while skills cut straight through.',
    AppLanguage.fr:
        'Les sentinelles du Chœur sont souvent Cuirassées\u00a0: elles encaissent un peu de chaque coup d’Attaque, alors que les compétences passent.',
  },
  'tip_fight_doctrine_pit': {
    AppLanguage.en:
        'The Pit’s things are often Venomous: their attacks poison whoever they hit.',
    AppLanguage.fr:
        'Les créatures de la Fosse sont souvent Venimeuses\u00a0: leurs attaques empoisonnent leur cible.',
  },
  'tip_fight_doctrine_giants': {
    AppLanguage.en:
        'The giants of Highhearth are often Armoured: they shrug off a little of each Attack hit, while skills cut straight through.',
    AppLanguage.fr:
        'Les géants de Haut-Âtre sont souvent Cuirassés\u00a0: ils encaissent un peu de chaque coup d’Attaque, alors que les compétences passent.',
  },
  'tip_fight_doctrine_tidekin': {
    AppLanguage.en:
        'The Tide-Kin are often Skittish: badly hurt, they flee and you get only part of their spoils. Finish them before they slip away.',
    AppLanguage.fr:
        'Les Gens de la Marée sont souvent Craintifs\u00a0: gravement blessés, ils fuient et vous n’avez qu’une partie de leur butin. Achevez-les avant qu’ils filent.',
  },
  'tip_fight_situation_ambush': {
    AppLanguage.en:
        'They strike before your first roll, and in that opening round you cannot read what they plan. Winning an ambush improves the spoils chest.',
    AppLanguage.fr:
        'Ils frappent avant votre premier jet, et pendant ce premier tour vous ne pouvez pas lire leurs intentions. Gagner une embuscade améliore le coffre de butin.',
  },
  'tip_fight_situation_dark': {
    AppLanguage.en:
        'In the dark you read what each enemy plans one step less clearly than your Perception would allow. Winning in the dark improves the spoils chest.',
    AppLanguage.fr:
        'Dans le noir, vous lisez les intentions de chaque ennemi un cran moins bien que votre Perception ne le permettrait. Gagner dans le noir améliore le coffre de butin.',
  },
  'tip_fight_situation_cramped': {
    AppLanguage.en:
        'Only two enemies can reach you each round; the rest hold back until there is room. Winning in the press improves the spoils chest a little.',
    AppLanguage.fr:
        'Seuls deux ennemis peuvent vous atteindre chaque tour\u00a0; les autres attendent qu’une place se libère. Gagner dans la cohue améliore un peu le coffre de butin.',
  },
  'tip_fight_situation_high_ground': {
    AppLanguage.en:
        'You hold the high ground: every Defend face you roll blocks half again as much.',
    AppLanguage.fr:
        'Vous tenez la hauteur\u00a0: chaque face Défense que vous obtenez bloque moitié plus.',
  },
  'tip_fight_situation_shrine': {
    AppLanguage.en:
        'A shrine stands here: every Heal face and every potion restores half again as much.',
    AppLanguage.fr:
        'Un sanctuaire se dresse ici\u00a0: chaque face Soin et chaque potion soigne moitié plus.',
  },
  'ship_fire_hint': {
    AppLanguage.en:
        'Tap a ready weapon, then the room to hit; hold the room to take aim.',
    AppLanguage.fr:
        'Touchez une arme prête, puis la salle à frapper\u00a0; maintenez la salle pour viser.',
  },
  'ship_station_hint': {
    AppLanguage.en: 'Tap a crew member, then the room to send them to.',
    AppLanguage.fr: 'Touchez un membre d’équipage, puis la salle où l’envoyer.',
  },
  'ship_aim_prefix': {AppLanguage.en: 'Aiming at', AppLanguage.fr: 'Vise'},
  'ship_incoming_label': {
    AppLanguage.en: 'incoming',
    AppLanguage.fr: 'en approche'
  },
  'ship_log_shot_hits': {
    AppLanguage.en: '{weapon} hits the {ship}\'s {room} for {n}',
    AppLanguage.fr: '{weapon} touche {room} de {ship} pour {n}',
  },
  'ship_log_shot_absorbed': {
    AppLanguage.en: '{weapon} breaks on the {ship}\'s bulwark',
    AppLanguage.fr: '{weapon} se brise sur le pavois de {ship}',
  },
  'ship_log_shield_chip': {
    AppLanguage.en: 'The blow still shakes the hull: -{n}',
    AppLanguage.fr: 'Le choc ébranle tout de même la coque\u00a0: -{n}',
  },
  'ship_log_shield_stripped': {
    AppLanguage.en: '{n} shield layers torn away at once!',
    AppLanguage.fr: '{n} couches de bouclier arrachées d’un coup\u00a0!',
  },
  'ship_log_shield_gap': {
    AppLanguage.en: 'The shot finds the gap in the shield!',
    AppLanguage.fr: 'Le tir trouve la brèche dans le bouclier\u00a0!',
  },
  'ship_sums': {
    AppLanguage.en: '{n} shield layers: {m} shots to get through',
    AppLanguage.fr: '{n} couches de bouclier\u00a0: {m} tirs pour passer',
  },
  'ship_sums_one': {
    AppLanguage.en: '1 shield layer: {m} shots to get through',
    AppLanguage.fr: '1 couche de bouclier\u00a0: {m} tirs pour passer',
  },
  'ship_sums_pierce': {
    AppLanguage.en: '{n} shield layers: this shot pierces them',
    AppLanguage.fr: '{n} couches de bouclier\u00a0: ce tir les perce',
  },
  'ship_sums_bulwark': {
    AppLanguage.en: ' ({k} at the bulwark)',
    AppLanguage.fr: ' ({k} sur le pavois)',
  },
  'ship_sums_salvo': {
    AppLanguage.en: 'Salvo ready',
    AppLanguage.fr: 'Salve prête',
  },
  'ship_log_shot_dodged': {
    AppLanguage.en: 'The {ship} slips {weapon}',
    AppLanguage.fr: '{ship} esquive {weapon}',
  },
  'ship_log_room_down': {
    AppLanguage.en: 'The {ship}\'s {room} is knocked out',
    AppLanguage.fr: '{room} de {ship} est hors service',
  },
  'ship_log_fire_started': {
    AppLanguage.en: 'Fire in the {ship}\'s {room}!',
    AppLanguage.fr: 'Feu dans {room} de {ship}\u00a0!',
  },
  'ship_log_fire_burns': {
    AppLanguage.en: 'The fire spreads in the {ship}\'s {room}',
    AppLanguage.fr: 'Le feu gagne dans {room} de {ship}',
  },
  'ship_log_fire_out': {
    AppLanguage.en: '{crew} puts out the fire in the {room}',
    AppLanguage.fr: '{crew} éteint le feu dans {room}',
  },
  'ship_log_room_repaired': {
    AppLanguage.en: '{crew} repairs the {room}',
    AppLanguage.fr: '{crew} répare {room}',
  },
  'ship_log_hull_patched': {
    AppLanguage.en: '{crew} patches the hull, +{n}',
    AppLanguage.fr: '{crew} colmate la coque, +{n}',
  },
  'ship_log_dice_stun': {
    AppLanguage.en: "{crew}'s die stuns the {weapon}: a step of charge lost",
    AppLanguage.fr:
        'Le dé de {crew} étourdit {weapon}\u00a0: un cran de charge perdu',
  },
  'ship_log_dice_wound': {
    AppLanguage.en: "{crew}'s die winds the {weapon} a step",
    AppLanguage.fr: 'Le dé de {crew} remonte {weapon} d’un cran',
  },
  'ship_dice_blank': {
    AppLanguage.en: 'Its die has no face for this room: nothing this turn',
    AppLanguage.fr:
        'Son dé n’a aucune face pour cette salle\u00a0: rien ce tour',
  },
  'ship_dice_attack': {
    AppLanguage.en: 'Its die landed a strike: your shots +{n}% this turn',
    AppLanguage.fr: 'Son dé donne un coup\u00a0: vos tirs +{n}\u00a0% ce tour',
  },
  'ship_dice_poison': {
    AppLanguage.en: 'Its die landed a venom: your shots +{n}% this turn',
    AppLanguage.fr: 'Son dé donne un venin\u00a0: vos tirs +{n}\u00a0% ce tour',
  },
  'ship_dice_defend': {
    AppLanguage.en: 'Its die landed a guard: enemy shots -{n}% this turn',
    AppLanguage.fr:
        'Son dé donne une garde\u00a0: tirs ennemis -{n}\u00a0% ce tour',
  },
  'ship_dice_heal': {
    AppLanguage.en: 'Its die landed a mending: hull +{n} when the round ends',
    AppLanguage.fr: 'Son dé donne un soin\u00a0: coque +{n} en fin de tour',
  },
  'ship_dice_mana': {
    AppLanguage.en:
        'Its die landed a charge: a gun wound a step when the round ends',
    AppLanguage.fr:
        'Son dé donne une charge\u00a0: un canon remonté d’un cran en fin de tour',
  },
  'ship_dice_stun': {
    AppLanguage.en:
        "Its die landed a stun: the enemy's most charged gun loses a step",
    AppLanguage.fr:
        'Son dé donne un étourdissement\u00a0: le canon ennemi le plus chargé perd un cran',
  },
  'ship_dice_weaken': {
    AppLanguage.en: 'Its die landed a sap: enemy shots -{n}% this turn',
    AppLanguage.fr:
        'Son dé donne un affaiblissement\u00a0: tirs ennemis -{n}\u00a0% ce tour',
  },
  'ship_log_crew_hurt': {
    AppLanguage.en: '{crew} is hurt at the {room}, -{n}',
    AppLanguage.fr: '{crew} prend un coup à {room}, -{n}',
  },
  'ship_log_enemy_repairs': {
    AppLanguage.en: 'The {ship} repairs its {room}',
    AppLanguage.fr: '{ship} répare {room}',
  },
  'ship_log_leak_bailed': {
    AppLanguage.en: '{crew} bails out the hold',
    AppLanguage.fr: '{crew} écope la cale',
  },
  'ship_log_shot_wide': {
    AppLanguage.en: '{weapon} goes wide',
    AppLanguage.fr: '{weapon} part à côté',
  },
  'ship_log_critical': {
    AppLanguage.en: 'A clean hit!',
    AppLanguage.fr: 'Coup parfait\u00a0!',
  },
  'ship_log_focus': {
    AppLanguage.en: 'Focused fire: the {room} takes another pip',
    AppLanguage.fr: 'Tir concentré\u00a0: {room} perd un cran de plus',
  },
  'ship_log_grape': {
    AppLanguage.en: 'Grapeshot cuts down the {ship}\'s crew',
    AppLanguage.fr: 'La mitraille fauche l’équipage de {ship}',
  },
  'ship_log_close_in': {
    AppLanguage.en: 'The {ship} closes in: {range}',
    AppLanguage.fr: '{ship} se rapproche\u00a0: {range}',
  },
  'ship_log_pull_away': {
    AppLanguage.en: 'The {ship} pulls away: {range}',
    AppLanguage.fr: '{ship} s’éloigne\u00a0: {range}',
  },
  'ship_log_enemy_closes': {
    AppLanguage.en: 'The {ship} closes in: {range}',
    AppLanguage.fr: '{ship} se rapproche\u00a0: {range}',
  },
  'ship_log_enemy_pulls_away': {
    AppLanguage.en: 'The {ship} pulls away: {range}',
    AppLanguage.fr: '{ship} s’éloigne\u00a0: {range}',
  },
  'ship_log_quick_orders': {
    AppLanguage.en: 'Quick orders: the Eel is already turning, +{n}% evasion',
    AppLanguage.fr:
        'Ordres rapides\u00a0: l’Eel vire déjà, +{n}\u00a0% d’esquive',
  },
  'ship_log_escaped': {
    AppLanguage.en: 'The {ship} slips away over the horizon',
    AppLanguage.fr: '{ship} disparaît à l’horizon',
  },
  'ship_log_enemy_leak_plugged': {
    AppLanguage.en: 'The {ship} plugs a leak',
    AppLanguage.fr: '{ship} colmate une voie d’eau',
  },
  'ship_log_rammed': {
    AppLanguage.en: 'The {ship} rams you! -{n} hull, and the sea comes in',
    AppLanguage.fr:
        '{ship} vous éperonne\u00a0! -{n} de coque, et la mer entre',
  },
  'ship_log_warded': {
    AppLanguage.en: 'A ward of void turns {weapon} aside',
    AppLanguage.fr: 'Une garde du Néant détourne {weapon}',
  },
  'ship_log_wreck_hit': {
    AppLanguage.en: '{weapon} smashes into the drifting wreck',
    AppLanguage.fr: '{weapon} s’écrase sur l’épave à la dérive',
  },
  'ship_log_squall_quench': {
    AppLanguage.en: 'The squall puts out the {ship}\'s fires',
    AppLanguage.fr: 'Le grain éteint les feux de {ship}',
  },
  'ship_log_flooding': {
    AppLanguage.en: 'The {ship} takes on water, -{n} hull',
    AppLanguage.fr: '{ship} embarque de l’eau, -{n} de coque',
  },
  'ship_log_rigging_torn': {
    AppLanguage.en: 'Chain shot tears the {ship}\'s rigging',
    AppLanguage.fr: 'Les boulets ramés déchirent le gréement de {ship}',
  },
  'ship_log_leak': {
    AppLanguage.en: 'The {ship} is holed below the waterline!',
    AppLanguage.fr: 'Voie d’eau sous la ligne de flottaison de {ship}\u00a0!',
  },
  'ship_log_weather_calm': {
    AppLanguage.en: 'The wind drops: calm',
    AppLanguage.fr: 'Le vent tombe\u00a0: calme',
  },
  'ship_log_weather_tailwind': {
    AppLanguage.en: 'The wind swings behind the Eel',
    AppLanguage.fr: 'Le vent passe dans le dos de l’Eel',
  },
  'ship_log_weather_crosswind': {
    AppLanguage.en: 'A crosswind rises: shots drift',
    AppLanguage.fr: 'Un vent de travers se lève\u00a0: les tirs dévient',
  },
  'ship_log_weather_squall': {
    AppLanguage.en: 'A squall sweeps in: rain on every deck',
    AppLanguage.fr: 'Un grain arrive\u00a0: la pluie sur tous les ponts',
  },
  'ship_log_weather_fog': {
    AppLanguage.en: 'Fog rolls in',
    AppLanguage.fr: 'Le brouillard tombe',
  },
  'ship_event_rogue_wave': {
    AppLanguage.en:
        'A rogue wave breaks over both ships: a shield layer lost on each',
    AppLanguage.fr:
        'Une vague scélérate balaie les deux navires\u00a0: chacun perd une couche de bouclier',
  },
  'ship_event_sea_creature': {
    AppLanguage.en:
        'Something huge rises under the {ship}! -{n} hull, the hold stove in',
    AppLanguage.fr:
        'Une chose énorme surgit sous {ship}\u00a0! -{n} de coque, la cale enfoncée',
  },
  'ship_event_wreck': {
    AppLanguage.en:
        'A wreck drifts between the ships: the next shot at the Eel will hit it',
    AppLanguage.fr:
        'Une épave dérive entre les navires\u00a0: le prochain tir contre l’Eel la touchera',
  },
  'ship_log_got_away': {
    AppLanguage.en: 'The {ship} got away: no prize, but the Eel sails on',
    AppLanguage.fr:
        '{ship} a pris la fuite\u00a0: pas de prise, mais l’Eel poursuit sa route',
  },
  'ship_order_log_allHands': {
    AppLanguage.en: '{crew}: "All hands!" Every damaged room is mended a pip',
    AppLanguage.fr:
        '{crew}\u00a0: «\u00a0Tout le monde sur le pont\u00a0!\u00a0» Chaque salle endommagée regagne un cran',
  },
  'ship_order_log_brace': {
    AppLanguage.en: '{crew}: "Brace!" The Eel takes half the hull this round',
    AppLanguage.fr:
        '{crew}\u00a0: «\u00a0Tenez bon\u00a0!\u00a0» L’Eel ne perd que la moitié de la coque ce tour-ci',
  },
  'ship_order_log_grapple': {
    AppLanguage.en: '{crew}: "Grapple!" The ships are hauled side by side',
    AppLanguage.fr:
        '{crew}\u00a0: «\u00a0Grappins\u00a0!\u00a0» Les navires sont hâlés bord à bord',
  },
  'ship_order_log_bless': {
    AppLanguage.en:
        '{crew} blesses the deck: the fires die and the crew take heart',
    AppLanguage.fr:
        '{crew} bénit le pont\u00a0: les feux meurent et l’équipage reprend courage',
  },
  'ship_order_log_shoreUp': {
    AppLanguage.en: '{crew} shores up the bulwark: mended, and a layer raised',
    AppLanguage.fr:
        '{crew} étaye le pavois\u00a0: réparé, et une couche relevée',
  },
  'ship_order_log_markHelm': {
    AppLanguage.en: '{crew} marks their helmsman: they slip nothing this turn',
    AppLanguage.fr:
        '{crew} marque leur timonier\u00a0: il n’esquive rien ce tour-ci',
  },
  'ship_order_log_cutRigging': {
    AppLanguage.en:
        '{crew} cuts their rigging: every weapon loses a step of charge',
    AppLanguage.fr:
        '{crew} coupe leur gréement\u00a0: chaque arme perd un cran de charge',
  },
  'ship_order_log_eagleEye': {
    AppLanguage.en: '{crew} takes aim: the next shot will be a clean hit',
    AppLanguage.fr: '{crew} ajuste\u00a0: le prochain tir fera mouche',
  },
  'ship_order_log_voidWard': {
    AppLanguage.en: '{crew} raises a ward of void over the Eel',
    AppLanguage.fr: '{crew} dresse une garde du Néant sur l’Eel',
  },
  'ship_quick_orders_hint': {
    AppLanguage.en:
        'End the turn with half the clock left: +{n}% evasion against the volley that follows.',
    AppLanguage.fr:
        'Terminez le tour avec la moitié du temps restant\u00a0: +{n}\u00a0% d’esquive contre la bordée qui suit.',
  },
  'ship_aim_fire_button': {
    AppLanguage.en: 'Fire!',
    AppLanguage.fr: 'Feu\u00a0!',
  },
  'ship_weather_next_label': {
    AppLanguage.en: 'next:',
    AppLanguage.fr: 'ensuite\u00a0:',
  },
  'ship_weather_calm': {
    AppLanguage.en: 'Calm',
    AppLanguage.fr: 'Calme',
  },
  'ship_weather_tailwind': {
    AppLanguage.en: 'Tailwind',
    AppLanguage.fr: 'Vent arrière',
  },
  'ship_weather_crosswind': {
    AppLanguage.en: 'Crosswind',
    AppLanguage.fr: 'Vent de travers',
  },
  'ship_weather_squall': {
    AppLanguage.en: 'Squall',
    AppLanguage.fr: 'Grain',
  },
  'ship_weather_fog': {
    AppLanguage.en: 'Fog',
    AppLanguage.fr: 'Brouillard',
  },
  'ship_weather_calm_hint': {
    AppLanguage.en: 'Calm sea: nothing changes.',
    AppLanguage.fr: 'Mer calme\u00a0: rien ne change.',
  },
  'ship_weather_tailwind_hint': {
    AppLanguage.en:
        'Wind behind the Eel: +10% evasion for her, and her helm turns without a hand\'s work.',
    AppLanguage.fr:
        'Vent dans le dos de l’Eel\u00a0: +10\u00a0% d’esquive pour elle, et sa barre manœuvre sans y employer personne.',
  },
  'ship_weather_crosswind_hint': {
    AppLanguage.en:
        'Shots drift: +10% evasion for both ships (the Wind-Knot turns it into a tailwind for the Eel).',
    AppLanguage.fr:
        'Les tirs dévient\u00a0: +10\u00a0% d’esquive pour les deux navires (le Nœud de Vent en fait un vent arrière pour l’Eel).',
  },
  'ship_weather_squall_hint': {
    AppLanguage.en:
        'Rain on every deck: no fire starts, and every fire goes out at the end of the round.',
    AppLanguage.fr:
        'La pluie sur tous les ponts\u00a0: aucun feu ne prend, et tous s’éteignent en fin de tour.',
  },
  'ship_weather_fog_hint': {
    AppLanguage.en:
        'The enemy\'s aim cannot be read, and both ships gain +5% evasion.',
    AppLanguage.fr:
        'La visée ennemie ne se lit plus, et les deux navires gagnent +5\u00a0% d’esquive.',
  },
  'ship_wreck_hint': {
    AppLanguage.en:
        'A wreck drifts between the ships: the next enemy shot hits it.',
    AppLanguage.fr:
        'Une épave dérive entre les navires\u00a0: le prochain tir ennemi la touche.',
  },
  'ship_close_in_button': {
    AppLanguage.en: 'Close in',
    AppLanguage.fr: 'Approcher',
  },
  'ship_pull_away_button': {
    AppLanguage.en: 'Pull away',
    AppLanguage.fr: 'S’éloigner',
  },
  'ship_range_close': {
    AppLanguage.en: 'close range',
    AppLanguage.fr: 'bord à bord',
  },
  'ship_range_medium': {
    AppLanguage.en: 'medium range',
    AppLanguage.fr: 'moyenne portée',
  },
  'ship_range_long': {
    AppLanguage.en: 'long range',
    AppLanguage.fr: 'longue portée',
  },
  'ship_range_close_title': {
    AppLanguage.en: 'Close',
    AppLanguage.fr: 'Bord à bord',
  },
  'ship_range_medium_title': {
    AppLanguage.en: 'Medium range',
    AppLanguage.fr: 'Moyenne portée',
  },
  'ship_range_long_title': {
    AppLanguage.en: 'Long range',
    AppLanguage.fr: 'Longue portée',
  },
  'ship_range_close_hint': {
    AppLanguage.en:
        'Side by side: -10% evasion for both ships; boarding is possible; every weapon reaches.',
    AppLanguage.fr:
        'Bord à bord\u00a0: -10\u00a0% d’esquive pour les deux navires\u00a0; l’abordage est possible\u00a0; toutes les armes portent.',
  },
  'ship_range_medium_hint': {
    AppLanguage.en: 'Medium range: no change; fire pots cannot reach.',
    AppLanguage.fr:
        'Moyenne portée\u00a0: rien ne change\u00a0; les pots à feu ne portent pas.',
  },
  'ship_range_long_hint': {
    AppLanguage.en:
        'Far apart: +10% evasion for both ships; harpoons and fire pots cannot reach. A fleeing ship escapes from here.',
    AppLanguage.fr:
        'Loin l’un de l’autre\u00a0: +10\u00a0% d’esquive pour les deux navires\u00a0; harpons et pots à feu ne portent pas. Un navire en fuite s’échappe d’ici.',
  },
  'ship_habit_flee': {
    AppLanguage.en: 'Runs when hurt',
    AppLanguage.fr: 'Fuit une fois touché',
  },
  'ship_habit_marksman': {
    AppLanguage.en: 'Keeps its distance, shoots the crew',
    AppLanguage.fr: 'Garde ses distances, vise l’équipage',
  },
  'ship_habit_ram': {
    AppLanguage.en: 'Rams',
    AppLanguage.fr: 'Éperonne',
  },
  'ship_habit_boarder': {
    AppLanguage.en: 'Boards again and again',
    AppLanguage.fr: 'Aborde encore et encore',
  },
  'ship_habit_none': {
    AppLanguage.en: 'Fights',
    AppLanguage.fr: 'Combat',
  },
  'ship_habit_none_hint': {
    AppLanguage.en: 'An ordinary opponent.',
    AppLanguage.fr: 'Un adversaire ordinaire.',
  },
  'ship_habit_flee_hint': {
    AppLanguage.en:
        'Closes in to grapple while healthy; at 40% hull or less it runs for long range, and escapes if it starts its turn there. Close in, or break its helm.',
    AppLanguage.fr:
        'Se rapproche pour agripper tant qu’il est intact\u00a0; à 40\u00a0% de coque ou moins il file vers la longue portée, et s’échappe s’il y commence son tour. Rapprochez-vous, ou brisez sa barre.',
  },
  'ship_habit_marksman_hint': {
    AppLanguage.en:
        'Steers for long range and aims at the rooms your crew stand in; its hits hurt the crew half again as much.',
    AppLanguage.fr:
        'Cherche la longue portée et vise les salles où se tient votre équipage\u00a0; ses coups blessent moitié plus l’équipage.',
  },
  'ship_habit_ram_hint': {
    AppLanguage.en:
        'Steers alongside and, once a battle, rams: 12 hull through any shield, and a leak.',
    AppLanguage.fr:
        'Vient bord à bord et, une fois par bataille, éperonne\u00a0: 12 de coque à travers tout bouclier, et une voie d’eau.',
  },
  'ship_habit_boarder_hint': {
    AppLanguage.en:
        'Steers alongside and boards every third round spent side by side, shields or not (twice a battle at most).',
    AppLanguage.fr:
        'Vient bord à bord et aborde tous les trois tours passés bord à bord, boucliers ou non (deux fois par bataille au plus).',
  },
  'ship_focus_hint': {
    AppLanguage.en: 'Hit this turn: another hit here knocks off an extra pip.',
    AppLanguage.fr:
        'Touchée ce tour\u00a0: un nouveau coup ici arrache un cran de plus.',
  },
  'ship_out_of_range_label': {
    AppLanguage.en: 'out of reach',
    AppLanguage.fr: 'hors de portée',
  },
  'ship_slips_label': {
    AppLanguage.en: 'SLIPS {n}%',
    AppLanguage.fr: 'ESQUIVE {n}\u00a0%',
  },
  'ship_evasion_hint': {
    AppLanguage.en:
        'The chance this ship slips a shot: its helm, its helmsman, the range and the weather. None at all with its helm knocked out.',
    AppLanguage.fr:
        'La chance que ce navire esquive un tir\u00a0: sa barre, son timonier, la portée et le temps. Aucune si sa barre est hors d’usage.',
  },
  'ship_crew_button': {
    AppLanguage.en: 'Crew',
    AppLanguage.fr: 'Équipage',
  },
  'ship_crew_title': {
    AppLanguage.en: 'Crew & orders',
    AppLanguage.fr: 'Équipage et ordres',
  },
  'ship_log_title': {
    AppLanguage.en: 'Battle log',
    AppLanguage.fr: 'Journal de bataille',
  },
  'ship_room_out_label': {
    AppLanguage.en: 'OUT',
    AppLanguage.fr: 'HS',
  },
  'ship_slipped_label': {
    AppLanguage.en: 'Slipped',
    AppLanguage.fr: 'Esquivé',
  },
  'ship_blocked_label': {
    AppLanguage.en: 'Blocked',
    AppLanguage.fr: 'Paré',
  },
  'ship_enemy_turn_label': {
    AppLanguage.en: '{ship} fires',
    AppLanguage.fr: '{ship} fait feu',
  },
  'ship_weapon_armed_label': {
    AppLanguage.en: 'armed',
    AppLanguage.fr: 'armée',
  },
  'ship_ammo_round_hint': {
    AppLanguage.en: 'Round shot: the weapon as it is.',
    AppLanguage.fr: 'Boulet\u00a0: l’arme telle quelle.',
  },
  'ship_ammo_chain_hint': {
    AppLanguage.en:
        'Chain shot: half the hull, but it tears a pip off their helm wherever it lands.',
    AppLanguage.fr:
        'Boulet ramé\u00a0: moitié moins de coque, mais il arrache un cran à leur barre où qu’il touche.',
  },
  'ship_ammo_grape_hint': {
    AppLanguage.en:
        'Grapeshot: half the hull, but their crew repairs one less for two rounds.',
    AppLanguage.fr:
        'Mitraille\u00a0: moitié moins de coque, mais leur équipage répare une fois de moins pendant deux tours.',
  },
  'ship_ammo_heated_hint': {
    AppLanguage.en:
        'Heated shot: three quarters of the hull, and the room it lands in burns.',
    AppLanguage.fr:
        'Boulet rouge\u00a0: trois quarts de la coque, et la salle touchée prend feu.',
  },
  'ship_orders_label': {
    AppLanguage.en: 'Orders:',
    AppLanguage.fr: 'Ordres\u00a0:',
  },
  'ship_order_allHands': {
    AppLanguage.en: 'All hands!',
    AppLanguage.fr: 'Tous sur le pont\u00a0!',
  },
  'ship_order_brace': {
    AppLanguage.en: 'Brace!',
    AppLanguage.fr: 'Tenez bon\u00a0!',
  },
  'ship_order_grapple': {
    AppLanguage.en: 'Grapple!',
    AppLanguage.fr: 'Grappins\u00a0!',
  },
  'ship_order_bless': {
    AppLanguage.en: 'Bless the deck',
    AppLanguage.fr: 'Bénir le pont',
  },
  'ship_order_shoreUp': {
    AppLanguage.en: 'Shore up',
    AppLanguage.fr: 'Étayer',
  },
  'ship_order_markHelm': {
    AppLanguage.en: 'Mark their helmsman',
    AppLanguage.fr: 'Marquer le timonier',
  },
  'ship_order_cutRigging': {
    AppLanguage.en: 'Cut their rigging',
    AppLanguage.fr: 'Couper le gréement',
  },
  'ship_order_eagleEye': {
    AppLanguage.en: 'Eagle eye',
    AppLanguage.fr: 'Œil d’aigle',
  },
  'ship_order_voidWard': {
    AppLanguage.en: 'Void ward',
    AppLanguage.fr: 'Garde du Néant',
  },
  'ship_order_allHands_hint': {
    AppLanguage.en:
        'Once a battle: every damaged room on the Eel is mended a pip.',
    AppLanguage.fr:
        'Une fois par bataille\u00a0: chaque salle endommagée de l’Eel regagne un cran.',
  },
  'ship_order_brace_hint': {
    AppLanguage.en: 'Once a battle: the Eel takes half the hull this round.',
    AppLanguage.fr:
        'Une fois par bataille\u00a0: l’Eel ne perd que la moitié de la coque ce tour-ci.',
  },
  'ship_order_grapple_hint': {
    AppLanguage.en:
        'Once a battle: the ships are hauled side by side and the grapples hold; board this turn, shields or not.',
    AppLanguage.fr:
        'Une fois par bataille\u00a0: les navires sont hâlés bord à bord et les grappins tiennent\u00a0; abordez ce tour-ci, boucliers ou non.',
  },
  'ship_order_bless_hint': {
    AppLanguage.en:
        'Once a battle: every fire aboard goes out and the crew heal 10.',
    AppLanguage.fr:
        'Une fois par bataille\u00a0: tous les feux à bord s’éteignent et l’équipage récupère 10 points de vie.',
  },
  'ship_order_shoreUp_hint': {
    AppLanguage.en:
        'Once a battle: the bulwark is mended and a shield layer raised.',
    AppLanguage.fr:
        'Une fois par bataille\u00a0: le pavois est réparé et une couche de bouclier relevée.',
  },
  'ship_order_markHelm_hint': {
    AppLanguage.en: 'Once a battle: the enemy slips nothing this turn.',
    AppLanguage.fr:
        'Une fois par bataille\u00a0: l’ennemi n’esquive rien ce tour-ci.',
  },
  'ship_order_cutRigging_hint': {
    AppLanguage.en: 'Once a battle: every enemy weapon loses a step of charge.',
    AppLanguage.fr:
        'Une fois par bataille\u00a0: chaque arme ennemie perd un cran de charge.',
  },
  'ship_order_eagleEye_hint': {
    AppLanguage.en:
        'Once a battle: the next shot this turn cannot be slipped, does half again the hull and an extra pip.',
    AppLanguage.fr:
        'Une fois par bataille\u00a0: le prochain tir de ce tour ne peut être esquivé, inflige moitié plus de coque et un cran de plus.',
  },
  'ship_order_voidWard_hint': {
    AppLanguage.en:
        'Once a battle: the first enemy shot this round is turned aside.',
    AppLanguage.fr:
        'Une fois par bataille\u00a0: le premier tir ennemi de ce tour est détourné.',
  },
  'weapon_reach_label': {
    AppLanguage.en: 'reach:',
    AppLanguage.fr: 'portée\u00a0:',
  },
  'ship_log_enemy_fire_out': {
    AppLanguage.en: 'The {ship} fights the fire in its {room}',
    AppLanguage.fr: '{ship} combat le feu dans {room}',
  },
  'port_shops_section': {
    AppLanguage.en: 'Harbour trade',
    AppLanguage.fr: 'Commerce du port'
  },
  'home_port_label': {
    AppLanguage.en: 'Home port',
    AppLanguage.fr: "Port d’attache"
  },
  'back_to_port_button': {
    AppLanguage.en: 'Back to port',
    AppLanguage.fr: 'Retour au port'
  },
  'export_as_csv_option': {
    AppLanguage.en: 'Export as CSV (.csv)',
    AppLanguage.fr: 'Exporter en CSV (.csv)',
  },
  // --- Boss phases ---
  'phase_chip_prefix': {AppLanguage.en: 'Phase', AppLanguage.fr: 'Phase'},
  'phases_label': {AppLanguage.en: 'Phases', AppLanguage.fr: 'Phases'},
  'phases_hint': {
    AppLanguage.en: 'this one changes as it weakens',
    AppLanguage.fr: "celui-ci change à mesure qu’il faiblit",
  },
  'phase_heals_prefix': {
    AppLanguage.en: 'recovers',
    AppLanguage.fr: 'récupère'
  },
  'phase_cleansed_label': {
    AppLanguage.en: 'shrugs off every affliction',
    AppLanguage.fr: 'se débarrasse de toutes ses afflictions',
  },
  'phase_enraged_label': {
    AppLanguage.en: 'hits harder from now on',
    AppLanguage.fr: 'frappe plus fort désormais',
  },
  // --- Gear effects: sets and uniques ---
  'set_label': {AppLanguage.en: 'Set', AppLanguage.fr: 'Panoplie'},
  'set_pieces_label': {AppLanguage.en: 'pieces', AppLanguage.fr: 'pièces'},
  'unique_label': {AppLanguage.en: 'Unique', AppLanguage.fr: 'Unique'},
  'unique_lifesteal_desc': {
    AppLanguage.en: 'heals {v}% of the damage it deals',
    AppLanguage.fr: "soigne {v}\u00a0% des dégâts infligés",
  },
  'unique_thorns_desc': {
    AppLanguage.en: 'whatever hits you takes {v} damage back',
    AppLanguage.fr: 'ce qui vous frappe encaisse {v} dégâts en retour',
  },
  'unique_thorns_percent_desc': {
    AppLanguage.en: 'whatever hits you takes {v}% of the blow back',
    AppLanguage.fr: 'ce qui vous frappe encaisse {v}\u00a0% du coup en retour',
  },
  'unique_second_wind_desc': {
    AppLanguage.en: 'once per fight, a lethal blow leaves you at 1 HP',
    AppLanguage.fr: 'une fois par combat, un coup mortel vous laisse à 1 PV',
  },
  'unique_mana_on_hit_desc': {
    AppLanguage.en: '+{v} mana on every damaging hit',
    AppLanguage.fr: '+{v} mana à chaque coup qui blesse',
  },
  'unique_mana_on_hit_desc_mage': {
    AppLanguage.en: '+{v} ink on every damaging hit',
    AppLanguage.fr: '+{v} d’encre à chaque coup qui blesse',
  },
  'unique_crit_desc': {
    AppLanguage.en: '+{v}% critical chance',
    AppLanguage.fr: '+{v}\u00a0% de chance de critique',
  },
  'unique_dodge_desc': {
    AppLanguage.en: '+{v}% dodge',
    AppLanguage.fr: "+{v}\u00a0% d’esquive",
  },
  'lifesteal_suffix': {
    AppLanguage.en: 'drinks back',
    AppLanguage.fr: 'récupère par le sang'
  },
  'thorns_suffix': {
    AppLanguage.en: 'is cut by the thorns for',
    AppLanguage.fr: 'est entaillé par les épines\u00a0:',
  },
  'second_wind_message': {
    AppLanguage.en: 'refuses to fall — the Phoenix Sigil burns out!',
    AppLanguage.fr: "refuse de tomber — le Sceau du Phénix se consume\u00a0!",
  },
  // --- Companion targeting ---
  'companion_auto_target_setting_title': {
    AppLanguage.en: 'Companions pick their own targets',
    AppLanguage.fr: 'Les compagnons choisissent leurs cibles',
  },
  'companion_auto_target_setting_desc': {
    AppLanguage.en:
        'In a pack fight, companions focus fire on your target (or the weakest enemy). Turn off to aim every party member by hand.',
    AppLanguage.fr:
        'Dans un combat de groupe, les compagnons concentrent leurs coups sur votre cible (ou le plus faible ennemi). Désactivez pour viser chaque membre à la main.',
  },
  // --- New Game+ ---
  'new_game_plus_label': {
    AppLanguage.en: 'New Game+',
    AppLanguage.fr: 'Nouvelle partie+'
  },
  'new_game_plus_button': {
    AppLanguage.en: 'New Game+',
    AppLanguage.fr: 'Nouvelle partie+'
  },
  'new_game_plus_cycle_label': {
    AppLanguage.en: 'Cycle',
    AppLanguage.fr: 'Cycle'
  },
  'new_game_plus_hint': {
    AppLanguage.en:
        'Go round again with your dice, your spells and a quarter of your gold. Everything else starts over, and every enemy is tougher.',
    AppLanguage.fr:
        "Repartez avec vos dés, vos sorts et un quart de votre or. Tout le reste recommence, et chaque ennemi est plus coriace.",
  },
  'new_game_plus_hint_mage': {
    AppLanguage.en:
        'Go round again with your dice, your spells and a quarter of your gold. Everything else starts over, and every enemy is tougher.',
    AppLanguage.fr:
        'Repartez avec vos dés, vos sorts et un quart de votre or. Tout le reste recommence, et chaque ennemi est plus coriace.',
  },
  'new_game_plus_desc': {
    AppLanguage.en:
        'The next cycle starts the story from the top with a new character who inherits every die you own, every spell you know and a quarter of your gold. Level, gear, companions, camp and quests start over.',
    AppLanguage.fr:
        "Le cycle suivant reprend l’histoire depuis le début avec un nouveau personnage qui hérite de tous vos dés, de tous vos sorts et d’un quart de votre or. Niveau, équipement, compagnons, camp et quêtes recommencent.",
  },
  'new_game_plus_desc_mage': {
    AppLanguage.en:
        'The next cycle starts the story from the top with a new character who inherits every die you own, every spell you know and a quarter of your gold. Level, gear, companions, camp and quests start over.',
    AppLanguage.fr:
        'Le cycle suivant reprend l’histoire depuis le début avec un nouveau personnage qui hérite de tous vos dés, de tous vos sorts et d’un quart de votre or. Niveau, équipement, compagnons, camp et quêtes recommencent.',
  },
  'new_game_plus_enemies_prefix': {
    AppLanguage.en: 'Enemies',
    AppLanguage.fr: 'Ennemis'
  },
  'new_game_plus_enemies_suffix': {
    AppLanguage.en: 'health and damage',
    AppLanguage.fr: 'de santé et de dégâts',
  },
  'new_game_plus_confirm': {
    AppLanguage.en: 'Begin the next cycle',
    AppLanguage.fr: 'Commencer le cycle suivant',
  },
  'new_game_plus_started_message': {
    AppLanguage.en:
        'The road begins again. Your legacy waits at character creation.',
    AppLanguage.fr:
        'La route recommence. Votre héritage vous attend à la création du personnage.',
  },
  'new_game_plus_card_desc': {
    AppLanguage.en:
        'Your dice, spells and a share of your gold came through from the last cycle.',
    AppLanguage.fr:
        "Vos dés, vos sorts et une part de votre or viennent du cycle précédent.",
  },
  'new_game_plus_card_desc_mage': {
    AppLanguage.en:
        'Your dice, spells and a share of your gold came through from the last cycle.',
    AppLanguage.fr:
        'Vos dés, vos sorts et une part de votre or viennent du cycle précédent.',
  },
  // --- Endings ---
  'epilogue_heading': {AppLanguage.en: 'Epilogue', AppLanguage.fr: 'Épilogue'},
  // The epilogue map: who holds each town at the ending.
  'epilogue_map_button': {
    AppLanguage.en: 'The realm, at the end',
    AppLanguage.fr: 'Le royaume, à la fin',
  },
  'epilogue_map_subtitle': {
    AppLanguage.en: 'Who holds what, and how.',
    AppLanguage.fr: 'Qui tient quoi, et comment.',
  },
  'epilogue_map_big_towns': {
    AppLanguage.en: 'The big towns',
    AppLanguage.fr: 'Les grandes villes',
  },
  'epilogue_map_semantics': {
    AppLanguage.en: 'The world chart, each town in the colour of its holder',
    AppLanguage.fr:
        'La carte du monde, chaque ville aux couleurs de son maître',
  },
  'epilogue_map_none': {
    AppLanguage.en: 'No clan holds it.',
    AppLanguage.fr: 'Aucun clan ne la tient.',
  },
  'epilogue_how_seat': {
    AppLanguage.en: 'held since the start',
    AppLanguage.fr: 'tenue depuis le début',
  },
  'epilogue_how_war': {
    AppLanguage.en: 'taken by force',
    AppLanguage.fr: 'prise par la force',
  },
  'epilogue_how_influence': {
    AppLanguage.en: 'won by influence',
    AppLanguage.fr: 'gagnée par l’influence',
  },
  'epilogue_districts_differ_one': {
    AppLanguage.en: '1 district differs',
    AppLanguage.fr: '1 quartier diffère',
  },
  'epilogue_districts_differ_n': {
    AppLanguage.en: '{n} districts differ',
    AppLanguage.fr: '{n} quartiers diffèrent',
  },
  'epilogue_districts_title': {
    AppLanguage.en: 'Districts of {town}',
    AppLanguage.fr: 'Quartiers de {town}',
  },
  'epilogue_districts_with_town': {
    AppLanguage.en: 'Like the town',
    AppLanguage.fr: 'Comme la ville',
  },
  'epilogue_map_legend': {
    AppLanguage.en:
        'A town wears its holder’s colour. A road in a clan’s colour joins two towns of that clan; a grey dashed road joins towns of different holders. The numbers are the big towns.',
    AppLanguage.fr:
        'Une ville porte la couleur de son maître. Une route de la couleur d’un clan relie deux villes de ce clan\u00a0; une route grise en pointillés relie des villes de maîtres différents. Les numéros sont les grandes villes.',
  },
  'aftermath_heading': {
    AppLanguage.en: 'After the fight',
    AppLanguage.fr: 'Après le combat',
  },
  'expedition_midpoint_label': {
    AppLanguage.en: 'Halfway',
    AppLanguage.fr: 'À mi-chemin',
  },
  'expedition_press_on': {
    AppLanguage.en: 'Press on',
    AppLanguage.fr: 'Continuer',
  },
  'fate_title': {
    AppLanguage.en: 'The fate die',
    AppLanguage.fr: 'Le dé du destin',
  },
  'fate_intro': {
    AppLanguage.en:
        'The fire burns low. Before sleep, someone rolls the camp\'s old die, the one that decides the night.',
    AppLanguage.fr:
        'Le feu baisse. Avant de dormir, quelqu’un lance le vieux dé du camp, celui qui décide de la nuit.',
  },
  'fate_roll_button': {
    AppLanguage.en: 'Roll',
    AppLanguage.fr: 'Lancer',
  },
  'fate_close_button': {
    AppLanguage.en: 'Sleep',
    AppLanguage.fr: 'Dormir',
  },
  'fate_hint': {
    AppLanguage.en:
        'Every rest at the camp rolls it. A face that cannot happen tonight shows a quiet night.',
    AppLanguage.fr:
        'Chaque repos au camp le lance. Une face qui ne peut pas arriver cette nuit montre une nuit calme.',
  },
  'fate_face_windfall': {
    AppLanguage.en: 'Windfall',
    AppLanguage.fr: 'Aubaine',
  },
  'fate_face_visitor': {
    AppLanguage.en: 'Visitor',
    AppLanguage.fr: 'Visite',
  },
  'fate_face_rumor': {
    AppLanguage.en: 'Rumour',
    AppLanguage.fr: 'Rumeur',
  },
  'fate_face_quarrel': {
    AppLanguage.en: 'Quarrel',
    AppLanguage.fr: 'Querelle',
  },
  'fate_face_theft': {
    AppLanguage.en: 'Theft',
    AppLanguage.fr: 'Vol',
  },
  'fate_face_quiet': {
    AppLanguage.en: 'Quiet night',
    AppLanguage.fr: 'Nuit calme',
  },
  'fate_windfall_gold': {
    AppLanguage.en:
        'Someone gathering firewood finds a purse half buried in the sand, and no one to claim it.',
    AppLanguage.fr:
        'En ramassant du bois, quelqu’un trouve une bourse à moitié enfouie dans le sable, et personne pour la réclamer.',
  },
  'fate_windfall_rations': {
    AppLanguage.en:
        'A crate washes up on the shore with its seal still good: salt fish and hard bread.',
    AppLanguage.fr:
        'Une caisse s’échoue sur la rive, le sceau intact\u00a0: du poisson salé et du pain dur.',
  },
  'fate_visitor_pilgrims': {
    AppLanguage.en:
        'Three pilgrims come out of the dark, thin as their staffs. They ask for nothing, which is worse.',
    AppLanguage.fr:
        'Trois pèlerins sortent de l’obscurité, maigres comme leurs bâtons. Ils ne demandent rien, et c’est pire.',
  },
  'fate_visitor_deserter': {
    AppLanguage.en:
        'A young soldier in Crusade colours stumbles into the firelight, sword belt cut away. "They hang deserters."',
    AppLanguage.fr:
        'Un jeune soldat aux couleurs de la Croisade entre en titubant dans la lumière du feu, le baudrier tranché. «\u00a0Ils pendent les déserteurs.\u00a0»',
  },
  'fate_visitor_storyteller': {
    AppLanguage.en:
        'An old storyteller asks for a seat by the fire and offers a tale for it.',
    AppLanguage.fr:
        'Un vieux conteur demande une place près du feu et offre une histoire en échange.',
  },
  'fate_choice_shareRations': {
    AppLanguage.en: 'Share our rations ({n} rations)',
    AppLanguage.fr: 'Partager nos rations ({n} rations)',
  },
  'fate_choice_sendOn': {
    AppLanguage.en: 'Send them on',
    AppLanguage.fr: 'Les laisser repartir',
  },
  'fate_choice_hideDeserter': {
    AppLanguage.en: 'Hide the deserter',
    AppLanguage.fr: 'Cacher le déserteur',
  },
  'fate_choice_handOver': {
    AppLanguage.en: 'Hand them over (+{n} gold)',
    AppLanguage.fr: 'Le livrer (+{n} or)',
  },
  'fate_choice_listen': {
    AppLanguage.en: 'Listen',
    AppLanguage.fr: 'Écouter',
  },
  'fate_choice_sendAway': {
    AppLanguage.en: 'Send the storyteller away',
    AppLanguage.fr: 'Renvoyer le conteur',
  },
  'fate_choice_sideWithFirst': {
    AppLanguage.en: 'Side with {name}',
    AppLanguage.fr: 'Donner raison à {name}',
  },
  'fate_choice_sideWithSecond': {
    AppLanguage.en: 'Side with {name}',
    AppLanguage.fr: 'Donner raison à {name}',
  },
  'fate_choice_makePeace': {
    AppLanguage.en: 'Make peace (Charisma, DC {dc})',
    AppLanguage.fr: 'Ramener la paix (Charisme, DD {dc})',
  },
  'fate_result_shareRations': {
    AppLanguage.en:
        'They eat in silence and leave before dawn, lighter of step.',
    AppLanguage.fr:
        'Ils mangent en silence et repartent avant l’aube, d’un pas plus léger.',
  },
  'fate_result_sendOn': {
    AppLanguage.en:
        'They nod as if they had expected it, and walk on into the dark.',
    AppLanguage.fr:
        'Ils hochent la tête comme s’ils s’y attendaient, et repartent dans la nuit.',
  },
  'fate_result_hideDeserter': {
    AppLanguage.en:
        'At dawn a patrol passes the camp and finds nothing. The deserter is gone by noon, in a borrowed cloak.',
    AppLanguage.fr:
        'À l’aube, une patrouille passe au camp et ne trouve rien. Le déserteur est parti avant midi, dans un manteau prêté.',
  },
  'fate_result_handOver': {
    AppLanguage.en:
        'The patrol pays in silver and does not look back. Neither does the deserter.',
    AppLanguage.fr:
        'La patrouille paie en argent et ne se retourne pas. Le déserteur non plus.',
  },
  'fate_result_listen': {
    AppLanguage.en:
        'The tale runs past midnight, and the whole camp laughs in the same places.',
    AppLanguage.fr:
        'L’histoire dure jusqu’après minuit, et tout le camp rit aux mêmes endroits.',
  },
  'fate_result_sendAway': {
    AppLanguage.en: 'The storyteller shrugs and takes the tale elsewhere.',
    AppLanguage.fr:
        'Le conteur hausse les épaules et emporte son histoire ailleurs.',
  },
  'fate_rumor': {
    AppLanguage.en:
        'A rider stops to water a horse and talks of {place}. Before dawn, it is on your map.',
    AppLanguage.fr:
        'Un cavalier s’arrête pour abreuver son cheval et parle de {place}. Avant l’aube, l’endroit est sur votre carte.',
  },
  'fate_quarrel': {
    AppLanguage.en: '{a} and {b} are at it again, {topic}.',
    AppLanguage.fr: '{a} et {b} se disputent encore, {topic}.',
  },
  'fate_quarrel_topic_0': {
    AppLanguage.en: 'over the watch rota',
    AppLanguage.fr: 'pour les tours de garde',
  },
  'fate_quarrel_topic_1': {
    AppLanguage.en: 'over the last of the wine',
    AppLanguage.fr: 'pour le fond de la dernière bouteille',
  },
  'fate_quarrel_topic_2': {
    AppLanguage.en: 'about how the last fight went',
    AppLanguage.fr: 'sur la façon dont le dernier combat a tourné',
  },
  'fate_quarrel_topic_3': {
    AppLanguage.en: 'over whose turn it is to cook',
    AppLanguage.fr: 'pour savoir à qui revient la cuisine',
  },
  'fate_result_side': {
    AppLanguage.en: '{winner} nods. {loser} goes to sleep without a word.',
    AppLanguage.fr:
        '{winner} approuve d’un signe de tête. {loser} va se coucher sans un mot.',
  },
  'fate_result_peace': {
    AppLanguage.en:
        'By the end, the two of them are laughing at the whole thing.',
    AppLanguage.fr: 'À la fin, les deux en rient.',
  },
  'fate_result_no_peace': {
    AppLanguage.en: 'Your words only give them something else to argue about.',
    AppLanguage.fr: 'Vos mots ne leur donnent qu’un autre sujet de dispute.',
  },
  'fate_theft': {
    AppLanguage.en: 'Something moves among the packs in the dark.',
    AppLanguage.fr: 'Quelque chose bouge parmi les sacs, dans le noir.',
  },
  'fate_theft_caught': {
    AppLanguage.en:
        'You catch a thin hand in the supplies and send its owner running, empty-handed.',
    AppLanguage.fr:
        'Vous surprenez une main maigre dans les provisions et faites fuir son propriétaire, les mains vides.',
  },
  'fate_theft_gold': {
    AppLanguage.en:
        'By morning the thief is long gone, and the gold with them.',
    AppLanguage.fr: 'Au matin, le voleur est loin, et l’or avec lui.',
  },
  'fate_theft_rations': {
    AppLanguage.en:
        'By morning the thief is long gone, and some rations with them.',
    AppLanguage.fr: 'Au matin, le voleur est loin, et des rations avec lui.',
  },
  'fate_theft_nothing': {
    AppLanguage.en:
        'By morning the thief is gone, empty-handed: there was nothing left to take.',
    AppLanguage.fr:
        "Au matin, le voleur est reparti les mains vides\u00a0: il n’y avait plus rien à prendre.",
  },
  'fate_check_line': {
    AppLanguage.en: '{stat} {total} against {dc}.',
    AppLanguage.fr: '{stat} {total} contre {dc}.',
  },
  'fate_quiet_0': {
    AppLanguage.en:
        'Nothing comes out of the dark tonight. The fire, the sea, and sleep.',
    AppLanguage.fr:
        'Rien ne sort de l’obscurité cette nuit. Le feu, la mer, et le sommeil.',
  },
  'fate_quiet_1': {
    AppLanguage.en: 'Someone hums an old song until the others join in, badly.',
    AppLanguage.fr:
        'Quelqu’un fredonne une vieille chanson jusqu’à ce que les autres s’y mettent, mal.',
  },
  'fate_quiet_2': {
    AppLanguage.en:
        'The sky is clear. For one night, nobody talks about the Shroud.',
    AppLanguage.fr:
        'Le ciel est clair. Pour une nuit, personne ne parle du Linceul.',
  },
  'fate_gain_gold': {
    AppLanguage.en: '+{n} gold',
    AppLanguage.fr: '+{n} or',
  },
  'fate_lose_gold': {
    AppLanguage.en: '−{n} gold',
    AppLanguage.fr: '−{n} or',
  },
  'fate_gain_rations': {
    AppLanguage.en: '+{n} rations',
    AppLanguage.fr: '+{n} rations',
  },
  'fate_lose_rations': {
    AppLanguage.en: '−{n} rations',
    AppLanguage.fr: '−{n} rations',
  },
  'fate_alignment': {
    AppLanguage.en: 'Alignment {n}',
    AppLanguage.fr: 'Alignement {n}',
  },
  'fate_place_found': {
    AppLanguage.en: 'New place: {place}',
    AppLanguage.fr: 'Nouveau lieu\u00a0: {place}',
  },
  'ship_run_button': {
    AppLanguage.en: 'Run for it',
    AppLanguage.fr: 'Prendre la fuite',
  },
  'ship_run_hint': {
    AppLanguage.en:
        'Far off, turn tail instead of firing: three turns of it and the Eel is away (a tailwind counts double). No gun fires in a turn you run.',
    AppLanguage.fr:
        'De loin, virer de bord au lieu de tirer\u00a0: trois tours et l’Eel est hors d’atteinte (un vent arrière compte double). Aucun canon ne tire pendant un tour de fuite.',
  },
  'ship_escape_label': {
    AppLanguage.en: 'run: {n} to go',
    AppLanguage.fr: 'fuite\u00a0: encore {n}',
  },
  'ship_run_left_hint': {
    AppLanguage.en: 'Turns of running still needed to get away: {n}.',
    AppLanguage.fr:
        'Tours de fuite encore nécessaires pour s’échapper\u00a0: {n}.',
  },
  'ship_run_warning': {
    AppLanguage.en:
        'Hull under 30%: get to long range and run for it while you can.',
    AppLanguage.fr:
        'Coque sous 30\u00a0%\u00a0: gagnez la longue portée et prenez la fuite tant que vous le pouvez.',
  },
  'ship_log_running': {
    AppLanguage.en: 'The {ship} turns tail and runs ({n}/3)',
    AppLanguage.fr: '{ship} vire de bord et fuit ({n}/3)',
  },
  'ship_log_fled': {
    AppLanguage.en: 'The {ship} runs clear and leaves the fight behind',
    AppLanguage.fr: '{ship} prend le large et laisse le combat derrière lui',
  },
  'ship_log_run_caught': {
    AppLanguage.en: 'The {ship} closes the gap: the run loses ground ({n}/3)',
    AppLanguage.fr:
        '{ship} réduit l’écart\u00a0: la fuite perd du terrain ({n}/3)',
  },
  'tip_ship_run': {
    AppLanguage.en:
        'At long range the Eel can run for it instead of firing. Three turns of running and she is away, two with the wind behind her. If the enemy closes the gap, the run loses a turn: start before the hull runs low.',
    AppLanguage.fr:
        'À longue portée, l’Eel peut prendre la fuite au lieu de tirer. Trois tours de fuite et il est hors d’atteinte, deux avec le vent arrière. Si l’ennemi réduit l’écart, la fuite perd un tour\u00a0: fuyez avant que la coque ne soit trop basse.',
  },
  'contract_sinkShips': {
    AppLanguage.en: 'Sink or take {n} ships at sea',
    AppLanguage.fr: 'Couler ou prendre {n} navires en mer',
  },
  'contract_takeShip': {
    AppLanguage.en: 'Take a ship by boarding her',
    AppLanguage.fr: 'Prendre un navire à l’abordage',
  },
  'contract_keelIntact': {
    AppLanguage.en: 'Win a sea fight losing no more than a quarter of the hull',
    AppLanguage.fr:
        'Gagner un combat en mer sans perdre plus d’un quart de la coque',
  }, // --- Sea beasts (v1.185, see sea_beasts.dart) ---
  'contract_beastFought': {
    AppLanguage.en: 'Stand up to a sea beast and live',
    AppLanguage.fr: 'Tenir tête à une bête marine et en revenir',
  },
  'beast_room_helm_title': {
    AppLanguage.en: 'Fins',
    AppLanguage.fr: 'Nageoires'
  },
  'beast_room_guns_title': {AppLanguage.en: 'Jaws', AppLanguage.fr: 'Gueule'},
  'beast_room_bulwark_title': {AppLanguage.en: 'Hide', AppLanguage.fr: 'Cuir'},
  'beast_room_hold_title': {AppLanguage.en: 'Heart', AppLanguage.fr: 'Cœur'},
  'beast_room_helm': {AppLanguage.en: 'fins', AppLanguage.fr: 'les nageoires'},
  'beast_room_guns': {AppLanguage.en: 'jaws', AppLanguage.fr: 'la gueule'},
  'beast_room_bulwark': {AppLanguage.en: 'hide', AppLanguage.fr: 'le cuir'},
  'beast_room_hold': {AppLanguage.en: 'heart', AppLanguage.fr: 'le cœur'},
  'beast_room_helm_hint': {
    AppLanguage.en:
        'How it slips your shots and turns. With its fins torn it can neither dive nor flee.',
    AppLanguage.fr:
        'Ce qui lui fait esquiver vos tirs et virer. Nageoires déchirées, la bête ne peut ni plonger ni fuir.',
  },
  'beast_room_guns_hint': {
    AppLanguage.en:
        'Its bites and blows charge here. Knock the jaws out and it strikes at nothing.',
    AppLanguage.fr:
        'Ses morsures et ses coups se préparent ici. Gueule hors d’état, la bête ne frappe plus rien.',
  },
  'beast_room_bulwark_hint': {
    AppLanguage.en:
        'One layer of hide per pip turns a shot that does not pierce, and cracks for it.',
    AppLanguage.fr:
        'Chaque cran de cuir arrête un tir qui ne perce pas, et se fend à chaque fois.',
  },
  'beast_room_hold_hint': {
    AppLanguage.en:
        'While the heart beats it heals every round. Stop it, or hold it on a harpoon line.',
    AppLanguage.fr:
        'Tant que le cœur bat, la bête guérit à chaque tour. Arrêtez ce cœur, ou tenez-la au bout d’une ligne de harpon.',
  },
  'beast_status_turning': {
    AppLanguage.en: 'Turning for the deep!',
    AppLanguage.fr: 'Part vers les fonds\u00a0!',
  },
  'beast_status_tethered': {
    AppLanguage.en: 'On the line: {n}',
    AppLanguage.fr: 'À la ligne\u00a0: {n}',
  },
  'beast_status_dives_now': {
    AppLanguage.en: 'Dives this turn!',
    AppLanguage.fr: 'Plonge ce tour-ci\u00a0!',
  },
  'beast_status_dives_in': {
    AppLanguage.en: 'Dives in {n}',
    AppLanguage.fr: 'Plonge dans {n}',
  },
  'beast_status_regen': {
    AppLanguage.en: 'Heals {n} a round',
    AppLanguage.fr: 'Guérit de {n} par tour',
  },
  'beast_status_regen_stopped': {
    AppLanguage.en: 'Not healing',
    AppLanguage.fr: 'Ne guérit plus',
  },
  'beast_status_edge': {
    AppLanguage.en: 'Known ways: -{n}% slip',
    AppLanguage.fr: 'Ruses connues\u00a0: -{n}\u00a0% d’esquive',
  },
  'tip_ship_beast': {
    AppLanguage.en:
        'A sea beast, not a ship. It heals every round while its heart beats, some dive under the Eel, and when it is hurt it turns for the deep and is gone the next turn. Tear its fins or hold it on a harpoon line and it cannot go. Run for it if it is too much: its wounds stay with it for the next meeting.',
    AppLanguage.fr:
        'Une bête marine, pas un navire. Elle guérit à chaque tour tant que son cœur bat, certaines plongent sous l’Eel, et blessée elle part vers les fonds et disparaît au tour suivant. Déchirez ses nageoires ou tenez-la au bout d’une ligne de harpon et elle ne peut plus partir. Fuyez si c’est trop\u00a0: ses blessures la suivent jusqu’à la prochaine rencontre.',
  },
  'tip_ship_tether': {
    AppLanguage.en:
        'A harpoon that bites holds the beast on the line for a few rounds: no healing, no diving, no fleeing while it holds.',
    AppLanguage.fr:
        'Un harpon qui mord tient la bête au bout de la ligne quelques tours\u00a0: ni guérison, ni plongée, ni fuite tant qu’il tient.',
  },
  'ship_log_tethered': {
    AppLanguage.en: 'The harpoon bites: the {ship} is on the line ({n})',
    AppLanguage.fr: 'Le harpon mord\u00a0: {ship} est à la ligne ({n})',
  },
  'ship_log_tether_slips': {
    AppLanguage.en: 'The line goes slack: the {ship} is free of it',
    AppLanguage.fr: 'La ligne mollit\u00a0: {ship} s’en libère',
  },
  'ship_log_beast_escaped': {
    AppLanguage.en: 'The {ship} sounds into the deep and is gone',
    AppLanguage.fr: '{ship} sonde vers les fonds et disparaît',
  },
  'ship_log_beast_dives': {
    AppLanguage.en: 'The {ship} dives under the Eel…',
    AppLanguage.fr: '{ship} plonge sous l’Eel…',
  },
  'ship_log_beast_breach': {
    AppLanguage.en:
        '…and breaches beneath her keel! -{n} hull, and the sea comes in',
    AppLanguage.fr:
        '…et jaillit sous sa quille\u00a0! -{n} de coque, et la mer entre',
  },
  'ship_log_beast_heals': {
    AppLanguage.en: 'The {ship}\'s wounds close, +{n}',
    AppLanguage.fr: 'Les plaies de {ship} se referment, +{n}',
  },
  'ship_log_beast_turning': {
    AppLanguage.en: 'The {ship} turns for the deep: hold it now or lose it',
    AppLanguage.fr:
        '{ship} vire vers les fonds\u00a0: retenez la bête maintenant, ou elle est perdue',
  },
  'ship_log_beast_turns_back': {
    AppLanguage.en: 'Its wounds closed, the {ship} turns back to the fight',
    AppLanguage.fr: 'Ses plaies refermées, {ship} revient au combat',
  },
  'beast_ship_log_enemy_repairs': {
    AppLanguage.en: 'Flesh knits over the {ship}\'s {room}',
    AppLanguage.fr: 'La chair se referme sur {room} de {ship}',
  },
  'beast_ship_log_enemy_fire_out': {
    AppLanguage.en:
        'The {ship} rolls in the swell and the fire on its {room} dies',
    AppLanguage.fr: '{ship} roule dans la houle et le feu sur {room} s’éteint',
  },
  'beast_ship_log_enemy_leak_plugged': {
    AppLanguage.en: 'A wound on the {ship} stops bleeding',
    AppLanguage.fr: 'Une plaie de {ship} cesse de saigner',
  },
  'beast_ship_log_leak': {
    AppLanguage.en: 'The {ship} is bleeding!',
    AppLanguage.fr: '{ship} saigne\u00a0!',
  },
  'beast_ship_log_flooding': {
    AppLanguage.en: 'The {ship} bleeds, -{n}',
    AppLanguage.fr: '{ship} saigne, -{n}',
  },
  'beast_ship_log_shot_absorbed': {
    AppLanguage.en: '{weapon} glances off the {ship}\'s hide',
    AppLanguage.fr: '{weapon} ricoche sur le cuir de {ship}',
  },
  'beast_ship_log_boarders': {
    AppLanguage.en: 'The {ship}\'s arms come over the rail into the hold!',
    AppLanguage.fr:
        'Les bras de {ship} franchissent le bastingage jusqu’à la cale\u00a0!',
  },
  'sea_event_beast': {
    AppLanguage.en: 'a sea beast',
    AppLanguage.fr: 'une bête marine',
  },
  'sea_event_hunt': {
    AppLanguage.en: 'the hunt',
    AppLanguage.fr: 'la chasse',
  },
  'beast_wounds_line': {
    AppLanguage.en: 'It still carries the wounds of the last meeting ({n}).',
    AppLanguage.fr:
        'La bête porte encore les blessures de la dernière rencontre ({n}).',
  },
  'beast_known_line': {
    AppLanguage.en: 'The crew knows its ways: it slips {n}% less.',
    AppLanguage.fr:
        'L’équipage connaît ses ruses\u00a0: la bête esquive {n}\u00a0% de moins.',
  },
  'ship_log_beast_sign_wreck': {
    AppLanguage.en: 'The wreck\'s timbers bear the marks of {ship}.',
    AppLanguage.fr: 'Les bordages de l’épave portent les marques de {ship}.',
  },
  'ship_log_beast_sign_sighting': {
    AppLanguage.en: 'The crew marks where it went down: a sign of {ship}.',
    AppLanguage.fr:
        'L’équipage note où la chose a plongé\u00a0: un signe de {ship}.',
  },
  'ship_log_beast_watched': {
    AppLanguage.en:
        'Every eye aboard follows {ship} as it goes: a sign of where it lairs.',
    AppLanguage.fr:
        'Chaque regard à bord suit {ship} qui s’éloigne\u00a0: un signe de son repaire.',
  },
  'ship_log_beast_sign_outran': {
    AppLanguage.en:
        'Looking back, the crew marks where it turned away: a sign of {ship}.',
    AppLanguage.fr:
        'En se retournant, l’équipage note où la bête a renoncé\u00a0: un signe de {ship}.',
  },
  'ship_log_beast_clues': {
    AppLanguage.en: 'Signs of {ship}: {n} of {of}',
    AppLanguage.fr: 'Signes de {ship}\u00a0: {n} sur {of}',
  },
  'ship_log_beast_hunt_ready': {
    AppLanguage.en:
        'Enough signs of {ship} to hunt it: the Harbour can send the Eel out.',
    AppLanguage.fr:
        'Assez de signes de {ship} pour partir en chasse\u00a0: le Port peut envoyer l’Eel.',
  },
  'ship_log_beast_passed': {
    AppLanguage.en:
        'Sails struck, nobody breathing: {ship} passes beneath the keel.',
    AppLanguage.fr:
        'Voiles amenées, personne ne respire\u00a0: {ship} passe sous la quille.',
  },
  'ship_log_beast_noticed': {
    AppLanguage.en: 'A rope creaks, and {ship} turns toward the sound.',
    AppLanguage.fr: 'Un cordage grince, et {ship} se tourne vers le bruit.',
  },
  'ship_log_beast_caught': {
    AppLanguage.en:
        'It is faster than any sail: it rams the Eel\'s quarter, -{n} hull',
    AppLanguage.fr:
        'Aucune voile ne va plus vite\u00a0: un coup de boutoir dans la hanche de l’Eel, -{n} de coque',
  },
  'ship_log_beast_slain': {
    AppLanguage.en: '{ship} goes still, and the sea around the Eel turns red.',
    AppLanguage.fr: '{ship} ne bouge plus, et la mer rougit autour de l’Eel.',
  },
  'ship_log_beast_got_away': {
    AppLanguage.en: '{ship} gets away, carrying its wounds into the deep.',
    AppLanguage.fr: '{ship} s’échappe et emporte ses blessures vers les fonds.',
  },
  'ship_log_trophy_fitted': {
    AppLanguage.en: 'A trophy for the Eel: {weapon}, fitted at once.',
    AppLanguage.fr:
        'Un trophée pour l’Eel\u00a0: {weapon}, monté sur-le-champ.',
  },
  'ship_log_trophy_waiting': {
    AppLanguage.en:
        'A trophy for the Eel: {weapon}. No room aboard; it waits at the Harbour.',
    AppLanguage.fr:
        'Un trophée pour l’Eel\u00a0: {weapon}. Pas de place à bord\u00a0; il attend au Port.',
  },
  'beasts_section': {
    AppLanguage.en: 'Sea beasts',
    AppLanguage.fr: 'Bêtes marines',
  },
  'beasts_none_hint': {
    AppLanguage.en:
        'No beast has crossed the Eel\'s path yet. They roam the open water from the Ashen Coast outward.',
    AppLanguage.fr:
        'Aucune bête n’a encore croisé la route de l’Eel. Elles rôdent en haute mer, de la Côte de Cendre vers le large.',
  },
  'beasts_hint': {
    AppLanguage.en:
        'Every fight with a beast seen through to the end and survived, every beast let pass or outrun, and some wrecks give a sign of where it lairs (a fight run from gives none). With {of} signs the Eel can go out and hunt it: it carries its wounds, and the crew knows its ways.',
    AppLanguage.fr:
        'Chaque combat contre une bête mené jusqu’au bout et dont l’Eel réchappe, chaque bête laissée passer ou distancée, et certaines épaves donnent un signe de son repaire (un combat qu’on a fui n’en donne aucun). Avec {of} signes, l’Eel peut partir en chasse\u00a0: la bête garde ses blessures, et l’équipage connaît ses ruses.',
  },
  'beast_slain_label': {
    AppLanguage.en: 'Slain. Its trophy is at the shipwright\'s.',
    AppLanguage.fr: 'Bête abattue. Son trophée est chez le charpentier.',
  },
  'beast_signs_label': {
    AppLanguage.en: 'Signs: {n} of {of}',
    AppLanguage.fr: 'Signes\u00a0: {n} sur {of}',
  },
  'beast_wounds_label': {
    AppLanguage.en: 'Wounds it carries: {n}',
    AppLanguage.fr: 'Blessures portées\u00a0: {n}',
  },
  'beast_hunt_away_hint': {
    AppLanguage.en: 'The Eel must be moored at the camp to set out.',
    AppLanguage.fr: 'L’Eel doit être amarré au camp pour partir.',
  },
  'beast_hunt_button': {
    AppLanguage.en: 'Hunt',
    AppLanguage.fr: 'Chasser',
  },
  'swap_title': {
    AppLanguage.en: 'Fit {part} in place of',
    AppLanguage.fr: 'Monter {part} à la place de',
  },
  'swap_button': {
    AppLanguage.en: 'Swap',
    AppLanguage.fr: 'Échanger',
  },
  'part_stored_note': {
    AppLanguage.en: 'In store at the Harbour: it goes back on for nothing.',
    AppLanguage.fr: 'En réserve au Port\u00a0: il se remonte sans frais.',
  },
  'free_label': {
    AppLanguage.en: 'free',
    AppLanguage.fr: 'gratuit',
  },
  'tether_label': {
    AppLanguage.en: 'holds a beast {n} rounds',
    AppLanguage.fr: 'retient une bête {n} tours',
  },
  // --- v1.190: the enemy's intents -----------------------------------------
  'ship_intent_volley': {
    AppLanguage.en: 'Aiming a volley',
    AppLanguage.fr: 'Prépare une bordée',
  },
  'ship_intent_volley_hint': {
    AppLanguage.en:
        'Every gun it has ready and in reach fires this round. Keep a shield up, or brace.',
    AppLanguage.fr:
        'Toutes ses pièces prêtes et à portée tirent ce tour-ci. Gardez un bouclier levé, ou préparez-vous à encaisser.',
  },
  'ship_intent_closeIn': {
    AppLanguage.en: 'Closing in',
    AppLanguage.fr: 'Se rapproche',
  },
  'ship_intent_closeIn_hint': {
    AppLanguage.en:
        'It steers one range closer, then fires. Pull away to keep your distance.',
    AppLanguage.fr:
        'L’ennemi se rapproche d’une portée, puis tire. Éloignez-vous pour garder la distance.',
  },
  'ship_intent_pullAway': {
    AppLanguage.en: 'Pulling away',
    AppLanguage.fr: 'S’éloigne',
  },
  'ship_intent_pullAway_hint': {
    AppLanguage.en:
        'It steers one range farther off, then fires. Close in to stay on it.',
    AppLanguage.fr:
        'L’ennemi s’éloigne d’une portée, puis tire. Rapprochez-vous pour ne pas le lâcher.',
  },
  'ship_intent_ram': {
    AppLanguage.en: 'Coming about to ram',
    AppLanguage.fr: 'Vire pour éperonner',
  },
  'ship_intent_ram_hint': {
    AppLanguage.en:
        'Side by side, it drives its prow into you: hull through any shield, and a leak. Pull away before it comes, or brace.',
    AppLanguage.fr:
        'Bord à bord, l’ennemi vous enfonce sa proue\u00a0: de la coque malgré les boucliers, et une voie d’eau. Éloignez-vous avant, ou préparez-vous à encaisser.',
  },
  'ship_intent_board': {
    AppLanguage.en: 'Crew massing at the rail',
    AppLanguage.fr: 'L’équipage se masse au bastingage',
  },
  'ship_intent_board_hint': {
    AppLanguage.en:
        'After its volley its crew comes over your rail if the rail is open. Keep a shield up, pull away, or put a hand in the hold.',
    AppLanguage.fr:
        'Après sa bordée, son équipage passe votre bastingage s’il est ouvert. Gardez un bouclier levé, éloignez-vous, ou postez quelqu’un dans la cale.',
  },
  'ship_intent_mend': {
    AppLanguage.en: 'All hands to the pumps',
    AppLanguage.fr: 'Tout le monde aux pompes',
  },
  'ship_intent_mend_hint': {
    AppLanguage.en:
        'Its crew mends instead of fighting: its guns hold fire this round and come back charged. Hit it hard now.',
    AppLanguage.fr:
        'Son équipage répare au lieu de se battre\u00a0: ses pièces se taisent ce tour-ci et reviennent chargées. Frappez fort maintenant.',
  },
  'ship_intent_brace': {
    AppLanguage.en: 'Braced for your volley',
    AppLanguage.fr: 'Paré à encaisser votre bordée',
  },
  'ship_intent_brace_hint': {
    AppLanguage.en:
        'This turn your shots take half the hull they would (its rooms as ever), and it holds its own fire. Repair, push a room or manoeuvre, or aim at its rooms.',
    AppLanguage.fr:
        'Ce tour-ci, vos tirs ne lui prennent que la moitié de la coque (ses salles, elles, comme d’habitude), et l’ennemi retient son feu. Réparez, forcez une salle ou manœuvrez, ou visez ses salles.',
  },
  'ship_intent_flee': {
    AppLanguage.en: 'Making sail to run',
    AppLanguage.fr: 'Hisse les voiles pour fuir',
  },
  'ship_intent_flee_hint': {
    AppLanguage.en:
        'It runs for it: one range farther off, and gone if it is already far. Close in to keep it.',
    AppLanguage.fr:
        'L’ennemi prend la fuite\u00a0: une portée plus loin, et hors de vue s’il est déjà loin. Rapprochez-vous pour le retenir.',
  },
  'ship_intent_dive': {
    AppLanguage.en: 'Going under',
    AppLanguage.fr: 'Plonge',
  },
  'ship_intent_dive_hint': {
    AppLanguage.en:
        'It goes under and comes up beneath you: hull through any shield, and a leak. Brace.',
    AppLanguage.fr:
        'La bête plonge et remonte sous vous\u00a0: de la coque malgré les boucliers, et une voie d’eau. Préparez-vous à encaisser.',
  },
  'beast_ship_intent_volley': {
    AppLanguage.en: 'About to strike',
    AppLanguage.fr: 'S’apprête à frapper',
  },
  'beast_ship_intent_volley_hint': {
    AppLanguage.en:
        'Every blow it has ready and in reach lands this round. Keep a shield up, or brace.',
    AppLanguage.fr:
        'Tous ses coups prêts et à portée tombent ce tour-ci. Gardez un bouclier levé, ou préparez-vous à encaisser.',
  },
  'beast_ship_intent_flee': {
    AppLanguage.en: 'Turning for the deep',
    AppLanguage.fr: 'Part vers les fonds',
  },
  'beast_ship_intent_flee_hint': {
    AppLanguage.en:
        'It is gone at its next turn unless a harpoon holds it or its fins are torn.',
    AppLanguage.fr:
        'La bête disparaît à son prochain tour, sauf si un harpon la retient ou si ses nageoires sont déchirées.',
  },
  'beast_ship_intent_ram': {
    AppLanguage.en: 'Coming to ram',
    AppLanguage.fr: 'Fonce pour éperonner',
  },
  'beast_ship_intent_ram_hint': {
    AppLanguage.en:
        'Side by side, it drives into you: hull through any shield, and a leak. Pull away before it comes, or brace.',
    AppLanguage.fr:
        'Bord à bord, la bête vous percute\u00a0: de la coque malgré les boucliers, et une voie d’eau. Éloignez-vous avant, ou préparez-vous à encaisser.',
  },
  'ship_intent_hidden': {
    AppLanguage.en: 'Hidden by the fog',
    AppLanguage.fr: 'Caché par le brouillard',
  },
  'ship_intent_hidden_hint': {
    AppLanguage.en: 'The fog hides what the enemy means to do next.',
    AppLanguage.fr: 'Le brouillard cache ce que l’ennemi prépare.',
  },
  'tip_ship_intent': {
    AppLanguage.en:
        'Read the enemy: its next move shows under its name. The fog hides it.',
    AppLanguage.fr:
        'Lisez l’ennemi\u00a0: son prochain coup s’affiche sous son nom. Le brouillard le cache.',
  },
  'ship_log_intent_helm_slow': {
    AppLanguage.en: 'The {ship}\'s helm is slow to answer',
    AppLanguage.fr: 'La barre de {ship} répond mal',
  },
  'ship_log_intent_ram_missed': {
    AppLanguage.en: 'The {ship}\'s prow cuts empty water',
    AppLanguage.fr: 'La proue de {ship} ne fend que l’eau',
  },
  'ship_log_intent_board_foiled': {
    AppLanguage.en:
        'The {ship}\'s boarders are left at the rail: too far to jump',
    AppLanguage.fr:
        'Les abordeurs de {ship} restent au bastingage\u00a0: trop loin pour sauter',
  },
  'ship_log_intent_board_held': {
    AppLanguage.en: 'The {ship}\'s boarders hang back: your rail holds',
    AppLanguage.fr:
        'Les abordeurs de {ship} hésitent\u00a0: votre bastingage tient',
  },
  'ship_log_intent_mend': {
    AppLanguage.en:
        'Every hand aboard the {ship} runs to the pumps and the fires',
    AppLanguage.fr: 'Tout l’équipage de {ship} court aux pompes et aux feux',
  },
  'ship_log_intent_brace': {
    AppLanguage.en: 'The {ship} braces for your volley: half the hull',
    AppLanguage.fr:
        '{ship} encaisse votre bordée\u00a0: la moitié seulement de la coque',
  },
  // --- v1.190: push a room past its limit ----------------------------------
  'ship_push_button': {
    AppLanguage.en: 'Push a room',
    AppLanguage.fr: 'Forcer une salle',
  },
  'ship_push_title': {
    AppLanguage.en: 'Push a room past its limit',
    AppLanguage.fr: 'Forcer une salle au-delà de ses limites',
  },
  'ship_push_once_label': {
    AppLanguage.en:
        'Once a turn. Every push makes the next one likelier to strain.',
    AppLanguage.fr:
        'Une fois par tour. Chaque salle forcée rend la suivante plus risquée.',
  },
  'ship_push_guns_hint': {
    AppLanguage.en: 'Push the guns: every gun a step closer to firing.',
    AppLanguage.fr: 'Forcer les canons\u00a0: chaque pièce gagne un cran.',
  },
  'ship_push_helm_hint': {
    AppLanguage.en: 'Push the helm: harder to hit this round.',
    AppLanguage.fr: 'Forcer la barre\u00a0: plus dur à toucher ce tour-ci.',
  },
  'ship_push_bulwark_hint': {
    AppLanguage.en: 'Push the bulwark: one more shield layer now.',
    AppLanguage.fr:
        'Forcer le pavois\u00a0: une couche de bouclier de plus tout de suite.',
  },
  'ship_push_hold_hint': {
    AppLanguage.en: 'Push the hold: bail a leak and patch {n} hull.',
    AppLanguage.fr:
        'Forcer la cale\u00a0: écoper une voie d’eau et colmater {n} de coque.',
  },
  'ship_push_strain_label': {
    AppLanguage.en: 'Strain {n}%',
    AppLanguage.fr: 'Tension {n}\u00a0%',
  },
  'ship_push_strain_hint': {
    AppLanguage.en: 'Strain {n}%: the room may lose a pip, or catch fire.',
    AppLanguage.fr:
        'Tension {n}\u00a0%\u00a0: la salle peut perdre un cran, ou prendre feu.',
  },
  'ship_push_flash': {
    AppLanguage.en: 'Pushed',
    AppLanguage.fr: 'À fond',
  },
  'ship_push_strain_flash': {
    AppLanguage.en: 'Strain!',
    AppLanguage.fr: 'Tension\u00a0!',
  },
  'tip_ship_push': {
    AppLanguage.en:
        'Once a turn, the bolt pushes one of the Eel\'s rooms past its limit: the guns charge, the helm slips, the bulwark shields, the hold patches. Each push risks the room, more every time.',
    AppLanguage.fr:
        'Une fois par tour, l’éclair force une salle de l’Eel au-delà de ses limites\u00a0: les canons chargent, la barre esquive, le pavois protège, la cale colmate. Chaque fois, la salle risque davantage de céder.',
  },
  'ship_log_push_guns': {
    AppLanguage.en: 'Guns pushed past their limit: every gun a step closer',
    AppLanguage.fr: 'Canons forcés\u00a0: chaque pièce gagne un cran',
  },
  'ship_log_push_helm': {
    AppLanguage.en: 'Helm pushed past its limit: +{n}% evasion this round',
    AppLanguage.fr: 'Barre forcée\u00a0: +{n}\u00a0% d’esquive ce tour-ci',
  },
  'ship_log_push_bulwark': {
    AppLanguage.en: 'Bulwark pushed past its limit: one more shield layer',
    AppLanguage.fr: 'Pavois forcé\u00a0: une couche de bouclier de plus',
  },
  'ship_log_push_hold': {
    AppLanguage.en:
        'Hold pushed past its limit: the pumps and the patches, +{n}',
    AppLanguage.fr: 'Cale forcée\u00a0: les pompes et les rustines, +{n}',
  },
  'ship_log_push_strain': {
    AppLanguage.en: 'The strain tells: a pip lost in the {room}',
    AppLanguage.fr: 'La tension se paie\u00a0: un cran perdu pour {room}',
  },
  'ship_log_push_strain_fire': {
    AppLanguage.en:
        'The strain tells: a pip lost in the {room}, and it catches fire!',
    AppLanguage.fr:
        'La tension se paie\u00a0: un cran perdu pour {room}, et le feu y prend\u00a0!',
  },
  // --- v1.190: the battle gets worse over time ------------------------------
  'ship_log_fire_spreads': {
    AppLanguage.en: 'The fire spreads to the {ship}\'s {room}!',
    AppLanguage.fr: 'Le feu gagne {room} de {ship}\u00a0!',
  },
  'ship_heavy_label': {
    AppLanguage.en: '−{n}%',
    AppLanguage.fr: '−{n}\u00a0%',
  },
  'ship_heavy_hint': {
    AppLanguage.en:
        'Heavy with water: −{n}%. Each open leak costs this ship evasion until it is bailed.',
    AppLanguage.fr:
        'De l’eau à bord\u00a0: −{n}\u00a0%. Chaque voie d’eau ouverte coûte de l’esquive à ce navire jusqu’à ce qu’on l’écope.',
  },
  'ship_weather_squall_coming': {
    AppLanguage.en: 'Squall coming',
    AppLanguage.fr: 'Grain en approche',
  },
  'ship_weather_squall_coming_hint': {
    AppLanguage.en:
        'A squall builds out of the crosswind: next round the rain puts every fire out and starts none.',
    AppLanguage.fr:
        'Un grain se forme dans le vent de travers\u00a0: au prochain tour, la pluie éteint tous les feux et n’en allume aucun.',
  },
  'ship_sail_coming_label': {
    AppLanguage.en: 'Sail on the horizon: {n}',
    AppLanguage.fr: 'Voile à l’horizon\u00a0: {n}',
  },
  'ship_sail_coming_hint': {
    AppLanguage.en:
        'A friend of theirs: in {n} rounds its guns join the fight, at medium and long range. Finish this before it comes, or fight side by side.',
    AppLanguage.fr:
        'Un renfort de l’ennemi\u00a0: dans {n} tours, ses canons entrent dans la bataille, à moyenne et longue portée. Finissez-en avant, ou battez-vous bord à bord.',
  },
  'ship_consort_label': {
    AppLanguage.en: 'Consort',
    AppLanguage.fr: 'Renfort',
  },
  'ship_consort_hint': {
    AppLanguage.en:
        'Its friend has come up: its guns fire at medium and long range. Side by side, only the ship itself can reach you.',
    AppLanguage.fr:
        'Son renfort est arrivé\u00a0: ses canons tirent à moyenne et longue portée. Bord à bord, seul le navire lui-même vous atteint.',
  },
  'ship_log_sail_sighted': {
    AppLanguage.en: 'A sail on the horizon, flying the {ship}\'s colours',
    AppLanguage.fr: 'Une voile à l’horizon, aux couleurs de {ship}',
  },
  'ship_log_sail_arrives': {
    AppLanguage.en: 'The {ship}\'s consort comes up and runs out her guns',
    AppLanguage.fr: 'Le renfort de {ship} arrive et met ses canons en batterie',
  },
  // v1.192: Signs, the patrons' boons (see signs.dart). French: « un
  // Signe » (masculine), the player is « vous », a non-breaking space
  // before : ; ! ? % and inside « ».
  'signs_section': {AppLanguage.en: 'Signs', AppLanguage.fr: 'Signes'},
  'signs_none': {
    AppLanguage.en:
        'No signs yet. The clans, the tribes, the Choir and the Pit bring them in their offers.',
    AppLanguage.fr:
        'Aucun Signe pour l’instant. Les clans, les tribus, le Chœur et la Fosse en apportent dans leurs offres.',
  },
  'sign_replaces': {
    AppLanguage.en: 'Replaces: {name}',
    AppLanguage.fr: 'Remplace\u00a0: {name}',
  },
  'sign_level': {AppLanguage.en: 'Lv {n}', AppLanguage.fr: 'Niv.\u00a0{n}'},
  'sign_vow_silent': {
    AppLanguage.en: 'Silent: your alignment is below 0.',
    AppLanguage.fr: 'Silencieux\u00a0: votre alignement est sous 0.',
  },
  'sign_passives_label': {
    AppLanguage.en: 'Passives',
    AppLanguage.fr: 'Passifs',
  },
  'titan_blood_label': {
    AppLanguage.en: 'Titan’s Blood: {n}',
    AppLanguage.fr: 'Sang de Titan\u00a0: {n}',
  },
  'titan_blood_hint': {
    AppLanguage.en: 'Tap a sign to raise it one level.',
    AppLanguage.fr: 'Touchez un Signe pour l’élever d’un niveau.',
  },
  'titan_blood_no_sign': {
    AppLanguage.en: 'It waits for a sign to raise.',
    AppLanguage.fr: 'Il attend un Signe à élever.',
  },
  'titan_blood_confirm_title': {
    AppLanguage.en: 'Raise {name}?',
    AppLanguage.fr: 'Élever {name}\u00a0?',
  },
  'titan_blood_confirm_body': {
    AppLanguage.en: 'A drop of Titan’s Blood raises it to level {n}.',
    AppLanguage.fr: 'Une goutte de Sang de Titan l’élève au niveau {n}.',
  },
  'titan_blood_raise_button': {
    AppLanguage.en: 'Raise',
    AppLanguage.fr: 'Élever',
  },
  'titan_blood_max': {
    AppLanguage.en: '{name} is at its highest level.',
    AppLanguage.fr: '{name} est à son plus haut niveau.',
  },
  'sign_rarity_common': {AppLanguage.en: 'Common', AppLanguage.fr: 'Commun'},
  'sign_rarity_rare': {AppLanguage.en: 'Rare', AppLanguage.fr: 'Rare'},
  'sign_rarity_epic': {AppLanguage.en: 'Epic', AppLanguage.fr: 'Épique'},
  'sign_rarity_heroic': {AppLanguage.en: 'Heroic', AppLanguage.fr: 'Héroïque'},
  'sign_slot_strike': {AppLanguage.en: 'Strike', AppLanguage.fr: 'Frappe'},
  'sign_slot_guard': {AppLanguage.en: 'Guard', AppLanguage.fr: 'Garde'},
  'sign_slot_mend': {AppLanguage.en: 'Mend', AppLanguage.fr: 'Soin'},
  'sign_slot_spell': {AppLanguage.en: 'Spell', AppLanguage.fr: 'Sort'},
  'sign_slot_spell_mage': {AppLanguage.en: 'Spell', AppLanguage.fr: 'Sort'},
  'sign_slot_passive': {AppLanguage.en: 'Passive', AppLanguage.fr: 'Passif'},
  'sign_status_chill': {
    AppLanguage.en: 'a chill ({m} for {d} turns)',
    AppLanguage.fr: 'un froid ({m} pendant {d}\u00a0tours)',
  },
  'sign_status_shock': {
    AppLanguage.en: 'a charge ({m} for {d} turns)',
    AppLanguage.fr: 'une charge ({m} pendant {d}\u00a0tours)',
  },
  'sign_status_frozen': {
    AppLanguage.en: 'a freeze ({d} turns)',
    AppLanguage.fr: 'un gel ({d}\u00a0tours)',
  },
  'sign_status_burn': {
    AppLanguage.en: 'a burn ({m} a turn for {d} turns)',
    AppLanguage.fr: 'une brûlure ({m} par tour pendant {d}\u00a0tours)',
  },
  'sign_status_poison': {
    AppLanguage.en: 'poison ({m} a turn for {d} turns)',
    AppLanguage.fr: 'du poison ({m} par tour pendant {d}\u00a0tours)',
  },
  'sign_status_weaken': {
    AppLanguage.en: 'weakness ({m}% for {d} turns)',
    AppLanguage.fr: 'un affaiblissement ({m}\u00a0% pendant {d}\u00a0tours)',
  },
  'sign_status_stun': {
    AppLanguage.en: 'a stun ({d} turn)',
    AppLanguage.fr: 'un étourdissement ({d}\u00a0tour)',
  },
  // One line per effect kind, written with the sign's numbers.
  'sign_fx_strikeDamagePercent': {
    AppLanguage.en: 'Attack faces deal +{v}% damage.',
    AppLanguage.fr: 'Les faces Attaque infligent +{v}\u00a0% de dégâts.',
  },
  'sign_fx_strikeFlat': {
    AppLanguage.en: 'Attack faces deal +{v} damage.',
    AppLanguage.fr: 'Les faces Attaque infligent +{v}\u00a0dégâts.',
  },
  'sign_fx_strikeElement': {
    AppLanguage.en: 'Attack faces strike with {e}, +{v} damage.',
    AppLanguage.fr:
        'Les faces Attaque prennent l’élément {e}, +{v}\u00a0dégâts.',
  },
  'sign_fx_strikeElement_plain': {
    AppLanguage.en: 'Attack faces strike with {e}.',
    AppLanguage.fr: 'Les faces Attaque prennent l’élément {e}.',
  },
  'sign_fx_strikeStatus': {
    AppLanguage.en: 'Attack faces: {c}% chance to inflict {s}.',
    AppLanguage.fr:
        'Faces Attaque\u00a0: {c}\u00a0% de chances d’infliger {s}.',
  },
  'sign_fx_strikeKeyword': {
    AppLanguage.en: 'Attack faces gain {k}.',
    AppLanguage.fr: 'Les faces Attaque gagnent {k}.',
  },
  'sign_fx_guardBlockPercent': {
    AppLanguage.en: 'Guard faces block +{v}%.',
    AppLanguage.fr: 'Les faces Garde bloquent +{v}\u00a0%.',
  },
  'sign_fx_guardFlat': {
    AppLanguage.en: 'Guard faces block +{v}.',
    AppLanguage.fr: 'Les faces Garde bloquent +{v}.',
  },
  'sign_fx_guardHeal': {
    AppLanguage.en: 'Guard faces also heal you {v}.',
    AppLanguage.fr: 'Les faces Garde vous soignent aussi de {v}.',
  },
  'sign_fx_guardRetaliate': {
    AppLanguage.en:
        'While your guard holds, the enemy that hits you takes {v} damage.',
    AppLanguage.fr:
        'Tant que votre garde tient, l’ennemi qui vous frappe subit {v}\u00a0dégâts.',
  },
  'sign_fx_guardStatus': {
    AppLanguage.en:
        'Behind your guard: {c}% chance to inflict {s} on the enemy that hits you.',
    AppLanguage.fr:
        'Derrière votre garde\u00a0: {c}\u00a0% de chances d’infliger {s} à l’ennemi qui vous frappe.',
  },
  'sign_fx_mendPercent': {
    AppLanguage.en: 'Heal faces heal +{v}%.',
    AppLanguage.fr: 'Les faces Soin soignent +{v}\u00a0%.',
  },
  'sign_fx_mendParty': {
    AppLanguage.en: 'Your Heal faces also heal each companion {v}% of it.',
    AppLanguage.fr:
        'Vos faces Soin soignent aussi chaque compagnon de {v}\u00a0% du soin.',
  },
  'sign_fx_mendShield': {
    AppLanguage.en: 'Healing past full health becomes block, up to {v}.',
    AppLanguage.fr:
        'Le soin au-delà de la santé pleine devient du blocage, jusqu’à {v}.',
  },
  'sign_fx_mendCleanse': {
    AppLanguage.en: 'Heal faces lift {v} of your afflictions.',
    AppLanguage.fr: 'Les faces Soin vous libèrent de {v}\u00a0affliction(s).',
  },
  'sign_fx_manaFlat': {
    AppLanguage.en: 'Mana faces give +{v} mana.',
    AppLanguage.fr: 'Les faces Mana donnent +{v}\u00a0mana.',
  },
  'sign_fx_manaFlat_mage': {
    AppLanguage.en: 'Ink faces give +{v} ink.',
    AppLanguage.fr: 'Les faces Encre donnent +{v} d’encre.',
  },
  'sign_fx_spellDamagePercent': {
    AppLanguage.en: 'Spells deal and heal +{v}%.',
    AppLanguage.fr: 'Les sorts infligent et soignent +{v}\u00a0%.',
  },
  'sign_fx_spellDamagePercent_mage': {
    AppLanguage.en: 'Spells deal and heal +{v}%.',
    AppLanguage.fr: 'Les sorts infligent et soignent +{v}\u00a0%.',
  },
  'sign_fx_spellCostLess': {
    AppLanguage.en: 'Spells cost {v} less mana (never under 1).',
    AppLanguage.fr:
        'Les sorts coûtent {v}\u00a0mana de moins (jamais moins de 1).',
  },
  'sign_fx_spellCostLess_mage': {
    AppLanguage.en: 'Spells cost {v} less ink (never under 1).',
    AppLanguage.fr:
        'Les sorts coûtent {v} d’encre de moins (jamais moins de 1).',
  },
  'sign_fx_spellStatus': {
    AppLanguage.en: 'Spells: {c}% chance to inflict {s}.',
    AppLanguage.fr: 'Sorts\u00a0: {c}\u00a0% de chances d’infliger {s}.',
  },
  'sign_fx_spellStatus_mage': {
    AppLanguage.en: 'Spells: {c}% chance to inflict {s}.',
    AppLanguage.fr: 'Sorts\u00a0: {c}\u00a0% de chances d’infliger {s}.',
  },
  'sign_fx_maxHealth': {
    AppLanguage.en: '+{v} max health in fights.',
    AppLanguage.fr: '+{v} de santé maximale en combat.',
  },
  'sign_fx_armor': {
    AppLanguage.en: '+{v} armour.',
    AppLanguage.fr: '+{v} d’armure.',
  },
  'sign_fx_critChance': {
    AppLanguage.en: '+{v}% chance of a critical hit.',
    AppLanguage.fr: '+{v}\u00a0% de chances de coup critique.',
  },
  'sign_fx_dodgeChance': {
    AppLanguage.en: '+{v}% chance to dodge.',
    AppLanguage.fr: '+{v}\u00a0% de chances d’esquive.',
  },
  'sign_fx_blockChance': {
    AppLanguage.en: '+{v}% chance to block a blow (it loses half).',
    AppLanguage.fr:
        '+{v}\u00a0% de chances de bloquer un coup (il perd la moitié).',
  },
  'sign_fx_lifestealPercent': {
    AppLanguage.en: 'Your hits heal you {v}% of their damage.',
    AppLanguage.fr: 'Vos coups vous soignent de {v}\u00a0% de leurs dégâts.',
  },
  'sign_fx_thorns': {
    AppLanguage.en: 'An enemy whose hit lands takes {v} damage back.',
    AppLanguage.fr:
        'Un ennemi dont le coup porte subit {v}\u00a0dégâts en retour.',
  },
  'sign_fx_thornsPercent': {
    AppLanguage.en: 'An enemy whose hit lands takes {v}% of it back.',
    AppLanguage.fr:
        'Un ennemi dont le coup porte en subit {v}\u00a0% en retour.',
  },
  'sign_fx_manaOnHit': {
    AppLanguage.en: 'Each hit you land gives {v} mana.',
    AppLanguage.fr: 'Chaque coup que vous portez donne {v}\u00a0mana.',
  },
  'sign_fx_manaOnHit_mage': {
    AppLanguage.en: 'Each hit you land gives {v} ink.',
    AppLanguage.fr: 'Chaque coup que vous portez donne {v} d’encre.',
  },
  'sign_fx_maxMana': {
    AppLanguage.en: '+{v} max mana in fights.',
    AppLanguage.fr: '+{v} de mana maximal en combat.',
  },
  'sign_fx_maxMana_mage': {
    AppLanguage.en: '+{v} max ink in fights.',
    AppLanguage.fr: '+{v} d’encre maximale en combat.',
  },
  'sign_fx_secondWind': {
    AppLanguage.en: 'Once a fight, a killing blow leaves you at 1 health.',
    AppLanguage.fr:
        'Une fois par combat, un coup fatal vous laisse à 1\u00a0point de vie.',
  },
  'sign_fx_potionBonus': {
    AppLanguage.en: 'Potions heal {v} more.',
    AppLanguage.fr: 'Les potions soignent {v} de plus.',
  },
  'sign_fx_goldPercent': {
    AppLanguage.en: '+{v}% gold from fights.',
    AppLanguage.fr: '+{v}\u00a0% d’or gagné en combat.',
  },
  'sign_fx_xpPercent': {
    AppLanguage.en: '+{v}% XP from fights.',
    AppLanguage.fr: '+{v}\u00a0% d’XP gagnée en combat.',
  },
  'sign_fx_allyDamagePercent': {
    AppLanguage.en: 'Companions deal +{v}% damage.',
    AppLanguage.fr: 'Les compagnons infligent +{v}\u00a0% de dégâts.',
  },
  'sign_fx_stat': {
    AppLanguage.en: '+{v} {stat} in fights.',
    AppLanguage.fr: '+{v} en {stat} en combat.',
  },
  'sign_fx_partyStartBlock': {
    AppLanguage.en: 'The whole party starts each fight with {v} block.',
    AppLanguage.fr:
        'Tout le groupe commence chaque combat avec {v} de blocage.',
  },
  'sign_fx_startMomentum': {
    AppLanguage.en: 'Start each fight with {v} momentum.',
    AppLanguage.fr: 'Commencez chaque combat avec {v} d’élan.',
  },
  'sign_fx_lowHealthDamagePercent': {
    AppLanguage.en: '+{v}% damage while under 35% health.',
    AppLanguage.fr: '+{v}\u00a0% de dégâts sous 35\u00a0% de santé.',
  },
  'sign_fx_killHeal': {
    AppLanguage.en: 'Recover {v} health when an enemy falls.',
    AppLanguage.fr: 'Récupérez {v}\u00a0PV quand un ennemi tombe.',
  },
  'sign_fx_afterFightHealPercent': {
    AppLanguage.en: 'After a won fight, the party heals {v}% of max health.',
    AppLanguage.fr:
        'Après un combat gagné, le groupe récupère {v}\u00a0% de sa santé maximale.',
  },
  'sign_fx_firstRoundDamagePercent': {
    AppLanguage.en: '+{v}% damage in the first round.',
    AppLanguage.fr: '+{v}\u00a0% de dégâts au premier tour.',
  },
  'sign_fx_partyMaxHealthPercent': {
    AppLanguage.en: 'The whole party has +{v}% max health in fights.',
    AppLanguage.fr: 'Tout le groupe a +{v}\u00a0% de santé maximale en combat.',
  },
  'sign_fx_shipHullPercent': {
    AppLanguage.en: 'The Rusty Eel has +{v}% hull in sea battles.',
    AppLanguage.fr: 'Le Rusty Eel a +{v}\u00a0% de coque en bataille navale.',
  },
  'sign_fx_shipGunPercent': {
    AppLanguage.en: 'The Eel’s guns deal +{v}% damage.',
    AppLanguage.fr: 'Les canons de l’Eel infligent +{v}\u00a0% de dégâts.',
  },
  'sign_fx_voyageCalm': {
    AppLanguage.en: 'Each bad day at sea: {v}% chance it passes you by.',
    AppLanguage.fr:
        'Chaque mauvais jour en mer\u00a0: {v}\u00a0% de chances qu’il vous épargne.',
  },
  'sign_fx_writFace': {
    AppLanguage.en: 'Writ face: cancels {v} enemy attack on you each fight.',
    AppLanguage.fr:
        'Face Mandat : annule {v} attaque ennemie contre vous par combat.',
  },
  'sign_fx_intentLookahead': {
    AppLanguage.en:
        'Open Eyes: you see each enemy’s intent {v} round further, and the tear’s things cannot ambush the party.',
    AppLanguage.fr:
        'Yeux ouverts : vous voyez l’intention de chaque ennemi {v} tour plus tôt, et les choses de la déchirure ne peuvent pas surprendre le groupe.',
  },
  'sign_fx_compactEdge': {
    AppLanguage.en: 'Compact edge: breaks {v} enemy guard outright each fight.',
    AppLanguage.fr: 'Fil du Pacte : brise net {v} garde ennemie par combat.',
  },
  'sign_fx_crowsPrice': {
    AppLanguage.en:
        'Crow’s Price: each hit you land steals {v} gold (10 hits a fight at most).',
    AppLanguage.fr:
        'Prix de la Corneille : chaque coup que vous portez vole {v} pièces d’or (10 coups par combat au plus).',
  },
  'sign_fx_emberFace': {
    AppLanguage.en: 'Ember face: lifts {v} Curse from your die each fight.',
    AppLanguage.fr:
        'Face Braise : lève {v} malédiction de votre dé par combat.',
  },
  'sign_fx_poisonExtraTurns': {
    AppLanguage.en: 'Poison you inflict lasts {v} more turn.',
    AppLanguage.fr: 'Le poison que vous infligez dure {v} tour de plus.',
  },
  'sign_curse_enemyDamagePercent': {
    AppLanguage.en:
        'Pact: enemies deal +{v}% damage for the next {n} fights, then the gift.',
    AppLanguage.fr:
        'Pacte\u00a0: les ennemis infligent +{v}\u00a0% de dégâts pendant les {n}\u00a0prochains combats, puis vient le don.',
  },
  'sign_curse_startHealthPercentLoss': {
    AppLanguage.en:
        'Pact: start each of the next {n} fights {v}% down, then the gift.',
    AppLanguage.fr:
        'Pacte\u00a0: commencez les {n}\u00a0prochains combats avec {v}\u00a0% de santé en moins, puis vient le don.',
  },
  'sign_curse_goldPercentLoss': {
    AppLanguage.en: 'Pact: the next {n} fights pay {v}% less, then the gift.',
    AppLanguage.fr:
        'Pacte\u00a0: les {n}\u00a0prochains combats rapportent {v}\u00a0% d’or en moins, puis vient le don.',
  },
  // The fight log, when a sign acts.
  'sign_log_status': {
    AppLanguage.en: '{sign}: {line}',
    AppLanguage.fr: '{sign}\u00a0: {line}',
  },
  'sign_log_retaliate': {
    AppLanguage.en: '{sign}: {name} takes {n} damage from your guard.',
    AppLanguage.fr:
        '{sign}\u00a0: {name} subit {n}\u00a0dégâts de votre garde.',
  },
  'sign_log_kill_heal': {
    AppLanguage.en: 'Your signs feed on the fall: you recover {n} HP.',
    AppLanguage.fr:
        'Vos Signes se nourrissent de la chute\u00a0: vous récupérez {n}\u00a0PV.',
  },
  'sign_log_guard_heal': {
    AppLanguage.en: 'The sign on your guard heals you {n} HP.',
    AppLanguage.fr: 'Le Signe de votre garde vous soigne de {n}\u00a0PV.',
  },
  'sign_log_mend_party': {
    AppLanguage.en: 'Your mending reaches the party: +{n} HP each.',
    AppLanguage.fr: 'Votre soin gagne le groupe\u00a0: +{n}\u00a0PV chacun.',
  },
  'sign_log_mend_shield': {
    AppLanguage.en: 'The healing spills over into {n} block.',
    AppLanguage.fr: 'Le soin déborde en {n} de blocage.',
  },
  'sign_log_cleanse': {
    AppLanguage.en: 'Your sign lifts an affliction from you.',
    AppLanguage.fr: 'Votre Signe vous libère d’une affliction.',
  },
  'sign_log_vow_silent': {
    AppLanguage.en: 'A vow is silent: your alignment is below 0.',
    AppLanguage.fr: 'Un vœu se tait\u00a0: votre alignement est sous 0.',
  },
  'sign_log_pact': {
    AppLanguage.en: 'A pact still binds you: {n} fight(s) before its gift.',
    AppLanguage.fr:
        'Un pacte vous lie encore\u00a0: {n}\u00a0combat(s) avant son don.',
  },
  'sign_log_start_block': {
    AppLanguage.en: 'Your signs: the party starts behind {n} block.',
    AppLanguage.fr:
        'Vos Signes\u00a0: le groupe commence derrière {n} de blocage.',
  },
  'sign_log_start_curse': {
    AppLanguage.en: 'A pact takes {n} HP before the fight begins.',
    AppLanguage.fr: 'Un pacte vous prend {n}\u00a0PV avant le combat.',
  },
  'sign_log_after_fight': {
    AppLanguage.en: 'Your signs: the party recovers {n}% of its health.',
    AppLanguage.fr:
        'Vos Signes\u00a0: le groupe récupère {n}\u00a0% de sa santé.',
  },
  'sign_log_offer': {
    AppLanguage.en: 'A boss beaten: the clans come to you with an offer.',
    AppLanguage.fr:
        'Un boss vaincu\u00a0: les clans viennent à vous avec une offre.',
  },
  'sign_log_titan_blood': {
    AppLanguage.en: 'A drop of Titan’s Blood!',
    AppLanguage.fr: 'Une goutte de Sang de Titan\u00a0!',
  },
  'ship_log_calm_sign': {
    AppLanguage.en: 'A sign keeps {n} bad day(s) at sea off the Eel',
    AppLanguage.fr: 'Un Signe épargne à l’Eel {n}\u00a0mauvais jour(s) en mer',
  },
  'signs_lost_label': {
    AppLanguage.en: 'Signs Lost',
    AppLanguage.fr: 'Signes perdus',
  },
  'patrons_section': {
    AppLanguage.en: 'Clans',
    AppLanguage.fr: 'Clans',
  },
  'patrons_none_met': {
    AppLanguage.en: 'No one has offered you a sign yet.',
    AppLanguage.fr: 'Personne ne vous a encore offert de Signe.',
  },
  'patron_favour': {
    AppLanguage.en: 'Favour {n} · level {l}',
    AppLanguage.fr: 'Faveur {n} · niveau {l}',
  },
  'patron_kind_clan': {AppLanguage.en: 'Clan', AppLanguage.fr: 'Clan'},
  'patron_kind_tribe': {AppLanguage.en: 'Tribe', AppLanguage.fr: 'Tribu'},
  'patron_kind_otherworld': {
    AppLanguage.en: 'Otherworld',
    AppLanguage.fr: 'Outre-monde',
  },
  'patron_closed_life': {
    AppLanguage.en: 'Closed to you this life',
    AppLanguage.fr: 'Fermé pour vous dans cette vie',
  },
  'tut_signs_title': {
    AppLanguage.en: 'Offers from the clans',
    AppLanguage.fr: 'Les offres des clans',
  },
  'tut_signs_1': {
    AppLanguage.en:
        'At each level, boss and chapter, three suitors from different factions come to you, each with one gift: a skill, a sign, an object or a title. Take one.',
    AppLanguage.fr:
        'À chaque niveau, boss et chapitre, trois prétendants de factions différentes viennent à vous, chacun avec un don\u00a0: une compétence, un Signe, un objet ou un titre. Prenez-en un.',
  },
  'tut_signs_2': {
    AppLanguage.en:
        'Each card says what its gift does and the standing it moves: the faction you take rises, its allies a little, and its rivals hold it against you.',
    AppLanguage.fr:
        'Chaque carte dit ce que fait son don et la réputation qu’il déplace\u00a0: la faction choisie monte, ses alliés un peu, et ses rivaux vous en tiennent rigueur.',
  },
  'tut_signs_3': {
    AppLanguage.en:
        'Signs hold one each in strike, guard, mend and spell; rarer ones are stronger, and Titan’s Blood raises one a level. Death takes them all; the patrons remember your favour.',
    AppLanguage.fr:
        'Les Signes de frappe, de garde, de soin et de sort en tiennent un chacun\u00a0; les plus rares sont plus forts, et le Sang de Titan en élève un d’un niveau. La mort les emporte tous\u00a0; les protecteurs se souviennent de votre faveur.',
  },
  'tut_signs_3_mage': {
    AppLanguage.en:
        'Signs hold one each in strike, guard, mend and spell; rarer ones are stronger, and Titan’s Blood raises one a level. Death takes them all; the patrons remember your favour.',
    AppLanguage.fr:
        'Les Signes de frappe, de garde, de soin et de sort en tiennent un chacun\u00a0; les plus rares sont plus forts, et le Sang de Titan en élève un d’un niveau. La mort les emporte tous\u00a0; les protecteurs se souviennent de votre faveur.',
  },
  'debug_titan_blood': {
    AppLanguage.en: '+1 Titan’s Blood',
    AppLanguage.fr: '+1 Sang de Titan',
  }, // Clans (v1.193): standing, marks, relations and the Edit Mode screen.
  'standing_tier_hunted': {
    AppLanguage.en: 'Hunted',
    AppLanguage.fr: 'Traque',
  },
  'standing_tier_hostile': {
    AppLanguage.en: 'Hostile',
    AppLanguage.fr: 'Hostilité',
  },
  'standing_tier_resented': {
    AppLanguage.en: 'Resented',
    AppLanguage.fr: 'Rancune',
  },
  'standing_tier_unfriendly': {
    AppLanguage.en: 'Unfriendly',
    AppLanguage.fr: 'Froideur',
  },
  'standing_tier_wary': {AppLanguage.en: 'Wary', AppLanguage.fr: 'Méfiance'},
  'standing_tier_unknown': {
    AppLanguage.en: 'Unknown',
    AppLanguage.fr: 'Anonymat',
  },
  'standing_tier_known': {AppLanguage.en: 'Known', AppLanguage.fr: 'Estime'},
  'standing_tier_friendly': {
    AppLanguage.en: 'Friendly',
    AppLanguage.fr: 'Cordialité',
  },
  'standing_tier_friend': {AppLanguage.en: 'Friend', AppLanguage.fr: 'Amitié'},
  'standing_tier_trusted': {
    AppLanguage.en: 'Trusted',
    AppLanguage.fr: 'Confiance',
  },
  'standing_tier_sworn': {AppLanguage.en: 'Sworn', AppLanguage.fr: 'Serment'},
  'subclan_mark_none': {
    AppLanguage.en: 'No mark',
    AppLanguage.fr: 'Aucune marque',
  },
  'subclan_mark_friend': {
    AppLanguage.en: 'Friend',
    AppLanguage.fr: 'Amitié',
  },
  'subclan_mark_foe': {AppLanguage.en: 'Foe', AppLanguage.fr: 'Inimitié'},
  'standing_cause_offer': {
    AppLanguage.en: 'Offer accepted',
    AppLanguage.fr: 'Offre acceptée',
  },
  'standing_cause_quest': {AppLanguage.en: 'Quest', AppLanguage.fr: 'Quête'},
  'standing_cause_chapter': {
    AppLanguage.en: 'Chapter’s end',
    AppLanguage.fr: 'Fin de chapitre',
  },
  'standing_cause_favour': {
    AppLanguage.en: 'Favour',
    AppLanguage.fr: 'Service rendu',
  },
  'standing_cause_intrigue': {
    AppLanguage.en: 'Intrigue',
    AppLanguage.fr: 'Intrigue',
  },
  'standing_cause_sea': {AppLanguage.en: 'Sea', AppLanguage.fr: 'Mer'},
  'standing_cause_story': {
    AppLanguage.en: 'Story',
    AppLanguage.fr: 'Histoire',
  },
  'standing_cause_boss': {
    AppLanguage.en: 'Boss beaten',
    AppLanguage.fr: 'Boss vaincu',
  },
  'standing_cause_patron': {
    AppLanguage.en: 'Patron’s favour',
    AppLanguage.fr: 'Faveur du patron',
  },
  'level_up_patron_line': {
    AppLanguage.en: '{clan}’s favour: {gains}',
    AppLanguage.fr: 'Faveur de {clan}\u00a0: {gains}',
  },
  'patron_max_health': {
    AppLanguage.en: '+{n} max health',
    AppLanguage.fr: '+{n} vie max',
  },
  'standing_cause_level': {
    AppLanguage.en: 'Level up',
    AppLanguage.fr: 'Niveau gagné',
  },
  'standing_cause_edit': {
    AppLanguage.en: 'Edit Mode',
    AppLanguage.fr: 'Mode édition',
  },
  'standing_cause_loyalty': {
    AppLanguage.en: 'Loyalty’s price',
    AppLanguage.fr: 'Le prix de la loyauté',
  },
  'standing_cause_territory': {
    AppLanguage.en: 'Territory',
    AppLanguage.fr: 'Territoire',
  },
  'standing_cause_mercy': {
    AppLanguage.en: 'Mercy for a hunter',
    AppLanguage.fr: 'Clémence envers un chasseur',
  },
  'standing_cause_no_mercy': {
    AppLanguage.en: 'No mercy for a hunter',
    AppLanguage.fr: 'Pas de clémence envers un chasseur',
  },
  'standing_cause_sworn_cap': {
    AppLanguage.en: 'The banner’s limit',
    AppLanguage.fr: 'Limite du serment',
  },
  'intrigue_stage_clue': {AppLanguage.en: 'Clue', AppLanguage.fr: 'Indice'},
  'intrigue_stage_hook': {AppLanguage.en: 'Hook', AppLanguage.fr: 'Accroche'},
  'intrigue_stage_turn': {AppLanguage.en: 'Turn', AppLanguage.fr: 'Tournant'},
  'intrigue_stage_reveal': {
    AppLanguage.en: 'Reveal',
    AppLanguage.fr: 'Révélation',
  },
  'intrigue_stage_crisis': {
    AppLanguage.en: 'Crisis',
    AppLanguage.fr: 'Crise',
  },
  'intrigue_stage_choice': {
    AppLanguage.en: 'Choice',
    AppLanguage.fr: 'Choix',
  },
  'clans_title': {
    AppLanguage.en: 'Clans & Politics',
    AppLanguage.fr: 'Clans et politique',
  },
  'clans_shops_label': {
    AppLanguage.en: 'Their shops:',
    AppLanguage.fr: 'Leurs boutiques\u00a0:',
  },
  'clans_title_play': {
    AppLanguage.en: 'Clans',
    AppLanguage.fr: 'Clans',
  },
  'clans_intrigues_none_play': {
    AppLanguage.en:
        'No intrigue has reached you yet. Keep your ears open on the road.',
    AppLanguage.fr:
        'Aucune intrigue ne vous est encore parvenue. Gardez l’oreille ouverte sur la route.',
  },
  'clans_intrigue_next': {
    AppLanguage.en: 'What comes next · chapter {c}',
    AppLanguage.fr: 'La suite · chapitre {c}',
  },
  'clans_intrigue_next_unknown': {
    AppLanguage.en: 'What comes next is still hidden',
    AppLanguage.fr: 'La suite est encore cachée',
  },
  'clans_tab_standing': {
    AppLanguage.en: 'Standing',
    AppLanguage.fr: 'Réputation',
  },
  'clans_tab_politics': {
    AppLanguage.en: 'Politics',
    AppLanguage.fr: 'Politique',
  },
  'clans_tab_evolution': {
    AppLanguage.en: 'Evolution',
    AppLanguage.fr: 'Évolution',
  },
  'clans_tab_intrigues': {
    AppLanguage.en: 'Intrigues',
    AppLanguage.fr: 'Intrigues',
  },
  'clans_section_hint': {
    AppLanguage.en: 'Where you stand with the coast.',
    AppLanguage.fr: 'Où vous en êtes avec la côte.',
  },
  'clans_tribes_label': {AppLanguage.en: 'Tribes', AppLanguage.fr: 'Tribus'},
  'clans_sworn_marker': {
    AppLanguage.en: 'Sworn: their banner hangs in your Loft',
    AppLanguage.fr: 'Serment\u00a0: leur bannière pend dans votre grenier',
  },
  'clans_edit_hint': {
    AppLanguage.en:
        'Slide to set a standing (no ripple); tap a sub-clan’s square to change its mark.',
    AppLanguage.fr:
        'Faites glisser pour fixer une réputation (sans contrecoup)\u00a0; touchez le carré d’un sous-clan pour changer sa marque.',
  },
  'clans_reset_done': {
    AppLanguage.en: 'The coast stands as the story opens.',
    AppLanguage.fr: 'La côte est telle qu’au début de l’histoire.',
  },
  'clans_alignment_title': {
    AppLanguage.en: 'The Choir and the Pit',
    AppLanguage.fr: 'Le Chœur et la Fosse',
  },
  'clans_vows_state': {
    AppLanguage.en: 'Vows held: {n} · silent: {s}',
    AppLanguage.fr: 'Vœux tenus\u00a0: {n} · silencieux\u00a0: {s}',
  },
  'clans_pacts_state': {
    AppLanguage.en: 'Pacts held: {n} · still binding: {r}',
    AppLanguage.fr: 'Pactes tenus\u00a0: {n} · encore actifs\u00a0: {r}',
  },
  'clans_otherworld_claim': {
    AppLanguage.en: 'Claimed this life: {name}. The other will not come.',
    AppLanguage.fr:
        'A réclamé cette vie\u00a0: {name}. L’autre ne viendra pas.',
  },
  'clans_otherworld_open': {
    AppLanguage.en: 'Neither has claimed this life.',
    AppLanguage.fr: 'Aucun des deux n’a réclamé cette vie.',
  },
  'clans_matrix_hint': {
    AppLanguage.en: 'Tap a cell for the reason.',
    AppLanguage.fr: 'Touchez une case pour en connaître la raison.',
  },
  'clans_chapter_label': {
    AppLanguage.en: 'Relations in chapter {n}',
    AppLanguage.fr: 'Les relations au chapitre {n}',
  },
  'clans_chapter_now': {
    AppLanguage.en: 'Relations now',
    AppLanguage.fr: 'Les relations aujourd’hui',
  },
  'clans_history_title': {
    AppLanguage.en: 'Six hundred years in one line',
    AppLanguage.fr: 'Six cents ans en une ligne',
  },
  'clans_pair_title': {
    AppLanguage.en: '{a} and {b}',
    AppLanguage.fr: '{a} et {b}',
  },
  'clans_pair_moved': {
    AppLanguage.en: 'Chapter {c}, day {d}: {from} → {to} ({cause})',
    AppLanguage.fr: 'Chapitre {c}, jour {d}\u00a0: {from} → {to} ({cause})',
  },
  'clans_shift_down': {
    AppLanguage.en: 'One step worse',
    AppLanguage.fr: 'Un cran plus bas',
  },
  'clans_shift_up': {
    AppLanguage.en: 'One step better',
    AppLanguage.fr: 'Un cran plus haut',
  },
  'clans_evolution_empty': {
    AppLanguage.en: 'Nothing has moved yet.',
    AppLanguage.fr: 'Rien n’a encore bougé.',
  },
  'clans_log_title': {
    AppLanguage.en: 'The log, newest first',
    AppLanguage.fr: 'Le journal, du plus récent au plus ancien',
  },
  'clans_log_when': {
    AppLanguage.en: 'Ch. {c} · day {d}',
    AppLanguage.fr: 'Ch. {c} · jour {d}',
  },
  'clans_log_swore': {
    AppLanguage.en: 'Sworn: {name}',
    AppLanguage.fr: 'Serment\u00a0: {name}',
  },
  'clans_log_released': {
    AppLanguage.en: 'Oath released: {name}',
    AppLanguage.fr: 'Serment rompu\u00a0: {name}',
  },
  'clans_chart_start': {AppLanguage.en: 'Start', AppLanguage.fr: 'Début'},
  'clans_chart_tick': {
    AppLanguage.en: 'Ch{c}·D{d}',
    AppLanguage.fr: 'Ch{c}·J{d}',
  },
  'clans_subclans_label': {
    AppLanguage.en: 'Sub-clans',
    AppLanguage.fr: 'Sous-clans',
  },
  'clans_relations_log_title': {
    AppLanguage.en: 'Relations that moved',
    AppLanguage.fr: 'Relations qui ont changé',
  },
  'clans_intrigue_not_started': {
    AppLanguage.en: 'Not started',
    AppLanguage.fr: 'Pas commencée',
  },
  'clans_intrigue_stage': {
    AppLanguage.en: 'Stage {n} of 6: {stage}',
    AppLanguage.fr: 'Étape {n} sur 6\u00a0: {stage}',
  },
  'clans_intrigue_outcomes': {
    AppLanguage.en: 'Outcomes',
    AppLanguage.fr: 'Issues',
  },
  'clans_intrigue_chosen': {
    AppLanguage.en: 'Chosen',
    AppLanguage.fr: 'Choisie',
  },
  'clans_intrigue_chapter': {
    AppLanguage.en: 'Ch. {c}',
    AppLanguage.fr: 'Ch. {c}',
  },
  'intrigue_companion_leaves': {
    AppLanguage.en: '{name} leaves',
    AppLanguage.fr: '{name} quitte le groupe',
  },
  'intrigue_companion_disapproves': {
    AppLanguage.en: '{name} disapproves',
    AppLanguage.fr: '{name} désapprouve',
  },
  'intrigue_companion_approves': {
    AppLanguage.en: '{name} approves',
    AppLanguage.fr: '{name} approuve',
  },
  'intrigue_title_effect': {
    AppLanguage.en: 'Title: {name}',
    AppLanguage.fr: 'Titre\u00a0: {name}',
  },
  'clans_none': {
    AppLanguage.en: 'No clan data yet.',
    AppLanguage.fr: 'Pas encore de données de clans.',
  },
  'offer_title': {
    AppLanguage.en: 'The clans come to you',
    AppLanguage.fr: 'Les clans viennent à vous',
  },
  'chest_skip_hint': {
    AppLanguage.en: 'Tap to skip',
    AppLanguage.fr: 'Toucher pour passer',
  },
  'offer_select_hint': {
    AppLanguage.en: 'Touch a card or a row to read its gift and its clan.',
    AppLanguage.fr:
        'Touchez une carte ou une ligne pour lire son don et son clan.',
  },
  'offer_pending': {
    AppLanguage.en: '{n} waiting',
    AppLanguage.fr: '{n}\u00a0en attente',
  },
  'offer_take_named': {
    AppLanguage.en: 'Take {gift} from {clan}',
    AppLanguage.fr: 'Prendre {gift} — {clan}',
  },
  'offer_raises_header': {
    AppLanguage.en: 'RAISES WHAT YOU HAVE',
    AppLanguage.fr: 'AMÉLIORE CE QUE VOUS AVEZ',
  },
  'offer_raises_line': {
    AppLanguage.en: 'Raises something you already have.',
    AppLanguage.fr: 'Améliore ce que vous avez déjà.',
  },
  'offer_take_button': {
    AppLanguage.en: 'Take this gift',
    AppLanguage.fr: 'Prendre ce don',
  },
  'offer_confirm_title': {
    AppLanguage.en: 'Take {gift}?',
    AppLanguage.fr: 'Prendre {gift}\u00a0?',
  },
  'offer_confirm_from': {
    AppLanguage.en: 'Offered by: {who}',
    AppLanguage.fr: 'Offert par\u00a0: {who}',
  },
  'offer_confirm_accept': {
    AppLanguage.en: 'Accept',
    AppLanguage.fr: 'Accepter',
  },
  'offer_confirm_back': {
    AppLanguage.en: 'Back',
    AppLanguage.fr: 'Retour',
  },
  // A specialisation or a Sworn boon offered alone (Wave 1, proposal 3):
  // yes (offer_confirm_accept), or the usual three cards instead.
  'offer_solo_title': {
    AppLanguage.en: 'A gift, offered alone',
    AppLanguage.fr: 'Un don, offert seul',
  },
  'offer_solo_decline': {
    AppLanguage.en: 'Not now',
    AppLanguage.fr: 'Plus tard',
  },
  'offer_solo_note': {
    AppLanguage.en: 'Not now is not never. The gift may come again later.',
    AppLanguage.fr: 'Plus tard n’est pas jamais. Le don pourra revenir.',
  },
  'offer_no_standing': {
    AppLanguage.en: 'No faction: standing doesn’t move.',
    AppLanguage.fr: 'Sans faction\u00a0: la réputation ne bouge pas.',
  },
  'clans_compass_title': {
    AppLanguage.en: 'The clans of the coast',
    AppLanguage.fr: 'Les clans de la côte',
  },
  'clans_compass_hint': {
    AppLanguage.en:
        'Friends sit side by side, blood feuds face each other. The number is where you stand. Tap a clan for its lines.',
    AppLanguage.fr:
        'Les amis sont côte à côte, les vendettas face à face. Le chiffre est votre réputation. Touchez un clan pour ses liens.',
  },
  'clans_compass_friends': {AppLanguage.en: 'Friends', AppLanguage.fr: 'Amis'},
  'clans_compass_foes': {AppLanguage.en: 'Foes', AppLanguage.fr: 'Ennemis'},
  'radar_axis_might': {AppLanguage.en: 'Might', AppLanguage.fr: 'Force'},
  'radar_axis_guard': {AppLanguage.en: 'Guard', AppLanguage.fr: 'Garde'},
  'radar_axis_mending': {AppLanguage.en: 'Mending', AppLanguage.fr: 'Soin'},
  'radar_axis_arcana': {AppLanguage.en: 'Arcana', AppLanguage.fr: 'Arcane'},
  'radar_axis_fortune': {AppLanguage.en: 'Fortune', AppLanguage.fr: 'Fortune'},
  'offer_stands_for': {AppLanguage.en: 'Stands for', AppLanguage.fr: 'Défend'},
  'offer_align_good': {
    AppLanguage.en: 'toward Good',
    AppLanguage.fr: 'vers le Bon',
  },
  'offer_align_evil': {
    AppLanguage.en: 'toward Evil',
    AppLanguage.fr: 'vers le Mauvais',
  },
  'offer_align_none': {
    AppLanguage.en: 'no change',
    AppLanguage.fr: 'inchangé',
  },
  'offer_none_to_come': {
    AppLanguage.en: 'Nobody can come to you yet.',
    AppLanguage.fr: 'Personne ne peut encore venir à vous.',
  },
  'offer_source_level': {
    AppLanguage.en: 'A level reached',
    AppLanguage.fr: 'Un niveau atteint',
  },
  'offer_source_boss': {
    AppLanguage.en: 'A boss beaten',
    AppLanguage.fr: 'Un boss vaincu',
  },
  'offer_source_chapter': {
    AppLanguage.en: 'Chapter {n} begins',
    AppLanguage.fr: 'Le chapitre {n} commence',
  },
  'offer_source_tome': {
    AppLanguage.en: 'A Tome of Mastery read',
    AppLanguage.fr: 'Un Tome de maîtrise lu',
  },
  'offer_source_quest': {
    AppLanguage.en: 'A quest step',
    AppLanguage.fr: 'Une étape de quête',
  },
  'offer_source_intrigue': {
    AppLanguage.en: 'An intrigue comes to a head',
    AppLanguage.fr: 'Une intrigue se dénoue',
  },
  'offer_source_start': {
    AppLanguage.en: 'Your first steps',
    AppLanguage.fr: 'Vos premiers pas',
  },
  'offer_source_migrated': {
    AppLanguage.en: 'From the points you had not spent',
    AppLanguage.fr: 'Des points que vous n’aviez pas dépensés',
  },
  'offer_source_edit': {
    AppLanguage.en: 'Edit Mode',
    AppLanguage.fr: 'Mode Édition',
  },
  'offer_gift_skill': {
    AppLanguage.en: 'Skill',
    AppLanguage.fr: 'Compétence',
  },
  'offer_gift_fusion': {
    AppLanguage.en: 'Fusion',
    AppLanguage.fr: 'Fusion',
  },
  'offer_gift_ascension': {
    AppLanguage.en: 'Ascension',
    AppLanguage.fr: 'Ascension',
  },
  'offer_gift_subclan': {
    AppLanguage.en: 'Sub-clan',
    AppLanguage.fr: 'Sous-clan',
  },
  'offer_gift_secret': {AppLanguage.en: 'Secret', AppLanguage.fr: 'Secret'},
  'offer_secret_line': {
    AppLanguage.en: 'Taught only to those who did what you did.',
    AppLanguage.fr:
        'Enseigné seulement à ceux qui ont fait ce que vous avez fait.',
  },
  'offer_fusion_line': {
    AppLanguage.en: 'Two clans, one skill: {a} and {b}, offered with {clan}.',
    AppLanguage.fr:
        'Deux clans, une compétence\u00a0: {a} et {b}, proposée avec {clan}.',
  },
  'offer_ascension_line': {
    AppLanguage.en: 'Raises {skill} to its ascended form.',
    AppLanguage.fr: 'Élève {skill} à sa forme supérieure.',
  },
  'offer_gift_sign': {
    AppLanguage.en: 'Sign',
    AppLanguage.fr: 'Signe',
  },
  'offer_gift_object': {
    AppLanguage.en: 'Object',
    AppLanguage.fr: 'Objet',
  },
  'offer_gift_title': {
    AppLanguage.en: 'Title',
    AppLanguage.fr: 'Titre',
  },
  'offer_gift_sworn': {
    AppLanguage.en: 'Sworn boon',
    AppLanguage.fr: 'Don du serment',
  },
  'offer_gift_perk': {
    AppLanguage.en: 'Perk',
    AppLanguage.fr: 'Atout',
  },
  'offer_gift_spec': {
    AppLanguage.en: 'Specialisation',
    AppLanguage.fr: 'Spécialisation',
  },
  // A clan's die (clan_dice.dart, v1.676).
  'offer_gift_die': {
    AppLanguage.en: 'Clan die',
    AppLanguage.fr: 'Dé de clan',
  },
  'clan_die_gift_title': {
    AppLanguage.en: "{clan}'s gift",
    AppLanguage.fr: 'Don — {clan}',
  },
  'clan_die_resonance_lit': {
    AppLanguage.en: 'Resonance: +{n} to faces up to {max}',
    AppLanguage.fr: "Résonance\u00a0: +{n} aux faces jusqu’à {max}",
  },
  'clan_die_resonance_main': {
    AppLanguage.en: 'Resonance asleep: {clan} is not your main clan',
    AppLanguage.fr:
        "Résonance endormie\u00a0: {clan} n’est pas votre clan principal",
  },
  'clan_die_resonance_standing': {
    AppLanguage.en: 'Resonance asleep: stand Friend or better with {clan}',
    AppLanguage.fr: 'Résonance endormie\u00a0: soyez au moins Ami de {clan}',
  },
  'resonance_lit_tip': {
    AppLanguage.en:
        "Resonance lit: this clan die's small faces count one more.",
    AppLanguage.fr:
        'Résonance allumée\u00a0: les petites faces de ce dé de clan comptent un de plus.',
  },
  'resonance_asleep_tip': {
    AppLanguage.en: 'Resonance asleep: see the dice bag for why.',
    AppLanguage.fr:
        'Résonance endormie\u00a0: voyez le sac de dés pour savoir pourquoi.',
  },
  'offer_die_note': {
    AppLanguage.en:
        'Given once. While this clan is your main clan and you stand Friend or better, its small faces (1 to 3) count one more.',
    AppLanguage.fr:
        'Offert une seule fois. Tant que ce clan est votre clan principal et que vous êtes au moins Ami, ses petites faces (de 1 à 3) comptent un de plus.',
  },
  'offer_sworn_note': {
    AppLanguage.en:
        'Given once, to the one sworn to them. It holds while you stay sworn.',
    AppLanguage.fr:
        'Donné une seule fois, à qui leur est juré. Il tient tant que vous le restez.',
  },
  'offer_wayfarer_name': {
    AppLanguage.en: 'The Wayfarer',
    AppLanguage.fr: 'Le Voyageur',
  },
  'offer_wayfarer_intro': {
    AppLanguage.en: 'A traveller with no banner falls in step beside you.',
    AppLanguage.fr: 'Un voyageur sans bannière se met à marcher à votre pas.',
  },
  'offer_wayfarer_greeting_0': {
    AppLanguage.en: 'No banner, no price. Take what helps.',
    AppLanguage.fr: 'Ni bannière ni prix. Prenez ce qui vous aide.',
  },
  'offer_wayfarer_greeting_1': {
    AppLanguage.en: 'The road teaches what the clans won’t.',
    AppLanguage.fr: 'La route enseigne ce que les clans taisent.',
  },
  'offer_wayfarer_greeting_2': {
    AppLanguage.en: 'I owe nobody on this coast. Neither do you, for this.',
    AppLanguage.fr:
        'Je ne dois rien à personne sur cette côte. Vous non plus, pour ceci.',
  },
  'offer_wayfarer_greeting_3': {
    AppLanguage.en: 'A small thing, freely given.',
    AppLanguage.fr: 'Une petite chose, donnée sans condition.',
  },
  'offers_section': {
    AppLanguage.en: 'Offers',
    AppLanguage.fr: 'Offres',
  },
  'offers_where_from': {
    AppLanguage.en:
        'Each level, boss beaten, chapter and Tome of Mastery brings an offer.',
    AppLanguage.fr:
        'Chaque niveau, boss vaincu, chapitre et Tome de maîtrise apporte une offre.',
  },
  'offer_open_button': {
    AppLanguage.en: 'Choose a gift',
    AppLanguage.fr: 'Choisir un don',
  },
  'offer_chapter_note': {
    AppLanguage.en: 'The clans come to you: an offer waits.',
    AppLanguage.fr: 'Les clans viennent à vous\u00a0: une offre vous attend.',
  },
  'offer_count_label': {
    AppLanguage.en: 'offer(s)',
    AppLanguage.fr: 'offre(s)',
  },
  'offer_bonus_label': {
    AppLanguage.en: 'Offer',
    AppLanguage.fr: 'Offre',
  },
  // Risky gifts (risky_gifts.dart): Narrative's texts.
  'offer_risky_badge': {
    AppLanguage.en: 'Risky',
    AppLanguage.fr: 'Risqué',
  },
  'offer_risky_hint': {
    AppLanguage.en: 'A better gift, at their price: let the die decide.',
    AppLanguage.fr:
        'Un meilleur don, à leur prix\u00a0: laissez le dé décider.',
  },
  'offer_risky_odds': {
    AppLanguage.en: 'Gift {gift}% · Price {price}%',
    AppLanguage.fr: 'Don {gift}\u00a0% · Prix {price}\u00a0%',
  },
  'offer_risky_gift': {
    AppLanguage.en: 'The die is kind. {clan} keeps its word.',
    AppLanguage.fr: 'Le dé est clément. Parole tenue par {clan}.',
  },
  'offer_risky_health': {
    AppLanguage.en: 'The price is paid in blood: −{n} health.',
    AppLanguage.fr: 'Le prix se paie en sang\u00a0: −{n} points de vie.',
  },
  'offer_risky_gold': {
    AppLanguage.en: 'The price is paid in coin: −{n} gold.',
    AppLanguage.fr: 'Le prix se paie en pièces\u00a0: −{n} or.',
  },
  'offer_risky_curse': {
    AppLanguage.en: 'The curse {clanOf}: −{n} {stat} for two levels.',
    AppLanguage.fr:
        'Malédiction {clanOf}\u00a0: −{n} {stat} pendant deux niveaux.',
  },
  'offer_risky_roll_title': {
    AppLanguage.en: 'The die decides',
    AppLanguage.fr: 'Le dé décide',
  },
  'offer_risky_roll_sum': {
    AppLanguage.en: '{roll} + {bonus} Luck = {total}',
    AppLanguage.fr: '{roll} + {bonus} Chance = {total}',
  },
  'offer_risky_roll_gift': {
    AppLanguage.en: 'The gift is yours.',
    AppLanguage.fr: 'Le don est à vous.',
  },
  'offer_risky_roll_price': {
    AppLanguage.en: 'A price to pay.',
    AppLanguage.fr: 'Un prix à payer.',
  },
  // The camp's roll houses (camp_rolls.dart): the Reroll, Banish and Raise
  // buttons on the stat pick and the offer. Narrative's texts.
  'roll_reroll': {
    AppLanguage.en: 'Reroll ({left})',
    AppLanguage.fr: 'Relancer ({left})',
  },
  'roll_reroll_done': {
    AppLanguage.en: 'The bones are cast again.',
    AppLanguage.fr: 'Les os sont jetés de nouveau.',
  },
  'roll_reroll_warning': {
    AppLanguage.en: 'The raised card goes too.',
    AppLanguage.fr: 'La carte haussée part aussi.',
  },
  'roll_banish': {
    AppLanguage.en: 'Banish ({left})',
    AppLanguage.fr: 'Écarter ({left})',
  },
  'roll_banish_length': {
    AppLanguage.en: '{draws} draws · charges: {cost}',
    AppLanguage.fr: '{draws} tirages · charges : {cost}',
  },
  'roll_banish_done': {
    AppLanguage.en: '{name} is warded off for {draws} draws.',
    AppLanguage.fr: 'On écarte {name} pour {draws} tirages.',
  },
  'roll_warded': {
    AppLanguage.en: 'Warded, {n} draws',
    AppLanguage.fr: 'À l’écart, {n} tirages',
  },
  'roll_raise': {
    AppLanguage.en: 'Raise ({left})',
    AppLanguage.fr: 'Hausser ({left})',
  },
  'roll_raise_done': {
    AppLanguage.en: '{name} rises to {rarity}.',
    AppLanguage.fr: '{name} monte au rang {rarity}.',
  },
  'roll_no_charge': {
    AppLanguage.en: 'No charge left.',
    AppLanguage.fr: 'Plus aucune charge.',
  },
  // Warding the road (road_wards.dart): the Warding Cairn's Banish keeps a
  // hunting clan off the trail. Narrative's texts (ward-lines.json); the
  // clan's placeholder is its name in English ("the Lantern Dominion") and
  // its "du …" in French (factions.json nameOf_fr), see wardLine.
  'ward_set': {
    AppLanguage.en: 'The cairn hides your trail from {clan}.',
    AppLanguage.fr: 'Le cairn cache votre piste à la chasse {clan}.',
  },
  'ward_set_nemesis': {
    AppLanguage.en:
        'The cairn hides your trail from {clan}’s ordinary hunters; its champion still comes.',
    AppLanguage.fr:
        'Le cairn cache votre piste aux chasseurs {clan}\u00a0; son champion, lui, vous trouvera.',
  },
  'ward_ended': {
    AppLanguage.en: 'The ward on {clan}’s hunters has worn off.',
    AppLanguage.fr: 'La garde contre la chasse {clan} s’est dissipée.',
  },
  'ward_choice': {
    AppLanguage.en: 'Ward the road',
    AppLanguage.fr: 'Garder la route',
  },
  'ward_choice_hint': {
    AppLanguage.en: 'Keep a hunting clan off your trail for a few roads.',
    AppLanguage.fr:
        'Tenir à l’écart la chasse d’un clan pendant quelques routes.',
  },
  'ward_length': {
    AppLanguage.en: '{roads} roads · charges: {cost}',
    AppLanguage.fr: '{roads} routes · charges : {cost}',
  },
  'ward_mark': {
    AppLanguage.en: 'Warded from {clan}: {n} roads',
    AppLanguage.fr: 'Protection contre la chasse {clan}\u00a0: {n} routes',
  },
  'ward_no_target': {
    AppLanguage.en: 'No clan is hunting you.',
    AppLanguage.fr: 'Aucun clan ne vous chasse.',
  },
  'ledger_curse': {
    AppLanguage.en: 'Curse',
    AppLanguage.fr: 'Malédiction',
  },
  'offers_waiting_label': {
    AppLanguage.en: 'Offers waiting',
    AppLanguage.fr: 'Offres en attente',
  },
  'purse_offers_note': {
    AppLanguage.en: 'skills come in the clans’ offers',
    AppLanguage.fr: 'les compétences viennent des offres des clans',
  },
  'skill_offered_by': {
    AppLanguage.en: 'Offered by {clan}',
    AppLanguage.fr: 'Offert par {clan}',
  },
  'skill_no_sponsor': {
    AppLanguage.en: 'No clan offers it.',
    AppLanguage.fr: 'Aucun clan ne l’offre.',
  },
  'skill_offers_note': {
    AppLanguage.en:
        'A clan offers its branch’s skills one by one, deeper as it trusts you more.',
    AppLanguage.fr:
        'Un clan offre les compétences de sa branche une à une, plus profondes à mesure qu’il vous fait confiance.',
  },
  'tab_overview': {AppLanguage.en: 'Overview', AppLanguage.fr: 'Aperçu'},
  'tab_gifts': {AppLanguage.en: 'Gifts', AppLanguage.fr: 'Dons'},
  'tab_pages': {AppLanguage.en: 'Pages', AppLanguage.fr: 'Pages'},
  'feature_chest_name': {
    AppLanguage.en: 'Spoils chest',
    AppLanguage.fr: 'Coffre de butin',
  },
  'feature_chest_line': {
    AppLanguage.en:
        'After a fight won, open the chest and pick from what it holds.',
    AppLanguage.fr:
        'Après un combat gagné, ouvrez le coffre et choisissez dans son contenu.',
  },
  'feature_placeRules_name': {
    AppLanguage.en: 'Place rules',
    AppLanguage.fr: 'Règles du lieu',
  },
  'feature_placeRules_line': {
    AppLanguage.en: 'A place can bend a fight: the town guards, the mist.',
    AppLanguage.fr:
        'Un lieu peut infléchir un combat\u00a0: la garde de la ville, la brume.',
  },
  'feature_conditions_name': {
    AppLanguage.en: 'Battlefield conditions',
    AppLanguage.fr: 'Conditions du terrain',
  },
  'feature_conditions_line': {
    AppLanguage.en: 'Rain, dark or crowd: the ground now changes the fight.',
    AppLanguage.fr:
        'Pluie, nuit ou foule\u00a0: le terrain change désormais le combat.',
  },
  'feature_levelUp_name': {
    AppLanguage.en: 'Level up',
    AppLanguage.fr: 'Montée de niveau',
  },
  'feature_levelUp_line': {
    AppLanguage.en: 'Spend your points and pick your training.',
    AppLanguage.fr: 'Dépensez vos points et choisissez votre entraînement.',
  },
  'feature_quests_name': {
    AppLanguage.en: 'Quests',
    AppLanguage.fr: 'Quêtes',
  },
  'feature_quests_line': {
    AppLanguage.en: 'The list of what you have taken on, in the Other tab.',
    AppLanguage.fr:
        'La liste de ce que vous avez entrepris, dans l’onglet Autre.',
  },
  'feature_inventory_name': {
    AppLanguage.en: 'Inventory',
    AppLanguage.fr: 'Inventaire',
  },
  'feature_inventory_line': {
    AppLanguage.en:
        'Carry, wear and compare what you find; the dice loadout too.',
    AppLanguage.fr:
        'Portez, équipez et comparez vos trouvailles\u00a0; l’ordre des dés aussi.',
  },
  'feature_skills_name': {
    AppLanguage.en: 'Skills',
    AppLanguage.fr: 'Compétences',
  },
  'feature_skills_line': {
    AppLanguage.en: 'Learn skills from the tree and use them in fights.',
    AppLanguage.fr:
        'Apprenez des compétences dans l’arbre et utilisez-les en combat.',
  },
  'feature_politics_name': {
    AppLanguage.en: 'Clans & Politics',
    AppLanguage.fr: 'Clans et politique',
  },
  'feature_politics_line': {
    AppLanguage.en: 'Who stands where on the coast, and what it costs you.',
    AppLanguage.fr: 'Qui se tient où sur la côte, et ce que cela vous coûte.',
  },
  'feature_clans_name': {
    AppLanguage.en: 'Clan offers',
    AppLanguage.fr: 'Offres des clans',
  },
  'feature_clans_line': {
    AppLanguage.en: 'Clans may offer signs and titles; Gifts holds them.',
    AppLanguage.fr:
        'Les clans peuvent offrir signes et titres\u00a0; les Dons les gardent.',
  },
  'feature_new': {
    AppLanguage.en: 'New: {name}',
    AppLanguage.fr: 'Nouveau\u00a0: {name}',
  },
  'feature_show_me': {AppLanguage.en: 'Show me', AppLanguage.fr: 'Montre-moi'},
  'feature_later': {AppLanguage.en: 'Later', AppLanguage.fr: 'Plus tard'},
  'feature_ok': {AppLanguage.en: 'OK', AppLanguage.fr: 'OK'},
  'feature_opens_in': {
    AppLanguage.en: 'Opens in chapter {n}: {name}',
    AppLanguage.fr: 'S’ouvre au chapitre {n}\u00a0: {name}',
  },
  'tile_inventory': {
    AppLanguage.en: 'Inventory',
    AppLanguage.fr: 'Inventaire',
  },
  'tile_dice': {AppLanguage.en: 'Dice', AppLanguage.fr: 'Dés'},
  'skills_see_all': {AppLanguage.en: 'All skills', AppLanguage.fr: 'Toutes'},
  'radar_view_detail': {AppLanguage.en: 'Detail', AppLanguage.fr: 'Détail'},
  'skills_radar_hint': {
    AppLanguage.en: 'The skills you know, by element.',
    AppLanguage.fr: 'Les compétences connues, par élément.',
  },
  'skills_none_short': {
    AppLanguage.en: 'No skills yet',
    AppLanguage.fr: 'Aucune compétence',
  },
  'titles_chip_hint': {
    AppLanguage.en: 'Tap to wear · hold to read',
    AppLanguage.fr: 'Toucher\u00a0: porter · maintenir\u00a0: lire',
  },
  'gifts_none_short': {
    AppLanguage.en: 'None yet',
    AppLanguage.fr: 'Aucun pour l’instant',
  },
  'offers_row_none': {
    AppLanguage.en: 'No offer waiting',
    AppLanguage.fr: 'Aucune offre en attente',
  },
  'titles_section': {
    AppLanguage.en: 'Titles',
    AppLanguage.fr: 'Titres',
  },
  'title_wear': {
    AppLanguage.en: 'Wear',
    AppLanguage.fr: 'Porter',
  },
  'title_worn': {
    AppLanguage.en: 'Worn',
    AppLanguage.fr: 'Porté',
  },
  'title_take_off': {
    AppLanguage.en: 'Take off',
    AppLanguage.fr: 'Retirer',
  },
  'title_effect_heading': {
    AppLanguage.en: 'Effect',
    AppLanguage.fr: 'Effet',
  },
  'title_granted_by': {
    AppLanguage.en: 'Granted by',
    AppLanguage.fr: 'Accordé par',
  },
  'title_no_clan': {
    AppLanguage.en: 'Earned on the road',
    AppLanguage.fr: 'Gagné sur la route',
  },
  'title_bad_note': {
    AppLanguage.en: 'A brand: it counts, worn or not.',
    AppLanguage.fr: 'Une marque\u00a0: elle compte, portée ou non.',
  },
  'debug_offer_now': {
    AppLanguage.en: 'Offer now',
    AppLanguage.fr: 'Offre maintenant',
  },
  'debug_offer_plus': {
    AppLanguage.en: '+1 offer',
    AppLanguage.fr: '+1\u00a0offre',
  },
  'sign_log_writ': {
    AppLanguage.en: 'The Lantern’s Writ cancels the blow.',
    AppLanguage.fr: 'Le Mandat de la Lanterne annule le coup.',
  },
  'sign_log_edge': {
    AppLanguage.en: 'loses its guard to the Compact edge.',
    AppLanguage.fr: 'perd sa garde sous le fil du Pacte.',
  },
  'sign_log_ember': {
    AppLanguage.en: 'The Ember face lifts the curse.',
    AppLanguage.fr: 'La face Braise lève la malédiction.',
  },
  'sign_log_crows': {
    AppLanguage.en: 'The Crow’s Price: {n} gold stolen.',
    AppLanguage.fr:
        'Le Prix de la Corneille\u00a0: {n}\u00a0pièces d’or volées.',
  },
  'intent_then_label': {
    AppLanguage.en: 'Then:',
    AppLanguage.fr: 'Ensuite\u00a0:',
  },
  'shop_faction_line': {
    AppLanguage.en: '{name}: {tier}, prices {p}%',
    AppLanguage.fr: '{name}\u00a0: {tier}, prix {p}\u00a0%',
  },
  'shop_faction_fair': {
    AppLanguage.en: '{name}: {tier}, fair prices',
    AppLanguage.fr: '{name}\u00a0: {tier}, prix justes',
  },
  'shop_faction_refuses': {
    AppLanguage.en: '{name}: {tier}. This shop will not trade with you.',
    AppLanguage.fr:
        '{name}\u00a0: {tier}. Cette boutique refuse de commercer avec vous.',
  },
  // The clan story (v1.195): politics on choices, the coast's events, the
  // Open Hand.
  'politics_hint_mark_friend': {
    AppLanguage.en: '{name}: friend',
    AppLanguage.fr: '{name}\u00a0: amitié',
  },
  'politics_hint_mark_foe': {
    AppLanguage.en: '{name}: foe',
    AppLanguage.fr: '{name}\u00a0: inimitié',
  },
  'politics_hint_mark_none': {
    AppLanguage.en: '{name}: no mark',
    AppLanguage.fr: '{name}\u00a0: aucune marque',
  },
  'politics_hints_setting_title': {
    AppLanguage.en: 'Show what choices do to the clans',
    AppLanguage.fr: 'Montrer l’effet des choix sur les clans',
  },
  'politics_hints_setting_desc': {
    AppLanguage.en:
        'A muted line under a choice that moves the clans, such as “Vigil +5 · Dominion −5”. Hidden consequences stay hidden.',
    AppLanguage.fr:
        'Une ligne discrète sous un choix qui fait bouger les clans, comme «\u00a0Veille +5 · Domaine −5\u00a0». Les conséquences cachées restent cachées.',
  },
  'standing_cause_event': {
    AppLanguage.en: 'News from the coast',
    AppLanguage.fr: 'Nouvelles de la côte',
  },
  'offer_source_story': {
    AppLanguage.en: 'From the story',
    AppLanguage.fr: 'De l’histoire',
  },
  'patron_kind_lost': {
    AppLanguage.en: 'Lost clan',
    AppLanguage.fr: 'Clan perdu',
  },
  'coast_news_title': {
    AppLanguage.en: 'News from the coast',
    AppLanguage.fr: 'Nouvelles de la côte',
  },
  'coast_news_noted': {
    AppLanguage.en: 'Noted',
    AppLanguage.fr: 'Noté',
  },
  'coast_news_more': {
    AppLanguage.en: '{n} more in the journal',
    AppLanguage.fr: '{n}\u00a0de plus dans le journal',
  },
  'coast_news_chip': {
    AppLanguage.en: 'News ({n})',
    AppLanguage.fr: 'Nouvelles ({n})',
  },
  'coast_news_when': {
    AppLanguage.en: 'Chapter {c}, day {d}',
    AppLanguage.fr: 'Chapitre {c}, jour {d}',
  },
  // Wave 18: a district changing hands by influence (district_influence.dart):
  // the district, the new holder (clan) and the old (from).
  'district_flipped': {
    AppLanguage.en: '{district} has a new master: {clan}. Before: {from}.',
    AppLanguage.fr:
        '{district} a un nouveau maître\u00a0: {clan}. Avant\u00a0: {from}.',
  },
  // The Town view (v1.572): a district that changed hands, and what opens a
  // shut one.
  'district_changed_hands': {
    AppLanguage.en: 'changed hands',
    AppLanguage.fr: 'a chang\u00e9 de mains',
  },
  'district_locked_by': {
    AppLanguage.en: 'Opens with: {quest}',
    AppLanguage.fr: 'S\u2019ouvre avec\u00a0: {quest}',
  },
  'journal_news_tab': {
    AppLanguage.en: 'News',
    AppLanguage.fr: 'Nouvelles',
  },
  'journal_news_empty': {
    AppLanguage.en:
        'No news from the coast yet. The clans move whether you are there or not; what they do is written here.',
    AppLanguage.fr:
        'Aucune nouvelle de la côte pour l’instant. Les clans bougent que vous soyez là ou non\u00a0; ce qu’ils font s’écrit ici.',
  },
  'clans_events_title': {
    AppLanguage.en: 'The coast moves',
    AppLanguage.fr: 'La côte bouge',
  },
  'clans_events_none': {
    AppLanguage.en: 'No politics events in the data.',
    AppLanguage.fr: 'Aucun événement politique dans les données.',
  },
  'clans_event_fired': {
    AppLanguage.en: 'Fired: chapter {c}, day {d} · variant {v}',
    AppLanguage.fr: 'Survenu\u00a0: chapitre {c}, jour {d} · variante {v}',
  },
  'clans_event_waiting': {
    AppLanguage.en: 'Not yet',
    AppLanguage.fr: 'Pas encore',
  },
  'clans_event_fire_now': {
    AppLanguage.en: 'Fire now',
    AppLanguage.fr: 'Déclencher',
  },
  'clans_event_fired_notice': {
    AppLanguage.en: '“{name}” fired.',
    AppLanguage.fr: '«\u00a0{name}\u00a0» est survenu.',
  },
  'clans_event_by_story': {
    AppLanguage.en: 'Fired by the story',
    AppLanguage.fr: 'Déclenché par l’histoire',
  },
  'clans_event_trigger_chapter': {
    AppLanguage.en: 'chapter {n}',
    AppLanguage.fr: 'chapitre {n}',
  },
  'clans_event_trigger_day': {
    AppLanguage.en: 'day {n}',
    AppLanguage.fr: 'jour {n}',
  },
  'clans_event_trigger_flag': {
    AppLanguage.en: 'flag {f}',
    AppLanguage.fr: 'drapeau {f}',
  },
  'clans_event_or': {
    AppLanguage.en: 'or',
    AppLanguage.fr: 'ou',
  },
  'open_hand_unknown_name': {
    AppLanguage.en: 'A clan with no name',
    AppLanguage.fr: 'Un clan sans nom',
  },
  'open_hand_unknown_line': {
    AppLanguage.en:
        'A grey cloth, a giant figure with its hands open. Nobody will say whose.',
    AppLanguage.fr:
        'Un tissu gris, une silhouette géante aux mains ouvertes. Personne ne veut dire à qui il était.',
  },
  'open_hand_stage': {
    AppLanguage.en: 'Remembrance {n}/{max}',
    AppLanguage.fr: 'Souvenir {n}/{max}',
  },
  'open_hand_stage_none': {
    AppLanguage.en: 'Not remembered yet',
    AppLanguage.fr: 'Pas encore de souvenir',
  },
  'open_hand_banner_raised': {
    AppLanguage.en: 'Banner raised',
    AppLanguage.fr: 'Bannière levée',
  },
  'open_hand_edit_hint': {
    AppLanguage.en:
        'No standing: the remembrance stage, from the flags open_hand_1 to open_hand_6.',
    AppLanguage.fr:
        'Pas de réputation\u00a0: le stade du souvenir, d’après les drapeaux open_hand_1 à open_hand_6.',
  },
  'offer_own_hand_name': {
    AppLanguage.en: 'Your own hand',
    AppLanguage.fr: 'Votre propre main',
  },
  'offer_own_hand_greeting': {
    AppLanguage.en:
        'No clan comes. Your hand moves of itself, and the old blood draws.',
    AppLanguage.fr:
        'Aucun clan ne vient. Votre main bouge d’elle-même, et le vieux sang trace.',
  },
  'politics_editor_label': {
    AppLanguage.en: 'Politics (JSON)',
    AppLanguage.fr: 'Politique (JSON)',
  },
  'politics_on_enter_label': {
    AppLanguage.en: 'Politics on entering (JSON)',
    AppLanguage.fr: 'Politique à l’entrée (JSON)',
  },
  'politics_editor_help': {
    AppLanguage.en:
        '{"standing": {"vigil": 5}, "marks": {"inquisition": "foe"}, "relations": [{"a": "mire", "b": "penitents", "steps": 1}], "offerFrom": "penitents", "intrigue": {"id": "hooded_lantern", "stage": 2}, "remembrance": 3, "event": "id", "hidden": true, "claim": "vigil", "pledge": "mire", "throneWinner": "vigil", "muster": true}',
    AppLanguage.fr:
        '{"standing": {"vigil": 5}, "marks": {"inquisition": "foe"}, "relations": [{"a": "mire", "b": "penitents", "steps": 1}], "offerFrom": "penitents", "intrigue": {"id": "hooded_lantern", "stage": 2}, "remembrance": 3, "event": "id", "hidden": true, "claim": "vigil", "pledge": "mire", "throneWinner": "vigil", "muster": true}',
  },
  // The climb to the Lantern Throne and the Host (v1.196, see throne.dart).
  'politics_if_editor_label': {
    AppLanguage.en: 'Shown only if (JSON)',
    AppLanguage.fr: 'Affiché seulement si (JSON)',
  },
  'politics_if_editor_help': {
    AppLanguage.en:
        '{"claim": "any", "rungAtLeast": {"vigil": 1}, "standingAtLeast": {"vigil": 26}, "throneWinner": "none", "flags": ["x"]} -- hidden when it fails, or shut with the locked text',
    AppLanguage.fr:
        '{"claim": "any", "rungAtLeast": {"vigil": 1}, "standingAtLeast": {"vigil": 26}, "throneWinner": "none", "flags": ["x"]} -- caché quand la condition échoue, ou fermé avec le texte verrouillé',
  },
  'host_fight_editor_label': {
    AppLanguage.en: 'A last battle: the Host fights beside the party',
    AppLanguage.fr: 'Une dernière bataille : l’Ost combat aux côtés du groupe',
  },
  'throne_hint_claim': {
    AppLanguage.en: 'Claim: {name}',
    AppLanguage.fr: 'Prétention : {name}',
  },
  'throne_hint_claim_renounce': {
    AppLanguage.en: 'Claim: {name} (gives up {old})',
    AppLanguage.fr: 'Prétention : {name} (vous quittez {old})',
  },
  'throne_hint_pledge': {
    AppLanguage.en: 'Joins your cause: {name}',
    AppLanguage.fr: 'Rejoint votre cause : {name}',
  },
  'throne_hint_throne': {
    AppLanguage.en: 'The Throne: {name}',
    AppLanguage.fr: 'Le Trône : {name}',
  },
  'standing_cause_claim': {
    AppLanguage.en: 'Claim taken',
    AppLanguage.fr: 'Prétention',
  },
  'standing_cause_renounce': {
    AppLanguage.en: 'Claim given up',
    AppLanguage.fr: 'Prétention abandonnée',
  },
  'standing_cause_pledge': {
    AppLanguage.en: 'Joins your cause',
    AppLanguage.fr: 'Rejoint votre cause',
  },
  'standing_cause_throne': {
    AppLanguage.en: 'The Lantern Throne',
    AppLanguage.fr: 'Le Trône de la Lanterne',
  },
  'standing_cause_muster': {
    AppLanguage.en: 'The Host musters',
    AppLanguage.fr: 'L’Ost se rassemble',
  },
  'throne_climb_title': {
    AppLanguage.en: 'The climb',
    AppLanguage.fr: 'L’Ascension',
  },
  'throne_climb_hint': {
    AppLanguage.en:
        'A House of a clan, then the clan itself, then the Lantern Throne.',
    AppLanguage.fr:
        'Une Maison d’un clan, puis le clan lui-même, puis le Trône de la Lanterne.',
  },
  'throne_your_claim': {
    AppLanguage.en: 'Your claim: {name}',
    AppLanguage.fr: 'Votre prétention : {name}',
  },
  'throne_no_claim': {
    AppLanguage.en: 'No claim yet',
    AppLanguage.fr: 'Aucune prétention pour l’instant',
  },
  'throne_climbing': {
    AppLanguage.en: 'Furthest climb: {name}',
    AppLanguage.fr: 'Ascension la plus avancée : {name}',
  },
  'throne_on_throne': {
    AppLanguage.en: 'On the Lantern Throne for {name}',
    AppLanguage.fr: 'Sur le Trône de la Lanterne pour {name}',
  },
  'throne_rung_house': {AppLanguage.en: 'House', AppLanguage.fr: 'Maison'},
  'throne_rung_clan': {
    AppLanguage.en: 'Clan {n}/3',
    AppLanguage.fr: 'Clan {n}/3',
  },
  'throne_rung_clan_plain': {AppLanguage.en: 'Clan', AppLanguage.fr: 'Clan'},
  'throne_rung_throne': {AppLanguage.en: 'Throne', AppLanguage.fr: 'Trône'},
  'throne_rung_reached': {
    AppLanguage.en: '{rung}, reached',
    AppLanguage.fr: '{rung}, atteint',
  },
  'throne_rung_open': {
    AppLanguage.en: '{rung}, not yet',
    AppLanguage.fr: '{rung}, pas encore',
  },
  'host_title': {AppLanguage.en: 'Your Host', AppLanguage.fr: 'Votre Ost'},
  'host_intro': {
    AppLanguage.en:
        'The force you raised on the way. It fights beside the party in the last battles.',
    AppLanguage.fr:
        'La force que vous avez levée en chemin. Elle combat aux côtés du groupe lors des dernières batailles.',
  },
  'host_preview_intro': {
    AppLanguage.en:
        'Who would come if you mustered now: the Host fights beside the party in the last battles.',
    AppLanguage.fr:
        'Qui viendrait si vous rassembliez l’Ost maintenant : il combat aux côtés du groupe lors des dernières batailles.',
  },
  'host_mustered_on': {
    AppLanguage.en: 'Mustered in chapter {c}, day {d}',
    AppLanguage.fr: 'Rassemblé au chapitre {c}, jour {d}',
  },
  'host_banner': {AppLanguage.en: 'The Banner', AppLanguage.fr: 'La Bannière'},
  'host_no_banner': {
    AppLanguage.en: 'No banner: you hold no claim.',
    AppLanguage.fr: 'Aucune bannière : vous n’avez pas de prétention.',
  },
  'host_allies': {AppLanguage.en: 'Allies', AppLanguage.fr: 'Alliés'},
  'host_no_allies': {
    AppLanguage.en: 'No faction stands with you yet.',
    AppLanguage.fr: 'Aucune faction ne se tient encore avec vous.',
  },
  'host_houses': {AppLanguage.en: 'Houses', AppLanguage.fr: 'Maisons'},
  'host_no_houses': {
    AppLanguage.en: 'No House has sent a champion.',
    AppLanguage.fr: 'Aucune Maison n’a envoyé de champion.',
  },
  'host_houses_line': {
    AppLanguage.en: 'A champion from each House:',
    AppLanguage.fr: 'Un champion de chaque Maison :',
  },
  'host_why_pledged': {
    AppLanguage.en: 'pledged',
    AppLanguage.fr: 'ralliement',
  },
  'host_why_sign': {
    AppLanguage.en: 'a sign this life',
    AppLanguage.fr: 'un signe dans cette vie',
  },
  'host_size': {
    AppLanguage.en: '{n} in the Host',
    AppLanguage.fr: '{n} dans l’Ost',
  },
  'host_fight_log': {
    AppLanguage.en: 'Your Host fights beside you: {names}.',
    AppLanguage.fr: 'Votre Ost combat à vos côtés : {names}.',
  },
  'host_fight_houses': {
    AppLanguage.en: '{n} Houses',
    AppLanguage.fr: '{n} Maisons',
  },
  'host_fight_house_one': {
    AppLanguage.en: 'one House',
    AppLanguage.fr: 'une Maison',
  },
  'host_fight_note': {
    AppLanguage.en: 'Your Host fights beside you.',
    AppLanguage.fr: 'Votre Ost combat à vos côtés.',
  },
  'clans_tab_affinity': {
    AppLanguage.en: 'Affinities',
    AppLanguage.fr: 'Affinités',
  },
  'clans_affinity_hint': {
    AppLanguage.en:
        'Which peoples and which classes each clan grows. A people’s cell is filled when the clan sponsors its heritage; a class’s cell counts the clan’s branches out of three. Read off factions.json (sponsors), so edit them there. Tap a cell for the branches.',
    AppLanguage.fr:
        'Quels peuples et quelles vocations chaque clan fait grandir. La case d’un peuple est pleine quand le clan parraine son héritage\u00a0; celle d’une vocation compte les branches du clan sur trois. Lu dans factions.json (parrainages), à modifier là. Touchez une case pour voir les branches.',
  },
  'clans_affinity_issues': {
    AppLanguage.en: 'Inconsistencies',
    AppLanguage.fr: 'Incohérences',
  },
  'clans_affinity_cards': {
    AppLanguage.en: 'Fusions and ascensions',
    AppLanguage.fr: 'Fusions et ascensions',
  },
  'clans_affinity_cards_hint': {
    AppLanguage.en:
        'A fusion needs both parent skills and Friend standing with both clans; either clan offers it, and taking it raises both. An ascension raises a skill you know and needs Friend standing with its clan. A sub-clan skill comes in the sub-clan’s voice once it is your friend; a secret is taught by its clan to those who did the deed.',
    AppLanguage.fr:
        'Une fusion demande les deux compétences d’origine et le palier «\u00a0Amitié\u00a0» auprès des deux clans\u00a0; l’un ou l’autre la propose, et la prendre élève les deux. Une ascension élève une compétence que vous connaissez et demande le palier «\u00a0Amitié\u00a0» auprès de son clan. Une compétence de sous-clan arrive avec la voix du sous-clan une fois qu’il est votre ami ; un secret est enseigné par son clan à ceux qui ont accompli l’acte.',
  },
  'clans_tab_throne': {AppLanguage.en: 'Throne', AppLanguage.fr: 'Trône'},
  'clans_tab_throne_room': {
    AppLanguage.en: 'Throne room',
    AppLanguage.fr: 'Salle du trône',
  },
  'throne_room_title': {
    AppLanguage.en: 'The Lantern Throne',
    AppLanguage.fr: 'Le Trône de la Lanterne',
  },
  'throne_room_empty': {
    AppLanguage.en: 'The throne stands empty.',
    AppLanguage.fr: 'Le trône est vide.',
  },
  'throne_room_held': {
    AppLanguage.en: 'The throne is held by {name}.',
    AppLanguage.fr: 'Le trône est tenu par {name}.',
  },
  'throne_room_none': {
    AppLanguage.en: 'No banner hangs here yet.',
    AppLanguage.fr: 'Aucune bannière ne pend encore ici.',
  },
  'throne_room_count': {
    AppLanguage.en: 'banners earned',
    AppLanguage.fr: 'bannières gagnées',
  },
  'throne_room_hint': {
    AppLanguage.en:
        'A clan’s banner hangs here once it is your friend, the Open Hand’s once it is raised, and the Shroud’s pieces as you find them. Tap one for its name.',
    AppLanguage.fr:
        'La bannière d’un clan pend ici dès qu’il est votre ami, celle de la Main Ouverte une fois relevée, et les pièces du Linceul à mesure que vous les trouvez. Touchez-en une pour son nom.',
  },
  'throne_edit_hint': {
    AppLanguage.en:
        'Each faction’s climb: its House, its clan steps (the flags clan_<id>_step_1 to 3), the claim and the Throne. Set them here, and muster the Host.',
    AppLanguage.fr:
        'L’ascension de chaque faction : sa Maison, les étapes du clan (les drapeaux clan_<id>_step_1 à 3), la prétention et le Trône. Réglez-les ici, et rassemblez l’Ost.',
  },
  'throne_edit_steps': {
    AppLanguage.en: 'Steps {n}/3',
    AppLanguage.fr: 'Étapes {n}/3',
  },
  'throne_edit_claim': {AppLanguage.en: 'Claim', AppLanguage.fr: 'Prétention'},
  'throne_edit_pledge': {
    AppLanguage.en: 'Pledge',
    AppLanguage.fr: 'Ralliement',
  },
  'throne_edit_crown': {AppLanguage.en: 'Crown', AppLanguage.fr: 'Couronner'},
  'throne_edit_muster': {
    AppLanguage.en: 'Muster now',
    AppLanguage.fr: 'Rassembler maintenant',
  },
  'throne_edit_clear': {
    AppLanguage.en: 'Undo the climb',
    AppLanguage.fr: 'Annuler l’ascension',
  },
  'throne_edit_preview': {
    AppLanguage.en: 'Host preview',
    AppLanguage.fr: 'Aperçu de l’Ost',
  },
  'throne_edit_claimed': {
    AppLanguage.en: 'Claim',
    AppLanguage.fr: 'Prétention',
  },
  'throne_edit_pledged': {
    AppLanguage.en: 'Pledged',
    AppLanguage.fr: 'Ralliement',
  },
  'throne_edit_crowned': {
    AppLanguage.en: 'On the Throne',
    AppLanguage.fr: 'Sur le Trône',
  },
  'throne_edit_done': {
    AppLanguage.en: 'Done.',
    AppLanguage.fr: 'C’est fait.',
  },
};

/// Translates the raw English [PlayerSession.alignmentLabel] value
/// ('Good' / 'Neutral' / 'Evil') for display.
String trAlignmentLabel(WidgetRef ref, String raw) {
  switch (raw) {
    case 'Good':
      return tr(ref, 'alignment_good');
    case 'Evil':
      return tr(ref, 'alignment_evil');
    default:
      return tr(ref, 'alignment_neutral');
  }
}

/// The display name of a raw item type ('Weapon', 'Spellbook'...), in the
/// player's language. [short] gives the filter chip's form ("Quête").
/// An unknown type is shown as it is.
String trItemType(WidgetRef ref, String raw, {bool short = false}) {
  final key = 'item_type_${raw.toLowerCase()}';
  if (raw == 'Quest' && short) return tr(ref, 'item_type_quest_short');
  return _strings.containsKey(key) ? tr(ref, key) : raw;
}

/// Whether [key] is in the table (for a line with a fallback).
bool hasStringKey(String key) => _strings.containsKey(key);

/// Looks up [key] for a known [language] without needing a [WidgetRef] —
/// for use in callbacks (dialogs, bottom sheets) outside a widget's build.
/// The keys a calling may word its own way (v2.10.383, the Drawer's ink
/// names): `<key>_<calling>` (e.g. `spells_label_mage`), when it exists, is
/// read in place of `<key>` for a hero of that calling. Every other calling
/// keeps `<key>`.
const Set<String> callingLabelKeys = {
  // A mage's Ink on the Tower's faces, its rank die and its no-Ink line
  // (2.10.559).
  'face_kind_mana_abbr',
  'tower_die_no_ink',
  'tower_rank_die_mana',
  'chill_tip',
  'frozen_tip',
  'ash_well_tip',
  'combo_wellspring_desc',
  'discover_spells',
  'face_kind_mana',
  'face_mana_label',
  'face_tip_mana',
  'filter_mana',
  'gloss_mana',
  'inv_type_spellbook',
  'item_type_spellbook',
  'loot_line_spell',
  'mana_faces_note',
  'mana_label',
  'mana_pool_desc',
  'mana_pool_label',
  'new_game_plus_card_desc',
  'new_game_plus_desc',
  'new_game_plus_hint',
  'no_spells_hint',
  'perk_deepWell_desc',
  'practice_face',
  'rp_casts',
  'sign_fx_manaFlat',
  'sign_fx_manaOnHit',
  'sign_fx_maxMana',
  'sign_fx_spellCostLess',
  'sign_fx_spellDamagePercent',
  'sign_fx_spellStatus',
  'sign_slot_spell',
  'skills_tab_spells',
  'spec_ashen_log',
  'spec_censer_log',
  'spellbook_not_sold',
  'spellbook_sold_at_prefix',
  'spells_button_label',
  'spells_label',
  'stat_effect_mana',
  'stat_preview_mana',
  'stat_preview_max_mana',
  'stat_preview_spells',
  'summary_mana',
  'tower_basic_rank_text_mana',
  'tower_basic_unit_mana',
  'tower_bm_spells',
  'tower_bm_title_spells',
  'tower_kind_spell',
  'tower_merchant_boon_text',
  'tower_recap_hint_spell',
  'tower_spells_empty',
  'tut_character_1',
  'tut_fight_5',
  'tut_signs_3',
  'tut_skills_5',
  'tut_story_3',
  'unique_mana_on_hit_desc',
  'wisdom_desc',
  'wisdom_mana_bonus_line',
};

/// The rule texts a Tower fight words its own way (v2.10.431): `<key>_tower`,
/// when it exists, is read in place of `<key>` while a Tower fight is open
/// ([labelTower]). The story's fights keep `<key>`: they play the old rules
/// (no armour meter, the old Fury and Watchfire).
const Set<String> towerRuleKeys = {
  'block_tip',
  'face_tip_blocks',
  'fury_tip',
  'gloss_block',
  'gloss_defend',
  'impact_block',
  'watchfire_tip',
  'wavering_tip',
};

/// Whether a Tower fight is open (fight_screen.dart sets it as the fight
/// opens and gives the one before back as it closes).
bool labelTower = false;

/// Which of the Tower's rules the open Tower fight plays (#1876: a Green
/// Descent plays older rules than a climb), set with [labelTower]: each
/// `<key>_tower` of [towerRuleKeys] is read only when its rule plays.
/// The callings' cores (the Fury, the Watchfire): EncounterModifiers.
/// towerCarver.
bool labelTowerCores = true;

/// The Kindler's spells feed the Watchfire (towerKindlerSpells): without
/// them, a fight with the cores reads `watchfire_tip_tower_nospell`.
bool labelTowerSpells = true;

/// The armour meter (EncounterModifiers.armourMeter).
bool labelTowerArmour = true;

/// The hero's Presence (EncounterModifiers.towerPresence > 0).
bool labelTowerPresence = true;

/// Whether the rule [key]'s Tower wording speaks of plays in the open fight.
bool _towerRulePlays(String key) => switch (key) {
      'fury_tip' || 'watchfire_tip' => labelTowerCores,
      'wavering_tip' => labelTowerPresence,
      _ => labelTowerArmour,
    };

/// The calling of the story's hero (player_session_provider.dart), for
/// [trFor] calls that name none.
String? labelCalling;

/// The calling of a hero whose screen is open over the story's: a Tower
/// climb's (tower_floor_screen.dart) or a fight's (fight_screen.dart), each
/// setting it as it opens and giving the one before back as it closes.
String? labelCallingOverride;

/// The hero whose words the labels are in now.
String? get labelCallingInView => labelCallingOverride ?? labelCalling;

/// [key] in [language]; for a hero of [calling] ([labelCallingInView] when
/// none is given), its own word for the keys of [callingLabelKeys].
String trFor(AppLanguage language, String key, {String? calling}) {
  if (labelTower && towerRuleKeys.contains(key) && _towerRulePlays(key)) {
    final tower = _strings[key == 'watchfire_tip' && !labelTowerSpells
        ? 'watchfire_tip_tower_nospell'
        : '${key}_tower'];
    if (tower != null) return tower[language] ?? tower[AppLanguage.en] ?? key;
  }
  calling ??= labelCallingInView;
  if (calling != null && calling.isNotEmpty && callingLabelKeys.contains(key)) {
    final own = _strings['${key}_$calling'];
    if (own != null) return own[language] ?? own[AppLanguage.en] ?? key;
  }
  final text =
      _strings[key]?[language] ?? _strings[key]?[AppLanguage.en] ?? key;
  // Perception's line names the Tower's thresholds as they stand
  // (towerSeeThroughFog, towerSeeThroughDark), not typed into the text.
  return key == 'perception_desc'
      ? text
          .replaceAll('{a}', '$towerSeeThroughFog')
          .replaceAll('{b}', '$towerSeeThroughDark')
      : text;
}

/// [key] in the app's language; a key of [callingLabelKeys] in the words of
/// the hero in scope (the story's, or a Tower fight's own session).
String tr(WidgetRef ref, String key) =>
    trFor(ref.watch(appLanguageProvider), key,
        calling: callingLabelKeys.contains(key)
            ? labelCallingOverride ??
                ref.watch(playerSessionProvider.select((s) => s.professionId))
            : null);
