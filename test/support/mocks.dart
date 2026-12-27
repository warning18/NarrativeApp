// QA: the mocks the widget tests share (wave 3a of docs/qa/code-cleanup-plan.md).
import 'package:flutter/services.dart' show MethodChannel;
import 'package:flutter_test/flutter_test.dart';

/// The text-to-speech channel answered with 1: a test has no speech engine,
/// and the screens that read aloud must not wait for one. It was written out
/// in 236 files.
void mockTts() {
  TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
      .setMockMethodCallHandler(
        const MethodChannel('flutter_tts'),
        (call) async => 1,
      );
}
