// A picture that fails to load once is asked for again (QA, 25 Dec 2026: the
// figures' cache kept the failure, so the picture stayed empty until the app
// closed).
import 'package:flutter_test/flutter_test.dart';

import 'package:narrative_data_app/screens/tower/ink/ink_sprites.dart';
import 'package:narrative_data_app/utils/future_cache.dart';

void main() {
  test('a failed future is forgotten, a good one is shared', () async {
    final cache = <String, Future<int>>{};
    var tries = 0;
    Future<int> make() async {
      tries++;
      if (tries == 1) throw StateError('no luck');
      return tries;
    }

    await expectLater(cachedFuture(cache, 'a', make), throwsStateError);
    await Future<void>.delayed(Duration.zero);
    expect(cache.containsKey('a'), isFalse, reason: 'the failure was kept');
    final second = cachedFuture(cache, 'a', make);
    expect(await second, 2, reason: 'the second ask tries again');
    // Shared while it holds.
    expect(identical(cachedFuture(cache, 'a', make), second), isTrue);
    expect(tries, 2);
  });

  test('InkSprites asks again after a picture failed to load', () async {
    TestWidgetsFlutterBinding.ensureInitialized();
    InkSprites.reset();
    final first = InkSprites.of('assets/visuals/does_not_exist.png');
    await expectLater(first, throwsA(anything));
    await Future<void>.delayed(Duration.zero);
    final second = InkSprites.of('assets/visuals/does_not_exist.png');
    expect(
      identical(first, second),
      isFalse,
      reason: 'the failure stayed in the cache',
    );
    await expectLater(second, throwsA(anything));
  });
}
