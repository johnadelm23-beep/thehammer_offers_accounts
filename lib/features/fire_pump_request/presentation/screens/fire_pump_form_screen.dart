import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:thehammer_docs/app/router/app_router.dart';
import 'package:thehammer_docs/app/theme/app_theme.dart';
import 'package:thehammer_docs/core/constants/app_strings.dart';
import 'package:thehammer_docs/core/di/injection_container.dart';
import 'package:thehammer_docs/core/widgets/app_section_header.dart';
import 'package:thehammer_docs/features/documents_history/domain/entities/document_suggestions.dart';
import 'package:thehammer_docs/features/documents_history/domain/services/document_suggestions_service.dart';
import 'package:thehammer_docs/features/fire_pump_request/domain/entities/fire_pump_request.dart';
import 'package:thehammer_docs/features/fire_pump_request/domain/entities/pump_component.dart';
import 'package:thehammer_docs/features/fire_pump_request/presentation/cubit/fire_pump_form_cubit.dart';
import 'package:thehammer_docs/features/fire_pump_request/presentation/cubit/fire_pump_form_state.dart';
import 'package:thehammer_docs/features/fire_pump_request/presentation/widgets/applicant_info_section.dart';
import 'package:thehammer_docs/features/fire_pump_request/presentation/widgets/component_expansion_card.dart';
import 'package:thehammer_docs/features/fire_pump_request/presentation/widgets/project_info_section.dart';

class FirePumpFormScreen extends StatelessWidget {
  const FirePumpFormScreen({
    super.key,
    this.initialRequest,
    this.suggestionsOverride,
  });

  final FirePumpRequest? initialRequest;

  /// Test seam: when set, autocomplete uses these instead of loading
  /// suggestions from saved document history.
  final DocumentSuggestions? suggestionsOverride;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) {
        final cubit = sl<FirePumpFormCubit>(param1: initialRequest);
        if (initialRequest == null) {
          cubit.initializeDefaults();
        }
        return cubit;
      },
      child: _FirePumpFormView(
        isDuplicate: initialRequest != null,
        suggestionsOverride: suggestionsOverride,
      ),
    );
  }
}

class _FirePumpFormView extends StatefulWidget {
  const _FirePumpFormView({
    required this.isDuplicate,
    this.suggestionsOverride,
  });

  final bool isDuplicate;
  final DocumentSuggestions? suggestionsOverride;

  @override
  State<_FirePumpFormView> createState() => _FirePumpFormViewState();
}

class _FirePumpFormViewState extends State<_FirePumpFormView> {
  final _formKey = GlobalKey<FormState>();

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

