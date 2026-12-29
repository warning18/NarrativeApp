// The designed worlds of the chart. This file was first written by a script
// (chartgen) that is no longer kept: nothing regenerates it, and it is now
// edited by hand. The names and notes (English and French) are Narrative's
// to word; the places, coasts and shapes are Maps'.
// ignore_for_file: prefer_const_constructors
// The three geographies of the world chart (see map_charts.dart): B, the Ring, is the default.
import 'dart:ui' show Offset;

import 'map_charts.dart';

final ChartGeography chartWorldA = ChartGeography(
  places: {
    'alster': Offset(40.286, 73.143),
    'crash': Offset(60, 30),
    'sleeper': Offset(78, 22),
    'wells': Offset(89, 14),
    'saltmouth': Offset(92.9, 35.85),
    'storm': Offset(122, 54),
    'camp': Offset(138, 74),
    'quarter': Offset(166, 66),
    'spire': Offset(196, 40),
    'emberwick': Offset(182, 48),
    'akagiri': Offset(204, 92),
    'wrack': Offset(224, 144),
    'cloister': Offset(178, 150),
    'court': Offset(196, 126),
    'kindly': Offset(160, 136),
    'reliquary': Offset(222, 30),
    'heart': Offset(232, 22),
    'rimewell': Offset(208, 50),
    'highhearth': Offset(230, 62),
    'shore': Offset(241, 90),
    'anchorage': Offset(242, 44),
    'greyhithe': Offset(245, 72),
    'wreck': Offset(246, 22),
    'battle': Offset(232, 102),
    'candlehold': Offset(112, 146),
  },
  lands: [
    [
      Offset(6, 60),
      Offset(14, 34),
      Offset(34, 20),
      Offset(62, 10),
      Offset(86, 6),
      Offset(104, 14),
      Offset(112, 30),
      Offset(100, 46),
      Offset(92, 70),
      Offset(96, 96),
      Offset(88, 120),
      Offset(74, 140),
      Offset(56, 158),
      Offset(30, 164),
      Offset(10, 150),
      Offset(4, 110)
    ],
    [
      Offset(126, 70),
      Offset(142, 44),
      Offset(166, 30),
      Offset(190, 14),
      Offset(214, 6),
      Offset(236, 14),
      Offset(250, 36),
      Offset(252, 70),
      Offset(246, 100),
      Offset(250, 130),
      Offset(236, 156),
      Offset(210, 170),
      Offset(178, 168),
      Offset(152, 150),
      Offset(136, 124),
      Offset(130, 96)
    ],
    [
      Offset(96, 140),
      Offset(112, 134),
      Offset(128, 140),
      Offset(126, 154),
      Offset(112, 162),
      Offset(98, 156)
    ],
    [Offset(70, 164), Offset(82, 160), Offset(90, 170), Offset(76, 174)],
    [Offset(136, 160), Offset(146, 158), Offset(150, 168), Offset(140, 172)],
  ],
  rivers: [
    [
      Offset(30, 20),
      Offset(36, 50),
      Offset(44, 74),
      Offset(56, 94),
      Offset(76, 104),
      Offset(92, 98)
    ],
    [
      Offset(214, 10),
      Offset(208, 36),
      Offset(200, 60),
      Offset(196, 90),
      Offset(190, 112)
    ],
  ],
  labels: [
    ChartLabel('the Narrow Sea', 'la Mer Étroite', 118, 100, 1, sea: true),
    ChartLabel('the Open Water', 'la Haute Mer', 60, 166, 1, sea: true),
    ChartLabel('the Grey Water', 'l’Eau Grise', 236, 140, 1, sea: true),
  ],
  zones: [
    ChartZone('temperate', 'The Alster Marches', 'Les Marches d’Alster',
        Offset(30, 50), [
      Offset(6, 62),
      Offset(20, 40),
      Offset(44, 44),
      Offset(56, 70),
      Offset(60, 100),
      Offset(50, 130),
      Offset(30, 140),
      Offset(8, 128)
    ],
        influence: [
          ('dominion', 1.0),
          ('crows', 0.35)
        ]),
    ChartZone('desert', 'The Waste', 'La Désolation', Offset(66, 16), [
      Offset(34, 20),
      Offset(62, 10),
      Offset(86, 6),
      Offset(98, 18),
      Offset(92, 36),
      Offset(74, 50),
      Offset(50, 44),
      Offset(36, 36)
    ], influence: []),
    ChartZone(
        'arid_coast', 'The Salt Coast', 'La Côte de Sel', Offset(94, 62), [
      Offset(90, 24),
      Offset(104, 14),
      Offset(112, 30),
      Offset(104, 48),
      Offset(94, 66),
      Offset(82, 56)
    ],
        influence: [
          ('crows', 1.0),
          ('dominion', 0.4)
        ]),
    ChartZone('sea_cliffs', 'The Cove', 'La Crique', Offset(150, 108), [
      Offset(126, 70),
      Offset(142, 44),
      Offset(156, 52),
      Offset(150, 78),
      Offset(140, 96),
      Offset(130, 92)
    ], influence: [
      ('dominion', 0.9)
    ]),
    ChartZone(
        'ashlands', 'The Ash Flats', 'Les Plaines de cendre', Offset(172, 86), [
      Offset(150, 52),
      Offset(176, 30),
      Offset(200, 34),
      Offset(204, 62),
      Offset(184, 84),
      Offset(160, 86),
      Offset(150, 76)
    ],
        influence: [
          ('compact', 0.9),
          ('penitents', 0.5),
          ('dominion', 0.5)
        ]),
    ChartZone(
        'volcanic', 'The Red Hills', 'Les Collines rouges', Offset(210, 118), [
      Offset(184, 84),
      Offset(210, 70),
      Offset(222, 92),
      Offset(204, 108),
      Offset(184, 102)
    ],
        influence: [
          ('oni', 0.8),
          ('compact', 0.5)
        ]),
    ChartZone('fen', 'The Grey Fen', 'Le Marais gris', Offset(166, 118), [
      Offset(146, 112),
      Offset(176, 100),
      Offset(206, 112),
      Offset(212, 140),
      Offset(190, 164),
      Offset(160, 160),
      Offset(142, 136)
    ], influence: [
      ('mire', 1.0),
      ('kindly', 0.4)
    ]),
    ChartZone('sea_cliffs', 'The Wrack Cliffs', 'Les Falaises du Varech',
        Offset(226, 164), [
      Offset(206, 112),
      Offset(236, 120),
      Offset(240, 150),
      Offset(212, 168),
      Offset(200, 150)
    ],
        influence: [
          ('penitents', 0.9),
          ('crows', 0.3)
        ]),
    ChartZone(
        'frost', 'The Frost Reach', 'Les Confins du Givre', Offset(206, 16), [
      Offset(190, 14),
      Offset(214, 6),
      Offset(236, 14),
      Offset(240, 44),
      Offset(228, 66),
      Offset(204, 62),
      Offset(196, 36)
    ],
        influence: [
          ('dominion', 0.9),
          ('compact', 0.4),
          ('giants', 0.4)
        ]),
    ChartZone('tear', 'The Hollow Cape', 'Le Cap Creux', Offset(234, 122), [
      Offset(236, 14),
      Offset(250, 36),
      Offset(252, 70),
      Offset(242, 86),
      Offset(228, 66),
      Offset(240, 44)
    ], influence: [
      ('vigil', 1.0)
    ]),
    ChartZone('sea_cliffs', 'The Lantern Isles', 'Les Îles de la Lanterne',
        Offset(112, 170), [
      Offset(96, 140),
      Offset(112, 134),
      Offset(128, 140),
      Offset(126, 154),
      Offset(112, 162),
      Offset(98, 156)
    ],
        influence: [
          ('dominion', 1.0)
        ]),
  ],
);

