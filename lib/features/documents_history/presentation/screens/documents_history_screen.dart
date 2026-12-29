import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:thehammer_docs/app/router/app_router.dart';
import 'package:thehammer_docs/app/theme/app_theme.dart';
import 'package:thehammer_docs/core/constants/app_strings.dart';
import 'package:thehammer_docs/core/di/injection_container.dart';
import 'package:thehammer_docs/core/widgets/app_empty_state.dart';
import 'package:thehammer_docs/features/documents_history/domain/entities/document_record.dart';
import 'package:thehammer_docs/features/documents_history/domain/repositories/document_history_repository.dart';
import 'package:thehammer_docs/features/documents_history/domain/services/document_pdf_service.dart';
import 'package:thehammer_docs/features/documents_history/presentation/cubit/history_cubit.dart';
import 'package:thehammer_docs/features/documents_history/presentation/cubit/history_state.dart';
import 'package:thehammer_docs/features/documents_history/presentation/widgets/history_document_card.dart';
import 'package:thehammer_docs/features/home/presentation/cubit/home_cubit.dart';
import 'package:thehammer_docs/services/file_service/pdf_file_service.dart';

class DocumentsHistoryScreen extends StatefulWidget {
  const DocumentsHistoryScreen({super.key});

  @override
  State<DocumentsHistoryScreen> createState() => _DocumentsHistoryScreenState();
}

class _DocumentsHistoryScreenState extends State<DocumentsHistoryScreen> {
  final _searchCtrl = TextEditingController();

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text(AppStrings.navHistory)),
      body: BlocBuilder<HistoryCubit, HistoryState>(
        builder: (context, state) {
          final cubit = context.read<HistoryCubit>();
          return Column(
            children: [
              Container(
                color: AppTheme.surfaceColor,
                padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 10.h),
                child: Column(
                  children: [
                    TextField(
                      controller: _searchCtrl,
                      textDirection: TextDirection.rtl,
                      decoration: InputDecoration(
                        hintText: AppStrings.historySearchHint,
                        prefixIcon: const Icon(Icons.search),
                        suffixIcon: _searchCtrl.text.isEmpty
                            ? null
                            : IconButton(
                                onPressed: () {
                                  _searchCtrl.clear();
                                  cubit.loadDocuments(query: '');
                                },
                                icon: const Icon(Icons.clear),
                              ),
                      ),
                      onChanged: (q) => cubit.loadDocuments(query: q),
                    ),
                    SizedBox(height: 10.h),
                    Row(
                      children: [
                        _FilterChipItem(
                          label: AppStrings.filterAll,
                          selected: state.dateFilter == DocumentDateFilter.all,
                          onSelected: () => cubit.loadDocuments(
                            dateFilter: DocumentDateFilter.all,
                          ),
                        ),
                        SizedBox(width: 8.w),
                        _FilterChipItem(
                          label: AppStrings.filterThisMonth,
                          selected:
                              state.dateFilter == DocumentDateFilter.thisMonth,
                          onSelected: () => cubit.loadDocuments(
                            dateFilter: DocumentDateFilter.thisMonth,
                          ),
                        ),
                        SizedBox(width: 8.w),
                        _FilterChipItem(
                          label: AppStrings.filterLast30Days,
                          selected:
                              state.dateFilter == DocumentDateFilter.last30Days,
                          onSelected: () => cubit.loadDocuments(
                            dateFilter: DocumentDateFilter.last30Days,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const Divider(height: 1, color: AppTheme.borderColor),
              Expanded(child: _buildBody(context, state)),
            ],
          );
        },
      ),
    );
  }

  Widget _buildBody(BuildContext context, HistoryState state) {
    if (state.status == HistoryStatus.loading && state.documents.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }
    if (state.documents.isEmpty) {
      final hasFilter =
          state.searchQuery.trim().isNotEmpty ||
          state.dateFilter != DocumentDateFilter.all;
      return AppEmptyState(
        icon: Icons.folder_open_outlined,
        title: hasFilter
            ? AppStrings.noHistorySearchResults
            : AppStrings.noHistoryDocuments,
        subtitle: hasFilter ? null : AppStrings.noRecentDocumentsHint,
      );
    }

    return RefreshIndicator(
      onRefresh: () => context.read<HistoryCubit>().loadDocuments(),
      child: ListView.builder(
        padding: EdgeInsets.all(16.w),
        itemCount: state.documents.length,
        itemBuilder: (context, index) {
          final record = state.documents[index];
          return HistoryDocumentCard(
            record: record,
            onTap: () => Navigator.of(
              context,
            ).pushNamed(AppRouter.documentDetails, arguments: record),
            onOpenPdf: () => _openPdf(context, record),
            onShare: () => _sharePdf(context, record),
            onDelete: () => _confirmDelete(context, record),
          );
        },
      ),
    );
  }

  Future<void> _openPdf(BuildContext context, DocumentRecord record) async {
    final fileService = sl<PdfFileService>();
    final pdfService = sl<DocumentPdfService>();
    final bytes = await pdfService.bytesFor(record);
    if (bytes == null) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(AppStrings.fileMissingWarning),
            backgroundColor: AppTheme.errorColor,
          ),
        );
      }
      return;
    }
    final result = await fileService.openPdfBytes(
      bytes: bytes,
      projectName: pdfService.baseNameFor(record),
    );
    if (result.type.name != 'done' && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(AppStrings.errorOpeningFile),
          backgroundColor: AppTheme.errorColor,
        ),
      );
    }
  }

  Future<void> _sharePdf(BuildContext context, DocumentRecord record) async {
    final fileService = sl<PdfFileService>();
    final pdfService = sl<DocumentPdfService>();
    final bytes = await pdfService.bytesFor(record);
    if (bytes == null) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(AppStrings.fileMissingWarning),
            backgroundColor: AppTheme.errorColor,
          ),
        );
      }
      return;
    }
    await fileService.sharePdfBytes(
      bytes: bytes,
      projectName: pdfService.baseNameFor(record),
      title: record.projectName,
    );
  }

  Future<void> _confirmDelete(
    BuildContext context,
    DocumentRecord record,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text(AppStrings.deleteConfirmTitle),
        content: const Text(AppStrings.deleteConfirmMessage),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text(AppStrings.cancel),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.errorColor,
            ),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text(AppStrings.delete),
          ),
        ],
      ),
    );

    if (confirmed == true && context.mounted) {
      final deleted = await context.read<HistoryCubit>().deleteDocument(record);
      if (deleted && context.mounted) {
        sl<HomeCubit>().loadDashboard();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(AppStrings.documentDeletedSuccess),
            backgroundColor: AppTheme.successColor,
          ),
        );
      }
    }
  }
}

class _FilterChipItem extends StatelessWidget {
  const _FilterChipItem({
    required this.label,
    required this.selected,
    required this.onSelected,
  });

  final String label;
  final bool selected;
  final VoidCallback onSelected;

  @override
  Widget build(BuildContext context) {
    return ChoiceChip(
      label: Text(label),
      selected: selected,
      selectedColor: AppTheme.primaryColor.withValues(alpha: 0.14),
      labelStyle: TextStyle(
        fontFamily: 'Tajawal',
        fontSize: 12.sp,
        fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
        color: selected ? AppTheme.primaryColor : AppTheme.textSecondary,
      ),
      onSelected: (_) => onSelected(),
    );
  }
}
