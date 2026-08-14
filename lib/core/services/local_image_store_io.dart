import 'dart:io';

import 'package:path_provider/path_provider.dart';

import '../utils/id_generator.dart';

abstract final class LocalImageStore {
  static Future<String> persist(String sourcePath) async {
    if (sourcePath.isEmpty || sourcePath.startsWith('assets/')) {
      return sourcePath;
    }

    final source = File(sourcePath);
    if (!await source.exists()) return sourcePath;

    final documents = await getApplicationDocumentsDirectory();
    final images = Directory('${documents.path}/taste_images');
    if (!await images.exists()) await images.create(recursive: true);

    final dot = sourcePath.lastIndexOf('.');
    final extension = dot >= 0 ? sourcePath.substring(dot) : '.jpg';
    final target = '${images.path}/${IdGenerator.create('image')}$extension';
    return (await source.copy(target)).path;
  }
}
