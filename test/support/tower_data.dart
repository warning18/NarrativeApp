// The Tower's tables read from assets/gamedata/ for the tests and the
// simulator (the app reads them from its own database, towerDataProvider).
// Moved out of lib/data/tower/tower_bot.dart so that nothing under lib/
// reads files with dart:io.
import 'dart:convert';
import 'dart:io';

import 'package:narrative_data_app/data/tower/tower_hero.dart';

/// The Tower's tables read from [dir] (every one of TowerData.tableNames:
/// the clans' tables, factions, relations and skill trees, included, as
/// the bot's choice and fights need them).
TowerData towerDataFromAssets([String dir = 'assets/gamedata']) =>
    TowerData.fromTables({
      for (final name in TowerData.tableNames)
        name: jsonDecode(
          File('$dir/$name.json').readAsStringSync(),
        ) as Map<String, dynamic>,
    });
