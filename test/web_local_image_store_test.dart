import 'package:cross_file/cross_file.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:taste_archive/core/services/local_image_store.dart';

void main() {
  test(
    'persists and reloads guest image bytes in IndexedDB',
    () async {
      final original = Uint8List.fromList([137, 80, 78, 71, 13, 10, 26, 10]);
      final image = XFile.fromData(
        original,
        mimeType: 'image/png',
        name: 'guest-image.png',
      );

      final path = await LocalImageStore.persist(image);
      final restored = await LocalImageStore.load(path);

      expect(path, startsWith(LocalImageStore.indexedDbPrefix));
      expect(restored, isNotNull);
      expect(restored!.mimeType, 'image/png');
      expect(restored.bytes, original);
    },
    skip: kIsWeb ? false : 'IndexedDB is only available in the web app.',
  );
}
