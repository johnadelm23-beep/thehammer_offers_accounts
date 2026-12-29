import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:thehammer_docs/app/theme/app_theme.dart';
import 'package:thehammer_docs/core/constants/app_strings.dart';
import 'package:thehammer_docs/core/utils/validators.dart';
import 'package:thehammer_docs/core/widgets/app_autocomplete_field.dart';
import 'package:thehammer_docs/features/documents_history/domain/entities/document_suggestions.dart';
import 'package:thehammer_docs/features/fire_pump_request/domain/entities/pump_component.dart';

class ComponentExpansionCard extends StatefulWidget {
  const ComponentExpansionCard({
    super.key,
    required this.index,
    required this.component,
    required this.onChanged,
    this.initiallyExpanded = false,
    this.suggestions = DocumentSuggestions.empty,
  });

  final int index;
  final PumpComponent component;
  final ValueChanged<PumpComponent> onChanged;
  final bool initiallyExpanded;

  /// Brand/model suggestions from saved documents.
  final DocumentSuggestions suggestions;

  @override
  State<ComponentExpansionCard> createState() => _ComponentExpansionCardState();
}

class _ComponentExpansionCardState extends State<ComponentExpansionCard> {
  late final TextEditingController _brandCtrl;
  late final TextEditingController _modelCtrl;
  late final TextEditingController _countryCtrl;
  late final TextEditingController _serialCtrl;
  late final TextEditingController _gpmCtrl;
  late final TextEditingController _barCtrl;
  late final TextEditingController _hpCtrl;
  late final TextEditingController _panelCapCtrl;

  @override
  void initState() {
    super.initState();
    final c = widget.component;
    _brandCtrl = TextEditingController(text: c.brand);
    _modelCtrl = TextEditingController(text: c.model);
    _countryCtrl = TextEditingController(text: c.countryOfOrigin);
    _serialCtrl = TextEditingController(text: c.serialNumber);
    _gpmCtrl = TextEditingController(text: c.flowRateGpm);
    _barCtrl = TextEditingController(text: c.pressureBar);
    _hpCtrl = TextEditingController(text: c.powerHp);
    _panelCapCtrl = TextEditingController(text: c.controlPanelCapacity);
  }

  @override
  void dispose() {
    _brandCtrl.dispose();
    _modelCtrl.dispose();
    _countryCtrl.dispose();
    _serialCtrl.dispose();
    _gpmCtrl.dispose();
    _barCtrl.dispose();
    _hpCtrl.dispose();
    _panelCapCtrl.dispose();
    super.dispose();
  }

  bool get _hasAnyValue {
    final c = widget.component;
    return c.brand.trim().isNotEmpty ||
        c.model.trim().isNotEmpty ||
        c.countryOfOrigin.trim().isNotEmpty ||
        c.serialNumber.trim().isNotEmpty ||
        c.formattedCapacity().isNotEmpty;
  }

