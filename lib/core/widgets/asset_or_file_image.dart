import 'package:flutter/material.dart';

import '../services/local_image_store.dart';
import 'external_image.dart';
import 'persistent_local_image.dart';
import 'supabase_storage_image.dart';

class AssetOrFileImage extends StatelessWidget {
  const AssetOrFileImage({
    super.key,
    required this.path,
    this.fit = BoxFit.cover,
    this.width,
    this.height,
  });

  final String path;
  final BoxFit fit;
  final double? width;
  final double? height;

  @override
  Widget build(BuildContext context) {
    if (path.startsWith('assets/')) {
      return Image.asset(path, fit: fit, width: width, height: height);
    }
    const storagePrefix = 'supabase-storage://';
    if (path.startsWith(storagePrefix)) {
      return SupabaseStorageImage(
        storagePath: path.substring(storagePrefix.length),
        fit: fit,
        width: width,
        height: height,
      );
    }
    if (LocalImageStore.isPersistentWebImage(path)) {
      return PersistentLocalImage(
        path: path,
        fit: fit,
        width: width,
        height: height,
      );
    }
    if (path.isNotEmpty) {
      return buildExternalImage(
        path: path,
        fit: fit,
        width: width,
        height: height,
      );
    }
    return Container(
      width: width,
      height: height,
      color: const Color(0xFFF0EFEC),
      alignment: Alignment.center,
      child: const Icon(Icons.photo_outlined, size: 36),
    );
  }
}
