import 'package:cross_file/cross_file.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../core/services/local_image_store.dart';
import '../../domain/models/taste_entry.dart';
import '../../domain/models/user_data.dart';
import '../../domain/repositories/taste_repository.dart';
import '../../domain/sync/cloud_archive_store.dart';
import '../codecs/stored_user_data_codec.dart';

class SupabaseCloudArchiveStore implements CloudArchiveStore {
  SupabaseCloudArchiveStore({
    required SupabaseClient client,
    StoredUserDataCodec codec = const StoredUserDataCodec(),
  })  : _client = client,
        _codec = codec;

  static const _table = 'taste_archives';
  static const _bucket = 'taste-images';
  static const _storagePrefix = 'supabase-storage://';

  final SupabaseClient _client;
  final StoredUserDataCodec _codec;
  final Map<String, String> _uploadedPathCache = {};

  @override
  Future<CloudArchiveSnapshot?> load(String userId) async {
    final row = await _client
        .from(_table)
        .select('payload, updated_at')
        .eq('user_id', userId)
        .maybeSingle();
    if (row == null) return null;
    return CloudArchiveSnapshot(
      data: _codec.decode(row['payload'] as Map<String, dynamic>),
      updatedAt: DateTime.parse(row['updated_at'] as String),
    );
  }

  @override
  Future<CloudArchiveSnapshot> save(
    String userId,
    StoredUserData data,
  ) async {
    final cloudReady = await _uploadLocalImages(userId, data);
    final now = DateTime.now().toUtc();
    final row = await _client
        .from(_table)
        .upsert(
          {
            'user_id': userId,
            'payload': _codec.encode(cloudReady),
            'client_updated_at': now.toIso8601String(),
            'updated_at': now.toIso8601String(),
          },
          onConflict: 'user_id',
        )
        .select('payload, updated_at')
        .single();
    return CloudArchiveSnapshot(
      data: _codec.decode(row['payload'] as Map<String, dynamic>),
      updatedAt: DateTime.parse(row['updated_at'] as String),
    );
  }

  Future<StoredUserData> _uploadLocalImages(
    String userId,
    StoredUserData data,
  ) async {
    final tastes = <TasteEntry>[];
    for (final taste in data.tastes) {
      tastes.add(taste.copyWith(
        imagePath: await _cloudImagePath(
          userId: userId,
          recordId: 'taste-${taste.id}',
          imagePath: taste.imagePath,
        ),
      ));
    }

    final madeRecords = <MadeRecord>[];
    for (final record in data.madeRecords) {
      madeRecords.add(MadeRecord(
        id: record.id,
        recipeId: record.recipeId,
        madeAt: record.madeAt,
        imagePath: await _cloudImagePath(
          userId: userId,
          recordId: 'made-${record.id}',
          imagePath: record.imagePath,
        ),
        rating: record.rating,
        memo: record.memo,
        wouldMakeAgain: record.wouldMakeAgain,
        flavorTagIds: record.flavorTagIds,
        textureTagIds: record.textureTagIds,
      ));
    }

    return StoredUserData(
      tastes: tastes,
      wantToMake: data.wantToMake,
      madeRecords: madeRecords,
      preferences: data.preferences,
      onboardingComplete: data.onboardingComplete,
    );
  }

  Future<String> _cloudImagePath({
    required String userId,
    required String recordId,
    required String imagePath,
  }) async {
    if (imagePath.isEmpty ||
        imagePath.startsWith('assets/') ||
        imagePath.startsWith('http://') ||
        imagePath.startsWith('https://') ||
        imagePath.startsWith(_storagePrefix)) {
      return imagePath;
    }
    final cached = _uploadedPathCache[imagePath];
    if (cached != null) return cached;

    final storedImage = await LocalImageStore.load(imagePath);
    final source = storedImage == null ? XFile(imagePath) : null;
    final bytes = storedImage?.bytes ?? await source!.readAsBytes();
    final contentType =
        storedImage?.mimeType ?? source?.mimeType ?? 'image/jpeg';
    final extension = _extensionFor(contentType);
    final storagePath = '$userId/$recordId.$extension';
    await _client.storage.from(_bucket).uploadBinary(
          storagePath,
          bytes,
          fileOptions: FileOptions(
            upsert: true,
            contentType: contentType,
            cacheControl: '3600',
          ),
        );
    final result = '$_storagePrefix$storagePath';
    _uploadedPathCache[imagePath] = result;
    return result;
  }

  String _extensionFor(String contentType) {
    return switch (contentType.toLowerCase()) {
      'image/png' => 'png',
      'image/webp' => 'webp',
      'image/heic' => 'heic',
      'image/heif' => 'heif',
      _ => 'jpg',
    };
  }
}
