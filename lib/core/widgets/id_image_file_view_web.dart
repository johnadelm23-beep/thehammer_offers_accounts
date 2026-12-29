// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:thehammer_docs/core/constants/app_constants.dart';

/// Web images are stored as data URIs and handled before this is reached;
/// a leftover file path cannot be shown, so fall back to the default.
Widget buildFileImage(
  String path, {
  BoxFit? fit,
  required ImageErrorWidgetBuilder errorBuilder,
}) {
  return Image.asset(
    AppConstants.defaultAuthorizedIdImageAsset,
    fit: fit,
    errorBuilder: errorBuilder,
  );
}
