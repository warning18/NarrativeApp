import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../combat/combat_engine.dart' show applySkillTier;
import '../combat/dice_faces.dart'
    show dieDisplayName, skillDescriptionOf, skillDisplayName, skillRarity;
import '../combat/specialisations.dart' show specId;
import '../data/camp_rolls.dart' show suitorBanishable;
import '../data/companion_remarks.dart';
import '../data/factions.dart';
import '../data/item_origin_here.dart';
import '../data/offers.dart';
import '../data/perks.dart';
import '../data/risky_gifts.dart';
import 'risky_roll_dialog.dart';
import 'sheet_kit.dart';
import '../data/signs.dart';
import '../gamedata/db_schema.dart';
import '../l10n/app_locale.dart';
import '../l10n/app_strings.dart';
import '../providers/game_db_providers.dart';
import '../providers/moment_remark_provider.dart';
import '../providers/offers_provider.dart';
import '../providers/player_session_provider.dart';
import '../providers/territory_provider.dart';
import '../tutorial/guide_tour.dart';
import '../tutorial/tutorial_topics.dart';
import '../theme/stitched_ink.dart';
import '../utils/pixel_icons/item_icons.dart';
import '../utils/pixel_icons/pixel_icon.dart';
import '../utils/pixel_icons/skill_icons.dart';
import 'clan_compass.dart';
import 'clan_offer_gifts.dart';
import 'clan_peek.dart';
import 'clan_radar_chart.dart';
import 'companion_remark_bubble.dart';
import 'item_stats.dart';
import 'pixel_banner.dart';
import 'reward_card.dart';
import 'reward_cards.dart';
import 'roll_power_row.dart';
import 'sign_widgets.dart';
import '../theme/palette.dart';
import '../theme/motion.dart';
import 'ink_loading.dart';
import '../theme/icon_sizes.dart';

/// The Wayfarer's colour and mark: no banner, a walker's.
const Color _wayfarerColor = Color(0xFF8D6E63);
const int _wayfarerGreetings = 4;

/// Opens the offer when one is due (see offers.dart): after a level-up's
/// dialog, after a boss, from the Character tab, and whenever one waits
/// over the home screen (offer_autopilot.dart).
/// The offer is drawn once and kept; it is never left for later (Wave 6):
/// the dialog closes when a gift is taken. [sayWhenNone]: when nobody can come yet,
/// say so (the Character tab's button) rather than nothing (after a
/// fight). True when an offer is on the table (shown here, or already open);
/// false when none could be drawn.
Future<bool> showOfferIfWaiting(
  BuildContext context,
  WidgetRef ref, {
  bool sayWhenNone = false,
}) async {
  if (ref.read(playerSessionProvider).pendingOffers.isEmpty) return false;
  // One offer dialog at a time, opened over the whole app: a fight left
  // while the offer loads does not lose it.
  final navigator = Navigator.of(context, rootNavigator: true);
  final scope = ProviderScope.containerOf(context, listen: false);
  if (offerOpenOn(navigator)) return true;
  _offerOpen[navigator] = true;
  try {
    final notifier = ref.read(playerSessionProvider.notifier);
    final holder = ref.read(holderHereProvider);
    final tables = await loadOfferTables(ref);
    final offer = await notifier.ensureOffer(tables, placeHolder: holder);
    if (!navigator.mounted) return offer != null;
    if (offer == null) {
      if (sayWhenNone && context.mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(tr(ref, 'offer_none_to_come'))));
      }
      return false;
    }
    // The dialog opens on the root navigator, above any scope that holds
    // another hero (the Tower's detached session): it reads the session
    // that drew the offer, the caller's, never the one at the root (v1.910:
    // the root's had no offer and its spinner waited for ever).
    await showDialog<void>(
      context: navigator.context,
      barrierDismissible: false,
      builder: (_) => UncontrolledProviderScope(
        container: scope,
        child: OfferDialog(tables: tables),
      ),
    );
    return true;
  } finally {
    _offerOpen[navigator] = null;
  }
}

/// The navigators an offer dialog is open (or loading) over.
final Expando<bool> _offerOpen = Expando<bool>('offerOpen');

/// Whether an offer dialog is open, or about to be, over [navigator].
bool offerOpenOn(NavigatorState navigator) => _offerOpen[navigator] ?? false;

/// The suitor's name as the card says it: "The Emberwives of the Cinder
/// Compact" for a clan's voice, the faction's name for the others, "The
/// Wayfarer", and "Your own hand" for the lost clan (v1.195).
String _suitorName(Suitor suitor, ClanData data, AppLanguage lang) {
  if (suitor.isWayfarer) return trFor(lang, 'offer_wayfarer_name');
  final faction = data.faction(suitor.factionId);
  if (faction?.isLost ?? false) return trFor(lang, 'offer_own_hand_name');
  final voice = data.subclan(suitor.subclanId);
  if (faction == null) return suitor.factionId;
  if (voice == null) return faction.nameFor(lang);
  return '${voice.nameFor(lang)} ${faction.nameOfFor(lang)}';
}

/// [name] in the middle of an English sentence: a leading article loses its
/// capital ("from the Mire Courts"). French names are left as they are.
String _midSentence(String name, AppLanguage lang) {
  if (lang != AppLanguage.en) return name;
  for (final article in const ['The ', 'Your ']) {
    if (name.startsWith(article)) {
      return '${article[0].toLowerCase()}${name.substring(1)}';
    }
  }
  return name;
}

/// What the suitor says: their intro the first time, else a greeting.
String _suitorGreeting(Suitor suitor, ClanData data, AppLanguage lang) {
  if (suitor.isWayfarer) {
    return suitor.firstMeeting
        ? trFor(lang, 'offer_wayfarer_intro')
        : trFor(
            lang,
            'offer_wayfarer_greeting_${suitor.greetingIndex % _wayfarerGreetings}',
          );
  }
  if (data.faction(suitor.factionId)?.isLost ?? false) {
    return trFor(lang, 'offer_own_hand_greeting');
  }
  final patron = data.faction(suitor.factionId)?.patron;
  if (patron == null) return '';
  if (suitor.firstMeeting && patron.introFor(lang).isNotEmpty) {
    return patron.introFor(lang);
  }
  return patron.greetingFor(lang, suitor.greetingIndex);
}

/// The tag over a gift: its kind, or "Fusion" / "Ascension" for a skill
/// that is one (v1.232).
String _giftTagKey(OfferGift gift, Map<String, dynamic> skills) {
  if (gift.kind == GiftKind.skill) {
    final skill = skills[gift.id];
    if (skill is Map<String, dynamic>) {
      if (skill['fusionOf'] is List) return 'offer_gift_fusion';
      if ((skill['subclanId']?.toString() ?? '').isNotEmpty) {
        return 'offer_gift_subclan';
      }
      if (skill['hiddenFlags'] is List) return 'offer_gift_secret';
      if ((skill['ascendsSkillID']?.toString() ?? '').isNotEmpty) {
        return 'offer_gift_ascension';
      }
    }
  }
  return 'offer_gift_${gift.kind.name}';
}

