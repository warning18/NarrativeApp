// The door cards' worn-edge frames (Art's, 48 x 32 art pixels in nine slices,
// 6 px corners): the plain one and the Tower red for the held door, stored as
// indexed PNGs with a transparent middle.
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';

void main() {
  for (final name in ['normal', 'lit_red']) {
    test('door_frame_$name is a 48 x 32 indexed picture with transparency', () {
      final bytes = File('assets/visuals/tower_ink/door_frame_$name.png')
          .readAsBytesSync();
      final d = ByteData.sublistView(Uint8List.fromList(bytes));
      expect(d.getUint32(16), 48, reason: 'width');
      expect(d.getUint32(20), 32, reason: 'height');
      expect(bytes[25], 3, reason: 'an indexed (palette) PNG');
      // The nine-slice reads its middle as clear, so a tRNS chunk is there.
      expect(
        String.fromCharCodes(bytes).contains('tRNS'),
        isTrue,
        reason: 'transparent middle',
      );
    });
  }
}
