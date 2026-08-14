import 'package:flutter/material.dart';

import '../services/local_image_store.dart';

class PersistentLocalImage extends StatefulWidget {
  const PersistentLocalImage({
    super.key,
    required this.path,
    required this.fit,
    this.width,
    this.height,
  });

  final String path;
  final BoxFit fit;
  final double? width;
  final double? height;

  @override
  State<PersistentLocalImage> createState() => _PersistentLocalImageState();
}

class _PersistentLocalImageState extends State<PersistentLocalImage> {
  late Future<StoredImageData?> _image;

  @override
  void initState() {
    super.initState();
    _image = LocalImageStore.load(widget.path);
  }

  @override
  void didUpdateWidget(covariant PersistentLocalImage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.path != widget.path) {
      _image = LocalImageStore.load(widget.path);
    }
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<StoredImageData?>(
      future: _image,
      builder: (context, snapshot) {
        final data = snapshot.data;
        if (data != null) {
          return Image.memory(
            data.bytes,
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
          child: snapshot.connectionState == ConnectionState.waiting
              ? const CircularProgressIndicator(strokeWidth: 2)
              : const Icon(Icons.broken_image_outlined),
        );
      },
    );
  }
}
