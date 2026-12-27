import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/camp_state.dart';
import '../data/chapter_loop.dart';
import '../data/journey_rules.dart';
import '../data/port_helpers.dart';
import '../gamedata/db_schema.dart';
import '../l10n/app_locale.dart';
import '../l10n/app_strings.dart';
import '../models/story_node.dart';
import '../providers/chapter_loop_provider.dart';
import '../providers/combat_active_provider.dart';
import '../providers/expedition_active_provider.dart';
import '../providers/game_db_providers.dart';
import '../providers/geography_provider.dart';
import '../providers/player_session_provider.dart';
import '../providers/story_providers.dart';
import '../screens/story_player_screen.dart'
    show roadEventOn, startRoadEncounter, takeStoryChoice, walkRoadStep;
import '../data/world_map.dart' show landmarkOfScene;
import '../screens/full_map_screen.dart' show FullMapScreen;
import '../screens/land_crossing_screen.dart' show runLandCrossing;
import '../providers/app_mode_provider.dart';
import 'immersive_notice.dart';
import 'ship_widgets.dart';
import '../theme/icon_sizes.dart';

// The way between the camp and the places of the open chapters (see
// chapter_loop.dart). The camp is the party's base: the story stands there
// between trips. A place on the same shore as the Rusty Eel is a walk, with
// whatever the road holds (a detour, a raid); one with a landing of its own
// is a voyage, with its sea events and raiders. The same roads lead from
// one place to another, and back to the camp.

/// The port a trip to [settlement] ends at: its landing, or null for the
/// camp's own shore.
String? _destinationPortIdFor(
  Settlement? settlement,
  Map<String, dynamic> ports,
) => landingPortIdFor(settlement, ports);

/// Whether a trip to [destinationPortId] (null: the camp's shore) is a
/// walk from where the Eel is moored now.
bool _isWalkFrom(
  String? destinationPortId, {
  required Map<String, dynamic> ports,
  required String savedPortId,
}) {
  final here = currentPortIdFor(ports, savedPortId);
  final there = destinationPortId ?? homePortId(ports);
  return there == null || here == there;
}

/// How far [destinationPortId] (null: the camp's shore) is from where the
/// Eel is moored, as the player reads it: "a day's walk", or "3 days at
/// sea".
String _routeLabelTo(
  WidgetRef ref,
  String? destinationPortId, {
  required Map<String, dynamic> ports,
  required String savedPortId,
}) {
  if (_isWalkFrom(destinationPortId, ports: ports, savedPortId: savedPortId)) {
    return tr(ref, 'camp_route_walk');
  }
  final here = currentPortIdFor(ports, savedPortId);
  final there = destinationPortId ?? homePortId(ports);
  // Home is as far as the port the Eel leaves (see VoyageScreen).
  final measured = there == homePortId(ports) ? here : there;
  final port = measured == null ? null : ports[measured];
  final days = port is Map<String, dynamic> ? portVoyageLength(port) : 1;
  return tr(ref, 'camp_route_sail').replaceAll('{n}', '$days');
}

/// Sails the party to [destinationPortId] (null: the camp's shore), a
/// voyage played out on its own screen. True once it is there. (A walk is
/// a step on the road, see [_travelTo] and setOutOnMainQuest.)
Future<bool> sailParty(
  BuildContext context,
  WidgetRef ref, {
  required String? destinationPortId,
}) async {
  final ports = ref.read(localizedDbProvider(portsSchema)).value ?? const {};
  final there = destinationPortId ?? homePortId(ports);
  if (there == null) return true;
  if (!context.mounted) return false;
  // The days at sea pass on the voyage screen, one a day as sailed.
  return sailTo(
    context,
    ref,
    toPortId: there,
    toPort: ports[there] as Map<String, dynamic>,
  );
}

