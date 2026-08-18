import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../../domain/repositories/taste_repository.dart';
import '../codecs/stored_user_data_codec.dart';

class LocalTasteRepository implements TasteRepository {
  LocalTasteRepository({
    StoredUserDataCodec codec = const StoredUserDataCodec(),
  }) : _codec = codec;

  final StoredUserDataCodec _codec;

  static const _schemaVersion = 2;
  static const _primaryKey = 'taste_archive_user_data_v2';
  static const _backupKey = 'taste_archive_user_data_v2_backup';
  static const _corruptedKey = 'taste_archive_user_data_v2_corrupted';
  static const _legacyKey = 'taste_archive_user_data_v1';

  @override
  Future<TasteDataLoadResult> load() async {
    final preferences = await SharedPreferences.getInstance();
    final primary = preferences.getString(_primaryKey);

    if (primary != null && primary.isNotEmpty) {
      try {
        final decoded = _decodeEnvelope(primary);
        if (decoded.schemaVersion < _schemaVersion) {
          final saved = await preferences.setString(
            _primaryKey,
            _encode(decoded.data),
          );
          return TasteDataLoadResult.migrated(
            decoded.data,
            message: saved ? null : '기록은 불러왔지만 새 날짜 형식으로 옮기지 못했어요.',
          );
        }
        return TasteDataLoadResult.loaded(decoded.data);
      } catch (_) {
        await preferences.setString(_corruptedKey, primary);
        final backup = preferences.getString(_backupKey);
        if (backup != null && backup.isNotEmpty) {
          try {
            final recovered = _decodeEnvelope(backup).data;
            final restored =
                await preferences.setString(_primaryKey, _encode(recovered));
            return TasteDataLoadResult.recovered(
              recovered,
              message: restored
                  ? '백업 데이터로 안전하게 복구했어요.'
                  : '백업 데이터를 불러왔지만 기본 저장소 복구에는 실패했어요.',
            );
          } catch (_) {
            // Continue to the explicit failure result below. Both raw values
            // remain untouched for a future recovery path.
          }
        }
        return const TasteDataLoadResult.failed(
          '저장된 데이터를 읽지 못했어요. 원본 데이터는 복구용으로 보관했어요.',
        );
      }
    }

    final legacy = preferences.getString(_legacyKey);
    if (legacy == null || legacy.isEmpty) {
      return const TasteDataLoadResult.missing();
    }

    try {
      final migrated = _decodeData(jsonDecode(legacy) as Map<String, dynamic>);
      String? message;
      final saved = await preferences.setString(_primaryKey, _encode(migrated));
      if (!saved) message = '기존 데이터는 불러왔지만 새 저장 형식으로 옮기지 못했어요.';
      return TasteDataLoadResult.migrated(migrated, message: message);
    } catch (_) {
      return const TasteDataLoadResult.failed(
        '이전 버전의 저장 데이터를 읽지 못했어요. 원본 데이터는 그대로 보관했어요.',
      );
    }
  }

  @override
  Future<void> save(StoredUserData data) async {
    final preferences = await SharedPreferences.getInstance();
    final current = preferences.getString(_primaryKey);
    if (current != null && current.isNotEmpty) {
      try {
        _decodeEnvelope(current);
        final backedUp = await preferences.setString(_backupKey, current);
        if (!backedUp) {
          throw const TastePersistenceException('기존 데이터 백업에 실패했어요.');
        }
      } catch (error) {
        if (error is TastePersistenceException) rethrow;
        await preferences.setString(_corruptedKey, current);
      }
    }

    final saved = await preferences.setString(_primaryKey, _encode(data));
    if (!saved) {
      throw const TastePersistenceException('변경 내용을 기기에 저장하지 못했어요.');
    }
  }

  String _encode(StoredUserData data) {
    return jsonEncode({
      'schemaVersion': _schemaVersion,
      'data': _encodeData(data),
    });
  }

  _DecodedEnvelope _decodeEnvelope(String raw) {
    final envelope = jsonDecode(raw) as Map<String, dynamic>;
    final schemaVersion = envelope['schemaVersion'] as int?;
    if (schemaVersion == null || schemaVersion < 1 || schemaVersion > 2) {
      throw const FormatException('Unsupported taste data schema.');
    }
    return _DecodedEnvelope(
      schemaVersion: schemaVersion,
      data: _decodeData(envelope['data'] as Map<String, dynamic>),
    );
  }

  Map<String, dynamic> _encodeData(StoredUserData data) {
    return _codec.encode(data);
  }

  StoredUserData _decodeData(Map<String, dynamic> json) {
    return _codec.decode(json);
  }
}

class _DecodedEnvelope {
  const _DecodedEnvelope({required this.schemaVersion, required this.data});

  final int schemaVersion;
  final StoredUserData data;
}