  @override
  Widget build(BuildContext context) {
    final type = widget.component.type;
    final accent = type.isElectric
        ? AppTheme.primaryColor
        : AppTheme.accentColor;

    return Padding(
      padding: EdgeInsets.only(bottom: 10.h),
      child: Material(
        color: AppTheme.surfaceColor,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14.r),
          side: BorderSide(
            color: _hasAnyValue
                ? accent.withValues(alpha: 0.45)
                : AppTheme.borderColor,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: Theme(
          data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
          child: ExpansionTile(
            initiallyExpanded: widget.initiallyExpanded,
            tilePadding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 4.h),
            childrenPadding: EdgeInsets.fromLTRB(14.w, 0, 14.w, 14.h),
            leading: CircleAvatar(
              radius: 16.r,
              backgroundColor: accent.withValues(alpha: 0.12),
              child: Text(
                '${widget.index + 1}',
                style: TextStyle(
                  fontFamily: 'Tajawal',
                  fontWeight: FontWeight.w700,
                  fontSize: 13.sp,
                  color: accent,
                ),
              ),
            ),
            title: Text(
              type.uiLabel,
              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w700,
                color: AppTheme.textPrimary,
              ),
            ),
            subtitle: Text(
              _hasAnyValue
                  ? _summaryText()
                  : 'اضغط لإدخال البيانات الفنية (اختياري)',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: _hasAnyValue ? accent : AppTheme.textSecondary,
              ),
            ),
            children: [
              Row(
                children: [
                  Expanded(
                    child: AppAutocompleteField<String>(
                      controller: _brandCtrl,
                      textDirection: TextDirection.ltr,
                      textAlign: TextAlign.left,
                      optionsBuilder: (q) => widget.suggestions.valuesMatching(
                        widget.suggestions.brands,
                        q,
                      ),
                      displayStringForOption: (v) => v,
                      decoration: const InputDecoration(
                        labelText: AppStrings.brandLabel,
                        hintText: AppStrings.brandHint,
                      ),
                      onChanged: (v) =>
                          widget.onChanged(widget.component.copyWith(brand: v)),
                    ),
                  ),
                  SizedBox(width: 10.w),
                  Expanded(
                    child: AppAutocompleteField<String>(
                      controller: _modelCtrl,
                      textDirection: TextDirection.ltr,
                      textAlign: TextAlign.left,
                      // Models of the brand typed in this card first; every
                      // known model when the brand is empty/unknown.
                      optionsBuilder: (q) => widget.suggestions.modelsMatching(
                        brand: _brandCtrl.text,
                        query: q,
                      ),
                      displayStringForOption: (v) => v,
                      decoration: const InputDecoration(
                        labelText: AppStrings.modelLabel,
                        hintText: AppStrings.modelHint,
                      ),
                      onChanged: (v) =>
                          widget.onChanged(widget.component.copyWith(model: v)),
                    ),
                  ),
                ],
              ),
              SizedBox(height: 10.h),
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _countryCtrl,
                      textDirection: TextDirection.rtl,
                      decoration: const InputDecoration(
                        labelText: AppStrings.countryLabel,
                        hintText: AppStrings.countryHint,
                      ),
                      onChanged: (v) => widget.onChanged(
                        widget.component.copyWith(countryOfOrigin: v),
                      ),
                    ),
                  ),
                  SizedBox(width: 10.w),
                  Expanded(
                    child: TextFormField(
                      controller: _serialCtrl,
                      textDirection: TextDirection.ltr,
                      textAlign: TextAlign.left,
                      decoration: const InputDecoration(
                        labelText: AppStrings.serialLabel,
                        hintText: AppStrings.serialHint,
                      ),
                      onChanged: (v) => widget.onChanged(
                        widget.component.copyWith(serialNumber: v),
                      ),
                    ),
                  ),
                ],
              ),
              SizedBox(height: 10.h),
              _buildCapacityFields(type),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCapacityFields(PumpComponentType type) {
    if (type.isPump) {
      return Row(
        children: [
          Expanded(
            child: TextFormField(
              controller: _gpmCtrl,
              textDirection: TextDirection.ltr,
              textAlign: TextAlign.left,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              decoration: const InputDecoration(
                labelText: AppStrings.capacityGpmLabel,
                hintText: AppStrings.requiredFlowGpmHint,
              ),
              validator: (v) => AppValidators.optionalPositiveNumber(
                v,
                fieldLabel: '${type.uiLabel} - ${AppStrings.capacityGpmLabel}',
              ),
              onChanged: (v) =>
                  widget.onChanged(widget.component.copyWith(flowRateGpm: v)),
            ),
          ),
          SizedBox(width: 10.w),
          Expanded(
            child: TextFormField(
              controller: _barCtrl,
              textDirection: TextDirection.ltr,
              textAlign: TextAlign.left,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              decoration: const InputDecoration(
                labelText: AppStrings.capacityBarLabel,
                hintText: AppStrings.requiredPressureBarHint,
              ),
              validator: (v) => AppValidators.optionalPositiveNumber(
                v,
                fieldLabel: '${type.uiLabel} - ${AppStrings.capacityBarLabel}',
              ),
              onChanged: (v) =>
                  widget.onChanged(widget.component.copyWith(pressureBar: v)),
            ),
          ),
        ],
      );
    }

    if (type.isMotorOrEngine) {
      return TextFormField(
        controller: _hpCtrl,
        textDirection: TextDirection.ltr,
        textAlign: TextAlign.left,
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        decoration: const InputDecoration(
          labelText: AppStrings.capacityHpLabel,
          hintText: 'مثال: 150',
        ),
        validator: (v) => AppValidators.optionalPositiveNumber(
          v,
          fieldLabel: '${type.uiLabel} - ${AppStrings.capacityHpLabel}',
        ),
        onChanged: (v) =>
            widget.onChanged(widget.component.copyWith(powerHp: v)),
      );
    }

    return TextFormField(
      controller: _panelCapCtrl,
      textDirection: TextDirection.ltr,
      textAlign: TextAlign.left,
      decoration: const InputDecoration(
        labelText: AppStrings.capacityControlPanelLabel,
        hintText: AppStrings.capacityControlPanelHint,
      ),
      onChanged: (v) =>
          widget.onChanged(widget.component.copyWith(controlPanelCapacity: v)),
    );
  }

  String _summaryText() {
    final c = widget.component;
    final cap = c.formattedCapacity();
    final parts = <String>[
      if (c.brand.trim().isNotEmpty) c.brand.trim(),
      if (c.model.trim().isNotEmpty) c.model.trim(),
      if (cap.isNotEmpty) cap,
    ];
    return parts.isEmpty ? 'تم إدخال بيانات' : parts.join(' • ');
  }
}
