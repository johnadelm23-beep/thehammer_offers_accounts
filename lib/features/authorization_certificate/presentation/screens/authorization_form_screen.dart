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
import 'package:thehammer_docs/features/documents_history/domain/entities/document_suggestions.dart';
import 'package:thehammer_docs/features/documents_history/domain/services/document_suggestions_service.dart';
import 'package:thehammer_docs/core/widgets/app_section_header.dart';
import 'package:thehammer_docs/features/authorization_certificate/domain/entities/authorization_certificate.dart';
import 'package:thehammer_docs/features/authorization_certificate/presentation/cubit/authorization_form_cubit.dart';
import 'package:thehammer_docs/features/authorization_certificate/presentation/cubit/authorization_form_state.dart';
import 'package:thehammer_docs/features/authorization_certificate/presentation/widgets/authorized_id_image_field.dart';

/// Navigation arguments for [AuthorizationFormScreen].
///
/// [loadSettingsDefaults] is used when [initialCertificate] is prefilled
/// from another document (e.g. a fire-pump request for the same project):
/// the authorized-person/company defaults still come from settings, while
/// the prefilled project name and pumps description are kept. It stays
/// `false` for duplicates of a saved authorization, whose stored
/// authorized-person data must not be overwritten by settings.
class AuthorizationFormArgs {
  const AuthorizationFormArgs({
    this.initialCertificate,
    this.loadSettingsDefaults = false,
    this.isDuplicate = false,
  });

  final AuthorizationCertificate? initialCertificate;
  final bool loadSettingsDefaults;
  final bool isDuplicate;
}

class AuthorizationFormScreen extends StatelessWidget {
  const AuthorizationFormScreen({
    super.key,
    this.initialCertificate,
    this.loadSettingsDefaults = false,
    this.isDuplicate = false,
    this.suggestionsOverride,
  });

  final AuthorizationCertificate? initialCertificate;
  final bool loadSettingsDefaults;
  final bool isDuplicate;

  /// Test seam: when set, autocomplete uses these instead of loading
  /// suggestions from saved document history.
  final DocumentSuggestions? suggestionsOverride;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) {
        final cubit = sl<AuthorizationFormCubit>(param1: initialCertificate);
        if (initialCertificate == null || loadSettingsDefaults) {
          cubit.initializeDefaults();
        }
        return cubit;
      },
      child: _AuthorizationFormView(
        isDuplicate: isDuplicate,
        suggestionsOverride: suggestionsOverride,
      ),
    );
  }
}

class _AuthorizationFormView extends StatefulWidget {
  const _AuthorizationFormView({
    required this.isDuplicate,
    this.suggestionsOverride,
  });

  final bool isDuplicate;
  final DocumentSuggestions? suggestionsOverride;

  @override
  State<_AuthorizationFormView> createState() => _AuthorizationFormViewState();
}

class _AuthorizationFormViewState extends State<_AuthorizationFormView> {
  final _formKey = GlobalKey<FormState>();

  final _projectNumberCtrl = TextEditingController();
  final _projectNameCtrl = TextEditingController();
  final _pumpsCtrl = TextEditingController();
  final _authorizedNameCtrl = TextEditingController();
  final _authorizedIdCtrl = TextEditingController();
  final _companyCtrl = TextEditingController();
  final _registerCtrl = TextEditingController();

  bool _controllersSeeded = false;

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
  void dispose() {
    _projectNumberCtrl.dispose();
    _projectNameCtrl.dispose();
    _pumpsCtrl.dispose();
    _authorizedNameCtrl.dispose();
    _authorizedIdCtrl.dispose();
    _companyCtrl.dispose();
    _registerCtrl.dispose();
    super.dispose();
  }

