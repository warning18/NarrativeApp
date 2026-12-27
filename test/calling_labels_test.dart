// The Drawer's ink names (v2.10.383): the hooks Narrative's words go
// through. A skill's own `name` (and `name_fr`) in skills.json is read
// before the id (skillDisplayName), and five shared labels have a
// `<key>_mage` variant read for a mage (callingLabelKeys), every other
// calling keeping today's word. The words themselves are Narrative's.
import 'package:flutter_test/flutter_test.dart';

import 'package:narrative_data_app/combat/dice_faces.dart';
import 'package:narrative_data_app/l10n/app_locale.dart';
import 'package:narrative_data_app/l10n/app_strings.dart';

void main() {
  tearDown(() {
    labelCalling = null;
    registerSkillNames(const {
      'fireball': <String, dynamic>{},
      'zz_test_skill': <String, dynamic>{},
    });
  });

  test('the keys, each with its mage variant', () {
    // The fight's and the character sheet's (v2.10.383), and the rest of the
    // Drawer's world (v2.10.388): the Tower's build menu, the stat preview,
    // the faces' tips, the signs' and relics' lines.
    expect(
      callingLabelKeys,
      containsAll([
        'face_kind_mana',
        'face_mana_label',
        'filter_mana',
        'mana_label',
        'mana_pool_desc',
        'mana_pool_label',
        'spells_button_label',
        'spells_label',
        'tower_basic_unit_mana',
        'face_tip_mana',
        'stat_preview_max_mana',
        'stat_preview_mana',
        'tower_bm_spells',
        'tower_bm_title_spells',
        'no_spells_hint',
        'sign_fx_spellCostLess',
        'sign_fx_manaFlat',
        'sign_fx_manaOnHit',
      ]),
    );
    for (final key in callingLabelKeys) {
      for (final lang in AppLanguage.values) {
        final own = trFor(lang, '${key}_mage');
        expect(own, isNot('${key}_mage'), reason: '$key: no mage variant');
        expect(trFor(lang, key, calling: 'mage'), own, reason: key);
        // The other callings keep the shared word.
        for (final calling in ['warrior', 'rogue', 'cleric', 'ranger']) {
          expect(
            trFor(lang, key, calling: calling),
            trFor(lang, key),
            reason: '$key, $calling',
          );
        }
      }
    }
  });

  test('a key outside the five never takes a calling variant', () {
    expect(
      trFor(AppLanguage.en, 'potion_button_prefix', calling: 'mage'),
      trFor(AppLanguage.en, 'potion_button_prefix'),
    );
  });

  test('a Tower climb or a fight words the labels over the story', () {
    labelCalling = 'rogue';
    labelCallingOverride = 'mage';
    addTearDown(() => labelCallingOverride = null);
    expect(labelCallingInView, 'mage');
    expect(
      trFor(AppLanguage.en, 'tower_bm_spells'),
      trFor(AppLanguage.en, 'tower_bm_spells_mage'),
    );
    labelCallingOverride = null;
    expect(labelCallingInView, 'rogue');
  });

  test('with no calling given, the hero on screen words the labels', () {
    labelCalling = 'mage';
    expect(
      trFor(AppLanguage.en, 'spells_label'),
      trFor(AppLanguage.en, 'spells_label_mage'),
    );
    // An explicit calling wins over the hero on screen.
    expect(
      trFor(AppLanguage.en, 'spells_label', calling: 'rogue'),
      trFor(AppLanguage.en, 'spells_label', calling: 'warrior'),
    );
  });

  test("a skill's own name is read before its id", () {
    expect(skillDisplayName('zz_test_skill'), 'Zz Test Skill');
    registerSkillNames(const {
      'zz_test_skill': {'name': 'Inkwell Burst', 'name_fr': 'Gerbe d’encre'},
    });
    expect(skillDisplayName('zz_test_skill'), 'Inkwell Burst');
    expect(
      skillDisplayName('zz_test_skill', language: AppLanguage.fr),
      'Gerbe d’encre',
    );
    // Its name taken away: back to the id.
    registerSkillNames(const {'zz_test_skill': <String, dynamic>{}});
    expect(skillDisplayName('zz_test_skill'), 'Zz Test Skill');
  });

  test('French: the data name_fr, then the French table, then the name', () {
    final french = skillDisplayName('fireball', language: AppLanguage.fr);
    registerSkillNames(const {
      'fireball': {'name': 'Ink Comet'},
    });
    expect(skillDisplayName('fireball'), 'Ink Comet');
    // No name_fr of its own: the French table's word stays.
    expect(skillDisplayName('fireball', language: AppLanguage.fr), french);
  });

  test("a shared skill's description worded for the Drawer", () {
    const skill = {
      'description': 'Adds the face\'s number in mana.',
      'description_fr': 'Ajoute la valeur de la face en mana.',
      'description_mage': 'Adds the face\'s number in ink.',
      'description_mage_fr': '',
    };
    expect(
      skillDescriptionOf(skill, calling: 'mage'),
      'Adds the face\'s number in ink.',
    );
    expect(
      skillDescriptionOf(skill, calling: 'cleric'),
      'Adds the face\'s number in mana.',
    );
    // No French of its own for the Drawer: the skill's French.
    expect(
      skillDescriptionOf(skill, language: AppLanguage.fr, calling: 'mage'),
      'Ajoute la valeur de la face en mana.',
    );
    labelCallingOverride = 'mage';
    addTearDown(() => labelCallingOverride = null);
    expect(skillDescriptionOf(skill), 'Adds the face\'s number in ink.');
  });
}