/// Travels to [targetNodeId] ([destinationPortId] its port, null for the
/// camp's shore): the voyage or the walk, then the story moves there. A
/// walk between places is [walkWatches] of the day and a ration, and may
/// meet something on the road first (a road event, a detour or a raid,
/// see [startRoadEncounter], by the same rules as the story's roads),
/// which the story plays before arriving.
/// [origin] is the road's name on a detour's card.
Future<void> _travelTo(
  BuildContext context,
  WidgetRef ref, {
  required String targetNodeId,
  required String? destinationPortId,
  required String walkNotice,
  required String origin,
}) async {
  final ports = ref.read(localizedDbProvider(portsSchema)).value ?? const {};
  final walk = _isWalkFrom(
    destinationPortId,
    ports: ports,
    savedPortId: ref.read(playerSessionProvider).currentPortId,
  );
  final play = ref.read(storyPlayProvider.notifier);
  if (walk) {
    // The watches of where the walk goes (a far place can take a day, see
    // GeoPlace.watches).
    final story = await ref.read(storyDataProvider.future);
    final world = await loadGeography(ref);
    final watches = world.watchesToNode(
      story.nodeFor(targetNodeId),
      fallback: walkWatches,
    );
    await walkRoadStep(ref, watches: watches);
    if (!context.mounted) return;
    // A road event on the way (see road_events.dart), else what the road
    // may hold.
    final from = ref.read(storyPlayProvider);
    final event = await roadEventOn(
      ref,
      story,
      fromNodeId: from.currentNodeId,
      toNodeId: targetNodeId,
      historyLength: from.history.length,
    );
    if (!context.mounted) return;
    final started = await startRoadEncounter(
      ref,
      story,
      fromNodeId: from.currentNodeId,
      toNodeId: targetNodeId,
      historyLength: from.history.length,
      travels: true,
      watches: watches,
      taken: event != null,
      origin: origin,
    );
    if (!context.mounted) return;
    if (event != null) {
      play.startExcursion(event, targetNodeId, origin: origin);
      return;
    }
    if (started) return;
    unawaited(
      showImmersiveNotice(context, icon: Icons.hiking, message: walkNotice),
    );
    play.choose(targetNodeId);
    return;
  }
  final arrived = await sailParty(
    context,
    ref,
    destinationPortId: destinationPortId,
  );
  if (!arrived || !context.mounted) return;
  // The landing rolls as a road arriving there would (v1.361).
  final story = await ref.read(storyDataProvider.future);
  final from = ref.read(storyPlayProvider);
  final started = await startRoadEncounter(
    ref,
    story,
    fromNodeId: from.currentNodeId,
    toNodeId: targetNodeId,
    historyLength: from.history.length,
    travels: true,
    origin: origin,
  );
  if (started) return;
  play.choose(targetNodeId);
}

/// Travels to [place]: its arrival scene the first time, the place itself
/// after.
Future<void> travelToPlace(
  BuildContext context,
  WidgetRef ref,
  StoryNode place,
) async {
  final settlement = place.settlement;
  if (settlement == null) return;
  final ports = ref.read(localizedDbProvider(portsSchema)).value ?? const {};
  final fr = ref.read(appLanguageProvider) == AppLanguage.fr;
  final name = settlement.nameFor(fr);
  await _travelTo(
    context,
    ref,
    targetNodeId: arrivalNodeFor(
      place,
      ref.read(storyPlayProvider).visitedNodeIds,
    ),
    destinationPortId: _destinationPortIdFor(settlement, ports),
    walkNotice: tr(ref, 'travel_walked_to').replaceAll('{place}', name),
    origin: tr(ref, 'travel_road_to').replaceAll('{place}', name),
  );
}

/// Goes back to the camp from wherever the party is: a walk, or a voyage
/// home. The story stands at the camp again.
Future<void> returnToCamp(BuildContext context, WidgetRef ref) async {
  final campId = ref.read(currentCampNodeIdProvider);
  if (campId == null) return;
  await _travelTo(
    context,
    ref,
    targetNodeId: campId,
    destinationPortId: null,
    walkNotice: tr(ref, 'camp_walked_back'),
    origin: tr(ref, 'travel_road_to_camp'),
  );
}

