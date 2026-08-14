import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class SupabaseStorageImage extends StatefulWidget {
  const SupabaseStorageImage({
    super.key,
    required this.storagePath,
    required this.fit,
    this.width,
    this.height,
  });

  final String storagePath;
  final BoxFit fit;
  final double? width;
  final double? height;

  @override
  State<SupabaseStorageImage> createState() => _SupabaseStorageImageState();
}

class _SupabaseStorageImageState extends State<SupabaseStorageImage> {
  late Future<String> _signedUrl;

  @override
  void initState() {
    super.initState();
    _signedUrl = Supabase.instance.client.storage
        .from('taste-images')
        .createSignedUrl(widget.storagePath, 3600);
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<String>(
      future: _signedUrl,
      builder: (context, snapshot) {
        final url = snapshot.data;
        if (url != null) {
          return Image.network(
            url,
            fit: widget.fit,
            width: widget.width,
            height: widget.height,
          );
        }
        return Container(
          width: widget.width,
          height: widget.height,
          color: const Color(0xFFF0EFEC),
          alignment: Alignment.center,
          child: snapshot.hasError
              ? const Icon(Icons.cloud_off_outlined)
              : const CircularProgressIndicator(strokeWidth: 2),
        );
      },
    );
  }
}