  void _seedControllers(AuthorizationCertificate cert) {
    _projectNumberCtrl.text = cert.projectNumber;
    _projectNameCtrl.text = cert.projectName;
    _pumpsCtrl.text = cert.pumpsDescription;
    _authorizedNameCtrl.text = cert.authorizedPerson.name;
    _authorizedIdCtrl.text = cert.authorizedPerson.nationalId;
    _companyCtrl.text = cert.companyName;
    _registerCtrl.text = cert.commercialRegister;
    _controllersSeeded = true;
  }

  /// Syncs fields that changed outside typing (settings defaults loaded,
  /// restore-defaults tapped) without disturbing the cursor while typing:
  /// typing already pushed the same value into the cubit.
  void _syncExternalChanges(AuthorizationCertificate cert) {
    void sync(TextEditingController ctrl, String value) {
      if (ctrl.text != value) ctrl.text = value;
    }

    sync(_authorizedNameCtrl, cert.authorizedPerson.name);
    sync(_authorizedIdCtrl, cert.authorizedPerson.nationalId);
    sync(_companyCtrl, cert.companyName);
    sync(_registerCtrl, cert.commercialRegister);
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<AuthorizationFormCubit, AuthorizationFormState>(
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
        final cubit = context.read<AuthorizationFormCubit>();
        final cert = state.certificate;
        if (!_controllersSeeded) {
          _seedControllers(cert);
        } else {
          _syncExternalChanges(cert);
        }
        final isGenerating = state.status == AuthorizationFormStatus.generating;

        return Scaffold(
          appBar: AppBar(
            title: Text(
              widget.isDuplicate
                  ? AppStrings.authorizationEditFormTitle
                  : AppStrings.authorizationFormTitle,
            ),
          ),
          body: Form(
            key: _formKey,
            child: ListView(
              padding: EdgeInsets.all(16.w),
              children: [
                const AppSectionHeader(title: AppStrings.sectionProjectInfo),
                SizedBox(height: 12.h),
                AppCard(
                  child: Column(
                    children: [
                      TextFormField(
                        controller: _projectNumberCtrl,
                        textDirection: TextDirection.ltr,
                        textAlign: TextAlign.left,
                        decoration: const InputDecoration(
                          labelText: AppStrings.projectNumberLabel,
                          hintText: AppStrings.projectNumberHint,
                          prefixIcon: Icon(Icons.numbers_outlined),
                        ),
                        onChanged: (v) =>
                            cubit.updateProjectInfo(projectNumber: v),
                      ),
                      SizedBox(height: 12.h),
                      AppAutocompleteField<ProjectSuggestion>(
                        controller: _projectNameCtrl,
                        optionsBuilder: _suggestions.projectsMatching,
                        displayStringForOption: (p) => p.name,
                        subtitleForOption: (p) => [
                          if (p.projectNumber.isNotEmpty)
                            'رقم المشروع: ${p.projectNumber}',
                          if (p.ownerName.isNotEmpty) p.ownerName,
                          if (p.requestingEntity.isNotEmpty) p.requestingEntity,
                        ].join(' • '),
                        decoration: const InputDecoration(
                          labelText: AppStrings.projectNameLabel,
                          hintText: AppStrings.projectNameHint,
                          prefixIcon: Icon(Icons.apartment_outlined),
                        ),
                        validator: (v) =>
                            AppValidators.requiredField(v, 'اسم المشروع'),
                        onChanged: (v) =>
                            cubit.updateProjectInfo(projectName: v),
                        onSelected: (project) {
                          // Fill the project number too when this project
                          // was saved before in an authorization.
                          if (project.projectNumber.trim().isNotEmpty) {
                            _projectNumberCtrl.text = project.projectNumber;
                            cubit.updateProjectInfo(
                              projectName: project.name,
                              projectNumber: project.projectNumber,
                            );
                          }
                        },
                      ),
                      SizedBox(height: 12.h),
                      TextFormField(
                        controller: _pumpsCtrl,
                        textDirection: TextDirection.rtl,
                        keyboardType: TextInputType.multiline,
                        maxLines: 8,
                        minLines: 2,
                        decoration: const InputDecoration(
                          labelText: AppStrings.pumpsDescriptionLabel,
                          hintText: AppStrings.pumpsDescriptionHint,
                          prefixIcon: Icon(
                            Icons.precision_manufacturing_outlined,
                          ),
                        ),
                        validator: (v) =>
                            AppValidators.requiredField(v, 'الطلمبات'),
                        onChanged: (v) =>
                            cubit.updateProjectInfo(pumpsDescription: v),
                      ),
                    ],
                  ),
                ),
                SizedBox(height: 18.h),
                AppSectionHeader(
                  title: AppStrings.sectionAuthorizedPerson,
                  trailing: TextButton.icon(
                    onPressed: cubit.restoreDefaultsFromSettings,
                    icon: const Icon(Icons.restore),
                    label: const Text(AppStrings.loadDefaultsButton),
                  ),
                ),
                SizedBox(height: 10.h),
                AppCard(
                  backgroundColor: AppTheme.primaryColor.withValues(
                    alpha: 0.04,
                  ),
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
                          AppStrings.authorizationOverrideNote,
                          style: Theme.of(context).textTheme.bodySmall
                              ?.copyWith(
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
                        controller: _authorizedNameCtrl,
                        textDirection: TextDirection.rtl,
                        decoration: const InputDecoration(
                          labelText: AppStrings.authorizedNameLabel,
                          hintText: AppStrings.authorizedNameHint,
                          prefixIcon: Icon(Icons.person_outline),
                        ),
                        validator: (v) =>
                            AppValidators.requiredField(v, 'اسم المفوَّض'),
                        onChanged: (v) => cubit.updateAuthorizedPerson(name: v),
                      ),
                      SizedBox(height: 12.h),
                      TextFormField(
                        controller: _authorizedIdCtrl,
                        textDirection: TextDirection.ltr,
                        textAlign: TextAlign.left,
                        keyboardType: TextInputType.number,
                        maxLength: 14,
                        decoration: const InputDecoration(
                          labelText: AppStrings.authorizedNationalIdLabel,
                          hintText: AppStrings.nationalIdHint,
                          prefixIcon: Icon(Icons.badge_outlined),
                          counterText: '',
                        ),
                        validator: AppValidators.requiredNationalId,
                        onChanged: (v) =>
                            cubit.updateAuthorizedPerson(nationalId: v),
                      ),
                      SizedBox(height: 16.h),
                      AuthorizedIdImageField(
                        idImagePath: cert.authorizedPerson.idImagePath,
                        onImagePicked: cubit.setIdImageFromPath,
                        onResetToDefault: cubit.resetIdImageToDefault,
                      ),
                    ],
                  ),
                ),
                SizedBox(height: 18.h),
                const AppSectionHeader(
                  title: AppStrings.sectionAuthorizationCompany,
                ),
                SizedBox(height: 12.h),
                AppCard(
                  child: Column(
                    children: [
                      TextFormField(
                        controller: _companyCtrl,
                        textDirection: TextDirection.rtl,
                        maxLines: 2,
                        minLines: 1,
                        decoration: const InputDecoration(
                          labelText: AppStrings.authorizationCompanyNameLabel,
                          prefixIcon: Icon(Icons.business_outlined),
                        ),
                        validator: (v) =>
                            AppValidators.requiredField(v, 'اسم الشركة'),
                        onChanged: (v) =>
                            cubit.updateCompanyInfo(companyName: v),
                      ),
                      SizedBox(height: 12.h),
                      TextFormField(
                        controller: _registerCtrl,
                        textDirection: TextDirection.ltr,
                        textAlign: TextAlign.left,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          labelText: AppStrings.commercialRegisterLabel,
                          hintText: AppStrings.commercialRegisterHint,
                          prefixIcon: Icon(Icons.app_registration_outlined),
                        ),
                        onChanged: (v) =>
                            cubit.updateCompanyInfo(commercialRegister: v),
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
                            AppRouter.authorizationPdfPreview,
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