/// Sets out from the camp on its chapter's main quest ([choice]): the trip
/// to where it starts first (its `travelPlaceId`), then the choice itself,
/// as the story would take it (its expedition, its fight, its scene). On
/// foot, the trip is the choice's own walk between places, taken with it
/// (see takeStoryChoice); by sea, the voyage lands the party there, with
/// no road left to walk but a long land road from the landing.
Future<void> setOutOnMainQuest(
  BuildContext context,
  WidgetRef ref,
  StoryChoice choice,
) async {
  var sailed = false;
  if (choice.travels) {
    final story = ref.read(storyDataProvider).value;
    final place = story?.nodeFor(choice.travelPlaceId!);
    final ports = ref.read(localizedDbProvider(portsSchema)).value ?? const {};
    final destinationPortId = _destinationPortIdFor(place?.settlement, ports);
    if (!_isWalkFrom(
      destinationPortId,
      ports: ports,
      savedPortId: ref.read(playerSessionProvider).currentPortId,
    )) {
      final arrived = await sailParty(
        context,
        ref,
        destinationPortId: destinationPortId,
      );
      if (!arrived || !context.mounted) return;
      sailed = true;
    }
  }
  // A long land road on the way (land_crossing.dart) is crossed once
  // landed, as a voyage is sailed: lost or turned back from, the party
  // stays (wave 16: the fen to the Hollow Court and the Lantern Cliffs are
  // crossed from where the ship puts in).
  if (choice.crossesLand && ref.read(appModeProvider) != AppMode.edit) {
    if (!context.mounted) return;
    if (!await runLandCrossing(context, ref, choice.landRouteId!)) return;
    if (!context.mounted) return;
    sailed = true;
  }
  await takeStoryChoice(context, ref, choice, travelled: sailed);
}

/// "Back to the camp", in a place once the camp stands: how far it is, and
/// the way back.
class CampReturnButton extends ConsumerWidget {
  const CampReturnButton({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ports = ref.watch(localizedDbProvider(portsSchema)).value ?? const {};
    final savedPortId = ref.watch(
      playerSessionProvider.select((s) => s.currentPortId),
    );
    final busy =
        ref.watch(combatActiveProvider) || ref.watch(expeditionActiveProvider);
    return FilledButton.tonalIcon(
      key: const Key('town_back_to_camp'),
      style: FilledButton.styleFrom(
        visualDensity: VisualDensity.compact,
        alignment: Alignment.centerLeft,
      ),
      onPressed: busy ? null : () => returnToCamp(context, ref),
      icon: const Icon(
        Icons.local_fire_department_outlined,
        size: IconSize.s16,
      ),
      label: Text(
        '${tr(ref, 'camp_return_button')} · '
        '${_routeLabelTo(ref, null, ports: ports, savedPortId: savedPortId)}',
        overflow: TextOverflow.ellipsis,
      ),
    );
  }
}

/// The places the party can travel on to from [fromNodeId] (every known
/// place but that one), each with how far it is and its "Go".
class TravelOnList extends ConsumerWidget {
  const TravelOnList({super.key, required this.fromNodeId});

  final String fromNodeId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final places = ref
        .watch(knownPlacesProvider)
        .where((p) => p.id != fromNodeId)
        .toList();
    if (places.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [for (final place in places) PlaceCard(place: place)],
    );
  }
}

/// A place the party knows: its kind, its name, one line about it, how
/// much of it is done, how far it is from where the Eel is, and "Go".
class PlaceCard extends ConsumerWidget {
  const PlaceCard({super.key, required this.place});

