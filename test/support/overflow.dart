// QA: the layout tests that ask "did anything overflow?" (wave 3a of
// docs/qa/code-cleanup-plan.md). It was written out in 14 files.
import 'package:flutter/foundation.dart' show FlutterError;
import 'package:flutter_test/flutter_test.dart';

/// Starts collecting the "overflowed" errors of this test: the first line of
/// each goes in the returned list, every other error goes to the handler that
/// was set (which is put back when the test ends).
List<String> captureOverflows() {
  final overflows = <String>[];
  final previous = FlutterError.onError;
  FlutterError.onError = (details) {
    if (details.exceptionAsString().contains('overflowed')) {
      overflows.add(details.exceptionAsString().split('\n').first);
    } else {
      previous?.call(details);
    }
  };
  addTearDown(() => FlutterError.onError = previous);
  return overflows;
}
