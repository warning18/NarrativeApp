/// Icon paths for enemies (generated from enemies.json). The file name
/// matches the enemy's id exactly.
class EnemyIcons {
  EnemyIcons._();

  static String pathFor(String enemyId) =>
      'assets/icons/enemies/${_borrowed[enemyId] ?? enemyId}.png';

  /// Enemies drawn with another's icon until they have their own: the
  /// v1.176-v1.182 foes as the nearest of their kind.
  static const Map<String, String> _borrowed = {
    // v1.196's chapter 1: the casino's first fight, the wreck's
    // scavengers and the Inquisitor-General.
    'den_bouncer': 'slum_thug',
    'den_looter': 'street_bandit',
    'sore_loser': 'slum_thug',
    'aurel_vane': 'inquisition_high_warden',
    'rime_bailiff': 'bone_sexton',
    // v1.196's chapter 7-8 bosses: the other two claimants to the Lantern
    // Throne and the Tear-Herald (the Regent, claimant_vane, has his own
    // icon since v1.456).
    'claimant_tallis': 'angel_sentinel',
    'tear_herald': 'void_archon',
    // v1.413's Brother Clement (Lysa's arc), the porcelain mask, until UX
    // draws him.
    'brother_clement': 'masked_penitent',
    // The Green Descent's foes without a drawing of their own yet (v2.10.190):
    // the nearest of their kind. Art's seven (the howlers, the jaguar, the
    // strangler fig, the moss warden, the stone sentinel, the waking finger and
    // the Gardener) have theirs since v2.10.243.
    'descent_leafcutters': 'harbor_rat',
    'descent_caiman': 'plague_hound',
    'descent_thorn_liana': 'kraken_arm',
    'descent_lantern_husk': 'iron_golem',
    'descent_bone_keeper': 'bone_warden',
    'descent_relic_hunters': 'inquisition_auxiliary',
    'descent_crow_expedition': 'smuggler_captain',
    // The Tower's giants (Core's rules 26): drawn on their own page, not as
    // an icon; the nearest giant for a list or a card.
    'tower_lantern_giant': 'frost_kept_giant',
    'tower_banner_shroud': 'frost_kept_giant',
  };

  static const List<String> allIds = [
    'angel_judicator',
    'angel_sentinel',
    'aurel_vane',
    'bone_sexton',
    'bone_warden',
    'brine_jack',
    'brother_clement',
    'catacomb_ghoul',
    'champion_compact',
    'champion_crows',
    'champion_dominion',
    'champion_mire',
    'champion_penitents',
    'champion_vigil',
    'claimant_morrow',
    'claimant_tallis',
    'claimant_vane',
    'compact_anvil_deaf_tove',
    'compact_quarryman_brodin',
    'cultist_acolyte',
    'demon_imp',
    'demon_tormentor',
    'den_bouncer',
    'den_looter',
    'descent_bone_keeper',
    'descent_caiman',
    'descent_crow_expedition',
    'descent_gardener',
    'descent_howler_pack',
    'descent_jaguar',
    'descent_lantern_husk',
    'descent_leafcutters',
    'descent_moss_warden',
    'descent_relic_hunters',
    'descent_stone_sentinel',
    'descent_strangler_fig',
    'descent_thorn_liana',
    'descent_waking_finger',
    'dock_overseer',
    'drowned_pilgrim',
    'frost_kept_giant',
    'glass_shepherd',
    'grosh_turned',
    'harbor_rat',
    'hollow_court_inquisitor',
    'hollow_court_zealot',
    'hollow_reflection',
    'horn_taker',
    'inquisition_auxiliary',
    'inquisition_high_warden',
    'inquisition_legate',
    'inquisition_penitent',
    'inquisition_soldier',
    'inquisition_warden',
    'iron_golem',
    'kelda_turned',
    'knell_keeper',
    'kraken_arm',
    'kroll_the_branded',
    'liora_turned',
    'malrik_turned',
    'maren_turned',
    'masked_penitent',
    'mire_herons_wake_wen',
    'mire_returned_sedge',
    'plague_hound',
    'purifier_vell',
    'rat_matriarch',
    'rime_bailiff',
    'sable_turned',
    'slum_thug',
    'smuggler_captain',
    'sore_loser',
    'strand_colossus',
    'street_bandit',
    'tear_herald',
    'tear_spawn',
    'teind_rider',
    'tobin_turned',
    'tower_banner_shroud',
    'tower_lantern_giant',
    'unmade_knight',
    'vess_turned',
    'vigil_candlebearer_ysel',
    'vigil_spearman_halvard',
    'void_archon',
    'void_hound',
    'void_manifestation',
    'void_sovereign',
    'void_stalker',
    'void_wisp',
    'white_admiral',
    'white_soldier',
    'wreck_scavenger',
  ];
}
