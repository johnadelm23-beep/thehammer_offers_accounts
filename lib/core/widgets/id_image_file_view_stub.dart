// ignore: deprecated_member_use
import 'package:flutter/material.dart';

Widget buildFileImage(
  String path, {
  BoxFit? fit,
  required ImageErrorWidgetBuilder errorBuilder,
}) {
  return Image.asset(path, fit: fit, errorBuilder: errorBuilder);
}
