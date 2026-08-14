import 'dart:io';

import 'package:flutter/material.dart';

Widget buildExternalImage({
  required String path,
  required BoxFit fit,
  double? width,
  double? height,
}) {
  return Image.file(File(path), fit: fit, width: width, height: height);
}