/// What a gift does, in one line for its card: a skill's damage, multiplier,
/// healing or mana, a sign's first effect, an object's stats, a title's or a
/// boon's first effect, a perk's words, a specialisation's first sentence.
String _giftEffect(
  OfferGift gift, {
  required OfferTables tables,
  required Map<String, dynamic> items,
  required Map<String, dynamic> skills,
  required AppLanguage lang,
}) {
  String firstSentence(String text) {
    final cut = text.indexOf(RegExp(r'[.!?](\s|$)'));
    return (cut < 0 ? text : text.substring(0, cut + 1)).trim();
  }

  switch (gift.kind) {
    case GiftKind.skill:
      final skill = skills[gift.id];
      if (skill is! Map<String, dynamic>) return '';
      final s = applySkillTier(skill, 0);
      final damage = (s['damageMod'] as num?)?.toInt() ?? 0;
      final multiplier = (s['damageMultiplier'] as num?)?.toDouble() ?? 1.0;
      final heal = (s['healAmount'] as num?)?.toInt() ?? 0;
      final mana = (s['manaGain'] as num?)?.toInt() ?? 0;
      final line = [
        if (damage > 0)
          trFor(lang, 'summary_damage').replaceAll('{n}', '$damage'),
        if (multiplier > 1.0) '×${multiplier.toStringAsFixed(1)}',
        if (heal > 0) trFor(lang, 'summary_heal').replaceAll('{n}', '$heal'),
        if (mana > 0) trFor(lang, 'summary_mana').replaceAll('{n}', '$mana'),
      ].join(' · ');
      return line.isNotEmpty
          ? line
          : firstSentence(skillDescriptionOf(skill, language: lang));
    case GiftKind.sign:
      final sign = tables.signs[gift.id];
      if (sign == null) return '';
      final lines = signEffectLines(sign, gift.rarity, 1, lang);
      return lines.isEmpty ? '' : lines.first;
    case GiftKind.object:
      final item = items[gift.id] as Map<String, dynamic>?;
      return [
        for (final line in gearStatLines(item, null, lang).take(2))
          '${line.label} ${line.value > 0 ? '+' : ''}${line.value}',
      ].join(' · ');
    case GiftKind.title:
      final effects = tables.data.titles[gift.id]?.effects ?? const [];
      return effects.isEmpty ? '' : signEffectText(effects.first, lang);
    case GiftKind.sworn:
      final effects = tables.data.faction(gift.id)?.sworn?.effects ?? const [];
      return effects.isEmpty ? '' : signEffectText(effects.first, lang);
    case GiftKind.perk:
      final perk = perkFromName(gift.id);
      return perk == null ? '' : trFor(lang, perkDescKey(perk));
    case GiftKind.spec:
      final fr = lang == AppLanguage.fr;
      final text =
          tables.specs[gift.id]?.giftFor(fr) ??
          tables.specVariants[gift.id]?.textFor(fr);
      return text == null ? '' : firstSentence(text);
    case GiftKind.die:
      return firstSentence(trFor(lang, 'offer_die_note'));
  }
}

/// The gift's name in [lang].
String _giftName(
  OfferGift gift, {
  required OfferTables tables,
  required Map<String, dynamic> localizedItems,
  required AppLanguage lang,
}) {
  switch (gift.kind) {
    case GiftKind.skill:
      return skillDisplayName(gift.id, language: lang);
    case GiftKind.sign:
      return tables.signs[gift.id]?.nameFor(lang) ?? gift.id;
    case GiftKind.object:
      return (localizedItems[gift.id] as Map?)?['itemName']?.toString() ??
          gift.id;
    case GiftKind.title:
      return tables.data.titles[gift.id]?.nameFor(lang) ?? gift.id;
    case GiftKind.sworn:
      return tables.data.faction(gift.id)?.sworn?.nameFor(lang) ?? gift.id;
    case GiftKind.perk:
      final perk = perkFromName(gift.id);
      return perk == null ? gift.id : trFor(lang, perkNameKey(perk));
    case GiftKind.spec:
      return tables.specs[gift.id]?.nameFor(lang == AppLanguage.fr) ??
          tables.specVariants[gift.id]?.nameFor(lang == AppLanguage.fr) ??
          gift.id;
    case GiftKind.die:
      return dieDisplayName(gift.id, language: lang);
  }
}

/// The name of the gift whose id an offer's log cause carries
/// (`offer:<gift id>`, see offerCause), whatever kind it was: a title, a
/// sign, an object, a perk, a Sworn boon or a skill. Null when [id] names
/// none of them.
String? offerGiftLabel(
  String id, {
  required OfferTables tables,
  required Map<String, dynamic> localizedItems,
  required AppLanguage lang,
}) {
  final title = tables.data.titles[id];
  if (title != null) return title.nameFor(lang);
  final sign = tables.signs[id];
  if (sign != null) return sign.nameFor(lang);
  final item = localizedItems[id];
  if (item is Map && item['itemName'] != null) {
    return item['itemName'].toString();
  }
  final perk = perkFromName(id);
  if (perk != null) return trFor(lang, perkNameKey(perk));
  final boon = tables.data.faction(id)?.sworn;
  if (boon != null) return boon.nameFor(lang);
  if (tables.skills.containsKey(id)) {
    return skillDisplayName(id, language: lang);
  }
  final spec = tables.specs[id];
  if (spec != null) return spec.nameFor(lang == AppLanguage.fr);
  final variant = tables.specVariants[id];
  if (variant != null) return variant.nameFor(lang == AppLanguage.fr);
  return null;
}

/// The standing [suitor] would move, as one line: "+6 Compact · +1.5 Mire
/// · −3 Penitents" -- the faction taken first, then the allies' gains and
/// the rivals' losses, the biggest first, in the data's order.
List<({String text, double delta})> standingPreviewParts(
  Suitor suitor,
  OfferTicket ticket, {
  required PoliticsState politics,
  required ClanData data,
  required AppLanguage lang,
  Iterable<String> flags = const [],
}) {
  final order = data.factions.keys.toList();
  int rank(String id) {
    final i = order.indexOf(id);
    return i < 0 ? order.length : i;
  }

  final deltas =
      suitorPreview(
        suitor,
        ticket,
        politics: politics,
        data: data,
        flags: flags,
      ).entries.toList()..sort((a, b) {
        if (a.key == suitor.factionId) return -1;
        if (b.key == suitor.factionId) return 1;
        if ((a.value > 0) != (b.value > 0)) return a.value > 0 ? -1 : 1;
        final bySize = b.value.abs().compareTo(a.value.abs());
        return bySize != 0 ? bySize : rank(a.key).compareTo(rank(b.key));
      });
  return [
    for (final e in deltas)
      (
        // A no-break space: "+6 Compact" never splits across lines.
        text:
            '${formatStandingDelta(e.value, language: lang)}\u00a0'
            '${data.faction(e.key)?.shortFor(lang) ?? e.key}',
        delta: e.value,
      ),
  ];
}

/// The alignment [suitor]'s gift moves: the faction's or sub-clan's lean,
/// and a vow's or a pact's ±3.
int _alignmentNudgeOf(Suitor suitor, OfferTables tables) {
  final sign = suitor.gift.kind == GiftKind.sign
      ? tables.signs[suitor.gift.id]
      : null;
  return leanOf(suitor, tables.data) +
      (sign == null ? 0 : alignmentShiftFor(sign));
}

