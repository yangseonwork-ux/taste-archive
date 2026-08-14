import 'dart:io';
import 'dart:typed_data';

import 'package:cross_file/cross_file.dart';
import 'package:path_provider/path_provider.dart';

import '../utils/id_generator.dart';

abstract final class LocalImageStore {
  static const indexedDbPrefix = 'indexeddb-image://';

  static bool isPersistentWebImage(String path) =>
      path.startsWith(indexedDbPrefix);

  static Future<String> persist(XFile pickedImage) async {
    final sourcePath = pickedImage.path;
    if (sourcePath.isEmpty || sourcePath.startsWith('assets/')) {
      return sourcePath;
    }

    final sourceFile = File(sourcePath);
    if (!await sourceFile.exists()) return sourcePath;

    final documents = await getApplicationDocumentsDirectory();
    final images = Directory('${documents.path}/taste_images');
    if (!await images.exists()) await images.create(recursive: true);

    final dot = sourcePath.lastIndexOf('.');
    final extension = dot >= 0 ? sourcePath.substring(dot) : '.jpg';
    final target = '${images.path}/${IdGenerator.create('image')}$extension';
    return (await sourceFile.copy(target)).path;
  }

  static Future<StoredImageData?> load(String path) async {
    final source = File(path);
    if (!await source.exists()) return null;
    return StoredImageData(
      bytes: await source.readAsBytes(),
      mimeType: _mimeTypeFor(path),
    );
  }

  static String _mimeTypeFor(String path) {
    final normalized = path.toLowerCase();
    if (normalized.endsWith('.png')) return 'image/png';
    if (normalized.endsWith('.webp')) return 'image/webp';
    if (normalized.endsWith('.heic')) return 'image/heic';
    if (normalized.endsWith('.heif')) return 'image/heif';
    return 'image/jpeg';
  }
}

class StoredImageData {
  const StoredImageData({required this.bytes, required this.mimeType});

  final Uint8List bytes;
  final String mimeType;
}
