// QA (rules 36): the one place that knows how a run holds its frozen weights
// (TowerRun.memory, frozen as the run begins: towerWithPast).
import 'package:narrative_data_app/data/tower/tower_run.dart';

/// [read] of [run] played with [weights] (null: no memory).
T withMemory<T>(TowerRun run, Map<String, double>? weights,
        T Function(TowerRun run) read) =>
    read(run.copyWith(memory: weights ?? const {}));
