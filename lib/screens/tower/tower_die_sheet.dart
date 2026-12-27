// The die of an offer card, read in full (v2.10.274, the user's answer to
// feedback note 4): a long-press on a die card of the Tower's offer opens its
// faces, each with its skill's icon, name and one-line effect, in the rows of
// the Dice tab under the alcove (InkFaceRow).
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../combat/dice_faces.dart' show faceSkillId, skillDescriptionOf;
import '../../data/tower/tower_hero.dart' show TowerData;
import '../../l10n/app_locale.dart';
import '../../l10n/app_strings.dart';
import '../../theme/stitched_ink.dart' show InkFonts;
import 'ink/ink_palette.dart';
import 'tower_skill_info.dart' show towerSkillWordsRow;
import 'tower_ink_tabs.dart' show InkFaceRow, towerFaceKindAbbr;
import 'tower_offer_view.dart' show towerDieName;

/// The one line a skill face says: the skill's description in [lang], cut at
/// its first sentence; empty for a numbered face.
String towerFaceEffect(
  Map<String, dynamic> face,
  TowerData data,
  AppLanguage lang,
) {
  final id = faceSkillId(face, null);
  if (id == null || data.skills[id] is! Map) return '';
  final skill = towerSkillWordsRow(id, data.skills[id]);
  final raw = skillDescriptionOf(skill, language: lang);
  final cut = raw.indexOf(RegExp(r'[.!?](\s|$)'));
  return (cut < 0 ? raw : raw.substring(0, cut + 1)).trim();
}

/// Opens the sheet of [dieId]'s faces over the offer.
Future<void> showTowerDieSheet(
  BuildContext context,
  TowerData data,
  String dieId,
) =>
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      constraints: BoxConstraints(
        maxHeight: MediaQuery.sizeOf(context).height * 0.78,
      ),
      builder: (_) => TowerDieSheet(data: data, dieId: dieId),
    );

class TowerDieSheet extends ConsumerWidget {
  const TowerDieSheet({super.key, required this.data, required this.dieId});

  final TowerData data;
  final String dieId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final lang = ref.watch(appLanguageProvider);
    final faces = data.facesOf(dieId);
    return SafeArea(
      key: const Key('tower_die_sheet'),
      child: Padding(
        // Clear of the iron sheet's frame (16 at its top and sides).
        padding: const EdgeInsets.fromLTRB(22, 22, 22, 8),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              towerDieName(ref, dieId),
              style: const TextStyle(
                fontFamily: InkFonts.display,
                fontSize: 18,
                color: inkPaper,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              tr(
                ref,
                'tower_die_sheet_faces',
              ).replaceAll('{n}', '${faces.length}'),
              style: const TextStyle(
                fontFamily: InkFonts.prose,
                fontSize: 12,
                color: inkGrey,
              ),
            ),
            const SizedBox(height: 10),
            Flexible(
              child: SingleChildScrollView(
                child: Column(
                  children: [
                    for (var i = 0; i < faces.length; i++)
                      KeyedSubtree(
                        key: Key('tower_die_sheet_face_$i'),
                        child: InkFaceRow(
                          index: i,
                          face: faces[i],
                          skillId: faceSkillId(faces[i], null),
                          kindAbbr: towerFaceKindAbbr(
                            '${faces[i]['type']}',
                            lang,
                          ),
                          selected: false,
                          effect: towerFaceEffect(faces[i], data, lang),
                          onTap: () {},
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
