import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:thehammer_docs/app/router/app_router.dart';
import 'package:thehammer_docs/app/theme/app_theme.dart';
import 'package:thehammer_docs/core/constants/app_strings.dart';
import 'package:thehammer_docs/core/di/injection_container.dart';
import 'package:thehammer_docs/core/utils/validators.dart';
import 'package:thehammer_docs/core/widgets/app_autocomplete_field.dart';
import 'package:thehammer_docs/core/widgets/app_card.dart';
import 'package:thehammer_docs/core/widgets/app_section_header.dart';
import 'package:thehammer_docs/features/documents_history/domain/entities/document_suggestions.dart';
import 'package:thehammer_docs/features/documents_history/domain/services/document_suggestions_service.dart';
import 'package:thehammer_docs/features/price_offer/domain/entities/price_offer.dart';
import 'package:thehammer_docs/features/price_offer/presentation/cubit/price_offer_form_cubit.dart';
import 'package:thehammer_docs/features/price_offer/presentation/cubit/price_offer_form_state.dart';

class PriceOfferFormScreen extends StatelessWidget {
  const PriceOfferFormScreen({
    super.key,
    this.initialOffer,
    this.isDuplicate = false,
    this.suggestionsOverride,
  });

  final PriceOffer? initialOffer;
  final bool isDuplicate;
  final DocumentSuggestions? suggestionsOverride;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) {
        final cubit = sl<PriceOfferFormCubit>(param1: initialOffer);
        if (initialOffer == null) cubit.initializeDefaults();
        return cubit;
      },
      child: _PriceOfferFormView(
        isDuplicate: isDuplicate,
        suggestionsOverride: suggestionsOverride,
      ),
    );
  }
}

class _PriceOfferFormView extends StatefulWidget {
  const _PriceOfferFormView({
    required this.isDuplicate,
    this.suggestionsOverride,
  });

  final bool isDuplicate;
  final DocumentSuggestions? suggestionsOverride;

  @override
  State<_PriceOfferFormView> createState() => _PriceOfferFormViewState();
}

class _PriceOfferFormViewState extends State<_PriceOfferFormView> {
  final _formKey = GlobalKey<FormState>();
  final _dateCtrl = TextEditingController();
  final _offerNumberCtrl = TextEditingController();
  final _projectCtrl = TextEditingController();
  final _subjectCtrl = TextEditingController();
  final _attnCtrl = TextEditingController();
  final _telCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _revCtrl = TextEditingController();
  final _capacityCtrl = TextEditingController();
  final _pressureCtrl = TextEditingController();
  final _electricMotorCtrl = TextEditingController();
  final _dieselEngineCtrl = TextEditingController();
  final _jockeyCtrl = TextEditingController();
  final _brandCtrl = TextEditingController();
  final _brandArabicCtrl = TextEditingController();
  final _countryCtrl = TextEditingController();
  final _countryArabicCtrl = TextEditingController();
  final _descriptionCtrl = TextEditingController();
  final _extraItemCtrl = TextEditingController();
  final _unitCtrl = TextEditingController();
  final _qtyCtrl = TextEditingController();
  final _unitPriceCtrl = TextEditingController();
  final _capacityTestPriceCtrl = TextEditingController();
  final _pipesTestPriceCtrl = TextEditingController();
  final _faucetTestPriceCtrl = TextEditingController();
  bool _seeded = false;
  DocumentSuggestions _suggestions = DocumentSuggestions.empty;

  @override
  void initState() {
    super.initState();
    final override = widget.suggestionsOverride;
    if (override != null) {
      _suggestions = override;
    } else {
      _loadSuggestions();
    }
  }

  Future<void> _loadSuggestions() async {
    try {
      if (!sl.isRegistered<DocumentSuggestionsService>()) return;
      final loaded = await sl<DocumentSuggestionsService>().load();
      if (mounted && !loaded.isEmpty) setState(() => _suggestions = loaded);
    } catch (_) {}
  }

