// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:thehammer_docs/core/constants/app_constants.dart';
import 'package:thehammer_docs/core/utils/id_image_data.dart';
import 'package:thehammer_docs/core/widgets/id_image_file_view.dart';

/// Shows the authorized person's ID-card image wherever it came from:
/// empty [idImagePath] = bundled default asset, a data URI = image picked
/// on web (stored inline), anything else = a file path on mobile.
class IdImageView extends StatelessWidget {
  const IdImageView({super.key, required this.idImagePath, this.fit});

  final String idImagePath;
  final BoxFit? fit;

  @override
  Widget build(BuildContext context) {
    final trimmed = idImagePath.trim();
    final fallback = Image.asset(
      AppConstants.defaultAuthorizedIdImageAsset,
      fit: fit,
    );
    if (trimmed.isEmpty) return fallback;
    final bytes = IdImageData.tryDecode(trimmed);
    if (bytes != null) {
      return Image.memory(bytes, fit: fit, errorBuilder: (_, _, _) => fallback);
    }
    return buildFileImage(
      trimmed,
      fit: fit,
      errorBuilder: (_, _, _) => fallback,
    );
  }
}
