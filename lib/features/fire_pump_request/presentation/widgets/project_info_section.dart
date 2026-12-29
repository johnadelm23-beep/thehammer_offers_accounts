import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:thehammer_docs/core/constants/app_strings.dart';
import 'package:thehammer_docs/core/utils/validators.dart';
import 'package:thehammer_docs/core/widgets/app_autocomplete_field.dart';
import 'package:thehammer_docs/core/widgets/app_card.dart';
import 'package:thehammer_docs/features/documents_history/domain/entities/document_suggestions.dart';
import 'package:thehammer_docs/core/widgets/app_section_header.dart';
import 'package:thehammer_docs/features/fire_pump_request/domain/entities/fire_pump_request.dart';

class ProjectInfoSection extends StatefulWidget {
  const ProjectInfoSection({
    super.key,
    required this.request,
    required this.onChanged,
    this.suggestions = DocumentSuggestions.empty,
  });

  final FirePumpRequest request;

  /// Suggestions from saved documents; empty disables the dropdowns.
  final DocumentSuggestions suggestions;
  final void Function({
    String? projectName,
    String? projectAddress,
    String? ownerName,
    String? requestingEntity,
    String? consultantReportInfo,
    String? requiredFlowGpm,
    String? requiredPressureBar,
  })
  onChanged;

  @override
  State<ProjectInfoSection> createState() => _ProjectInfoSectionState();
}

class _ProjectInfoSectionState extends State<ProjectInfoSection> {
  late final TextEditingController _nameCtrl;
  late final TextEditingController _addressCtrl;
  late final TextEditingController _ownerCtrl;
  late final TextEditingController _entityCtrl;
  late final TextEditingController _consultantCtrl;
  late final TextEditingController _flowCtrl;
  late final TextEditingController _pressureCtrl;

  @override
  void initState() {
    super.initState();
    _nameCtrl = TextEditingController(text: widget.request.projectName);
    _addressCtrl = TextEditingController(text: widget.request.projectAddress);
    _ownerCtrl = TextEditingController(text: widget.request.ownerName);
    _entityCtrl = TextEditingController(text: widget.request.requestingEntity);
    _consultantCtrl = TextEditingController(
      text: widget.request.consultantReportInfo,
    );
    _flowCtrl = TextEditingController(text: widget.request.requiredFlowGpm);
    _pressureCtrl = TextEditingController(
      text: widget.request.requiredPressureBar,
    );
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _addressCtrl.dispose();
    _ownerCtrl.dispose();
    _entityCtrl.dispose();
    _consultantCtrl.dispose();
    _flowCtrl.dispose();
    _pressureCtrl.dispose();
    super.dispose();
  }

