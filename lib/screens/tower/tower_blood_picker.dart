// The Hooded Stranger's blood price, picked (v2.10.273): one ink sheet for the
// die and the face, instead of two pop-ins of plain buttons. The hero's dice
// are tags along the top (the one open red under it), its faces the rows of
// the Dice tab (InkFaceRow) each saying what the hone makes of it, and one
// red button at the foot that names the price in max health. Nothing is paid
// until that button.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/tower/tower_coin_sink.dart' show TowerSmithFace;
import '../../l10n/app_locale.dart' show appLanguageProvider;
import '../../l10n/app_strings.dart';
import '../../theme/stitched_ink.dart' show InkFonts;
import 'ink/ink_palette.dart';
import 'tower_ink_tabs.dart' show InkFaceRow, towerFaceKindAbbr;
import 'tower_store_menu.dart' show TowerSmithDie;

/// Opens the picker; resolves to (die index, face) or null when closed.
Future<({int die, int face})?> showTowerBloodPicker(
  BuildContext context, {
  required String title,
  required String price,
  required List<TowerSmithDie> dice,
  required List<TowerSmithFace> Function(int dieIndex) faces,
  Map<String, String> Function(int dieIndex)? skills,
}) => showModalBottomSheet<({int die, int face})>(
  context: context,
  isScrollControlled: true,
  constraints: BoxConstraints(
    maxHeight: MediaQuery.sizeOf(context).height * 0.8,
  ),
  builder: (_) => TowerBloodPicker(
    title: title,
    price: price,
    dice: dice,
    faces: faces,
    skills: skills,
  ),
);

class TowerBloodPicker extends ConsumerStatefulWidget {
  const TowerBloodPicker({
    super.key,
    required this.title,
    required this.price,
    required this.dice,
    required this.faces,
    this.skills,
  });

  final String title;
  final String price;
  final List<TowerSmithDie> dice;
  final List<TowerSmithFace> Function(int dieIndex) faces;

  /// The skill each face holds, by face index (towerSmithSkillsOf).
  final Map<String, String> Function(int dieIndex)? skills;

  @override
  ConsumerState<TowerBloodPicker> createState() => _TowerBloodPickerState();
}

class _TowerBloodPickerState extends ConsumerState<TowerBloodPicker> {
  late int _die = widget.dice.first.index;
  int? _face;

  @override
  Widget build(BuildContext context) {
    final faces = widget.faces(_die);
    final skills = widget.skills?.call(_die) ?? const <String, String>{};
    return SafeArea(
      key: const Key('tower_blood_picker'),
      child: Padding(
        // Clear of the iron sheet's frame (16 at its top and sides).
        padding: const EdgeInsets.fromLTRB(22, 22, 22, 10),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              widget.title,
              style: const TextStyle(
                fontFamily: InkFonts.display,
                fontSize: 18,
                color: inkPaper,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              tr(ref, 'tower_merchant_smith_face'),
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontFamily: InkFonts.prose,
                fontSize: 12,
                color: inkGrey,
              ),
            ),
            if (widget.dice.length > 1) ...[
              const SizedBox(height: 8),
              SizedBox(
                height: 34,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  children: [
                    for (final d in widget.dice)
                      GestureDetector(
                        key: Key('tower_blood_die_${d.index}'),
                        behavior: HitTestBehavior.opaque,
                        onTap: () => setState(() {
                          _die = d.index;
                          _face = null;
                        }),
                        child: Container(
                          margin: const EdgeInsets.only(right: 10),
                          padding: const EdgeInsets.symmetric(horizontal: 4),
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            border: Border(
                              bottom: BorderSide(
                                color: d.index == _die
                                    ? inkRed
                                    : Colors.transparent,
                                width: 3,
                              ),
                            ),
                          ),
                          child: Text(
                            d.name,
                            style: TextStyle(
                              fontFamily: InkFonts.prose,
                              fontSize: 13,
                              color: d.index == _die ? inkPaper : inkGrey,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 8),
            Flexible(
              child: SingleChildScrollView(
                child: Column(
                  children: [
                    for (final f in faces)
                      Opacity(
                        opacity: f.honesLeft > 0 && f.type.isNotEmpty
                            ? 1
                            : 0.45,
                        child: KeyedSubtree(
                          key: Key('tower_blood_face_${f.face}'),
                          child: InkFaceRow(
                            index: f.face,
                            face: {'type': f.type, 'value': f.value},
                            skillId: skills['${f.face}'],
                            kindAbbr: towerFaceKindAbbr(
                              f.type,
                              ref.watch(appLanguageProvider),
                            ),
                            selected: _face == f.face,
                            effect: f.honesLeft > 0
                                ? tr(ref, 'tower_merchant_smith_to')
                                      .replaceAll('{from}', '${f.value}')
                                      .replaceAll('{to}', '${f.value + 1}')
                                : tr(ref, 'tower_merchant_smith_none'),
                            onTap: () {
                              if (f.honesLeft > 0 && f.type.isNotEmpty) {
                                setState(() => _face = f.face);
                              }
                            },
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                // It only closes: a gold line, the price flat red beside it.
                TextButton(
                  key: const Key('tower_blood_back'),
                  onPressed: () => Navigator.of(context).pop(),
                  child: Text(tr(ref, 'cancel')),
                ),
                const SizedBox(width: 10),
                Expanded(
                  flex: 2,
                  child: FilledButton(
                    key: const Key('tower_blood_pay'),
                    style: FilledButton.styleFrom(
                      backgroundColor: inkRed,
                      foregroundColor: inkPaper,
                    ),
                    onPressed: _face == null
                        ? null
                        : () =>
                              Navigator.of(context)
                                  .pop((die: _die, face: _face!)),
                    child: Text(widget.price),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
