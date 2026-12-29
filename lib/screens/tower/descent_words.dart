// The Tower's words a Green Descent says its own way (2.10.451, #1760,
// Narrative's docs/proposals/green-descent-words.md): during a descent a
// screen reads the descent's key in place of the Tower's. One table, so a
// screen only asks for the Tower's key and whether it is a descent.

/// The descent's key for a Tower key (sections A and C).
const Map<String, String> _descentKeyOf = {
  'tower_floor_boss': 'descent_floor_boss',
  'tower_floor_warden': 'descent_floor_warden',
  'tower_close_boss': 'descent_close_boss',
  'tower_name': 'descent_title',
  'tower_hint_people': 'descent_hint_people',
  'tower_climb': 'descent_go',
  'tower_heat_plain': 'descent_heat_plain',
  'tower_heat_plain_line': 'descent_heat_plain_line',
  'tower_heat_locked': 'descent_heat_locked',
  'tower_carte_locked': 'descent_carte_locked',
  'tower_heat_flame_line': 'descent_heat_flame_line',
  'tower_heat_pyre_line': 'descent_heat_pyre_line',
  'tower_heat_ash_line': 'descent_heat_ash_line',
  'tower_carte_best': 'descent_best',
  'tower_best': 'descent_best',
  'tower_runs_line': 'descent_runs_line',
  'tower_cleared': 'descent_cleared',
  'tower_next_loot': 'descent_next_loot',
  'tower_place_lost': 'descent_place_lost',
  'tower_gift_health': 'descent_gift_health',
  'tower_recap_place': 'descent_recap_place',
  'tower_recap_floor': 'descent_recap_floor',
  'tower_end_floors': 'descent_end_depths',
  'tower_death': 'descent_death',
  'tower_victory': 'descent_victory',
  'tower_left': 'descent_left',
  'tower_climb_over_title': 'descent_climb_over_title',
  'tower_climb_over_confirm': 'descent_climb_over_confirm',
  'tower_climb_over': 'descent_climb_over',
  'tower_climb_again': 'descent_again_other',
  'tower_climb_same': 'descent_again_same',
  'tower_continue': 'descent_continue',
  'tower_leave': 'descent_leave',
  'tower_leave_confirm': 'descent_leave_confirm',
  'tower_no_retreat': 'descent_no_retreat',
  'tower_fight_resumed_last': 'descent_fight_resumed_last',
  'tower_fight_closed_third': 'descent_fight_closed_third',
  'tower_spoils_title': 'descent_spoils_title',
  'tower_spoils_loot_title': 'descent_spoils_loot_title',
  'tower_recap_hint_gear': 'descent_recap_hint_gear',
};

/// The merchant's and the Bargains' lines that name the stair (section D):
/// the descent's reads `<key>_descent`. The Courtier's Hex cost waits for
/// #1757 (a Hex does nothing in a descent yet) and keeps the Tower's line.
const Set<String> _descentSuffixed = {
  'tower_merchant_title',
  'tower_merchant_body',
  'tower_merchant_leave',
  'tower_market_smith_later',
  'tower_bargain_broker_body',
  'tower_bargain_broker_cost_text',
  'tower_bargain_croupier_gain_text',
  'tower_bargain_courtier_body',
  'tower_bargain_courtier_gain_text',
  'tower_bargain_body',
  'tower_bargain_gain_text',
  'tower_bargain_cost_text',
};

/// The key a screen reads for the Tower's [key]: the descent's own during
/// a [descent], else [key].
String towerKeyFor(String key, {required bool descent}) {
  if (!descent) return key;
  if (_descentKeyOf[key] case final k?) return k;
  return _descentSuffixed.contains(key) ? '${key}_descent' : key;
}
