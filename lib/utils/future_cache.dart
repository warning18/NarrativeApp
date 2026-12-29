import 'dart:async';

/// [cache]'s future for [key], made by [make] the first time and shared after
/// (one decode for many asks); a future that FAILS is forgotten, so the next
/// ask tries again instead of finding the failure for ever (a picture that
/// failed to load once stayed empty until the app closed).
Future<V> cachedFuture<K, V>(
  Map<K, Future<V>> cache,
  K key,
  Future<V> Function() make,
) {
  final future = cache.putIfAbsent(key, make);
  unawaited(
    future.then<void>(
      (_) {},
      onError: (Object _) {
        if (identical(cache[key], future)) cache.remove(key);
      },
    ),
  );
  return future;
}
