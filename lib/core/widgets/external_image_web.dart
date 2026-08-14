import 'package:flutter/material.dart';

Widget buildExternalImage({
  required String path,
  required BoxFit fit,
  double? width,
  double? height,
}) {
  return Image.network(path, fit: fit, width: width, height: height);
}
