import '../repositories/taste_repository.dart';

class CloudArchiveSnapshot {
  const CloudArchiveSnapshot({
    required this.data,
    required this.updatedAt,
  });

  final StoredUserData data;
  final DateTime updatedAt;
}

abstract interface class CloudArchiveStore {
  Future<CloudArchiveSnapshot?> load(String userId);

  Future<CloudArchiveSnapshot> save(
    String userId,
    StoredUserData data,
  );
}