final ChartGeography chartWorldB = ChartGeography(
  places: {
    'alster': Offset(34.286, 71.143),
    'crash': Offset(76, 24),
    'sleeper': Offset(94, 14),
    'wells': Offset(108, 22),
    'saltmouth': Offset(126.85, 30.083),
    'storm': Offset(147.8, 37.9),
    'camp': Offset(158, 70),
    'quarter': Offset(180, 48),
    'spire': Offset(194, 24),
    'emberwick': Offset(174, 30),
    'akagiri': Offset(206, 82),
    'wrack': Offset(176, 150),
    'cloister': Offset(96, 164),
    'court': Offset(111, 153),
    'kindly': Offset(60, 160),
    'reliquary': Offset(222, 32),
    'heart': Offset(232, 24),
    'rimewell': Offset(208, 50),
    'highhearth': Offset(243, 46),
    'shore': Offset(237, 136),
    'anchorage': Offset(237, 74),
    'greyhithe': Offset(232, 98),
    'wreck': Offset(250, 84),
    'battle': Offset(230, 146),
    'candlehold': Offset(128, 100),
  },
  lands: [
    [
      Offset(6, 70),
      Offset(14, 40),
      Offset(40, 30),
      Offset(62, 46),
      Offset(64, 80),
      Offset(50, 112),
      Offset(24, 118),
      Offset(6, 100)
    ],
    [
      Offset(60, 20),
      Offset(80, 6),
      Offset(110, 4),
      Offset(136, 8),
      Offset(150, 30),
      Offset(130, 44),
      Offset(104, 50),
      Offset(80, 40)
    ],
    [
      Offset(160, 24),
      Offset(186, 10),
      Offset(214, 6),
      Offset(238, 18),
      Offset(250, 44),
      Offset(240, 88),
      Offset(236, 114),
      Offset(248, 150),
      Offset(232, 170),
      Offset(196, 172),
      Offset(164, 160),
      Offset(148, 128),
      Offset(150, 96),
      Offset(142, 60)
    ],
    [
      Offset(40, 150),
      Offset(70, 136),
      Offset(104, 142),
      Offset(130, 156),
      Offset(112, 172),
      Offset(70, 174),
      Offset(44, 166)
    ],
    [
      Offset(112, 92),
      Offset(128, 84),
      Offset(144, 92),
      Offset(142, 108),
      Offset(126, 116),
      Offset(110, 106)
    ],
    [Offset(94, 104), Offset(104, 100), Offset(108, 112), Offset(96, 114)],
    [Offset(146, 116), Offset(156, 118), Offset(154, 128), Offset(144, 126)],
    [
      Offset(139, 46),
      Offset(143, 44),
      Offset(146, 47),
      Offset(145, 51),
      Offset(141, 52),
      Offset(138, 49)
    ],
  ],
  rivers: [
    [
      Offset(26, 36),
      Offset(32, 56),
      Offset(38, 76),
      Offset(36, 94),
      Offset(34, 112)
    ],
    [Offset(48, 44), Offset(42, 58), Offset(38, 70)],
    [Offset(176, 56), Offset(168, 62), Offset(158, 70)],
    [
      Offset(228, 6),
      Offset(222, 24),
      Offset(216, 44),
      Offset(208, 62),
      Offset(200, 84),
      Offset(198, 96)
    ],
    [Offset(50, 140), Offset(66, 150), Offset(88, 158), Offset(112, 168)],
    [Offset(214, 92), Offset(206, 102), Offset(198, 112)],
  ],
  labels: [
    ChartLabel('the Inner Sea', 'la Mer Intérieure', 80, 92, 1, sea: true),
    ChartLabel('the Narrow Sea', 'la Mer Étroite', 150, 48, 1, sea: true),
    ChartLabel('the Grey Water', 'l’Eau Grise', 240, 160, 1, sea: true),
  ],
  zones: [
    ChartZone('temperate', 'The Alster Marches', 'Les Marches d’Alster',
        Offset(34, 124), [
      Offset(6, 70),
      Offset(14, 40),
      Offset(40, 30),
      Offset(62, 46),
      Offset(64, 80),
      Offset(50, 112),
      Offset(24, 118),
      Offset(6, 100)
    ],
        influence: [
          ('dominion', 1.0),
          ('crows', 0.35)
        ]),
    ChartZone('desert', 'The Waste', 'La Désolation', Offset(74, 42), [
      Offset(60, 20),
      Offset(80, 6),
      Offset(110, 4),
      Offset(118, 20),
      Offset(104, 36),
      Offset(80, 40)
    ], influence: []),
    ChartZone(
        'arid_coast', 'The Salt Coast', 'La Côte de Sel', Offset(126, 12), [
      Offset(110, 4),
      Offset(134, 10),
      Offset(146, 28),
      Offset(130, 44),
      Offset(112, 42),
      Offset(118, 20)
    ],
        influence: [
          ('crows', 1.0),
          ('dominion', 0.4)
        ]),
    ChartZone('sea_cliffs', 'The Cove', 'La Crique', Offset(156, 106), [
      Offset(142, 60),
      Offset(160, 44),
      Offset(174, 60),
      Offset(168, 84),
      Offset(150, 96)
    ], influence: [
      ('dominion', 0.9)
    ]),
    ChartZone(
        'ashlands', 'The Ash Flats', 'Les Plaines de cendre', Offset(196, 62), [
      Offset(160, 24),
      Offset(186, 10),
      Offset(206, 20),
      Offset(204, 50),
      Offset(188, 74),
      Offset(174, 60)
    ],
        influence: [
          ('compact', 0.9),
          ('penitents', 0.5),
          ('dominion', 0.5)
        ]),
    ChartZone(
        'volcanic', 'The Red Hills', 'Les Collines rouges', Offset(200, 106), [
      Offset(188, 74),
      Offset(210, 62),
      Offset(224, 80),
      Offset(210, 100),
      Offset(190, 96)
    ],
        influence: [
          ('oni', 0.8),
          ('compact', 0.5)
        ]),
    ChartZone(
        'frost', 'The Frost Reach', 'Les Confins du Givre', Offset(232, 12), [
      Offset(206, 20),
      Offset(214, 6),
      Offset(238, 18),
      Offset(252, 44),
      Offset(240, 64),
      Offset(224, 60),
      Offset(204, 50)
    ],
        influence: [
          ('dominion', 0.9),
          ('compact', 0.4),
          ('giants', 0.4)
        ]),
    ChartZone('tear', 'The Hollow Cape', 'Le Cap Creux', Offset(226, 110), [
      Offset(240, 64),
      Offset(252, 44),
      Offset(250, 86),
      Offset(246, 120),
      Offset(232, 116),
      Offset(226, 92),
      Offset(224, 70)
    ], influence: [
      ('vigil', 1.0)
    ]),
    ChartZone('fen', 'The Grey Fen', 'Le Marais gris', Offset(86, 158), [
      Offset(40, 150),
      Offset(70, 136),
      Offset(104, 142),
      Offset(130, 156),
      Offset(112, 172),
      Offset(70, 174),
      Offset(44, 166)
    ], influence: [
      ('mire', 1.0),
      ('kindly', 0.4)
    ]),
    ChartZone('sea_cliffs', 'The Wrack Cliffs', 'Les Falaises du Varech',
        Offset(200, 150), [
      Offset(150, 128),
      Offset(190, 120),
      Offset(232, 132),
      Offset(250, 150),
      Offset(232, 170),
      Offset(196, 172),
      Offset(164, 160)
    ],
        influence: [
          ('penitents', 0.9),
          ('crows', 0.3)
        ]),
    ChartZone('sea_cliffs', 'The Lantern Isles', 'Les Îles de la Lanterne',
        Offset(128, 126), [
      Offset(112, 92),
      Offset(128, 84),
      Offset(144, 92),
      Offset(142, 108),
      Offset(126, 116),
      Offset(110, 106)
    ],
        influence: [
          ('dominion', 1.0)
        ]),
  ],
  ranges: [
    ChartRange(
        'The Rime Teeth',
        'Les Dents de Givre',
        [Offset(204, 34), Offset(216, 44), Offset(230, 50), Offset(244, 50)],
        5.0,
        snow: true,
        ember: false),
    ChartRange('The Scaffold Crags', 'Les Rocs des Échafauds',
        [Offset(148, 40), Offset(156, 52), Offset(166, 58)], 4.0,
        snow: false, ember: false),
    ChartRange('The Firebacks', 'Les Dos-de-Feu',
        [Offset(196, 74), Offset(208, 66), Offset(222, 78)], 4.4,
        snow: false, ember: true),
    ChartRange('The Vigil Ridge', 'La Crête de la Veille',
        [Offset(236, 84), Offset(246, 104), Offset(248, 120)], 4.6,
        snow: true, ember: false),
    ChartRange('The Alster Downs', 'Les Collines d’Alster',
        [Offset(24, 50), Offset(40, 60), Offset(52, 74)], 3.4,
        snow: false, ember: false),
    ChartRange('The Lantern Cliffs', 'Les Falaises de la Lanterne',
        [Offset(116, 86), Offset(130, 84), Offset(142, 94)], 3.6,
        snow: false, ember: false),
  ],
  features: [
    ChartFeature(
        ChartFeatureKind.village, Offset(22, 50), 'Hedgefold', 'Clos-des-Haies',
        noteEn: 'hill farms of the Vale', noteFr: 'fermes du Val'),
    ChartFeature(
        ChartFeatureKind.village, Offset(46, 54), 'Millbrook', 'Ru-du-Moulin',
        noteEn: 'a mill on the Vale brook',
        noteFr: 'un moulin sur le ru du Val'),
    ChartFeature(ChartFeatureKind.village, Offset(30, 78), 'Tallow Street',
        'la Rue du Suif',
        noteEn: 'Alster’s chalked street', noteFr: 'la rue marquée à la craie'),
    ChartFeature(ChartFeatureKind.village, Offset(71, 26), 'the Veiled Camp',
        'le Camp des Voilés',
        noteEn: 'the Waste’s scavengers',
        noteFr: 'les fouilleurs de la Désolation'),
    ChartFeature(ChartFeatureKind.village, Offset(120, 40), 'the Salt Pans',
        'les Marais salants',
        noteEn: 'salt flats below Saltmouth', noteFr: 'sous Bouche-de-Sel'),
    ChartFeature(ChartFeatureKind.village, Offset(140, 22),
        'the Wreckers’ Road', 'la Route des Naufrageurs',
        noteEn: 'the coast road, worked on stormy nights',
        noteFr: 'la route côtière'),
    ChartFeature(ChartFeatureKind.village, Offset(182, 36), 'the Slag Kilns',
        'les Fours à scories',
        noteEn: 'Emberwick’s kilns and heaps', noteFr: 'les fours d’Emberwick'),
    ChartFeature(ChartFeatureKind.village, Offset(184, 54),
        'the Reckoning Wall', 'le Mur des Comptes',
        noteEn: 'the Quarter’s wall of names', noteFr: 'le mur des noms'),
    ChartFeature(ChartFeatureKind.village, Offset(160, 76), 'the Dawn Wall',
        'le Mur de l’Aube',
        noteEn: 'the camp’s palisade', noteFr: 'la palissade du camp'),
    ChartFeature(ChartFeatureKind.village, Offset(212, 88), 'the Hot Springs',
        'les Sources chaudes',
        noteEn: 'the only warm valley on the coast',
        noteFr: 'la seule vallée tiède'),
    ChartFeature(ChartFeatureKind.village, Offset(60, 146), 'the Reed Gate',
        'la Porte des Roseaux',
        noteEn: 'the fen’s door', noteFr: 'la porte du marais'),
    ChartFeature(ChartFeatureKind.village, Offset(80, 160), 'the Bell Road',
        'la Route des Cloches',
        noteEn: 'a causeway of bells through the reeds',
        noteFr: 'une chaussée de cloches'),
    ChartFeature(ChartFeatureKind.village, Offset(186, 146), 'the Rope Stair',
        'l’Escalier de corde',
        noteEn: 'down the Wrack Cliffs', noteFr: 'au bas des falaises'),
    ChartFeature(ChartFeatureKind.village, Offset(182, 162), 'the False Lamps',
        'les Fausses Lampes',
        noteEn: 'the wreckers’ lights on the point',
        noteFr: 'les feux des naufrageurs'),
    ChartFeature(ChartFeatureKind.village, Offset(170, 158),
        'the Ossuary Galleries', 'les Galeries de l’ossuaire',
        noteEn: 'catacombs that meet the water',
        noteFr: 'des catacombes sur l’eau'),
    ChartFeature(ChartFeatureKind.village, Offset(212, 42), 'the Milestones',
        'les Bornes',
        noteEn: 'one for every pilgrim’s mile',
        noteFr: 'une par mille de pèlerin'),
    ChartFeature(ChartFeatureKind.village, Offset(204, 70), 'the Ember Run',
        'les Rapides de braise',
        noteEn: 'the frost river’s rapids', noteFr: 'les rapides du fleuve'),
    ChartFeature(ChartFeatureKind.village, Offset(236, 62), 'the Frost Quarry',
        'la Carrière du Givre',
        noteEn: 'the giants’ quarries', noteFr: 'les carrières des géants'),
    ChartFeature(ChartFeatureKind.village, Offset(235, 121), 'the Glass Strand',
        'la Grève de verre',
        noteEn: 'where the tear first breathed',
        noteFr: 'où la déchirure a soufflé'),
    ChartFeature(ChartFeatureKind.village, Offset(232, 100),
        'the Lantern Train', 'le Chapelet de lanternes',
        noteEn: 'lanterns strung toward the tear', noteFr: 'vers la déchirure'),
    ChartFeature(ChartFeatureKind.village, Offset(119, 108), 'the Salt Marsh',
        'le Marais salé',
        noteEn: 'at the foot of the cliffs', noteFr: 'au pied des falaises'),
    ChartFeature(ChartFeatureKind.village, Offset(115, 94), 'the Cliff Lamps',
        'les Lampes des falaises',
        noteEn: 'the Wickwardens’ lights', noteFr: 'les feux des Gardemèches'),
    ChartFeature(ChartFeatureKind.village, Offset(136, 104),
        'the Admiralty Yards', 'les Chantiers de l’Amirauté',
        noteEn: 'the White Fleet’s slips', noteFr: 'les cales de la Flotte'),
    ChartFeature(
        ChartFeatureKind.village, Offset(150, 120), 'Lowtide', 'Basse-Marée',
        noteEn: 'a Tide-Kin village on a drowned isle',
        noteFr: 'un village tidekin'),
    ChartFeature(ChartFeatureKind.seat, Offset(128, 100), 'The Lantern Throne',
        'Le Trône de la Lanterne',
        noteEn: 'the First Lantern over the Throne',
        noteFr: 'la Première Lanterne',
        clan: 'dominion',
        landmark: 'candlehold'),
    ChartFeature(ChartFeatureKind.seat, Offset(194, 24),
        'The Spire of Judgment', 'La Flèche du Jugement',
        noteEn: 'the Inquisition’s mother-house',
        noteFr: 'la maison-mère de l’Inquisition',
        clan: 'dominion',
        landmark: 'spire'),
    ChartFeature(
        ChartFeatureKind.seat, Offset(172, 42), 'Anvil Gate', 'Porte-Enclume',
        noteEn: 'the Compact’s hall-town under the Scaffold Crags',
        noteFr: 'la ville-halle du Pacte',
        clan: 'compact',
        landmark: ''),
    ChartFeature(ChartFeatureKind.seat, Offset(90, 150), 'The Heron’s Wake',
        'Le Sillage du Héron',
        noteEn: 'the Mire Courts’ hall on stilts in the fen',
        noteFr: 'la halle des Cours sur pilotis',
        clan: 'mire',
        landmark: ''),
    ChartFeature(ChartFeatureKind.seat, Offset(142, 48), 'The Brig', 'Le Brick',
        noteEn: 'the Salt Crows’ island fort off Saltmouth',
        noteFr: 'le fort des Corneilles',
        clan: 'crows',
        landmark: ''),
    ChartFeature(ChartFeatureKind.seat, Offset(236, 92), 'The Vigil’s Wall',
        'Le Mur de la Veille',
        noteEn: 'the Grey Vigil’s wall on the last ridge',
        noteFr: 'sur la dernière crête',
        clan: 'vigil',
        landmark: ''),
    ChartFeature(ChartFeatureKind.seat, Offset(216, 104), 'The Exorcists’ Gate',
        'La Porte des Exorcistes',
        noteEn: 'the Penitents’ shrine at the top of the Exorcists’ Road',
        noteFr: 'le sanctuaire des Pénitents',
        clan: 'penitents',
        landmark: ''),
    ChartFeature(
        ChartFeatureKind.seat, Offset(244, 46), 'Highhearth', 'Haut-Âtre',
        noteEn: 'forty giants, a fire six hundred years old',
        noteFr: 'quarante géants',
        clan: 'giants',
        landmark: 'highhearth'),
    ChartFeature(ChartFeatureKind.seat, Offset(206, 82), 'Akagiri', 'Akagiri',
        noteEn: 'the oni village above the springs',
        noteFr: 'le village oni',
        clan: 'oni',
        landmark: 'akagiri'),
    ChartFeature(ChartFeatureKind.seat, Offset(60, 160), 'The Kindly Hill',
        'La Colline Bienveillante',
        noteEn: 'where it is always a summer evening',
        noteFr: 'toujours un soir d’été',
        clan: 'kindly',
        landmark: 'kindly'),
    ChartFeature(
        ChartFeatureKind.seat, Offset(150, 120), 'Lowtide', 'Basse-Marée',
        noteEn: 'the Tide-Kin, one drowned island at a time',
        noteFr: 'les Tidekin',
        clan: 'tidekin',
        landmark: ''),
    ChartFeature(ChartFeatureKind.seat, Offset(101, 107),
        'The Open Hand’s hall', 'La halle de la Main Ouverte',
        noteEn: 'a ruin on the salt marsh; the lost clan',
        noteFr: 'une ruine ; le clan perdu',
        clan: 'open_hand',
        landmark: ''),
    ChartFeature(ChartFeatureKind.bridge, Offset(34, 70), 'The Stone Bridge',
        'Le Pont de Pierre',
        angle: 0.1),
    ChartFeature(ChartFeatureKind.bridge, Offset(208, 52), 'Rimewell’s bridge',
        'le pont de Rimewell',
        angle: 1.2),
    ChartFeature(ChartFeatureKind.bridge, Offset(222, 30), 'the river gate',
        'la porte fluviale',
        angle: 1.3),
    ChartFeature(ChartFeatureKind.bridge, Offset(80, 157),
        'the Bell Road causeway', 'la chaussée des Cloches',
        angle: 0.5),
    ChartFeature(ChartFeatureKind.bridge, Offset(40, 68), 'the Vale bridge',
        'le pont du Val',
        angle: 0.9),
    ChartFeature(
        ChartFeatureKind.giant,
        Offset(36, 112),
        'the stone giant of Alster’s harbour',
        'le géant de pierre du port d’Alster'),
    ChartFeature(
        ChartFeatureKind.giant,
        Offset(134, 32),
        'the giant in Saltmouth’s harbour mouth',
        'le géant de la passe de Bouche-de-Sel'),
    ChartFeature(ChartFeatureKind.site, Offset(115, 94), 'The Cliff Lamps',
        'Les Lampes des falaises',
        noteEn: 'Wickwardens · Keep the Light',
        noteFr: 'Gardemèches',
        atSea: false),
    ChartFeature(ChartFeatureKind.site, Offset(166, 56), 'Ashen Landing',
        'Le Débarcadère des Cendres',
        noteEn: 'Dominion · A Light for the Harbour',
        noteFr: 'Domaine',
        atSea: false),
    ChartFeature(ChartFeatureKind.site, Offset(164, 66),
        'Cinder Row & the Scaffold Yards', 'La Rangée des Cendres',
        noteEn: 'Cinder Compact · the Scaffold Yards',
        noteFr: 'Pacte des Cendres',
        atSea: false),
    ChartFeature(ChartFeatureKind.site, Offset(236, 62), 'The Frost Quarry',
        'La Carrière du Givre',
        noteEn: 'Cinder Compact · Frost Quarry',
        noteFr: 'Pacte des Cendres',
        atSea: false),
    ChartFeature(ChartFeatureKind.site, Offset(222, 100), 'The Shroud Vigil',
        'La Veille du Linceul',
        noteEn: 'Grey Vigil · the last ridge',
        noteFr: 'Veille Grise',
        atSea: false),
    ChartFeature(ChartFeatureKind.site, Offset(74, 150), 'The Changeling Fen',
        'Le Marais des Changelins',
        noteEn: 'Mire Courts · the fever-bark woods',
        noteFr: 'Cours du Marais',
        atSea: false),
    ChartFeature(ChartFeatureKind.site, Offset(200, 150), 'The Exorcists’ Road',
        'La Route des Exorcistes',
        noteEn: 'Ashen Penitents · a shrine on the cliffs',
        noteFr: 'Pénitents',
        atSea: false),
    ChartFeature(ChartFeatureKind.site, Offset(108, 36), 'The Salt Road toll',
        'Le péage de la Route du Sel',
        noteEn: 'Salt Ledger · the Salt Tithe',
        noteFr: 'Registre du Sel',
        atSea: false),
    ChartFeature(ChartFeatureKind.site, Offset(126, 70), 'The Tide-Kin shoals',
        'Les hauts-fonds tidekin',
        noteEn: 'Tide-Kin · a parley at sea', noteFr: 'Tidekin', atSea: true),
    ChartFeature(ChartFeatureKind.site, Offset(216, 92), 'The Oni springs',
        'Les sources des oni',
        noteEn: 'the oni · Akagiri’s hot springs',
        noteFr: 'les oni',
        atSea: false),
    ChartFeature(ChartFeatureKind.site, Offset(46, 44), 'The Hooded Chapel',
        'La Chapelle encapuchonnée',
        noteEn: 'Inquisition · the Hooded Lantern',
        noteFr: 'Inquisition',
        atSea: false),
    ChartFeature(ChartFeatureKind.site, Offset(239, 28), 'The Giants’ Hall',
        'La Halle des Géants',
        noteEn: 'giants · Highhearth’s moot', noteFr: 'géants', atSea: false),
  ],
  tradeRoads: [
    (Offset(34, 72), Offset(46, 44)),
    (Offset(128, 30), Offset(108, 36)),
    (Offset(108, 36), Offset(76, 24)),
    (Offset(158, 70), Offset(166, 56)),
    (Offset(166, 56), Offset(180, 48)),
    (Offset(180, 48), Offset(164, 66)),
    (Offset(164, 66), Offset(194, 24)),
    (Offset(244, 46), Offset(236, 62)),
    (Offset(236, 62), Offset(238, 74)),
    (Offset(244, 46), Offset(252, 22)),
    (Offset(236, 98), Offset(222, 100)),
    (Offset(222, 100), Offset(240, 134)),
    (Offset(60, 160), Offset(74, 150)),
    (Offset(176, 150), Offset(200, 150)),
    (Offset(200, 150), Offset(96, 164)),
    (Offset(206, 82), Offset(216, 92)),
    (Offset(216, 92), Offset(208, 50)),
    (Offset(128, 100), Offset(112, 94)),
    (Offset(174, 30), Offset(208, 50)),
    (Offset(222, 32), Offset(238, 74)),
    (Offset(34, 72), Offset(22, 50)),
    (Offset(34, 72), Offset(46, 54)),
    (Offset(108, 22), Offset(64, 34)),
    (Offset(128, 30), Offset(120, 40)),
    (Offset(128, 30), Offset(140, 22)),
    (Offset(174, 30), Offset(182, 36)),
    (Offset(158, 70), Offset(160, 76)),
    (Offset(206, 82), Offset(212, 88)),
    (Offset(60, 160), Offset(60, 146)),
    (Offset(60, 160), Offset(80, 160)),
    (Offset(176, 150), Offset(186, 146)),
    (Offset(176, 150), Offset(182, 162)),
    (Offset(96, 164), Offset(170, 158)),
    (Offset(208, 50), Offset(212, 42)),
    (Offset(244, 46), Offset(236, 62)),
    (Offset(240, 134), Offset(240, 120)),
    (Offset(236, 98), Offset(232, 100)),
    (Offset(128, 100), Offset(118, 112)),
    (Offset(128, 100), Offset(112, 94)),
    (Offset(128, 100), Offset(136, 104)),
    (Offset(180, 48), Offset(172, 42)),
    (Offset(206, 82), Offset(216, 104)),
    (Offset(238, 74), Offset(238, 92)),
    (Offset(180, 48), Offset(184, 54)),
  ],
);

