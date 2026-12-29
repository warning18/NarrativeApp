import 'package:flutter/material.dart';

import '../theme/icon_sizes.dart';
import '../theme/palette.dart';
import '../utils/game_icons.dart';
import 'pool_meter.dart' show isPoolHold;
import 'rime_passives.dart';

/// The Drawer's three starters by the meter (the user's pick, 18 December): a
/// small glyph each, lit while it is still to use this round and dim once
/// used, and an (i). A tap anywhere on them opens one sheet that names all
/// three.
class StarterGlyphs extends StatelessWidget {
  const StarterGlyphs({
    super.key,
    required this.ready,
    required this.onTap,
    this.lockedFloor = const {},
  });

  /// The starters not open yet, with the Tower floor that opens each: dim,
  /// the floor written on the glyph.
  final Map<DrawerStarter, int> lockedFloor;

  /// Whether each starter is still to use this round.
  final Map<DrawerStarter, bool> ready;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      key: const Key('starter_glyphs'),
      onTap: onTap,
      borderRadius: BorderRadius.circular(6),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final s in DrawerStarter.values)
              Padding(
                padding: const EdgeInsets.only(right: 4),
                child: lockedFloor.containsKey(s)
                    ? Container(
                        key: Key('starter_glyph_${s.name}_locked'),
                        width: 20,
                        height: 20,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(5),
                          border: Border.all(
                            color: Colors.grey.withValues(alpha: 0.5),
                          ),
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          'F${lockedFloor[s]}',
                          style: TextStyle(
                            fontSize: 9,
                            fontWeight: FontWeight.bold,
                            color: Colors.grey.shade600,
                          ),
                        ),
                      )
                    : Opacity(
                        key: Key(
                          'starter_glyph_${s.name}_${ready[s] ?? true ? 'ready' : 'used'}',
                        ),
                        opacity: ready[s] ?? true ? 1 : 0.35,
                        child: DrawerStarterIcon(s),
                      ),
              ),
            const Icon(
              Icons.info_outline,
              size: IconSize.s16,
              color: RimePassivesStrip.starterGold,
            ),
          ],
        ),
      ),
    );
  }
}

/// The spells button lit: its gold, its ground and its glow.
const Color spellsLitGold = Color(0xFFE2BE62);
const Color spellsLitGround = Color(0xFF3A2E12);
const Color spellsLitGlow = Color(0x88E2BE62);

/// The one button that opens the spell list: "Spells n/m", n castable now of
/// m known. Dim when none is affordable (it still opens, to read them); no tap
/// at all while the foes act.
class SpellsButton extends StatelessWidget {
  const SpellsButton({
    super.key,
    required this.label,
    required this.castable,
    required this.known,
    required this.color,
    required this.onTap,
    this.open = false,
    this.fresh = false,
  });

  final String label;
  final int castable, known;

  /// Something new waits in the list (a spell that opened on this floor): a
  /// gold dot on the button's corner until the list has been opened.
  final bool fresh;
  final Color color;

  /// Null: no tap now.
  final VoidCallback? onTap;
  final bool open;

  @override
  Widget build(BuildContext context) {
    final dim = castable == 0;
    // Lit gold while a spell can be cast now (QA's newcomer review, finding
    // 1: the button is the whole fight for a caster): gold frame, a dark gold
    // ground, a soft glow; quiet, in its own colour, when none can.
    final lit = !dim;
    final c = lit ? spellsLitGold : color.withValues(alpha: 0.45);
    final button = InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6),
        decoration: BoxDecoration(
          color: lit ? spellsLitGround : color.withValues(alpha: 0.06),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: c, width: lit || open ? 2 : 1),
          boxShadow: lit
              ? const [BoxShadow(color: spellsLitGlow, blurRadius: 10)]
              : null,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.auto_awesome, size: IconSize.s16, color: c),
            const SizedBox(width: 4),
            Text(
              label,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: c,
              ),
            ),
            const SizedBox(width: 6),
            Container(
              key: const Key('spells_count'),
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
              decoration: BoxDecoration(
                color: c,
                borderRadius: BorderRadius.circular(9),
              ),
              child: Text(
                '$castable/$known',
                style: const TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                  color: Colors.black,
                ),
              ),
            ),
          ],
        ),
      ),
    );
    if (!fresh) return button;
    return Stack(
      clipBehavior: Clip.none,
      children: [
        button,
        const Positioned(top: -5, right: -5, child: NewDot()),
      ],
    );
  }
}

