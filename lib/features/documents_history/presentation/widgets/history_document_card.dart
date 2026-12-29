import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:thehammer_docs/app/theme/app_theme.dart';
import 'package:thehammer_docs/core/constants/app_strings.dart';
import 'package:thehammer_docs/core/utils/arabic_formatters.dart';
import 'package:thehammer_docs/core/widgets/app_card.dart';
import 'package:thehammer_docs/features/documents_history/domain/entities/document_record.dart';

class HistoryDocumentCard extends StatelessWidget {
  const HistoryDocumentCard({
    super.key,
    required this.record,
    required this.onTap,
    required this.onOpenPdf,
    required this.onShare,
    required this.onDelete,
  });

  final DocumentRecord record;
  final VoidCallback onTap;
  final VoidCallback onOpenPdf;
  final VoidCallback onShare;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      margin: EdgeInsets.only(bottom: 10.h),
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 42.w,
                height: 42.w,
                decoration: BoxDecoration(
                  color: AppTheme.primaryColor.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(10.r),
                ),
                child: Icon(
                  record.isAuthorization
                      ? Icons.badge_outlined
                      : record.isPriceOffer
                      ? Icons.request_quote_outlined
                      : record.isCashReceipt
                      ? Icons.receipt_long_outlined
                      : Icons.picture_as_pdf_outlined,
                  color: AppTheme.accentColor,
                  size: 22.sp,
                ),
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      record.projectName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: AppTheme.textPrimary,
                      ),
                    ),
                    SizedBox(height: 2.h),
                    Text(
                      record.documentTitle,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: AppTheme.primaryColor,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                onPressed: onDelete,
                tooltip: AppStrings.delete,
                icon: const Icon(
                  Icons.delete_outline,
                  color: AppTheme.errorColor,
                ),
              ),
            ],
          ),
          if (record.ownerName.isNotEmpty ||
              record.requestingEntity.isNotEmpty) ...[
            SizedBox(height: 8.h),
            if (record.ownerName.isNotEmpty)
              Text(
                record.isAuthorization
                    ? 'المفوَّض: ${record.ownerName}'
                    : record.isPriceOffer
                    ? 'عناية: ${record.ownerName}'
                    : record.isCashReceipt
                    ? 'المستلم: ${record.ownerName}'
                    : 'المالك: ${record.ownerName}',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(
                  context,
                ).textTheme.bodySmall?.copyWith(color: AppTheme.textSecondary),
              ),
            if (record.requestingEntity.isNotEmpty)
              Text(
                record.isAuthorization
                    ? 'الشركة: ${record.requestingEntity}'
                    : record.isPriceOffer || record.isCashReceipt
                    ? record.requestingEntity
                    : 'الجهة الطالبة: ${record.requestingEntity}',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(
                  context,
                ).textTheme.bodySmall?.copyWith(color: AppTheme.textSecondary),
              ),
          ],
          SizedBox(height: 10.h),
          const Divider(height: 1, color: AppTheme.borderColor),
          SizedBox(height: 8.h),
          Row(
            children: [
              Icon(
                Icons.access_time,
                size: 14.sp,
                color: AppTheme.textSecondary,
              ),
              SizedBox(width: 4.w),
              Expanded(
                child: Text(
                  ArabicFormatters.formatDateTime(record.createdAt),
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: AppTheme.textSecondary,
                    fontSize: 11.sp,
                  ),
                ),
              ),
              TextButton.icon(
                onPressed: onOpenPdf,
                icon: const Icon(Icons.visibility_outlined, size: 17),
                label: const Text('فتح'),
              ),
              TextButton.icon(
                onPressed: onShare,
                icon: const Icon(Icons.share_outlined, size: 17),
                label: const Text(AppStrings.share),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