final ChartGeography chartWorldC = ChartGeography(
  places: {
    'alster': Offset(72.286, 135.143),
    'crash': Offset(104, 134),
    'sleeper': Offset(118, 118),
    'wells': Offset(112, 100),
    'saltmouth': Offset(90.667, 87.85),
    'storm': Offset(122, 60),
    'camp': Offset(160, 98),
    'quarter': Offset(167, 90),
    'spire': Offset(190, 39),
    'emberwick': Offset(176, 38),
    'akagiri': Offset(216, 56),
    'wrack': Offset(224, 110),
    'cloister': Offset(206, 126),
    'court': Offset(216, 92),
    'kindly': Offset(196, 108),
    'reliquary': Offset(126, 20),
    'heart': Offset(136, 14),
    'rimewell': Offset(150, 40),
    'highhearth': Offset(94, 24),
    'shore': Offset(244, 50),
    'anchorage': Offset(196, 14),
    'greyhithe': Offset(228, 38),
    'wreck': Offset(220.1, 6),
    'battle': Offset(234, 62),
    'candlehold': Offset(24, 66),
  },
  lands: [
    [
      Offset(60, 172),
      Offset(46, 140),
      Offset(50, 104),
      Offset(70, 82),
      Offset(100, 74),
      Offset(124, 86),
      Offset(140, 110),
      Offset(150, 140),
      Offset(144, 172)
    ],
    [
      Offset(70, 6),
      Offset(104, 4),
      Offset(140, 8),
      Offset(176, 4),
      Offset(214, 8),
      Offset(244, 20),
      Offset(252, 56),
      Offset(246, 90),
      Offset(232, 118),
      Offset(210, 136),
      Offset(182, 142),
      Offset(160, 130),
      Offset(146, 108),
      Offset(160, 86),
      Offset(190, 76),
      Offset(212, 66),
      Offset(200, 46),
      Offset(166, 44),
      Offset(130, 50),
      Offset(100, 54),
      Offset(76, 40)
    ],
    [
      Offset(8, 60),
      Offset(24, 48),
      Offset(40, 56),
      Offset(38, 76),
      Offset(22, 84),
      Offset(8, 76)
    ],
    [Offset(14, 94), Offset(28, 90), Offset(32, 102), Offset(18, 106)],
    [Offset(4, 36), Offset(16, 32), Offset(18, 44), Offset(6, 46)],
  ],
  rivers: [
    [
      Offset(66, 170),
      Offset(74, 140),
      Offset(82, 110),
      Offset(86, 90),
      Offset(84, 76)
    ],
    [Offset(110, 6), Offset(118, 24), Offset(130, 46), Offset(150, 60)],
  ],
  labels: [
    ChartLabel('the Narrow Sea', 'la Mer Étroite', 120, 72, 1, sea: true),
    ChartLabel('the Open Water', 'la Haute Mer', 30, 150, 1, sea: true),
    ChartLabel('the Grey Water', 'l’Eau Grise', 250, 110, 1, sea: true),
  ],
  zones: [
    ChartZone('temperate', 'The Alster Marches', 'Les Marches d’Alster',
        Offset(70, 130), [
      Offset(60, 172),
      Offset(46, 140),
      Offset(50, 104),
      Offset(70, 82),
      Offset(96, 84),
      Offset(96, 120),
      Offset(90, 160),
      Offset(84, 172)
    ],
        influence: [
          ('dominion', 1.0),
          ('crows', 0.35)
        ]),
    ChartZone('desert', 'The Waste', 'La Désolation', Offset(126, 128), [
      Offset(96, 84),
      Offset(124, 86),
      Offset(140, 110),
      Offset(150, 140),
      Offset(140, 160),
      Offset(112, 150),
      Offset(96, 120)
    ], influence: []),
    ChartZone(
        'arid_coast', 'The Salt Coast', 'La Côte de Sel', Offset(98, 106), [
      Offset(70, 82),
      Offset(100, 74),
      Offset(124, 86),
      Offset(116, 96),
      Offset(90, 96),
      Offset(74, 92)
    ],
        influence: [
          ('crows', 1.0),
          ('dominion', 0.4)
        ]),
    ChartZone('sea_cliffs', 'The Cove', 'La Crique', Offset(170, 140), [
      Offset(146, 108),
      Offset(160, 86),
      Offset(190, 76),
      Offset(196, 96),
      Offset(182, 118),
      Offset(160, 130)
    ], influence: [
      ('dominion', 0.9)
    ]),
    ChartZone('fen', 'The Grey Fen', 'Le Marais gris', Offset(214, 148), [
      Offset(190, 76),
      Offset(212, 66),
      Offset(232, 86),
      Offset(232, 118),
      Offset(210, 136),
      Offset(182, 142),
      Offset(182, 118),
      Offset(196, 96)
    ], influence: [
      ('mire', 1.0),
      ('kindly', 0.4)
    ]),
    ChartZone(
        'ashlands', 'The Ash Flats', 'Les Plaines de cendre', Offset(150, 80), [
      Offset(130, 50),
      Offset(166, 44),
      Offset(200, 46),
      Offset(212, 66),
      Offset(190, 76),
      Offset(160, 86),
      Offset(140, 76)
    ],
        influence: [
          ('compact', 0.9),
          ('penitents', 0.5),
          ('dominion', 0.5)
        ]),
    ChartZone(
        'volcanic', 'The Red Hills', 'Les Collines rouges', Offset(240, 98), [
      Offset(200, 46),
      Offset(224, 40),
      Offset(240, 60),
      Offset(232, 86),
      Offset(212, 66)
    ],
        influence: [
          ('oni', 0.8),
          ('compact', 0.5)
        ]),
    ChartZone(
        'frost', 'The Frost Reach', 'Les Confins du Givre', Offset(176, 26), [
      Offset(70, 6),
      Offset(104, 4),
      Offset(140, 8),
      Offset(176, 4),
      Offset(200, 20),
      Offset(200, 46),
      Offset(166, 44),
      Offset(130, 50),
      Offset(100, 54),
      Offset(76, 40)
    ],
        influence: [
          ('dominion', 0.9),
          ('compact', 0.4),
          ('giants', 0.4)
        ]),
    ChartZone('tear', 'The Hollow Cape', 'Le Cap Creux', Offset(236, 20), [
      Offset(176, 4),
      Offset(214, 8),
      Offset(244, 20),
      Offset(252, 56),
      Offset(240, 60),
      Offset(224, 40),
      Offset(200, 46),
      Offset(200, 20)
    ], influence: [
      ('vigil', 1.0)
    ]),
    ChartZone('sea_cliffs', 'The Lantern Isles', 'Les Îles de la Lanterne',
        Offset(24, 118), [
      Offset(8, 60),
      Offset(24, 48),
      Offset(40, 56),
      Offset(38, 76),
      Offset(22, 84),
      Offset(8, 76)
    ],
        influence: [
          ('dominion', 1.0)
        ]),
  ],
);