  /// Fire-and-forget: the form opens immediately and suggestions appear
  /// once history is read; any failure leaves the form suggestion-free.
  Future<void> _loadSuggestions() async {
    try {
      if (!sl.isRegistered<DocumentSuggestionsService>()) return;
      final loaded = await sl<DocumentSuggestionsService>().load();
      if (mounted && !loaded.isEmpty) {
        setState(() => _suggestions = loaded);
      }
    } catch (_) {
      // Suggestions are a convenience only.
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<FirePumpFormCubit, FirePumpFormState>(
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
        final cubit = context.read<FirePumpFormCubit>();
        final sectionIndex = state.currentSectionIndex;
        final isGenerating = state.status == FirePumpFormStatus.generating;

        return Scaffold(
          appBar: AppBar(
            title: Text(
              widget.isDuplicate
                  ? AppStrings.editFormScreenTitle
                  : AppStrings.formScreenTitle,
            ),
          ),
          body: Column(
            children: [
              // Section step indicator bar
              Container(
                color: AppTheme.surfaceColor,
                padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 10.h),
                child: Row(
                  children: [
                    _SectionStepChip(
                      index: 0,
                      label: AppStrings.sectionProjectInfo,
                      isActive: sectionIndex == 0,
                      onTap: () => cubit.setSection(0),
                    ),
                    SizedBox(width: 6.w),
                    _SectionStepChip(
                      index: 1,
                      label: AppStrings.sectionPumpsComponents,
                      isActive: sectionIndex == 1,
                      onTap: () => cubit.setSection(1),
                    ),
                    SizedBox(width: 6.w),
                    _SectionStepChip(
                      index: 2,
                      label: AppStrings.sectionApplicantInfo,
                      isActive: sectionIndex == 2,
                      onTap: () => cubit.setSection(2),
                    ),
                  ],
                ),
              ),
              const Divider(height: 1, color: AppTheme.borderColor),

              // Form sections kept alive via IndexedStack so no data is lost
              Expanded(
                child: Form(
                  key: _formKey,
                  child: IndexedStack(
                    index: sectionIndex,
                    children: [
                      ProjectInfoSection(
                        request: state.request,
                        onChanged: cubit.updateProjectInfo,
                        suggestions: _suggestions,
                      ),
                      _ComponentsListSection(
                        state: state,
                        onUpdate: cubit.updateComponent,
                        suggestions: _suggestions,
                      ),
                      ApplicantInfoSection(
                        applicant: state.request.applicant,
                        onChanged: cubit.updateApplicantInfo,
                        onRestoreDefaults:
                            cubit.restoreApplicantDefaultsFromSettings,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          bottomNavigationBar: SafeArea(
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
              decoration: const BoxDecoration(
                color: AppTheme.surfaceColor,
                border: Border(top: BorderSide(color: AppTheme.borderColor)),
              ),
              child: Row(
                children: [
                  if (sectionIndex > 0) ...[
                    OutlinedButton.icon(
                      onPressed: isGenerating
                          ? null
                          : () => cubit.setSection(sectionIndex - 1),
                      icon: const Icon(Icons.arrow_back_ios_new, size: 16),
                      label: const Text(AppStrings.previousStep),
                    ),
                    SizedBox(width: 10.w),
                  ],
                  Expanded(
                    child: sectionIndex < 2
                        ? ElevatedButton.icon(
                            onPressed: () {
                              _formKey.currentState?.validate();
                              cubit.setSection(sectionIndex + 1);
                            },
                            icon: const Icon(Icons.arrow_forward_ios, size: 16),
                            label: const Text(AppStrings.nextStep),
                          )
                        : ElevatedButton.icon(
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
                                        AppRouter.pdfPreview,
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
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _SectionStepChip extends StatelessWidget {
  const _SectionStepChip({
    required this.index,
    required this.label,
    required this.isActive,
    required this.onTap,
  });

  final int index;
  final String label;
  final bool isActive;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10.r),
        child: Container(
          padding: EdgeInsets.symmetric(horizontal: 6.w, vertical: 8.h),
          decoration: BoxDecoration(
            color: isActive ? AppTheme.primaryColor : AppTheme.backgroundColor,
            borderRadius: BorderRadius.circular(10.r),
            border: Border.all(
              color: isActive ? AppTheme.primaryColor : AppTheme.borderColor,
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                '${index + 1}',
                style: TextStyle(
                  fontFamily: 'Tajawal',
                  fontSize: 12.sp,
                  fontWeight: FontWeight.w700,
                  color: isActive
                      ? AppTheme.accentColor
                      : AppTheme.textSecondary,
                ),
              ),
              SizedBox(height: 2.h),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontFamily: 'Tajawal',
                  fontSize: 11.sp,
                  fontWeight: isActive ? FontWeight.w700 : FontWeight.w500,
                  color: isActive ? Colors.white : AppTheme.textPrimary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ComponentsListSection extends StatelessWidget {
  const _ComponentsListSection({
    required this.state,
    required this.onUpdate,
    this.suggestions = DocumentSuggestions.empty,
  });

  final FirePumpFormState state;
  final void Function(int index, PumpComponent updated) onUpdate;
  final DocumentSuggestions suggestions;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: EdgeInsets.all(16.w),
      children: [
        const AppSectionHeader(
          title: AppStrings.electricSystemTitle,
          subtitle: 'المضخة الكهربائية، الموتور، ولوحة التحكم',
        ),
        SizedBox(height: 10.h),
        for (var i = 0; i < 3; i++)
          ComponentExpansionCard(
            index: i,
            component: state.componentAt(i),
            initiallyExpanded: i == 0,
            onChanged: (updated) => onUpdate(i, updated),
            suggestions: suggestions,
          ),
        SizedBox(height: 14.h),
        const AppSectionHeader(
          title: AppStrings.dieselSystemTitle,
          subtitle: 'مضخة الديزل، محرك الديزل، ولوحة التحكم',
        ),
        SizedBox(height: 10.h),
        for (var i = 3; i < 6; i++)
          ComponentExpansionCard(
            index: i,
            component: state.componentAt(i),
            onChanged: (updated) => onUpdate(i, updated),
            suggestions: suggestions,
          ),
        SizedBox(height: 24.h),
      ],
    );
  }
}
