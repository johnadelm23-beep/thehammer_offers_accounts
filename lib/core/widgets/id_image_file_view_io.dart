import 'dart:io';

// ignore: deprecated_member_use
import 'package:flutter/material.dart';

Widget buildFileImage(
  String path, {
  BoxFit? fit,
  required ImageErrorWidgetBuilder errorBuilder,
}) {
  return Image.file(File(path), fit: fit, errorBuilder: errorBuilder);
}
