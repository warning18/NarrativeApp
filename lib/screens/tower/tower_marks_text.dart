// The Ash Marks as a count, in the right number: "1 Ash Mark", "2 Ash Marks"
// (French: one, and none, take the singular).
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../l10n/app_locale.dart';
import '../../l10n/app_strings.dart';

bool _singular(WidgetRef ref, int n) =>
    n == 1 || (n == 0 && ref.watch(appLanguageProvider) == AppLanguage.fr);

/// "{n} Ash Mark(s)": the name in its singular for one (and, in French, none).
String towerMarksCountText(WidgetRef ref, int n) =>
    '$n ${tr(ref, _singular(ref, n) ? 'tower_marks_name_one' : 'tower_marks_name')}';

/// "You earn {n} Ash Marks." in the right number.
String towerEarnedText(WidgetRef ref, int n) => _singular(ref, n)
    ? tr(ref, 'tower_earned_one').replaceAll('1', '$n')
    : tr(ref, 'tower_earned').replaceAll('{n}', '$n');
