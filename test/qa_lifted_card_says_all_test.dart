// QA guard (2.10.552, the print cards): a card says one number and one word,
// and lifted it says the rest. Nothing a player chooses by was lost with the
// old face: the element, a stun, what a splash does to the others, a piece's
// resistances and elemental damage, its set, the stat a skill raises, a die
// with no Mana face for a caster. The user's own cut stays out: no comparison
// with the piece worn.
// Each reward is drawn twice on the floor's own page, with the old face (the
// switch off) and with the print one, and lifted: every fact of the old one
// is on the new card or under the hand.
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:narrative_data_app/data/tower/tower_bot.dart';
import 'package:narrative_data_app/data/tower/tower_hero.dart';
import 'package:narrative_data_app/data/tower/tower_rewards.dart'
    show towerDieHasInk;
import 'package:narrative_data_app/data/tower/tower_progress.dart';
import 'package:narrative_data_app/data/tower/tower_run.dart';
import 'package:narrative_data_app/data/tower/tower_tables.dart';
import 'package:narrative_data_app/l10n/app_locale.dart';
import 'package:narrative_data_app/screens/tower/ink/ink_sprites.dart';
import 'package:narrative_data_app/screens/tower/tower_styled_card.dart'
    show towerPrintCardsOn;

import 'support/fonts.dart';
import 'support/tower_screens_152.dart';

/// The rewards read, and one fact of each that must be there.
const _facts = {
  'skill:mage_chain_lightning': 'others',
  _rare: 'others',
  'skill:radiant_judgment': 'Stun for 1 turn',
  'skill:second_wind': 'More health for the rest of the climb',
  'gear:harborwatch_cutlass': 'Water Dmg 1',
  'gear:cloak_frostward': 'Ice Resist 3',
  // "No Mana face", a mage's "No Ink face".
  _noInk: 'face for your spells',
};

const _rare = 'rankUp:warrior_whirlwind';

/// Any die with no Mana face, offered to a hero with spells.
const _noInk = 'die with no Mana face';

void main() {
  tearDown(() => towerPrintCardsOn = true);

  testWidgets('the lifted card says all the old face said', (tester) async {
    // The first table that offers each, from the bot's climbs.
    final found = <String, (TowerRun, int)>{};
    void climb(int seed, String calling, TowerProgress progress,
            {int rules = towerRulesLive, Iterable<String>? only}) =>
        playTowerRun(
            seed: seed,
            data: data152,
            professionId: calling,
            progress: progress,
            events: towerEventsLive,
            rules: rules,
            choice: (run) {
              if (!run.atPouchStep) {
                for (final (i, r) in run.offer.indexed) {
                  final key = r.kind == TowerRewardKind.die
                      ? !towerDieHasInk(r.id, data152.dice) &&
                              towerHeroOf(run, data152).knownSpells.isNotEmpty
                          ? _noInk
                          : ''
                      : '${r.kind.name}:${r.id}';
                  if ((only ?? _facts.keys).contains(key)) {
                    found.putIfAbsent(key, () => (run, i));
                  }
                }
              }
              return towerBotChoice(run, clans: data152.clans);
            });
    // Whirlwind's rank-up is rare (once in some 30 climbs, by luck): from the
    // rules before the oaths', whose climbs are known to meet it. The card is
    // the same one.
    for (var seed = 1; seed <= 30 && found[_rare] == null; seed++) {
      climb(seed, 'warrior', towerAllUnlocked,
          rules: towerOathTermsRules - 1, only: const [_rare]);
    }
    for (final progress in [towerAllUnlocked, const TowerProgress()]) {
      for (final calling in ['mage', 'cleric', 'warrior', 'rogue', 'ranger']) {
        for (var seed = 1; seed <= 30 && found.length < _facts.length; seed++) {
          climb(seed, calling, progress);
        }
      }
    }
    expect(found.keys.toSet(), _facts.keys.toSet(), reason: 'all offered');

    await tester.runAsync(loadAppFonts);
    rootBundle.clear();
    InkSprites.reset();

    /// The words on card [i] of [run] and under the hand, lifted.
    Future<String> said(TowerRun run, int i, {required bool print}) async {
      towerPrintCardsOn = print;
      final rig = Rig152(tester, '', AppLanguage.en);
      await rig.boot(runPrefs152(run), size: const Size(384, 832));
      await rig.openTower();
      await rig.settle(4);
      await tester.tap(find.byKey(Key('tower_card_$i')).first,
          warnIfMissed: false);
      await rig.settle(5);
      return [
        for (final at in ['tower_card_$i', 'tower_card_detail'])
          for (final e in find
              .descendant(
                  of: find.byKey(Key(at)), matching: find.byType(RichText))
              .evaluate())
            (e.widget as RichText).text.toPlainText(),
      ].join(' / ');
    }

    final wrong = <String>[];
    for (final MapEntry(key: key, value: (run, i)) in found.entries) {
      final before = await said(run, i, print: false);
      final now = await said(run, i, print: true);
      expect(before, contains(_facts[key]), reason: '$key, the old face');
      final low = now.toLowerCase();
      for (final part in before.split(RegExp(' / | \u00b7 |, |\n'))) {
        // The comparison with the piece worn ("ATK 2 \u22121") is out by the
        // user's choice; the stat's "INT 3\u21924" is a "+1 INT" now.
        final fact = (key.startsWith('gear')
                ? part.replaceFirst(RegExp(r'\s[+\u2212]\d+$'), '')
                : part.replaceFirstMapped(
                    RegExp(r'^([A-Z]{3}) -?\d+\u2192\d+$'),
                    (m) => '+1 ${m[1]}'))
            .trim()
            .toLowerCase();
        final words = RegExp(r"[a-z][a-z']*|\d+").allMatches(fact);
        if (words.isEmpty || low.contains(fact)) continue;
        // "Damage 12" is a 12 over DAMAGE on the card.
        final whole = low.split(RegExp("[^a-z0-9']+")).toSet();
        if (words.every((w) => whole.contains(w[0]))) continue;
        wrong.add('$key: "$fact" not in: $now');
      }
    }
    expect(wrong, isEmpty);
  }, timeout: const Timeout(Duration(minutes: 5)));
}