/// The offer on the table: three suitors, one card each, stacked (it fits
/// a 360 px phone). A tap picks a card, "Take this gift" asks to confirm
/// it; the next offer follows while more are due.
class OfferDialog extends ConsumerStatefulWidget {
  const OfferDialog({super.key, required this.tables});

  final OfferTables tables;

  @override
  ConsumerState<OfferDialog> createState() => _OfferDialogState();
}

class _OfferDialogState extends ConsumerState<OfferDialog> {
  String? _selected;
  bool _busy = false;

  /// The offer last on the table: shown dimmed, with a spinner over it,
  /// while the next one is drawn, rather than a bare spinner in an empty box.
  ClanOffer? _lastOffer;

  Future<void> _take(ClanOffer offer, {bool confirm = true}) async {
    final factionId = _selected;
    final suitor = factionId == null ? null : offer.suitorOf(factionId);
    if (suitor == null || _busy) return;
    final lang = ref.read(appLanguageProvider);
    final tables = widget.tables;
    final items = ref.read(localizedDbProvider(itemsSchema)).value ?? const {};
    final name = _giftName(
      suitor.gift,
      tables: tables,
      localizedItems: items,
      lang: lang,
    );
    final preview = standingPreviewParts(
      suitor,
      offer.ticket,
      politics: ref.read(playerSessionProvider).politics,
      data: tables.data,
      lang: lang,
    );
    final odds = ref.read(playerSessionProvider.notifier).riskyOdds(tables);
    final confirmed = !confirm
        ? true
        : await showDialog<bool>(
            context: context,
            builder: (dialogContext) => Dialog(
              insetPadding: const EdgeInsets.symmetric(
                horizontal: 20,
                vertical: 24,
              ),
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(16, 20, 16, 16),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    SheetHeader(
                      title: trFor(
                        lang,
                        'offer_confirm_title',
                      ).replaceAll('{gift}', name),
                      caption: trFor(lang, 'offer_confirm_from').replaceAll(
                        '{who}',
                        _suitorName(suitor, tables.data, lang),
                      ),
                      padding: const EdgeInsets.only(bottom: 12),
                    ),
                    Text(
                      preview.isEmpty
                          ? trFor(lang, 'offer_no_standing')
                          : preview.map((p) => p.text).join(' · '),
                    ),
                    if (suitor.risky) ...[
                      const SizedBox(height: 8),
                      Text(trFor(lang, 'offer_risky_hint')),
                      Text(
                        trFor(lang, 'offer_risky_odds')
                            .replaceAll('{gift}', '${odds.gift}')
                            .replaceAll('{price}', '${odds.price}'),
                        key: const Key('offer_confirm_risky_odds'),
                      ),
                    ],
                    const SizedBox(height: 16),
                    SheetButtons(
                      primaryKey: const Key('offer_confirm_accept'),
                      primaryLabel: trFor(lang, 'offer_confirm_accept'),
                      onPrimary: () => Navigator.pop(dialogContext, true),
                      closeLabel: trFor(lang, 'offer_confirm_back'),
                      onClose: () => Navigator.pop(dialogContext, false),
                    ),
                  ],
                ),
              ),
            ),
          );
    if (confirmed != true || !mounted) return;
    setState(() => _busy = true);
    final notifier = ref.read(playerSessionProvider.notifier);
    // A risky card: what the die (rolled with the draw) says, read before
    // it is applied.
    final risk = notifier.riskyResultOf(suitor, tables);
    // A companion's word on taking the risk, before the die (Core's
    // speakUpOnMoment), and on what the die did, after the card.
    if (risk != null) await _speakUp(RemarkKind.riskyTaken);
    // ... and the die rolled in front of the player before it is applied.
    if (risk != null && mounted) {
      await showRiskyRoll(
        context,
        roll: suitor.riskRoll,
        luck: notifier.riskyLuck(tables),
        won: risk.won,
        lang: lang,
      );
    }
    await notifier.acceptSuitor(
      suitor.factionId,
      tables: tables,
      origin: itemOriginHere(ref),
    );
    // The gift, as the reward card tells it, before the next offer.
    if (mounted) {
      final skills =
          ref.read(localizedDbProvider(skillsSchema)).value ?? const {};
      final clanColour = _suitorColor(suitor, tables.data);
      final card = clanGiftCard(
        lang: lang,
        clanName: _suitorName(suitor, tables.data, lang),
        clanColour: clanColour,
        gift: risk != null && !risk.won
            // The price paid: the line says what the die took.
            ? RewardLine(
                key: Key('reward_risky_${risk.outcome.name}'),
                icon: Icon(Icons.casino_outlined, color: clanColour),
                accent: clanColour,
                title: riskyResultText(
                  risk,
                  tables.data.faction(suitor.factionId),
                  lang,
                ),
                sub: name,
                tag: trFor(lang, 'offer_risky_badge'),
              )
            : RewardLine(
                key: Key('reward_gift_${suitor.gift.id}'),
                icon: _giftGlyph(suitor.gift, clanColour),
                accent: clanColour,
                title: name,
                sub: trFor(lang, _giftTagKey(suitor.gift, skills)),
                value: trFor(lang, 'reward_new'),
              ),
        standing: [for (final p in preview) p.text],
      );
      await showRewardCard(
        context,
        risk == null || !risk.won
            ? card
            : RewardCardData(
                kind: card.kind,
                title: card.title,
                accent: card.accent,
                button: card.button,
                lines: card.lines,
                notes: [
                  RewardNote(
                    riskyResultText(
                      risk,
                      tables.data.faction(suitor.factionId),
                      lang,
                    ),
                  ),
                  ...card.notes,
                ],
              ),
      );
    }
    if (risk != null) await _speakUp(riskyOutcomeRemarkKind(risk.outcome));
    final next = await notifier.ensureOffer(
      tables,
      placeHolder: ref.read(holderHereProvider),
    );
    if (!mounted) return;
    if (next == null) {
      Navigator.of(context).pop();
      return;
    }
    setState(() {
      _busy = false;
      _selected = null;
    });
  }

  /// "Not now" on a gift offered alone: the usual cards are dealt instead
  /// (declineSoloOffer).
  Future<void> _decline() async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      await ref
          .read(playerSessionProvider.notifier)
          .declineSoloOffer(
            widget.tables,
            placeHolder: ref.read(holderHereProvider),
          );
    } finally {
      if (mounted) {
        setState(() {
          _busy = false;
          _selected = null;
        });
      }
    }
  }

  /// A companion's word on [kind] (Core's speakUpOnMoment), if any.
  Future<void> _speakUp(RemarkKind kind) async {
    if (!mounted) return;
    final remark = speakUpOnMoment(ref, kind);
    if (remark != null) await showCompanionRemarks(context, ref, [remark]);
  }

  /// A roll power (camp_rolls.dart) used on the offer on the table; the
  /// selection kept only for a raise.
  Future<void> _roll(Future<void> Function() use, {bool keep = false}) async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      await use();
    } finally {
      if (mounted) {
        setState(() {
          _busy = false;
          if (!keep) _selected = null;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final session = ref.watch(playerSessionProvider);
    watchMomentRemarks(ref);
    final lang = ref.watch(appLanguageProvider);
    final theme = Theme.of(context);
    final current = session.clanOffer;
    if (current != null) _lastOffer = current;
    final offer = current ?? _lastOffer;
    final drawing = current == null;
    if (offer == null) {
      return const Dialog(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: InkLoading(centered: false),
        ),
      );
    }
    final ticket = offer.ticket;
    final source = trFor(
      lang,
      'offer_source_${ticket.source.name}',
    ).replaceAll('{n}', ticket.detail);
    final waiting = session.pendingOffers.length;
    final selected = _selected == null ? null : offer.suitorOf(_selected!);
    final accent = selected == null
        ? theme.colorScheme.primary
        : _suitorColor(selected, widget.tables.data);

    // A gift alone (Wave 1): taken, or "Not now" for the usual cards.
    if (offer.solo) {
      final alone = offer.suitors.first;
      return PopScope(
        canPop: false,
        child: Dialog(
          key: const Key('offer_solo'),
          insetPadding: const EdgeInsets.symmetric(
            horizontal: 12,
            vertical: 24,
          ),
          clipBehavior: Clip.antiAlias,
          child: _Drawing(
            drawing: drawing,
            child: _SoloOffer(
              suitor: alone,
              offer: offer,
              tables: widget.tables,
              source: waiting > 1
                  ? '$source · ${trFor(lang, 'offer_pending').replaceAll('{n}', '$waiting')}'
                  : source,
              onAccept: _busy || drawing
                  ? null
                  : () {
                      _selected = alone.factionId;
                      _take(offer, confirm: false);
                    },
              onDecline: _busy || drawing ? null : _decline,
            ),
          ),
        ),
      );
    }

    // An offer is never left for later (Wave 6): a gift is taken to close it.
    return PopScope(
      canPop: false,
      child: Dialog(
        insetPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 24),
        clipBehavior: Clip.antiAlias,
        // The first offer's tour (the topic Signs had, see tutorial_topics).
        child: _Drawing(
          drawing: drawing,
          child: TutorialTrigger(
            topic: TutorialTopic.signs,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TutorialTarget(
                  id: 'signs.patron',
                  child: Container(
                    padding: const EdgeInsets.fromLTRB(16, 14, 16, 10),
                    color: theme.colorScheme.surfaceContainerHighest,
                    child: Row(
                      children: [
                        Icon(
                          Icons.diversity_3,
                          color: theme.colorScheme.primary,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                trFor(lang, 'offer_title'),
                                key: const Key('offer_title'),
                                style: theme.textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              Text(
                                waiting > 1
                                    ? '$source · ${trFor(lang, 'offer_pending').replaceAll('{n}', '$waiting')}'
                                    : source,
                                style: theme.textTheme.labelMedium?.copyWith(
                                  color: theme.colorScheme.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                // The three banners on top, then the clans' compass, then the
                // picked banner's words. It scrolls; the button below does not.
                Flexible(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(10, 10, 10, 4),
                    child: TutorialTarget(
                      id: 'signs.cards',
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          _OfferGifts(
                            offer: offer,
                            tables: widget.tables,
                            selected: _selected,
                            onPick: _busy
                                ? null
                                : (id) => setState(() => _selected = id),
                          ),
                          const SizedBox(height: 10),
                          ConstrainedBox(
                            key: const Key('offer_detail_zone'),
                            constraints: const BoxConstraints(minHeight: 280),
                            child: _OfferHall(
                              key: selected == null
                                  ? const Key('offer_hall_none')
                                  : Key('offer_summary_${selected.factionId}'),
                              offer: offer,
                              suitor: selected,
                              tables: widget.tables,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const Divider(height: 1),
                Padding(
                  padding: const EdgeInsets.fromLTRB(12, 4, 12, 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // The camp's roll houses (camp_rolls.dart).
                      RollPowerRow(
                        keyPrefix: 'offer',
                        rolls: ref.watch(campRollsProvider),
                        canBanish:
                            selected != null &&
                            suitorBanishable(selected, offer),
                        canRaise:
                            selected != null &&
                            ref
                                    .read(playerSessionProvider.notifier)
                                    .raisePreview(
                                      selected.factionId,
                                      widget.tables,
                                    ) !=
                                null,
                        warnRaised: offer.suitors.any((s) => s.raised),
                        onReroll: () => _roll(
                          () => ref
                              .read(playerSessionProvider.notifier)
                              .rerollOffer(
                                widget.tables,
                                placeHolder: ref.read(holderHereProvider),
                              ),
                        ),
                        onBanish: (draws) => _roll(
                          () => ref
                              .read(playerSessionProvider.notifier)
                              .banishSuitor(
                                selected!.factionId,
                                draws,
                                widget.tables,
                                placeHolder: ref.read(holderHereProvider),
                              ),
                        ),
                        onRaise: () => _roll(
                          () => ref
                              .read(playerSessionProvider.notifier)
                              .raiseSuitor(selected!.factionId, widget.tables),
                          keep: true,
                        ),
                      ),
                      FilledButton(
                        key: const Key('offer_take_button'),
                        style: FilledButton.styleFrom(backgroundColor: accent),
                        onPressed: selected == null || _busy
                            ? null
                            : () => _take(offer),
                        child: Text(
                          selected == null
                              ? trFor(lang, 'offer_take_button')
                              : trFor(lang, 'offer_take_named')
                                    .replaceAll(
                                      '{gift}',
                                      _giftName(
                                        selected.gift,
                                        tables: widget.tables,
                                        localizedItems:
                                            ref
                                                .watch(
                                                  localizedDbProvider(
                                                    itemsSchema,
                                                  ),
                                                )
                                                .value ??
                                            const {},
                                        lang: lang,
                                      ),
                                    )
                                    .replaceAll(
                                      '{clan}',
                                      _midSentence(
                                        _suitorName(
                                          selected,
                                          widget.tables.data,
                                          lang,
                                        ),
                                        lang,
                                      ),
                                    ),
                          key: const Key('offer_take_label'),
                          textAlign: TextAlign.center,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// A gift offered alone (Wave 1, UX's one-card sheet): the offer's header,
/// the clan (its banner, half size when the screen is short, its name, where
/// you stand, its greeting), the gift at full width, "Accept" and "Not now",
/// and a line saying the gift may come again.
class _SoloOffer extends ConsumerWidget {
  const _SoloOffer({
    required this.suitor,
    required this.offer,
    required this.tables,
    required this.source,
    required this.onAccept,
    required this.onDecline,
  });

  final Suitor suitor;
  final ClanOffer offer;
  final OfferTables tables;
  final String source;
  final VoidCallback? onAccept;
  final VoidCallback? onDecline;

  /// Below this height the banner is drawn at half size (320 x 568 fits).
  static const double tightHeight = 640;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final lang = ref.watch(appLanguageProvider);
    final session = ref.watch(playerSessionProvider);
    final items = ref.watch(localizedDbProvider(itemsSchema)).value ?? const {};
    final skills =
        ref.watch(localizedDbProvider(skillsSchema)).value ?? const {};
    final data = tables.data;
    final gift = suitor.gift;
    final color = _suitorColor(suitor, data);
    final tight = MediaQuery.sizeOf(context).height < tightHeight;
    final bannerId = clanBannerId(suitor.factionId);
    final banner = clanCardFlag(
      bannerId,
      plain: _PlainFlag(color: color, wayfarer: false),
    );
    final tier = session.politics.tierOf(suitor.factionId, data);
    final preview = standingPreviewParts(
      suitor,
      offer.ticket,
      politics: session.politics,
      data: data,
      lang: lang,
    );
    // A short screen (320 x 568) keeps everything in view: tighter gaps.
    final gap = tight ? 6.0 : 10.0;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          padding: EdgeInsets.fromLTRB(16, tight ? 8 : 14, 16, tight ? 6 : 10),
          color: theme.colorScheme.surfaceContainerHighest,
          child: Row(
            children: [
              Icon(Icons.diversity_3, color: theme.colorScheme.primary),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      trFor(lang, 'offer_solo_title'),
                      key: const Key('offer_title'),
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      source,
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        Flexible(
          child: SingleChildScrollView(
            padding: EdgeInsets.fromLTRB(10, gap, 10, 4),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // The clan: its banner, its name and standing, what it says.
                Container(
                  key: Key('offer_solo_clan_${suitor.factionId}'),
                  padding: const EdgeInsets.fromLTRB(10, 8, 10, 10),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: color.withValues(alpha: 0.6)),
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        color.withValues(alpha: 0.26),
                        color.withValues(alpha: 0.04),
                      ],
                    ),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      tight
                          ? SizedBox(
                              key: const Key('offer_solo_banner_half'),
                              width: pixelBannerSize.width / 2,
                              height: pixelBannerSize.height / 2,
                              child: FittedBox(child: banner),
                            )
                          : KeyedSubtree(
                              key: const Key('offer_solo_banner_full'),
                              child: banner,
                            ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              _suitorName(suitor, data, lang),
                              style: theme.textTheme.titleMedium?.copyWith(
                                fontFamily: InkFonts.display,
                                color: color,
                              ),
                            ),
                            const SizedBox(height: 4),
                            _Tag(
                              text: trFor(lang, standingTierKey(tier)),
                              color: color,
                            ),
                            const SizedBox(height: 8),
                            Text(
                              '“${_suitorGreeting(suitor, data, lang)}”',
                              style: theme.textTheme.bodyMedium?.copyWith(
                                fontFamily: InkFonts.prose,
                                fontStyle: FontStyle.italic,
                                height: tight ? 1.2 : 1.35,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(height: gap),
                // The gift, alone, at full width.
                Container(
                  key: Key('offer_solo_gift_${gift.id}'),
                  padding: EdgeInsets.all(tight ? 10 : 12),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: color, width: 2),
                    color: theme.colorScheme.surfaceContainerLow,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          _giftGlyph(gift, color, size: IconSize.s48),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  _giftName(
                                    gift,
                                    tables: tables,
                                    localizedItems: items,
                                    lang: lang,
                                  ),
                                  style: theme.textTheme.titleMedium,
                                ),
                                const SizedBox(height: 4),
                                Wrap(
                                  spacing: 6,
                                  runSpacing: 4,
                                  children: [
                                    _Tag(
                                      text: trFor(
                                        lang,
                                        _giftTagKey(gift, skills),
                                      ),
                                      color: color,
                                    ),
                                    SignRarityChip(
                                      rarity: gift.rarity,
                                      language: lang,
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: gap),
                      Text(
                        _giftEffect(
                          gift,
                          tables: tables,
                          items: items,
                          skills: skills,
                          lang: lang,
                        ),
                        style: theme.textTheme.bodyMedium?.copyWith(
                          height: tight ? 1.25 : 1.4,
                        ),
                      ),
                      if (preview.isNotEmpty) ...[
                        SizedBox(height: tight ? 4 : 8),
                        Text(
                          preview.map((p) => p.text).join(' · '),
                          key: const Key('offer_solo_standing'),
                          style: theme.textTheme.labelMedium?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        Padding(
          padding: EdgeInsets.fromLTRB(12, tight ? 4 : 6, 12, tight ? 6 : 10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              FilledButton(
                key: const Key('offer_solo_accept'),
                style: FilledButton.styleFrom(
                  backgroundColor: color,
                  minimumSize: Size.fromHeight(tight ? 44 : 48),
                ),
                onPressed: onAccept,
                child: Text(trFor(lang, 'offer_confirm_accept')),
              ),
              SizedBox(height: tight ? 0 : 4),
              TextButton(
                key: const Key('offer_solo_decline'),
                style: TextButton.styleFrom(
                  minimumSize: Size.fromHeight(tight ? 40 : 44),
                ),
                onPressed: onDecline,
                child: Text(trFor(lang, 'offer_solo_decline')),
              ),
              Padding(
                padding: const EdgeInsets.only(top: 2),
                child: Text(
                  trFor(lang, 'offer_solo_note'),
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                    fontStyle: FontStyle.italic,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Dims what it wraps and lays a spinner over it while [drawing]: the next
/// offer is on its way and the card on the table is the last one.
class _Drawing extends StatelessWidget {
  const _Drawing({required this.drawing, required this.child});

  final bool drawing;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Stack(
      alignment: Alignment.center,
      children: [
        AnimatedOpacity(
          duration: Motion.fast,
          opacity: drawing ? 0.4 : 1,
          child: IgnorePointer(ignoring: drawing, child: child),
        ),
        if (drawing) const CircularProgressIndicator(key: Key('offer_drawing')),
      ],
    );
  }
}

/// The offer's gifts: what is new as cards in a fanned hand, what raises
/// something the hero has as rows under it. One pick across both: a tap on a
/// card or a row picks its clan's suitor, and the compass and the words below
/// tell the rest.
class _OfferGifts extends ConsumerWidget {
  const _OfferGifts({
    required this.offer,
    required this.tables,
    required this.selected,
    required this.onPick,
  });

  final ClanOffer offer;
  final OfferTables tables;
  final String? selected;
  final void Function(String factionId)? onPick;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final lang = ref.watch(appLanguageProvider);
    final session = ref.watch(playerSessionProvider);
    final items = ref.watch(localizedDbProvider(itemsSchema)).value ?? const {};
    final skills =
        ref.watch(localizedDbProvider(skillsSchema)).value ?? const {};
    final data = tables.data;
    final cards = <Suitor>[];
    final rows = <Suitor>[];
    for (final s in offer.suitors) {
      (giftRaises(s.gift, skills: skills, specVariants: tables.specVariants)
              ? rows
              : cards)
          .add(s);
    }

    ({
      CardTier tier,
      Color color,
      Widget flag,
      Widget icon,
      String name,
      List<Widget> tags,
      String greeting,
      String clanName,
      String effect,
      String backdropId,
      String? standing,
      bool good,
    })
    parts(Suitor suitor) {
      final color = _suitorColor(suitor, data);
      final gift = suitor.gift;
      final preview = standingPreviewParts(
        suitor,
        offer.ticket,
        politics: session.politics,
        data: data,
        lang: lang,
        flags: session.flags,
      );
      final skill = skills[gift.id];
      final bannerId = suitor.isWayfarer
          ? null
          : clanBannerId(suitor.factionId);
      return (
        tier: gift.kind == GiftKind.skill && skill is Map<String, dynamic>
            ? tierOfSkill(skillRarity(skill))
            : tierOfGiftRarity(gift.rarity),
        color: color,
        flag: KeyedSubtree(
          key: Key('offer_banner_${suitor.factionId}'),
          child: clanCardFlag(
            bannerId,
            plain: _PlainFlag(color: color, wayfarer: suitor.isWayfarer),
          ),
        ),
        icon: _giftGlyph(gift, color, size: IconSize.s48),
        name: _giftName(
          gift,
          tables: tables,
          localizedItems: items,
          lang: lang,
        ),
        tags: [
          _Tag(text: trFor(lang, _giftTagKey(gift, skills)), color: color),
          if (gift.kind != GiftKind.perk)
            SignRarityChip(rarity: gift.rarity, language: lang),
          if (suitor.risky)
            _Tag(text: trFor(lang, 'offer_risky_badge'), color: Palette.alert),
        ],
        greeting: _suitorGreeting(suitor, data, lang),
        clanName: _suitorName(suitor, data, lang),
        effect: _giftEffect(
          gift,
          tables: tables,
          items: items,
          skills: skills,
          lang: lang,
        ),
        backdropId: suitor.isWayfarer ? 'wayfarer' : suitor.factionId,
        standing: preview.isEmpty ? null : preview.first.text,
        good: preview.isEmpty || preview.first.delta >= 0,
      );
    }

    Widget peek(Suitor s, Widget child) =>
        ClanPeek(factionId: s.isWayfarer ? null : s.factionId, child: child);

    final litCard = cards.indexWhere((s) => s.factionId == selected);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (cards.isNotEmpty)
          ClanHandFan(
            cards: [
              for (final s in cards)
                Builder(
                  builder: (_) {
                    final p = parts(s);
                    return peek(
                      s,
                      ClanCardView(
                        tier: p.tier,
                        color: p.color,
                        flag: p.flag,
                        icon: p.icon,
                        name: p.name,
                        tags: p.tags,
                        greeting: p.greeting,
                        clanName: p.clanName,
                        effect: p.effect,
                        backdropId: p.backdropId,
                        standing: p.standing,
                        standingGood: p.good,
                        lit: s.factionId == selected,
                      ),
                    );
                  },
                ),
            ],
            keys: [for (final s in cards) Key('offer_suitor_${s.factionId}')],
            lit: litCard,
            onTap: onPick == null ? null : (i) => onPick!(cards[i].factionId),
          ),
        if (rows.isNotEmpty) ...[
          const SizedBox(height: 6),
          Padding(
            padding: const EdgeInsets.only(left: 4, bottom: 4),
            child: Text(
              trFor(lang, 'offer_raises_header'),
              key: const Key('offer_raises_header'),
              style: TextStyle(
                fontFamily: InkFonts.system,
                fontSize: 10,
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
          ),
          for (final s in rows)
            Padding(
              key: Key('offer_suitor_${s.factionId}'),
              padding: const EdgeInsets.only(bottom: 6),
              child: Builder(
                builder: (_) {
                  final p = parts(s);
                  final skill = skills[s.gift.id];
                  final base = skill is Map<String, dynamic>
                      ? skill['ascendsSkillID']?.toString() ?? ''
                      : '';
                  return peek(
                    s,
                    Semantics(
                      button: true,
                      selected: s.factionId == selected,
                      label: '${p.clanName}: ${p.name}',
                      child: ClanRaiseRow(
                        tier: p.tier,
                        color: p.color,
                        flag: p.flag,
                        icon: p.icon,
                        name: p.name,
                        tags: p.tags,
                        raises: base.isNotEmpty
                            ? trFor(lang, 'offer_ascension_line').replaceAll(
                                '{skill}',
                                skillDisplayName(base, language: lang),
                              )
                            : trFor(lang, 'offer_raises_line'),
                        greeting: p.greeting,
                        clanName: p.clanName,
                        standing: p.standing,
                        standingGood: p.good,
                        selected: s.factionId == selected,
                        onTap: onPick == null
                            ? null
                            : () => onPick!(s.factionId),
                      ),
                    ),
                  );
                },
              ),
            ),
        ],
      ],
    );
  }
}

/// Under the banners: the clans' compass (the picked clan's lines and what
/// changes for each clan, the clans on offer ringed), then the picked
/// suitor's charter (name, where you stand with them, motto, what they stand
/// for, which way the alignment moves, in a word) and the gift with the
/// words the clan says. With none picked, the compass and a hint.
class _OfferHall extends ConsumerWidget {
  const _OfferHall({
    super.key,
    required this.offer,
    required this.suitor,
    required this.tables,
  });

  final ClanOffer offer;
  final Suitor? suitor;
  final OfferTables tables;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final lang = ref.watch(appLanguageProvider);
    final session = ref.watch(playerSessionProvider);
    final items = ref.watch(localizedDbProvider(itemsSchema)).value ?? const {};
    final skills =
        ref.watch(localizedDbProvider(skillsSchema)).value ?? const {};
    final data = tables.data;
    final politics = session.politics;
    final clanIds = {for (final c in data.clans) c.patron.id};
    final suitors = {
      for (final s in offer.suitors)
        if (!s.isWayfarer && clanIds.contains(s.factionId)) s.factionId,
    };
    final picked = suitor;
    final onRing = picked != null && clanIds.contains(picked.factionId);
    final preview = picked == null
        ? const <String, double>{}
        : suitorPreview(
            picked,
            offer.ticket,
            politics: politics,
            data: data,
            flags: session.flags,
          );
    const good = Palette.green43;
    final bad = theme.colorScheme.error;
    final compass = ClanCompass(
      clans: data.clans,
      language: lang,
      relations: data.relations,
      stepOf: (a, b) => politics.relationStep(a, b, data),
      height: 176,
      focusId: onRing ? picked.factionId : null,
      ringedIds: suitors,
      badges: {
        for (final e in preview.entries)
          if (clanIds.contains(e.key))
            e.key: (
              text: formatStandingDelta(e.value, language: lang),
              color: e.value >= 0 ? good : bad,
            ),
      },
    );
    if (picked == null) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          compass,
          const SizedBox(height: 10),
          Row(
            children: [
              Icon(
                Icons.touch_app_outlined,
                size: IconSize.s16,
                color: theme.colorScheme.onSurfaceVariant,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  trFor(lang, 'offer_select_hint'),
                  key: const Key('offer_select_hint'),
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
            ],
          ),
        ],
      );
    }

    final faction = data.faction(picked.factionId);
    final color = _suitorColor(picked, data);
    final gift = picked.gift;
    final greeting = _suitorGreeting(picked, data, lang);
    final nudge = _alignmentNudgeOf(picked, tables);
    final tier = faction == null || faction.isLost
        ? null
        : politics.tierOf(picked.factionId, data);
    final alignKey = nudge > 0
        ? 'offer_align_good'
        : nudge < 0
        ? 'offer_align_evil'
        : 'offer_align_none';
    final alignColor = nudge > 0
        ? good
        : nudge < 0
        ? bad
        : theme.colorScheme.onSurfaceVariant;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        compass,
        if (preview.isEmpty) ...[
          const SizedBox(height: 6),
          Text(
            trFor(lang, 'offer_no_standing'),
            key: Key('offer_preview_${picked.factionId}'),
            textAlign: TextAlign.center,
            style: theme.textTheme.labelMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
        const SizedBox(height: 10),
        // One block under the ring (Wave 8): the clan's name and standing
        // on top (a tap on the name opens its charter), what this banner
        // gives on the left, the clan's radar on the right.
        Container(
          key: const Key('offer_clan_block'),
          padding: const EdgeInsets.fromLTRB(10, 8, 10, 10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: color.withValues(alpha: 0.6)),
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                color.withValues(alpha: 0.26),
                color.withValues(alpha: 0.04),
              ],
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      _suitorName(picked, data, lang),
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontFamily: InkFonts.display,
                        color: color,
                      ),
                    ),
                  ),
                  // The same card a long press on the banner shows.
                  if (onRing)
                    IconButton(
                      key: const Key('offer_charter_open'),
                      tooltip: trFor(lang, 'clan_peek_orientation'),
                      visualDensity: VisualDensity.compact,
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(
                        minWidth: 32,
                        minHeight: 32,
                      ),
                      icon: Icon(
                        Icons.info_outline,
                        size: IconSize.s16,
                        color: picked.firstMeeting
                            ? theme.colorScheme.primary
                            : theme.colorScheme.onSurfaceVariant,
                      ),
                      onPressed: () => showClanDetails(
                        context,
                        factionId: picked.factionId,
                        greeting: greeting,
                      ),
                    ),
                  if (tier != null) ...[
                    const SizedBox(width: 6),
                    Container(
                      key: const Key('offer_standing_chip'),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(10),
                        color: Color(tierColor(tier)).withValues(alpha: 0.15),
                        border: Border.all(
                          color: Color(tierColor(tier)).withValues(alpha: 0.7),
                        ),
                      ),
                      child: Text(
                        trFor(lang, standingTierKey(tier)),
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: Color(tierColor(tier)),
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
              const SizedBox(height: 8),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      key: Key('offer_gift_block_${picked.factionId}'),
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _GiftIcon(gift: gift, color: color),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    _giftName(
                                      gift,
                                      tables: tables,
                                      localizedItems: items,
                                      lang: lang,
                                    ),
                                    style: theme.textTheme.titleSmall,
                                  ),
                                  const SizedBox(height: 3),
                                  Wrap(
                                    spacing: 6,
                                    runSpacing: 4,
                                    crossAxisAlignment:
                                        WrapCrossAlignment.center,
                                    children: [
                                      _Tag(
                                        text: trFor(
                                          lang,
                                          _giftTagKey(gift, skills),
                                        ),
                                        color: color,
                                      ),
                                      if (gift.kind != GiftKind.perk)
                                        SignRarityChip(
                                          rarity: gift.rarity,
                                          language: lang,
                                        ),
                                      if (picked.risky)
                                        _Tag(
                                          key: const Key('offer_risky_badge'),
                                          text: trFor(
                                            lang,
                                            'offer_risky_badge',
                                          ),
                                          color: bad,
                                        ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        _GiftBody(
                          gift: gift,
                          tables: tables,
                          items: items,
                          skills: skills,
                          session: session,
                          lang: lang,
                        ),
                        // A risky gift (risky_gifts.dart): what the clan
                        // says, its price, and the odds.
                        if (picked.risky) ...[
                          const SizedBox(height: 6),
                          if ((faction?.riskyOfferFor(lang) ?? '').isNotEmpty)
                            Text(
                              faction!.riskyOfferFor(lang),
                              style: theme.textTheme.bodySmall?.copyWith(
                                fontStyle: FontStyle.italic,
                              ),
                            ),
                          Text(
                            trFor(lang, 'offer_risky_hint'),
                            style: theme.textTheme.bodySmall,
                          ),
                          const SizedBox(height: 4),
                          RiskyOddsBar(
                            luck: ref
                                .read(playerSessionProvider.notifier)
                                .riskyLuck(tables),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            riskyOddsText(
                              ref
                                  .read(playerSessionProvider.notifier)
                                  .riskyLuck(tables),
                              lang,
                            ),
                            key: const Key('offer_risky_odds'),
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: bad,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                        const SizedBox(height: 6),
                        Container(
                          key: const Key('offer_alignment_word'),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                              color: alignColor.withValues(alpha: 0.7),
                            ),
                            color: alignColor.withValues(alpha: 0.10),
                          ),
                          child: Text(
                            '${trFor(lang, 'alignment_label')} · ${trFor(lang, alignKey)}',
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: alignColor,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  // What its gifts lean on (clanRadarProvider), on five axes.
                  if (onRing) ...[
                    const SizedBox(width: 6),
                    ClanRadarChart(
                      factionId: picked.factionId,
                      color: color,
                      size: 108,
                    ),
                  ],
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// The icon of a gift: an object's or a skill's own picture, else a mark
/// for its kind, on a square of the clan's colour.
class _GiftIcon extends StatelessWidget {
  const _GiftIcon({required this.gift, required this.color});

  final OfferGift gift;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      key: Key('offer_gift_icon_${gift.id}'),
      width: 42,
      height: 42,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8),
        color: color.withValues(alpha: 0.14),
        border: Border.all(color: color.withValues(alpha: 0.6)),
      ),
      child: _giftGlyph(gift, color),
    );
  }
}

/// The picture inside a gift's tile: an object's or a skill's own, else a
/// mark for its kind.
Widget _giftGlyph(OfferGift gift, Color color, {double size = IconSize.s32}) {
  final IconData fallback = switch (gift.kind) {
    GiftKind.skill => Icons.auto_fix_high,
    GiftKind.object => Icons.inventory_2_outlined,
    GiftKind.sign => Icons.auto_awesome,
    GiftKind.title => Icons.military_tech_outlined,
    GiftKind.sworn => Icons.gavel,
    GiftKind.spec => Icons.alt_route,
    GiftKind.die => Icons.casino_outlined,
    GiftKind.perk => Icons.star_outline,
  };
  final mark = Icon(fallback, size: size, color: color);
  return switch (gift.kind) {
    GiftKind.object => PixelIcon(
      ItemIcons.pathFor(gift.id),
      size: size,
      fallback: mark,
    ),
    GiftKind.skill => PixelIcon(
      SkillIcons.pathFor(gift.id),
      size: size,
      fallback: mark,
    ),
    _ => mark,
  };
}

/// A flag with no banner of its own (the Wayfarer's, or a clan without one):
/// dark cloth under a rod, a band and a mark in the suitor's colour, and a
/// swallowtail hem.
class _PlainFlag extends StatelessWidget {
  const _PlainFlag({required this.color, required this.wayfarer});

  final Color color;
  final bool wayfarer;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 88,
      height: 128,
      child: Stack(
        alignment: Alignment.topCenter,
        children: [
          Positioned(
            top: 10,
            child: ClipPath(
              clipper: const _SwallowtailClipper(),
              child: Container(
                width: 56,
                height: 114,
                color: Palette.night8,
                child: Column(
                  children: [
                    Container(height: 4, color: color),
                    const Spacer(),
                    Icon(
                      wayfarer ? Icons.hiking : Icons.flag,
                      size: IconSize.s32,
                      color: Palette.amber88,
                    ),
                    const SizedBox(height: 14),
                    const Spacer(),
                  ],
                ),
              ),
            ),
          ),
          Positioned(
            top: 6,
            child: Container(
              width: 76,
              height: 5,
              decoration: BoxDecoration(
                color: const Color(0xFF8A6B2F),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SwallowtailClipper extends CustomClipper<Path> {
  const _SwallowtailClipper();

  @override
  Path getClip(Size size) => Path()
    ..moveTo(0, 0)
    ..lineTo(size.width, 0)
    ..lineTo(size.width, size.height)
    ..lineTo(size.width / 2, size.height - 16)
    ..lineTo(0, size.height)
    ..close();

  @override
  bool shouldReclip(_SwallowtailClipper old) => false;
}

Color _suitorColor(Suitor suitor, ClanData data) => suitor.isWayfarer
    ? _wayfarerColor
    : Color(data.faction(suitor.factionId)?.color ?? 0xFFB08D3C);

class _Tag extends StatelessWidget {
  const _Tag({super.key, required this.text, required this.color});

  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
    decoration: BoxDecoration(
      color: color.withValues(alpha: 0.18),
      borderRadius: BorderRadius.circular(8),
      border: Border.all(color: color.withValues(alpha: 0.7)),
    ),
    child: Text(
      text,
      style: Theme.of(context).textTheme.labelSmall
          ?.copyWith(fontWeight: FontWeight.w700),
    ),
  );
}

/// What a gift does, in its own words: a sign's effect lines (and what it
/// would replace), a skill's line, an object's stats, a title's or a
/// boon's effects, a perk's description.
class _GiftBody extends StatelessWidget {
  const _GiftBody({
    required this.gift,
    required this.tables,
    required this.items,
    required this.skills,
    required this.session,
    required this.lang,
  });

  final OfferGift gift;
  final OfferTables tables;
  final Map<String, dynamic> items;
  final Map<String, dynamic> skills;
  final PlayerSession session;
  final AppLanguage lang;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final small = theme.textTheme.bodySmall;
    final muted = small?.copyWith(color: theme.colorScheme.onSurfaceVariant);
    Widget lines(Iterable<String> texts, {TextStyle? style}) => Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final t in texts)
          if (t.trim().isNotEmpty) Text(t, style: style ?? small),
      ],
    );
    switch (gift.kind) {
      case GiftKind.sign:
        final sign = tables.signs[gift.id];
        if (sign == null) return const SizedBox.shrink();
        final replaces = heldInSlot(sign.slot, session.heldSigns, tables.signs);
        final replaced = replaces == null
            ? null
            : tables.signs[replaces.signId];
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(trFor(lang, signSlotKey(sign.slot)), style: muted),
            SignEffectText(
              sign: sign,
              rarity: gift.rarity,
              level: replaces?.level ?? 1,
              language: lang,
            ),
            if (replaced != null)
              Text(
                trFor(
                  lang,
                  'sign_replaces',
                ).replaceAll('{name}', replaced.nameFor(lang)),
                style: theme.textTheme.labelSmall?.copyWith(
                  color: theme.colorScheme.tertiary,
                  fontWeight: FontWeight.w600,
                ),
              ),
          ],
        );
      case GiftKind.skill:
        final skill = skills[gift.id] as Map<String, dynamic>?;
        final parents = [
          for (final p in (skill?['fusionOf'] as List?) ?? const [])
            skillDisplayName(p.toString(), language: lang),
        ];
        final base = skill?['ascendsSkillID']?.toString() ?? '';
        final partner = tables.data.faction(gift.partnerId)?.shortFor(lang);
        return lines([
          if (parents.length == 2)
            trFor(lang, 'offer_fusion_line')
                .replaceAll('{a}', parents[0])
                .replaceAll('{b}', parents[1])
                .replaceAll('{clan}', partner ?? ''),
          if (skill?['hiddenFlags'] is List) trFor(lang, 'offer_secret_line'),
          if (base.isNotEmpty)
            trFor(
              lang,
              'offer_ascension_line',
            ).replaceAll('{skill}', skillDisplayName(base, language: lang)),
          skillDescriptionOf(skill, language: lang),
        ]);
      case GiftKind.object:
        final item = items[gift.id] as Map<String, dynamic>?;
        final stats = [
          for (final line in gearStatLines(item, null, lang))
            '${line.label} ${line.value > 0 ? '+' : ''}${line.value}',
        ];
        return lines([
          if (stats.isNotEmpty) stats.join(' · '),
          ...itemTraitNotes(item, lang),
          if (consumableNote(gift.id, item, lang) case final note?) note,
          if (item?['description'] case final description?) '$description',
        ]);
      case GiftKind.title:
        final title = tables.data.titles[gift.id];
        if (title == null) return const SizedBox.shrink();
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            lines([for (final e in title.effects) signEffectText(e, lang)]),
            if (title.lineFor(lang).isNotEmpty)
              Text(
                title.lineFor(lang),
                style: muted?.copyWith(fontStyle: FontStyle.italic),
              ),
          ],
        );
      case GiftKind.sworn:
        final boon = tables.data.faction(gift.id)?.sworn;
        if (boon == null) return const SizedBox.shrink();
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            lines([for (final e in boon.effects) signEffectText(e, lang)]),
            if (boon.lineFor(lang).isNotEmpty)
              Text(
                boon.lineFor(lang),
                style: muted?.copyWith(fontStyle: FontStyle.italic),
              ),
            Text(trFor(lang, 'offer_sworn_note'), style: muted),
          ],
        );
      case GiftKind.die:
        return Text(trFor(lang, 'offer_die_note'), style: muted);
      case GiftKind.spec:
        final fr = lang == AppLanguage.fr;
        final spec = tables.specs[gift.id];
        final variant = tables.specVariants[gift.id];
        final text = spec?.giftFor(fr) ?? variant?.textFor(fr);
        final voice = spec?.voiceFor(fr) ?? variant?.voiceFor(fr) ?? '';
        if (text == null) return const SizedBox.shrink();
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // A variant says which specialisation it bends.
            if (variant != null)
              Text(
                tables.specs[specId(variant.spec)]?.nameFor(fr) ?? '',
                style: muted,
              ),
            lines([text]),
            if (voice.isNotEmpty)
              Text(voice, style: muted?.copyWith(fontStyle: FontStyle.italic)),
          ],
        );
      case GiftKind.perk:
        final perk = perkFromName(gift.id);
        if (perk == null) return const SizedBox.shrink();
        final rank = (session.perkRanks[gift.id] ?? 0) + 1;
        return lines([
          trFor(lang, perkDescKey(perk)),
          if (perkInfo[perk]!.maxRank > 1)
            trFor(lang, 'perk_rank')
                .replaceAll('{n}', '$rank')
                .replaceAll('{max}', '${perkInfo[perk]!.maxRank}'),
        ]);
    }
  }
}