  final StoryNode place;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final fr = ref.watch(appLanguageProvider) == AppLanguage.fr;
    final settlement = place.settlement!;
    final ports = ref.watch(localizedDbProvider(portsSchema)).value ?? const {};
    final session = ref.watch(playerSessionProvider);
    final busy =
        ref.watch(combatActiveProvider) || ref.watch(expeditionActiveProvider);
    final progress = placeProgress(place, session.flags);
    final companionHere = ref
        .watch(companionLeadsProvider)
        .containsKey(place.id);
    final route = _routeLabelTo(
      ref,
      _destinationPortIdFor(settlement, ports),
      ports: ports,
      savedPortId: session.currentPortId,
    );
    final theme = Theme.of(context);
    final blurb = settlement.blurbFor(fr);
    final landmark =
        landmarkOfScene(place.id) ??
        landmarkOfScene(settlement.arrivalNodeId ?? '');
    return Card(
      child: ListTile(
        key: Key('place_${place.id}'),
        leading: Icon(_placeIconFor(settlement)),
        title: Text(settlement.nameFor(fr)),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (blurb != null) Text(blurb, maxLines: 2),
            Text(
              [
                tr(ref, 'place_kind_${settlement.kind}'),
                route,
                if (progress.total > 0)
                  tr(ref, 'place_progress')
                      .replaceAll('{done}', '${progress.done}')
                      .replaceAll('{total}', '${progress.total}'),
              ].join(' · '),
              style: theme.textTheme.labelMedium,
            ),
            if (companionHere)
              Row(
                key: Key('place_companion_${place.id}'),
                children: [
                  Icon(
                    Icons.person_add_alt_1_outlined,
                    size: IconSize.s16,
                    color: theme.colorScheme.tertiary,
                  ),
                  const SizedBox(width: 4),
                  Flexible(
                    child: Text(
                      tr(ref, 'place_companion_label'),
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: theme.colorScheme.tertiary,
                      ),
                    ),
                  ),
                ],
              ),
          ],
        ),
        isThreeLine: blurb != null || companionHere,
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            // The place on the full map, with the offer to go there.
            if (landmark != null)
              IconButton(
                key: Key('map_${place.id}'),
                icon: const Icon(Icons.map_outlined, size: IconSize.s16),
                tooltip: tr(ref, 'map_on_map'),
                visualDensity: VisualDensity.compact,
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(minWidth: 36, minHeight: 36),
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => FullMapScreen(focusId: landmark.id),
                  ),
                ),
              ),
            FilledButton.tonal(
              key: Key('go_${place.id}'),
              onPressed: busy ? null : () => travelToPlace(context, ref, place),
              child: Text(tr(ref, 'place_go_button')),
            ),
          ],
        ),
      ),
    );
  }
}

IconData _placeIconFor(Settlement settlement) {
  switch (settlement.kind) {
    case 'camp':
      return Icons.local_fire_department_outlined;
    case 'village':
      return Icons.cottage_outlined;
    case 'site':
      return Icons.place_outlined;
    default:
      return Icons.location_city_outlined;
  }
}

/// The Camp tab while the party is away from the camp: where it is, the
/// way back from a place, and the Rusty Eel as she stands.
class CampAwayView extends ConsumerWidget {
  const CampAwayView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final fr = ref.watch(appLanguageProvider) == AppLanguage.fr;
    final play = ref.watch(storyPlayProvider);
    final node = ref
        .watch(storyDataProvider)
        .value
        ?.nodeFor(play.currentNodeId);
    final flags = ref.watch(playerSessionProvider.select((s) => s.flags));
    final savedPortId = ref.watch(
      playerSessionProvider.select((s) => s.currentPortId),
    );
    final ports = ref.watch(localizedDbProvider(portsSchema)).value ?? const {};
    final place =
        canReturnToCampFrom(node, inExcursion: play.isInExcursion, flags: flags)
        ? node!.settlement
        : null;
    final theme = Theme.of(context);
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Row(
          children: [
            const Icon(Icons.local_fire_department_outlined),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                tr(ref, 'camp_away_title'),
                style: theme.textTheme.titleLarge,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Text(
          place == null
              ? tr(ref, 'camp_away_body')
              : tr(ref, 'camp_away_town_body')
                    .replaceAll('{place}', place.nameFor(fr))
                    .replaceAll(
                      '{route}',
                      _routeLabelTo(
                        ref,
                        null,
                        ports: ports,
                        savedPortId: savedPortId,
                      ),
                    ),
          style: theme.textTheme.bodyMedium,
        ),
        if (place != null) ...[
          const SizedBox(height: 12),
          FilledButton.icon(
            key: const Key('camp_return'),
            onPressed:
                ref.watch(combatActiveProvider) ||
                    ref.watch(expeditionActiveProvider)
                ? null
                : () => returnToCamp(context, ref),
            icon: const Icon(Icons.local_fire_department_outlined),
            label: Text(tr(ref, 'camp_return_button')),
          ),
        ],
        const SizedBox(height: 16),
        const ShipStatusCard(),
      ],
    );
  }
}
