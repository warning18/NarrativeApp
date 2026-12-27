import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

/// A sheet over the fight, whichever page: the bottom sheet of the old page,
/// or the strip sheet the new pages open over the die strip.
Finder get anySheet => find.byWidgetPredicate(
      (w) => w is BottomSheet || w.key == const Key('strip_sheet'),
    );
