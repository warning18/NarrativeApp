import 'dart:collection';

import '../models/story_node.dart';

/// One choice whose `next_id` doesn't resolve to a real node and isn't an
/// EXIT/END marker — a broken link a player could actually hit mid-story.
class BrokenReference {
  const BrokenReference({
    required this.fromNodeId,
    required this.choiceText,
    required this.targetId,
  });

  final String fromNodeId;
  final String choiceText;
  final String targetId;

  @override
  String toString() =>
      '$fromNodeId -> "$choiceText" -> "$targetId" (no such node)';
}

/// Result of a structural audit of the story graph: every choice followed
/// exactly as authored, ignoring reqGold/reqAlignment/reqFlags gating — the
/// same "assume every choice is available" sweep this project has run by
/// hand after content changes to catch dead-ends and orphaned nodes.
class StoryGraphReport {
  const StoryGraphReport({
    required this.unreachableNodeIds,
    required this.deadEndNodeIds,
    required this.brokenReferences,
    required this.reachableEndingCount,
  });

  /// Nodes no path from the start node ever reaches.
  final List<String> unreachableNodeIds;

  /// Reachable nodes with no way to move the story forward: no choices at
  /// all, or every choice is either broken or points nowhere.
  final List<String> deadEndNodeIds;

  /// Choices pointing at an id that isn't a node and isn't EXIT/END.
  final List<BrokenReference> brokenReferences;

  /// How many distinct reachable nodes offer a choice that actually ends
  /// the story (`next_id` of EXIT/END). Zero means no playthrough can ever
  /// conclude — every run would loop or hit the simulator's step cap.
  final int reachableEndingCount;

  bool get isClean =>
      unreachableNodeIds.isEmpty &&
      deadEndNodeIds.isEmpty &&
      brokenReferences.isEmpty &&
      reachableEndingCount > 0;
}

/// Walks every choice reachable from [startNodeId], regardless of whether a
/// real player could currently satisfy its requirements, to find:
///  - nodes nothing can ever reach (orphaned content),
///  - nodes with nowhere left to go (dead ends), and
///  - choices whose `next_id` doesn't resolve to a real node (broken links).
///
/// This is the exhaustive, gating-blind BFS this project's commit history
/// describes running manually before/after content passes — codified so it
/// runs on every change instead of only when someone remembers to do it.
StoryGraphReport checkStoryGraphIntegrity(
  Map<String, StoryNode> nodes, {
  String startNodeId = '0',
}) {
  final visited = <String>{};
  final queue = Queue<String>();
  if (nodes.containsKey(startNodeId)) queue.add(startNodeId);
  final brokenReferences = <BrokenReference>[];
  final deadEndNodeIds = <String>[];
  var reachableEndingCount = 0;

  // From chapter 3 the camp is the party's base, and the places of the
  // chapters reached so far are a trip from it (see chapter_loop.dart), not
  // a choice: a camp reaches every such place, and the scene its first
  // visit goes through.
  final places = [
    for (final node in nodes.values)
      if (node.settlement != null &&
          !node.settlement!.isCamp &&
          node.settlement!.chapter != null)
        node,
  ];

  // Every camp offers the camp errands (see camp_errands.dart), and a way
  // back to the camp (returnToCamp) reaches whichever camp is current: any
  // of them.
  final camps = [
    for (final node in nodes.values)
      if (node.settlement?.isCamp ?? false) node.id,
  ];
  final errands = [
    for (final node in nodes.values)
      if (node.campErrand) node.id,
  ];

  while (queue.isNotEmpty) {
    final id = queue.removeFirst();
    if (!visited.add(id)) continue;
    final node = nodes[id]!;
    if (node.settlement?.isCamp ?? false) queue.addAll(errands);

    final campChapter = node.settlement?.isCamp ?? false
        ? node.settlement!.chapter
        : null;
    if (campChapter != null) {
      for (final place in places) {
        if (place.settlement!.chapter! > campChapter) continue;
        queue.add(place.id);
        final arrival = place.settlement!.arrivalNodeId;
        if (arrival != null && nodes.containsKey(arrival)) queue.add(arrival);
      }
    }

    var hasEnding = false;
    var hasForwardPath = false;
    for (final choice in node.choices) {
      if (choice.returnToCamp && camps.isNotEmpty) {
        hasForwardPath = true;
        queue.addAll(camps);
      }
      if (choice.isEnding) {
        hasEnding = true;
        hasForwardPath = true;
        continue;
      }
      // Empty next_id is only meaningful on procedurally generated excursion
      // nodes (see SubNodeEngine), never on the authored static graph; treat
      // it as "not this check's concern" rather than a broken link.
      if (choice.nextId.isEmpty) {
        hasForwardPath = true;
        continue;
      }
      if (!nodes.containsKey(choice.nextId)) {
        brokenReferences.add(
          BrokenReference(
            fromNodeId: id,
            choiceText: choice.text,
            targetId: choice.nextId,
          ),
        );
        continue;
      }
      hasForwardPath = true;
      if (!visited.contains(choice.nextId)) queue.add(choice.nextId);

      // A failed ability check can route the player to failNextId instead
      // of nextId (see StoryChoice.failNextId) -- walk it the same way, so
      // a node reached only via a check failure isn't wrongly flagged
      // unreachable, and a typo'd failNextId is still caught as broken.
      final failNextId = choice.failNextId;
      if (failNextId != null && failNextId.isNotEmpty) {
        if (failNextId != 'EXIT' && failNextId != 'END') {
          if (nodes.containsKey(failNextId)) {
            if (!visited.contains(failNextId)) queue.add(failNextId);
          } else {
            brokenReferences.add(
              BrokenReference(
                fromNodeId: id,
                choiceText: '${choice.text} (failNextId)',
                targetId: failNextId,
              ),
            );
          }
        }
      }
      // A lost fight can route the player to loseNextId the same way (see
      // StoryChoice.loseNextId).
      final loseNextId = choice.loseNextId;
      if (loseNextId != null && loseNextId.isNotEmpty) {
        if (loseNextId != 'EXIT' && loseNextId != 'END') {
          if (nodes.containsKey(loseNextId)) {
            if (!visited.contains(loseNextId)) queue.add(loseNextId);
          } else {
            brokenReferences.add(
              BrokenReference(
                fromNodeId: id,
                choiceText: '${choice.text} (loseNextId)',
                targetId: loseNextId,
              ),
            );
          }
        }
      }
    }

    if (hasEnding) reachableEndingCount++;
    if (!hasForwardPath) deadEndNodeIds.add(id);
  }

  final unreachableNodeIds = [
    for (final id in nodes.keys)
      if (!visited.contains(id)) id,
  ]..sort();

  return StoryGraphReport(
    unreachableNodeIds: unreachableNodeIds,
    deadEndNodeIds: deadEndNodeIds..sort(),
    brokenReferences: brokenReferences,
    reachableEndingCount: reachableEndingCount,
  );
}
