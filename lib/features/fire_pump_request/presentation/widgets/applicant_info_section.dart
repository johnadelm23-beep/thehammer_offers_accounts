import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:thehammer_docs/app/theme/app_theme.dart';
import 'package:thehammer_docs/core/constants/app_strings.dart';
import 'package:thehammer_docs/core/utils/validators.dart';
import 'package:thehammer_docs/core/widgets/app_card.dart';
import 'package:thehammer_docs/core/widgets/app_section_header.dart';
import 'package:thehammer_docs/features/fire_pump_request/domain/entities/applicant_info.dart';

class ApplicantInfoSection extends StatefulWidget {
  const ApplicantInfoSection({
    super.key,
    required this.applicant,
    required this.onChanged,
    required this.onRestoreDefaults,
  });

  final ApplicantInfo applicant;
  final void Function({
    String? representativeName,
    String? nationalId,
    String? phoneNumber,
  }) onChanged;
  final VoidCallback onRestoreDefaults;

  @override
  State<ApplicantInfoSection> createState() => _ApplicantInfoSectionState();
}

class _ApplicantInfoSectionState extends State<ApplicantInfoSection> {
  late final TextEditingController _repCtrl;
  late final TextEditingController _idCtrl;
  late final TextEditingController _phoneCtrl;

  @override
  void initState() {
    super.initState();
    _repCtrl =
        TextEditingController(text: widget.applicant.representativeName);
    _idCtrl = TextEditingController(text: widget.applicant.nationalId);
    _phoneCtrl = TextEditingController(text: widget.applicant.phoneNumber);
  }

  @override
  void didUpdateWidget(covariant ApplicantInfoSection oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.applicant != widget.applicant) {
      if (_repCtrl.text != widget.applicant.representativeName) {
        _repCtrl.text = widget.applicant.representativeName;
      }
      if (_idCtrl.text != widget.applicant.nationalId) {
        _idCtrl.text = widget.applicant.nationalId;
      }
      if (_phoneCtrl.text != widget.applicant.phoneNumber) {
        _phoneCtrl.text = widget.applicant.phoneNumber;
      }
    }
  }

  @override
  void dispose() {
    _repCtrl.dispose();
    _idCtrl.dispose();
    _phoneCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: EdgeInsets.all(16.w),
      children: [
        AppSectionHeader(
          title: AppStrings.sectionApplicantInfo,
          trailing: TextButton.icon(
            onPressed: widget.onRestoreDefaults,
            icon: const Icon(Icons.restore),
            label: const Text(AppStrings.loadDefaultsButton),
          ),
        ),
        SizedBox(height: 10.h),
        AppCard(
          backgroundColor: AppTheme.primaryColor.withValues(alpha: 0.04),
          borderColor: AppTheme.primaryColor.withValues(alpha: 0.18),
          padding: EdgeInsets.all(12.w),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                Icons.info_outline,
                color: AppTheme.primaryColor,
                size: 20.sp,
              ),
              SizedBox(width: 8.w),
              Expanded(
                child: Text(
                  AppStrings.applicantOverrideNote,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: AppTheme.primaryColor,
                        height: 1.45,
                      ),
                ),
              ),
            ],
          ),
        ),
        SizedBox(height: 12.h),
        AppCard(
          child: Column(
            children: [
              TextFormField(
                controller: _repCtrl,
                textDirection: TextDirection.rtl,
                decoration: const InputDecoration(
                  labelText: AppStrings.representativeLabel,
                  hintText: AppStrings.representativeHint,
                  prefixIcon: Icon(Icons.person_outline),
                ),
                onChanged: (v) =>
                    widget.onChanged(representativeName: v),
              ),
              SizedBox(height: 12.h),
              TextFormField(
                controller: _idCtrl,
                textDirection: TextDirection.ltr,
                textAlign: TextAlign.left,
                keyboardType: TextInputType.number,
                maxLength: 14,
                decoration: const InputDecoration(
                  labelText: AppStrings.nationalIdLabel,
                  hintText: AppStrings.nationalIdHint,
                  prefixIcon: Icon(Icons.badge_outlined),
                  counterText: '',
                ),
                validator: AppValidators.optionalNationalId,
                onChanged: (v) => widget.onChanged(nationalId: v),
              ),
              SizedBox(height: 12.h),
              TextFormField(
                controller: _phoneCtrl,
                textDirection: TextDirection.ltr,
                textAlign: TextAlign.left,
                keyboardType: TextInputType.phone,
                decoration: const InputDecoration(
                  labelText: AppStrings.phoneLabel,
                  hintText: AppStrings.phoneHint,
                  prefixIcon: Icon(Icons.phone_outlined),
                ),
                validator: AppValidators.optionalPhoneNumber,
                onChanged: (v) => widget.onChanged(phoneNumber: v),
              ),
            ],
          ),
        ),
        SizedBox(height: 24.h),
      ],
    );
  }
}