/// The gold dot that says something new waits behind a button (16 dp, seen at
/// arm's length), ringed in black so it holds on any ground.
class NewDot extends StatelessWidget {
  const NewDot({super.key});

  @override
  Widget build(BuildContext context) => IgnorePointer(
        child: Container(
          key: const Key('new_dot'),
          width: 16,
          height: 16,
          decoration: BoxDecoration(
            color: Palette.goldDark,
            shape: BoxShape.circle,
            border: Border.all(color: Colors.black, width: 2),
          ),
        ),
      );
}

/// The gold tag on a row that arrived and has not been seen.
class NewTag extends StatelessWidget {
  const NewTag(this.label, {super.key});

  final String label;

  @override
  Widget build(BuildContext context) => Container(
        key: const Key('new_tag'),
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
        decoration: BoxDecoration(
          color: Palette.goldDark,
          borderRadius: BorderRadius.circular(3),
        ),
        child: Text(
          label,
          maxLines: 1,
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.bold,
            color: Colors.black,
          ),
        ),
      );
}

/// One spell in the open list: name, its mana as pips, an (i), and a
/// greyed "needs N" when it cannot be paid. A tap casts it; a hold of 350 ms
/// or more only previews its cost (letting go casts nothing), sliding off
/// cancels.
class SpellRow extends StatefulWidget {
  const SpellRow({
    super.key,
    required this.name,
    required this.cost,
    required this.color,
    required this.enabled,
    required this.affordable,
    required this.needsLabel,
    required this.onCast,
    required this.onHold,
    required this.onInfo,
    this.infoKey,
    this.blood,
    this.effect,
    this.compact = false,
    this.freshLabel,
  });

  /// What the spell does, by its sign and its number (heal 6): shown beside
  /// the price; the (i) keeps the rest.
  final (Widget Function(double size, Color color), String)? effect;

  /// The gold tag's word ("New") on a spell that arrived and has not been
  /// seen; null: no tag.
  final String? freshLabel;

  final String name;
  final int cost;
  final Color color;

  /// Castable now (paid, the board is the player's).
  final bool enabled;

  /// The mana is there (a greyed row says "needs N" only when it is not).
  final bool affordable;
  final String needsLabel;
  final VoidCallback onCast;
  final void Function(bool held) onHold;
  final VoidCallback onInfo;
  final Key? infoKey;

  /// The health paid for the one drop of ink short (the Drawer's Open Nib),
  /// in red where the drop is missing ("\u22126 health"); null when the ink
  /// pays it all.
  final String? blood;

  /// A half-width cell of the two-column list: the name alone on its line
  /// (shrunk to fit, never cut), the drops, the price and the (i) under it.
  final bool compact;

  @override
  State<SpellRow> createState() => _SpellRowState();
}

class _SpellRowState extends State<SpellRow> {
  DateTime? _down;

