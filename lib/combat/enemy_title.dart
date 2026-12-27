// A foe's title as the fight shows it: its name with its affixes and, for an
// Elite, the word for it. English puts them before the name ("Venomous
// Elite Harbor Rat"); French after it, agreed with the foe's gender
// (enemies.json's `gender_fr`, "f" for a feminine name, masculine by
// default): "Sentinelle du Chœur venimeuse", "Rat des quais d’élite".

import '../l10n/app_locale.dart';
import '../l10n/app_strings.dart';
import 'enemy_affix.dart';

/// Whether [raw] (an enemies.json record) has a feminine French name.
bool enemyFeminineFr(Map<String, dynamic> raw) => raw['gender_fr'] == 'f';

/// The l10n key of [affix]'s label agreed with a feminine French name
/// (the same words in English); [affixLabelKey] for a masculine one.
String affixLabelKeyFor(EnemyAffix affix, {bool feminine = false}) =>
    feminine && affix != EnemyAffix.packLeader
        ? '${affixLabelKey(affix)}_f'
        : affixLabelKey(affix);

/// [baseName] titled with [affixes] and, when [elite], the Elite word, in
/// [lang]: before the name in English, after it in French (the adjectives
/// in lower case, agreed with [feminine], then "d’élite").
String enemyTitledName(
  String baseName, {
  required AppLanguage lang,
  List<EnemyAffix> affixes = const [],
  bool elite = false,
  bool feminine = false,
}) {
  if (lang == AppLanguage.fr) {
    final words = [
      for (final affix in affixes)
        _lowerFirst(trFor(lang, affixLabelKeyFor(affix, feminine: feminine))),
      if (elite) trFor(lang, 'elite_suffix'),
    ];
    return words.isEmpty ? baseName : '$baseName ${words.join(' ')}';
  }
  final words = [
    for (final affix in affixes) trFor(lang, affixLabelKey(affix)),
    if (elite) trFor(lang, 'elite_prefix'),
  ];
  return words.isEmpty ? baseName : '${words.join(' ')} $baseName';
}

String _lowerFirst(String s) =>
    s.isEmpty ? s : s[0].toLowerCase() + s.substring(1);