  /// Picking a saved project fills the related fields too. Only non-empty
  /// suggested values overwrite what is already typed, so a suggestion
  /// missing e.g. an owner never wipes a manually entered one.
  void _applyProjectSuggestion(ProjectSuggestion project) {
    void fill(TextEditingController ctrl, String value) {
      if (value.trim().isNotEmpty) ctrl.text = value;
    }

    fill(_addressCtrl, project.address);
    fill(_ownerCtrl, project.ownerName);
    fill(_entityCtrl, project.requestingEntity);
    fill(_consultantCtrl, project.consultantReportInfo);
    widget.onChanged(
      projectName: project.name,
      projectAddress: project.address.trim().isNotEmpty
          ? project.address
          : null,
      ownerName: project.ownerName.trim().isNotEmpty ? project.ownerName : null,
      requestingEntity: project.requestingEntity.trim().isNotEmpty
          ? project.requestingEntity
          : null,
      consultantReportInfo: project.consultantReportInfo.trim().isNotEmpty
          ? project.consultantReportInfo
          : null,
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: EdgeInsets.all(16.w),
      children: [
        const AppSectionHeader(title: AppStrings.sectionProjectInfo),
        SizedBox(height: 12.h),
        AppCard(
          child: Column(
            children: [
              AppAutocompleteField<ProjectSuggestion>(
                controller: _nameCtrl,
                optionsBuilder: widget.suggestions.projectsMatching,
                displayStringForOption: (p) => p.name,
                subtitleForOption: (p) => [
                  if (p.ownerName.isNotEmpty) p.ownerName,
                  if (p.requestingEntity.isNotEmpty) p.requestingEntity,
                  if (p.ownerName.isEmpty && p.requestingEntity.isEmpty)
                    p.address,
                ].join(' • '),
                decoration: const InputDecoration(
                  labelText: AppStrings.projectNameLabel,
                  hintText: AppStrings.projectNameHint,
                  prefixIcon: Icon(Icons.apartment_outlined),
                ),
                validator: (v) => AppValidators.requiredField(v, 'اسم المشروع'),
                onChanged: (v) => widget.onChanged(projectName: v),
                onSelected: _applyProjectSuggestion,
              ),
              SizedBox(height: 12.h),
              TextFormField(
                controller: _addressCtrl,
                textDirection: TextDirection.rtl,
                maxLines: 2,
                minLines: 1,
                decoration: const InputDecoration(
                  labelText: AppStrings.projectAddressLabel,
                  hintText: AppStrings.projectAddressHint,
                  prefixIcon: Icon(Icons.location_on_outlined),
                ),
                validator: (v) =>
                    AppValidators.requiredField(v, 'عنوان المشروع'),
                onChanged: (v) => widget.onChanged(projectAddress: v),
              ),
              SizedBox(height: 12.h),
              AppAutocompleteField<String>(
                controller: _ownerCtrl,
                optionsBuilder: (q) => widget.suggestions.valuesMatching(
                  widget.suggestions.owners,
                  q,
                ),
                displayStringForOption: (v) => v,
                decoration: const InputDecoration(
                  labelText: AppStrings.ownerNameLabel,
                  hintText: AppStrings.ownerNameHint,
                  prefixIcon: Icon(Icons.business_outlined),
                ),
                onChanged: (v) => widget.onChanged(ownerName: v),
              ),
              SizedBox(height: 12.h),
              AppAutocompleteField<String>(
                controller: _entityCtrl,
                optionsBuilder: (q) => widget.suggestions.valuesMatching(
                  widget.suggestions.requestingEntities,
                  q,
                ),
                displayStringForOption: (v) => v,
                decoration: const InputDecoration(
                  labelText: AppStrings.requestingEntityLabel,
                  hintText: AppStrings.requestingEntityHint,
                  prefixIcon: Icon(Icons.account_balance_outlined),
                ),
                onChanged: (v) => widget.onChanged(requestingEntity: v),
              ),
              SizedBox(height: 12.h),
              TextFormField(
                controller: _consultantCtrl,
                textDirection: TextDirection.rtl,
                decoration: const InputDecoration(
                  labelText: AppStrings.consultantReportLabel,
                  hintText: AppStrings.consultantReportHint,
                  prefixIcon: Icon(Icons.description_outlined),
                ),
                onChanged: (v) => widget.onChanged(consultantReportInfo: v),
              ),
              SizedBox(height: 14.h),
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _flowCtrl,
                      textDirection: TextDirection.ltr,
                      textAlign: TextAlign.left,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      decoration: const InputDecoration(
                        labelText: AppStrings.requiredFlowGpmLabel,
                        hintText: AppStrings.requiredFlowGpmHint,
                      ),
                      validator: (v) => AppValidators.optionalPositiveNumber(
                        v,
                        fieldLabel: AppStrings.requiredFlowGpmLabel,
                      ),
                      onChanged: (v) => widget.onChanged(requiredFlowGpm: v),
                    ),
                  ),
                  SizedBox(width: 10.w),
                  Expanded(
                    child: TextFormField(
                      controller: _pressureCtrl,
                      textDirection: TextDirection.ltr,
                      textAlign: TextAlign.left,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      decoration: const InputDecoration(
                        labelText: AppStrings.requiredPressureBarLabel,
                        hintText: AppStrings.requiredPressureBarHint,
                      ),
                      validator: (v) => AppValidators.optionalPositiveNumber(
                        v,
                        fieldLabel: AppStrings.requiredPressureBarLabel,
                      ),
                      onChanged: (v) =>
                          widget.onChanged(requiredPressureBar: v),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        SizedBox(height: 24.h),
      ],
    );
  }
}
