import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:image_picker/image_picker.dart';
import 'package:thehammer_docs/app/theme/app_theme.dart';
import 'package:thehammer_docs/core/constants/app_strings.dart';
import 'package:thehammer_docs/core/utils/id_image_data.dart';
import 'package:thehammer_docs/core/widgets/id_image_view.dart';

/// Shows the authorized person's ID-card image (bundled default or a
/// user-picked replacement) with replace/reset actions. Used by both the
/// authorization form and the settings screen.
///
/// [idImagePath] empty means the bundled default image is used.
/// [onImagePicked] receives the gallery file path on mobile, or an
/// inline data URI on web; the caller persists it via the file service.
class AuthorizedIdImageField extends StatelessWidget {
  const AuthorizedIdImageField({
    super.key,
    required this.idImagePath,
    required this.onImagePicked,
    required this.onResetToDefault,
  });

  final String idImagePath;
  final ValueChanged<String> onImagePicked;
  final VoidCallback onResetToDefault;

  bool get _usesDefault => idImagePath.trim().isEmpty;

  Future<void> _pickImage(BuildContext context) async {
    try {
      final picked = await ImagePicker().pickImage(
        source: ImageSource.gallery,
        maxWidth: 1600,
        imageQuality: 90,
      );
      if (picked != null) {
        if (kIsWeb) {
          final bytes = await picked.readAsBytes();
          onImagePicked(
            IdImageData.encode(
              bytes,
              mimeType: picked.mimeType ?? 'image/jpeg',
            ),
          );
        } else {
          onImagePicked(picked.path);
        }
      }
    } catch (_) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(AppStrings.errorPickingImage),
            backgroundColor: AppTheme.errorColor,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final image = IdImageView(idImagePath: idImagePath, fit: BoxFit.cover);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          AppStrings.authorizedIdImageLabel,
          style: Theme.of(context).textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.w700,
            color: AppTheme.primaryColor,
          ),
        ),
        SizedBox(height: 8.h),
        ClipRRect(
          borderRadius: BorderRadius.circular(10.r),
          child: AspectRatio(
            aspectRatio: 617 / 397,
            child: Container(
              decoration: BoxDecoration(
                border: Border.all(color: AppTheme.borderColor),
                borderRadius: BorderRadius.circular(10.r),
              ),
              child: image,
            ),
          ),
        ),
        SizedBox(height: 8.h),
        Text(
          _usesDefault
              ? AppStrings.authorizedIdImageDefaultNote
              : AppStrings.authorizedIdImageCustomNote,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
            color: AppTheme.textSecondary,
            height: 1.4,
          ),
        ),
        SizedBox(height: 10.h),
        Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: () => _pickImage(context),
                icon: const Icon(Icons.image_outlined),
                label: const Text(AppStrings.replaceIdImage),
              ),
            ),
            if (!_usesDefault) ...[
              SizedBox(width: 8.w),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: onResetToDefault,
                  icon: const Icon(Icons.restore),
                  label: const Text(AppStrings.resetIdImage),
                ),
              ),
            ],
          ],
        ),
      ],
    );
  }
}
