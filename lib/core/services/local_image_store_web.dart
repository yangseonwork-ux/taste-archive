// ignore_for_file: avoid_web_libraries_in_flutter

import 'dart:html' as html;
import 'dart:typed_data';

import 'package:cross_file/cross_file.dart';

import '../utils/id_generator.dart';

abstract final class LocalImageStore {
  static const indexedDbPrefix = 'indexeddb-image://';
  static const _databaseName = 'taste_archive_images';
  static const _storeName = 'images';
  static const _databaseVersion = 1;

  static bool isPersistentWebImage(String path) =>
      path.startsWith(indexedDbPrefix);

  static Future<String> persist(XFile source) async {
    final factory = html.window.indexedDB;
    if (factory == null) {
      throw StateError('이 브라우저에서는 사진을 안전하게 저장할 수 없어요.');
    }

    final bytes = await source.readAsBytes();
    final imageId = IdGenerator.create('web-image');
    final mimeType = source.mimeType ?? _mimeTypeFor(source.name);
    final database = await _open(factory);
    try {
      final transaction = database.transaction(_storeName, 'readwrite');
      transaction.objectStore(_storeName).put({
        'bytes': bytes,
        'mimeType': mimeType,
      }, imageId);
      await transaction.completed;
    } finally {
      database.close();
    }
    return '$indexedDbPrefix$imageId';
  }

  static Future<StoredImageData?> load(String path) async {
    if (!isPersistentWebImage(path)) return null;
    final factory = html.window.indexedDB;
    if (factory == null) return null;

    final imageId = path.substring(indexedDbPrefix.length);
    final database = await _open(factory);
    try {
      final transaction = database.transaction(_storeName, 'readonly');
      final value =
          await transaction.objectStore(_storeName).getObject(imageId);
      await transaction.completed;
      if (value is! Map) return null;

      final rawBytes = value['bytes'];
      final bytes = switch (rawBytes) {
        Uint8List data => data,
        ByteBuffer data => data.asUint8List(),
        List<int> data => Uint8List.fromList(data),
        _ => null,
      };
      if (bytes == null) return null;
      return StoredImageData(
        bytes: bytes,
        mimeType: value['mimeType'] as String? ?? 'image/jpeg',
      );
    } finally {
      database.close();
    }
  }

  static Future<dynamic> _open(dynamic factory) {
    return factory.open(
      _databaseName,
      version: _databaseVersion,
      onUpgradeNeeded: (event) {
        final dynamic database = (event.target as dynamic).result;
        if (!database.objectStoreNames!.contains(_storeName)) {
          database.createObjectStore(_storeName);
        }
      },
    );
  }

  static String _mimeTypeFor(String name) {
    final normalized = name.toLowerCase();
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
