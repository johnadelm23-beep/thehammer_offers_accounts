import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:printing/printing.dart';
import 'package:thehammer_docs/app/router/app_router.dart';
import 'package:thehammer_docs/app/theme/app_theme.dart';
import 'package:thehammer_docs/core/constants/app_strings.dart';
import 'package:thehammer_docs/core/di/injection_container.dart';
import 'package:thehammer_docs/features/authorization_certificate/domain/authorization_prefill_mapper.dart';
import 'package:thehammer_docs/features/authorization_certificate/presentation/screens/authorization_form_screen.dart';
import 'package:thehammer_docs/features/documents_history/presentation/cubit/history_cubit.dart';
import 'package:thehammer_docs/features/fire_pump_request/presentation/cubit/fire_pump_form_cubit.dart';
import 'package:thehammer_docs/features/fire_pump_request/presentation/cubit/fire_pump_form_state.dart';
import 'package:thehammer_docs/features/home/presentation/cubit/home_cubit.dart';
import 'package:thehammer_docs/services/document_generator/fire_pump_pdf_generator.dart';

class PdfPreviewScreen extends StatelessWidget {
  const PdfPreviewScreen({super.key, required this.formCubit});

  final FirePumpFormCubit formCubit;

  @override
  Widget build(BuildContext context) {
    return BlocProvider.value(
      value: formCubit,
      child: BlocConsumer<FirePumpFormCubit, FirePumpFormState>(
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
          final bytes = state.generatedPdfBytes;
          if (bytes == null) {
            return Scaffold(
              appBar: AppBar(title: const Text(AppStrings.previewScreenTitle)),
              body: const Center(child: Text(AppStrings.errorPdfGeneration)),
            );
          }

          return Scaffold(
            appBar: AppBar(
              title: const Text(AppStrings.previewScreenTitle),
              actions: [
                TextButton.icon(
                  onPressed: () => Navigator.of(context).pop(),
                  icon: const Icon(Icons.edit_outlined, color: Colors.white),
                  label: const Text(
                    AppStrings.edit,
                    style: TextStyle(color: Colors.white),
                  ),
                ),
              ],
            ),
            body: Column(
              children: [
                if (state.isSaved)
                  Container(
                    width: double.infinity,
                    color: AppTheme.successColor.withValues(alpha: 0.1),
                    padding: EdgeInsets.symmetric(
                      horizontal: 14.w,
                      vertical: 8.h,
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Icons.check_circle_outline,
                          color: AppTheme.successColor,
                          size: 18.sp,
                        ),
                        SizedBox(width: 8.w),
                        Expanded(
                          child: Text(
                            AppStrings.documentSavedSuccess,
                            style: Theme.of(context).textTheme.bodySmall
                                ?.copyWith(
                                  color: AppTheme.successColor,
                                  fontWeight: FontWeight.w700,
                                ),
                          ),
                        ),
                      ],
                    ),
                  ),
                Expanded(
                  child: PdfPreview(
                    build: (_) async => bytes,
                    initialPageFormat: FirePumpPdfGenerator.pageFormat,
                    useActions: false,
                    canChangeOrientation: false,
                    canChangePageFormat: false,
                    canDebug: false,
                    padding: EdgeInsets.all(12.w),
                    loadingWidget: const Center(
                      child: CircularProgressIndicator(),
                    ),
                  ),
                ),
              ],
            ),
            bottomNavigationBar: SafeArea(
              child: Container(
                padding: EdgeInsets.fromLTRB(12.w, 10.h, 12.w, 12.h),
                decoration: const BoxDecoration(
                  color: AppTheme.surfaceColor,
                  border: Border(top: BorderSide(color: AppTheme.borderColor)),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: ElevatedButton.icon(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: state.isSaved
                                  ? AppTheme.successColor
                                  : AppTheme.accentColor,
                            ),
                            onPressed: state.isSaving || state.isSaved
                                ? null
                                : () async {
                                    final saved = await formCubit
                                        .saveGeneratedDocument();
                                    if (saved != null && context.mounted) {
                                      sl<HomeCubit>().loadDashboard();
                                      sl<HistoryCubit>().loadDocuments();
                                      ScaffoldMessenger.of(
                                        context,
                                      ).showSnackBar(
                                        const SnackBar(
                                          content: Text(
                                            AppStrings.documentSavedSuccess,
                                          ),
                                          backgroundColor:
                                              AppTheme.successColor,
                                        ),
                                      );
                                    }
                                  },
                            icon: state.isSaving
                                ? SizedBox(
                                    width: 16.w,
                                    height: 16.w,
                                    child: const CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: Colors.white,
                                    ),
                                  )
                                : Icon(
                                    state.isSaved
                                        ? Icons.check
                                        : Icons.save_outlined,
                                  ),
                            label: Text(
                              state.isSaved
                                  ? AppStrings.savedAlready
                                  : AppStrings.saveDocument,
                            ),
                          ),
                        ),
                        SizedBox(width: 8.w),
                        Expanded(
                          child: ElevatedButton.icon(
                            onPressed: () async {
                              final wasSaved = state.isSaved;
                              await formCubit.sharePdf();
                              if (!wasSaved &&
                                  formCubit.state.isSaved &&
                                  context.mounted) {
                                sl<HomeCubit>().loadDashboard();
                                sl<HistoryCubit>().loadDocuments();
                              }
                            },
                            icon: const Icon(Icons.share_outlined),
                            label: const Text(AppStrings.share),
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 8.h),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: () async {
                              final wasSaved = state.isSaved;
                              await formCubit.printPdf();
                              if (!wasSaved &&
                                  formCubit.state.isSaved &&
                                  context.mounted) {
                                sl<HomeCubit>().loadDashboard();
                                sl<HistoryCubit>().loadDocuments();
                              }
                            },
                            icon: const Icon(Icons.print_outlined),
                            label: const Text(AppStrings.print),
                          ),
                        ),
                        SizedBox(width: 8.w),
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: () async {
                              final err = await formCubit.openPdfExternally();
                              if (err != null && context.mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text(err),
                                    backgroundColor: AppTheme.errorColor,
                                  ),
                                );
                              }
                            },
                            icon: const Icon(Icons.open_in_new_outlined),
                            label: const Text(AppStrings.openExternal),
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 8.h),
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton.icon(
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppTheme.accentColor,
                          side: const BorderSide(color: AppTheme.accentColor),
                        ),
                        onPressed: () {
                          Navigator.of(context).pushNamed(
                            AppRouter.authorizationForm,
                            arguments: AuthorizationFormArgs(
                              initialCertificate:
                                  AuthorizationPrefillMapper.fromFirePumpRequest(
                                    state.request,
                                  ),
                              loadSettingsDefaults: true,
                            ),
                          );
                        },
                        icon: const Icon(Icons.assignment_ind_outlined),
                        label: const Text(
                          AppStrings.createAuthorizationForSameProject,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