  @override
  void dispose() {
    for (final c in [
      _dateCtrl,
      _offerNumberCtrl,
      _projectCtrl,
      _subjectCtrl,
      _attnCtrl,
      _telCtrl,
      _emailCtrl,
      _revCtrl,
      _capacityCtrl,
      _pressureCtrl,
      _electricMotorCtrl,
      _dieselEngineCtrl,
      _jockeyCtrl,
      _brandCtrl,
      _brandArabicCtrl,
      _countryCtrl,
      _countryArabicCtrl,
      _descriptionCtrl,
      _extraItemCtrl,
      _unitCtrl,
      _qtyCtrl,
      _unitPriceCtrl,
      _capacityTestPriceCtrl,
      _pipesTestPriceCtrl,
      _faucetTestPriceCtrl,
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  void _seed(PriceOffer o) {
    _dateCtrl.text = o.date;
    _offerNumberCtrl.text = o.offerNumber;
    _projectCtrl.text = o.project;
    _subjectCtrl.text = o.subject;
    _attnCtrl.text = o.attn;
    _telCtrl.text = o.tel;
    _emailCtrl.text = o.email;
    _revCtrl.text = o.rev;
    _capacityCtrl.text = o.capacityGpm;
    _pressureCtrl.text = o.pressureBar;
    _electricMotorCtrl.text = o.electricMotorHp;
    _dieselEngineCtrl.text = o.dieselEngineHp;
    _jockeyCtrl.text = o.jockeyPumpHp;
    _brandCtrl.text = o.brand;
    _brandArabicCtrl.text = o.brandArabic;
    _countryCtrl.text = o.countryOfOrigin;
    _countryArabicCtrl.text = o.countryOfOriginArabic;
    _descriptionCtrl.text = o.itemDescription;
    _extraItemCtrl.text = o.extraItem;
    _unitCtrl.text = o.unit;
    _qtyCtrl.text = o.qty;
    _unitPriceCtrl.text = o.unitPrice;
    _capacityTestPriceCtrl.text = o.capacityTestPrice;
    _pipesTestPriceCtrl.text = o.pipesTestPrice;
    _faucetTestPriceCtrl.text = o.faucetTestPrice;
    _seeded = true;
  }

  Widget _field({
    required TextEditingController controller,
    required String label,
    String? hint,
    required IconData icon,
    required ValueChanged<String> onChanged,
    String? Function(String?)? validator,
    TextDirection direction = TextDirection.ltr,
    TextInputType? keyboardType,
    int maxLines = 1,
    int minLines = 1,
  }) {
    return TextFormField(
      controller: controller,
      textDirection: direction,
      textAlign: direction == TextDirection.rtl
          ? TextAlign.right
          : TextAlign.left,
      keyboardType: keyboardType,
      maxLines: maxLines,
      minLines: minLines,
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        prefixIcon: Icon(icon),
      ),
      validator: validator,
      onChanged: onChanged,
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<PriceOfferFormCubit, PriceOfferFormState>(
      listenWhen: (prev, curr) =>
          curr.errorMessage != null && curr.errorMessage != prev.errorMessage,
      listener: (context, state) {
        if (state.errorMessage != null) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.errorMessage!),
              backgroundColor: AppTheme.errorColor,
            ),
          );
        }
      },
      builder: (context, state) {
        final cubit = context.read<PriceOfferFormCubit>();
        final offer = state.offer;
        if (!_seeded) {
          _seed(offer);
        } else {
          // Two-way sync in the cubit: a spec change regenerates the
          // description and rewrites the subject numbers, and a subject
          // edit with a GPM/Bar pattern updates the spec fields and the
          // description. Mirror state into the text fields. Manual typing
          // already matches the state, and setting controller text does
          // not fire onChanged, so this never loops or fights the cursor.
          if (_offerNumberCtrl.text != offer.offerNumber &&
              _offerNumberCtrl.text.isEmpty) {
            _offerNumberCtrl.text = offer.offerNumber;
          }
          if (_descriptionCtrl.text != offer.itemDescription) {
            _descriptionCtrl.text = offer.itemDescription;
          }
          if (_subjectCtrl.text != offer.subject) {
            _subjectCtrl.text = offer.subject;
          }
          if (_capacityCtrl.text != offer.capacityGpm) {
            _capacityCtrl.text = offer.capacityGpm;
          }
          if (_pressureCtrl.text != offer.pressureBar) {
            _pressureCtrl.text = offer.pressureBar;
          }
          if (_brandCtrl.text != offer.brand) {
            _brandCtrl.text = offer.brand;
          }
          if (_brandArabicCtrl.text != offer.brandArabic) {
            _brandArabicCtrl.text = offer.brandArabic;
          }
          if (_countryCtrl.text != offer.countryOfOrigin) {
            _countryCtrl.text = offer.countryOfOrigin;
          }
          if (_countryArabicCtrl.text != offer.countryOfOriginArabic) {
            _countryArabicCtrl.text = offer.countryOfOriginArabic;
          }
        }
        final isGenerating = state.status == PriceOfferFormStatus.generating;

        return Scaffold(
          appBar: AppBar(
            title: Text(
              widget.isDuplicate
                  ? AppStrings.priceOfferEditFormTitle
                  : AppStrings.priceOfferFormTitle,
            ),
          ),
          body: Form(
            key: _formKey,
            child: ListView(
              padding: EdgeInsets.all(16.w),
              children: [
                const AppSectionHeader(title: AppStrings.sectionPriceOfferInfo),
                SizedBox(height: 12.h),
                AppCard(
                  child: Column(
                    children: [
                      Row(
                        children: [
                          const Text('لغة العرض:'),
                          SizedBox(width: 10.w),
                          ChoiceChip(
                            label: const Text('عربي'),
                            selected: offer.isArabic,
                            onSelected: (_) =>
                                cubit.updateOffer(language: 'ar'),
                          ),
                          SizedBox(width: 8.w),
                          ChoiceChip(
                            label: const Text('English'),
                            selected: offer.isEnglish,
                            onSelected: (_) =>
                                cubit.updateOffer(language: 'en'),
                          ),
                        ],
                      ),
                      SizedBox(height: 12.h),
                      Row(
                        children: [
                          Expanded(
                            child: _field(
                              controller: _dateCtrl,
                              label: AppStrings.offerDateLabel,
                              icon: Icons.calendar_month_outlined,
                              onChanged: (v) => cubit.updateOffer(date: v),
                            ),
                          ),
                          SizedBox(width: 10.w),
                          Expanded(
                            child: _field(
                              controller: _offerNumberCtrl,
                              label: AppStrings.offerNumberLabel,
                              hint: AppStrings.offerNumberHint,
                              icon: Icons.numbers_outlined,
                              onChanged: (v) =>
                                  cubit.updateOffer(offerNumber: v),
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 12.h),
                      AppAutocompleteField<ProjectSuggestion>(
                        controller: _projectCtrl,
                        optionsBuilder: _suggestions.projectsMatching,
                        displayStringForOption: (p) => p.name,
                        subtitleForOption: (p) => [
                          if (p.ownerName.isNotEmpty) p.ownerName,
                          if (p.requestingEntity.isNotEmpty) p.requestingEntity,
                        ].join(' • '),
                        decoration: const InputDecoration(
                          labelText: AppStrings.offerProjectLabel,
                          hintText: AppStrings.projectNameHint,
                          prefixIcon: Icon(Icons.apartment_outlined),
                        ),
                        validator: (v) =>
                            AppValidators.requiredField(v, 'المشروع'),
                        onChanged: (v) => cubit.updateOffer(project: v),
                        onSelected: (project) =>
                            cubit.updateOffer(project: project.name),
                      ),
                      SizedBox(height: 12.h),
                      _field(
                        controller: _subjectCtrl,
                        label: AppStrings.offerSubjectLabel,
                        icon: Icons.subject_outlined,
                        maxLines: 2,
                        validator: (v) =>
                            AppValidators.requiredField(v, 'الموضوع'),
                        onChanged: (v) => cubit.updateOffer(subject: v),
                      ),
                      SizedBox(height: 12.h),
                      _field(
                        controller: _attnCtrl,
                        label: AppStrings.offerAttnLabel,
                        hint: AppStrings.offerAttnHint,
                        icon: Icons.person_outline,
                        direction: TextDirection.rtl,
                        onChanged: (v) => cubit.updateOffer(attn: v),
                      ),
                      SizedBox(height: 12.h),
                      Row(
                        children: [
                          Expanded(
                            child: _field(
                              controller: _telCtrl,
                              label: AppStrings.offerTelLabel,
                              icon: Icons.phone_outlined,
                              keyboardType: TextInputType.phone,
                              onChanged: (v) => cubit.updateOffer(tel: v),
                            ),
                          ),
                          SizedBox(width: 10.w),
                          Expanded(
                            child: _field(
                              controller: _revCtrl,
                              label: AppStrings.offerRevLabel,
                              icon: Icons.history_outlined,
                              onChanged: (v) => cubit.updateOffer(rev: v),
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 12.h),
                      _field(
                        controller: _emailCtrl,
                        label: AppStrings.offerEmailLabel,
                        icon: Icons.mail_outline,
                        keyboardType: TextInputType.emailAddress,
                        onChanged: (v) => cubit.updateOffer(email: v),
                      ),
                    ],
                  ),
                ),
                SizedBox(height: 18.h),
                const AppSectionHeader(title: AppStrings.sectionPriceOfferItem),
                SizedBox(height: 12.h),
                AppCard(
                  child: Column(
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: _field(
                              controller: _capacityCtrl,
                              label: AppStrings.offerCapacityLabel,
                              icon: Icons.water_drop_outlined,
                              keyboardType:
                                  const TextInputType.numberWithOptions(
                                    decimal: true,
                                  ),
                              validator: (v) => (v == null || v.trim().isEmpty)
                                  ? 'حقل "القدرة (GPM)" مطلوب'
                                  : AppValidators.optionalPositiveNumber(
                                      v,
                                      fieldLabel: 'القدرة (GPM)',
                                    ),
                              onChanged: (v) =>
                                  cubit.updateOffer(capacityGpm: v),
                            ),
                          ),
                          SizedBox(width: 10.w),
                          Expanded(
                            child: _field(
                              controller: _pressureCtrl,
                              label: AppStrings.offerPressureLabel,
                              icon: Icons.speed_outlined,
                              keyboardType:
                                  const TextInputType.numberWithOptions(
                                    decimal: true,
                                  ),
                              validator: (v) => (v == null || v.trim().isEmpty)
                                  ? 'حقل "الضغط (Bar)" مطلوب'
                                  : AppValidators.optionalPositiveNumber(
                                      v,
                                      fieldLabel: 'الضغط (Bar)',
                                    ),
                              onChanged: (v) =>
                                  cubit.updateOffer(pressureBar: v),
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 12.h),
                      Row(
                        children: [
                          Expanded(
                            child: _field(
                              controller: _electricMotorCtrl,
                              label: AppStrings.offerElectricMotorLabel,
                              icon: Icons.electric_bolt_outlined,
                              keyboardType:
                                  const TextInputType.numberWithOptions(
                                    decimal: true,
                                  ),
                              validator: (v) => (v == null || v.trim().isEmpty)
                                  ? 'حقل "قدرة المحرك الكهرباء (HP)" مطلوب'
                                  : AppValidators.optionalPositiveNumber(
                                      v,
                                      fieldLabel: 'قدرة المحرك الكهرباء (HP)',
                                    ),
                              onChanged: (v) =>
                                  cubit.updateOffer(electricMotorHp: v),
                            ),
                          ),
                          SizedBox(width: 10.w),
                          Expanded(
                            child: _field(
                              controller: _dieselEngineCtrl,
                              label: AppStrings.offerDieselEngineLabel,
                              icon: Icons.local_gas_station_outlined,
                              keyboardType:
                                  const TextInputType.numberWithOptions(
                                    decimal: true,
                                  ),
                              validator: (v) => (v == null || v.trim().isEmpty)
                                  ? 'حقل "قدرة محرك الديزل (HP)" مطلوب'
                                  : AppValidators.optionalPositiveNumber(
                                      v,
                                      fieldLabel: 'قدرة محرك الديزل (HP)',
                                    ),
                              onChanged: (v) =>
                                  cubit.updateOffer(dieselEngineHp: v),
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 12.h),
                      _field(
                        controller: _jockeyCtrl,
                        label: AppStrings.offerJockeyLabel,
                        icon: Icons.settings_outlined,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        validator: (v) => (v == null || v.trim().isEmpty)
                            ? 'حقل "قدرة الجوكي (HP)" مطلوب'
                            : AppValidators.optionalPositiveNumber(
                                v,
                                fieldLabel: 'قدرة الجوكي (HP)',
                              ),
                        onChanged: (v) => cubit.updateOffer(jockeyPumpHp: v),
                      ),
                      SizedBox(height: 16.h),
                      Align(
                        alignment: AlignmentDirectional.centerStart,
                        child: Text(
                          AppStrings.offerBrandPresetsLabel,
                          style: Theme.of(context).textTheme.bodyMedium
                              ?.copyWith(fontWeight: FontWeight.w700),
                        ),
                      ),
                      SizedBox(height: 8.h),
                      Wrap(
                        spacing: 8.w,
                        runSpacing: 8.h,
                        children: [
                          for (final preset in PriceOffer.brandPresets)
                            ChoiceChip(
                              label: Text('${preset.$1} — ${preset.$4}'),
                              selected:
                                  offer.brand == preset.$1 &&
                                  offer.countryOfOrigin == preset.$3,
                              onSelected: (_) => cubit.updateOffer(
                                brand: preset.$1,
                                brandArabic: preset.$2,
                                countryOfOrigin: preset.$3,
                                countryOfOriginArabic: preset.$4,
                              ),
                            ),
                        ],
                      ),
                      SizedBox(height: 12.h),
                      Row(
                        children: [
                          Expanded(
                            child: _field(
                              controller: _brandCtrl,
                              label: AppStrings.offerBrandLabel,
                              hint: AppStrings.offerBrandHint,
                              icon: Icons.branding_watermark_outlined,
                              validator: (v) =>
                                  AppValidators.requiredField(v, 'الماركة'),
                              onChanged: (v) => cubit.updateOffer(brand: v),
                            ),
                          ),
                          SizedBox(width: 10.w),
                          Expanded(
                            child: _field(
                              controller: _brandArabicCtrl,
                              label: AppStrings.offerBrandArabicLabel,
                              hint: AppStrings.offerBrandArabicHint,
                              icon: Icons.translate_outlined,
                              direction: TextDirection.rtl,
                              onChanged: (v) =>
                                  cubit.updateOffer(brandArabic: v),
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 12.h),
                      Row(
                        children: [
                          Expanded(
                            child: _field(
                              controller: _countryCtrl,
                              label: AppStrings.offerCountryLabel,
                              hint: AppStrings.offerCountryHint,
                              icon: Icons.public_outlined,
                              validator: (v) =>
                                  AppValidators.requiredField(v, 'بلد المنشأ'),
                              onChanged: (v) =>
                                  cubit.updateOffer(countryOfOrigin: v),
                            ),
                          ),
                          SizedBox(width: 10.w),
                          Expanded(
                            child: _field(
                              controller: _countryArabicCtrl,
                              label: AppStrings.offerCountryArabicLabel,
                              hint: AppStrings.offerCountryArabicHint,
                              icon: Icons.flag_outlined,
                              direction: TextDirection.rtl,
                              onChanged: (v) =>
                                  cubit.updateOffer(countryOfOriginArabic: v),
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 8.h),
                      Align(
                        alignment: AlignmentDirectional.centerStart,
                        child: Text(
                          AppStrings.offerBrandHint2,
                          style: Theme.of(context).textTheme.bodySmall
                              ?.copyWith(color: AppTheme.textSecondary),
                        ),
                      ),
                      SizedBox(height: 8.h),
                      Align(
                        alignment: AlignmentDirectional.centerStart,
                        child: Text(
                          AppStrings.offerSpecsHint,
                          style: Theme.of(context).textTheme.bodySmall
                              ?.copyWith(color: AppTheme.textSecondary),
                        ),
                      ),
                      SizedBox(height: 12.h),
                      _field(
                        controller: _descriptionCtrl,
                        label: AppStrings.offerDescriptionLabel,
                        icon: Icons.description_outlined,
                        direction: TextDirection.rtl,
                        keyboardType: TextInputType.multiline,
                        maxLines: 16,
                        minLines: 8,
                        validator: (v) =>
                            AppValidators.requiredField(v, 'وصف البند'),
                        onChanged: (v) => cubit.updateOffer(itemDescription: v),
                      ),
                      SizedBox(height: 12.h),
                      _field(
                        controller: _extraItemCtrl,
                        label: AppStrings.offerExtraItemLabel,
                        hint: AppStrings.offerExtraItemHint,
                        icon: Icons.playlist_add_outlined,
                        direction: TextDirection.rtl,
                        keyboardType: TextInputType.multiline,
                        maxLines: 5,
                        minLines: 2,
                        onChanged: (v) => cubit.updateOffer(extraItem: v),
                      ),
                      SizedBox(height: 12.h),
                      Row(
                        children: [
                          Expanded(
                            child: _field(
                              controller: _unitCtrl,
                              label: AppStrings.offerUnitLabel,
                              icon: Icons.straighten_outlined,
                              validator: (v) =>
                                  AppValidators.requiredField(v, 'الوحدة'),
                              onChanged: (v) => cubit.updateOffer(unit: v),
                            ),
                          ),
                          SizedBox(width: 10.w),
                          Expanded(
                            child: _field(
                              controller: _qtyCtrl,
                              label: AppStrings.offerQtyLabel,
                              icon: Icons.format_list_numbered_outlined,
                              keyboardType:
                                  const TextInputType.numberWithOptions(
                                    decimal: true,
                                  ),
                              validator: (v) => (v == null || v.trim().isEmpty)
                                  ? 'حقل "الكمية" مطلوب'
                                  : AppValidators.optionalPositiveNumber(
                                      v,
                                      fieldLabel: 'الكمية',
                                    ),
                              onChanged: (v) => cubit.updateOffer(qty: v),
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 12.h),
                      _field(
                        controller: _unitPriceCtrl,
                        label: AppStrings.offerUnitPriceLabel,
                        hint: AppStrings.offerUnitPriceHint,
                        icon: Icons.payments_outlined,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        validator: (v) => (v == null || v.trim().isEmpty)
                            ? 'حقل "سعر الوحدة" مطلوب'
                            : AppValidators.optionalPositiveNumber(
                                v.replaceAll(',', ''),
                                fieldLabel: 'سعر الوحدة',
                                allowZero: true,
                              ),
                        onChanged: (v) => cubit.updateOffer(unitPrice: v),
                      ),
                      SizedBox(height: 12.h),
                      Row(
                        children: [
                          Expanded(
                            child: _field(
                              controller: _capacityTestPriceCtrl,
                              label: 'سعر اختبار الطلمبات',
                              hint: 'اختياري - بيضاف للإجمالي',
                              icon: Icons.fact_check_outlined,
                              keyboardType:
                                  const TextInputType.numberWithOptions(
                                    decimal: true,
                                  ),
                              validator: (v) =>
                                  AppValidators.optionalPositiveNumber(
                                    (v ?? '').replaceAll(',', ''),
                                    fieldLabel: 'سعر اختبار الطلمبات',
                                    allowZero: true,
                                  ),
                              onChanged: (v) =>
                                  cubit.updateOffer(capacityTestPrice: v),
                            ),
                          ),
                          SizedBox(width: 10.w),
                          Expanded(
                            child: _field(
                              controller: _pipesTestPriceCtrl,
                              label: 'سعر اختبار مواسير',
                              hint: 'اختياري - بيضاف للإجمالي',
                              icon: Icons.plumbing_outlined,
                              keyboardType:
                                  const TextInputType.numberWithOptions(
                                    decimal: true,
                                  ),
                              validator: (v) =>
                                  AppValidators.optionalPositiveNumber(
                                    (v ?? '').replaceAll(',', ''),
                                    fieldLabel: 'سعر اختبار مواسير',
                                    allowZero: true,
                                  ),
                              onChanged: (v) =>
                                  cubit.updateOffer(pipesTestPrice: v),
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 12.h),
                      _field(
                        controller: _faucetTestPriceCtrl,
                        label: 'سعر اختبار الحنفية',
                        hint: 'اختياري - بيضاف للإجمالي',
                        icon: Icons.water_drop_outlined,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        validator: (v) => AppValidators.optionalPositiveNumber(
                          (v ?? '').replaceAll(',', ''),
                          fieldLabel: 'سعر اختبار الحنفية',
                          allowZero: true,
                        ),
                        onChanged: (v) => cubit.updateOffer(faucetTestPrice: v),
                      ),
                      SizedBox(height: 14.h),
                      Container(
                        width: double.infinity,
                        padding: EdgeInsets.all(12.w),
                        decoration: BoxDecoration(
                          color: AppTheme.primaryColor.withValues(alpha: 0.05),
                          borderRadius: BorderRadius.circular(10.r),
                          border: Border.all(
                            color: AppTheme.primaryColor.withValues(
                              alpha: 0.18,
                            ),
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '${AppStrings.offerTotalLabel}: ${offer.formattedTotal} EGP',
                              style: Theme.of(context).textTheme.titleMedium
                                  ?.copyWith(
                                    fontWeight: FontWeight.w700,
                                    color: AppTheme.primaryColor,
                                  ),
                            ),
                            SizedBox(height: 4.h),
                            Text(
                              offer.subtotalInWords,
                              style: Theme.of(context).textTheme.bodyMedium
                                  ?.copyWith(color: AppTheme.textSecondary),
                            ),
                            SizedBox(height: 2.h),
                            Text(
                              AppStrings.offerExcludeTaxNote,
                              style: Theme.of(context).textTheme.bodySmall
                                  ?.copyWith(color: AppTheme.textSecondary),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(height: 24.h),
              ],
            ),
          ),
          bottomNavigationBar: SafeArea(
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
              decoration: const BoxDecoration(
                color: AppTheme.surfaceColor,
                border: Border(top: BorderSide(color: AppTheme.borderColor)),
              ),
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.accentColor,
                ),
                onPressed: isGenerating
                    ? null
                    : () async {
                        _formKey.currentState?.validate();
                        final ok = await cubit.generatePreviewPdf();
                        if (ok && context.mounted) {
                          await Navigator.of(context).pushNamed(
                            AppRouter.priceOfferPdfPreview,
                            arguments: cubit,
                          );
                        }
                      },
                icon: isGenerating
                    ? SizedBox(
                        width: 18.w,
                        height: 18.w,
                        child: const CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Icon(Icons.picture_as_pdf_outlined),
                label: Text(
                  isGenerating
                      ? 'جاري تجهيز المستند...'
                      : AppStrings.generateAndPreview,
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