  List<Widget> _drops() => [
        for (var i = 0; i < widget.cost; i++)
          Container(
            width: 7,
            height: 7,
            margin: const EdgeInsets.only(right: 3),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: widget.blood != null && i == widget.cost - 1
                  ? Border.all(color: Colors.red.shade700, width: 1.4)
                  : null,
              color: widget.blood != null && i == widget.cost - 1
                  ? Colors.transparent
                  : widget.affordable
                      ? manaColor
                      : manaColor.withValues(alpha: 0.35),
            ),
          ),
      ];

  /// The half-width cell (two columns): name on its own line(s), one size, two
  /// lines at most; the drops, the price and the (i) under it.
  Widget _compact(Color c) => ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 48),
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: Padding(
                  padding: EdgeInsets.fromLTRB(
                    8,
                    widget.effect == null ? 4 : 3,
                    0,
                    widget.effect == null ? 4 : 3,
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // The tag on its own line over the name: a half-width
                      // cell has no room for it beside the drops.
                      if (widget.freshLabel case final tag?) ...[
                        NewTag(tag),
                        const SizedBox(height: 2),
                      ],
                      // One size for the whole list; a long name takes a
                      // second line (never shrunk to a smaller size).
                      Text(
                        widget.name,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 14,
                          height: 1.15,
                          fontWeight: FontWeight.bold,
                          color: c,
                        ),
                      ),
                      SizedBox(height: widget.effect == null ? 2 : 1),
                      Row(
                        children: [
                          ..._drops(),
                          if (widget.effect case final e?) ...[
                            const SizedBox(width: 4),
                            // As tall as the drops' line was: the list keeps its
                            // rows.
                            SizedBox(
                              height: 10,
                              child: FittedBox(
                                fit: BoxFit.scaleDown,
                                child: Row(
                                  children: [
                                    e.$1(12, c),
                                    Text(
                                      ' ${e.$2}',
                                      key: const Key('spell_effect'),
                                      style: TextStyle(
                                        fontSize: 12,
                                        height: 1,
                                        fontWeight: FontWeight.bold,
                                        color: c,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                          if (widget.blood case final blood?)
                            Flexible(
                              child: Padding(
                                padding: const EdgeInsets.only(left: 3),
                                child: FittedBox(
                                  fit: BoxFit.scaleDown,
                                  child: Text(
                                    blood,
                                    key: const Key('spell_blood_cost'),
                                    maxLines: 1,
                                    softWrap: false,
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.red.shade700,
                                    ),
                                  ),
                                ),
                              ),
                            )
                          else if (!widget.affordable)
                            Flexible(
                              child: Padding(
                                padding: const EdgeInsets.only(left: 3),
                                child: FittedBox(
                                  fit: BoxFit.scaleDown,
                                  child: Text(
                                    widget.needsLabel,
                                    maxLines: 1,
                                    softWrap: false,
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: Colors.red.shade700,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              // The (i) is a column of its own, at least 44 dp wide and the cell's
              // whole height: a tap that misses it must not cast the spell.
              GestureDetector(
                key: widget.infoKey,
                behavior: HitTestBehavior.opaque,
                onTap: widget.onInfo,
                child: SizedBox(
                  width: 48,
                  child: Center(
                    child:
                        Icon(Icons.info_outline, size: IconSize.s16, color: c),
                  ),
                ),
              ),
            ],
          ),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final c = widget.color.withValues(alpha: widget.enabled ? 1 : 0.5);
    return InkWell(
      onTapDown: (_) {
        _down = DateTime.now();
        widget.onHold(true);
      },
      onTapCancel: () => widget.onHold(false),
      onTap: () {
        final held =
            _down != null && isPoolHold(DateTime.now().difference(_down!));
        widget.onHold(false);
        if (widget.enabled && !held) widget.onCast();
      },
      borderRadius: BorderRadius.circular(8),
      child: widget.compact
          ? _compact(c)
          : Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
              child: Row(
                children: [
                  // The name shortens first; the drops and the red price in health
                  // ("-6 health") are never cut (a player lost 6 health on a tap
                  // that did not show it). The (i) stays at the end.
                  Expanded(
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Flexible(
                          child: Text(
                            widget.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.bold,
                              color: c,
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        for (var i = 0; i < widget.cost; i++)
                          Container(
                            width: 7,
                            height: 7,
                            margin: const EdgeInsets.only(right: 3),
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              // The drop paid in blood: hollow, ringed in red.
                              border:
                                  widget.blood != null && i == widget.cost - 1
                                      ? Border.all(
                                          color: Colors.red.shade700,
                                          width: 1.4,
                                        )
                                      : null,
                              color:
                                  widget.blood != null && i == widget.cost - 1
                                      ? Colors.transparent
                                      : widget.affordable
                                          ? manaColor
                                          : manaColor.withValues(alpha: 0.35),
                            ),
                          ),
                        if (widget.effect case final e?) ...[
                          const SizedBox(width: 6),
                          e.$1(15, c),
                          Text(
                            ' ${e.$2}',
                            key: const Key('spell_effect'),
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                              color: c,
                            ),
                          ),
                        ],
                        if (widget.blood case final blood?) ...[
                          const SizedBox(width: 6),
                          Text(
                            blood,
                            key: const Key('spell_blood_cost'),
                            maxLines: 1,
                            softWrap: false,
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              color: Colors.red.shade700,
                            ),
                          ),
                        ] else if (!widget.affordable) ...[
                          const SizedBox(width: 6),
                          Text(
                            widget.needsLabel,
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.red.shade700,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  if (widget.freshLabel case final tag?) NewTag(tag),
                  GestureDetector(
                    key: widget.infoKey,
                    behavior: HitTestBehavior.opaque,
                    onTap: widget.onInfo,
                    child: Padding(
                      padding: const EdgeInsets.all(4),
                      child: Icon(
                        Icons.info_outline,
                        size: IconSize.s16,
                        color: c,
                      ),
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}
