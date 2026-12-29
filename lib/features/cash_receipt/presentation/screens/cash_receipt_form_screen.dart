import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:thehammer_docs/app/router/app_router.dart';
import 'package:thehammer_docs/app/theme/app_theme.dart';
import 'package:thehammer_docs/core/constants/app_strings.dart';
import 'package:thehammer_docs/core/di/injection_container.dart';
import 'package:thehammer_docs/core/utils/validators.dart';
import 'package:thehammer_docs/core/widgets/app_card.dart';
import 'package:thehammer_docs/core/widgets/app_section_header.dart';
import 'package:thehammer_docs/features/cash_receipt/domain/entities/cash_receipt.dart';
import 'package:thehammer_docs/features/cash_receipt/presentation/cubit/cash_receipt_form_cubit.dart';
import 'package:thehammer_docs/features/cash_receipt/presentation/cubit/cash_receipt_form_state.dart';

class CashReceiptFormScreen extends StatelessWidget {
  const CashReceiptFormScreen({
    super.key,
    this.initialReceipt,
    this.isDuplicate = false,
  });

  final CashReceipt? initialReceipt;
  final bool isDuplicate;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<CashReceiptFormCubit>(param1: initialReceipt),
      child: _CashReceiptFormView(isDuplicate: isDuplicate),
    );
  }
}

class _CashReceiptFormView extends StatefulWidget {
  const _CashReceiptFormView({required this.isDuplicate});

  final bool isDuplicate;

  @override
  State<_CashReceiptFormView> createState() => _CashReceiptFormViewState();
}

class _CashReceiptFormViewState extends State<_CashReceiptFormView> {
  final _formKey = GlobalKey<FormState>();
  final _receiptNumberCtrl = TextEditingController();
  final _receivedFromCtrl = TextEditingController();
  final _amountCtrl = TextEditingController();
  final _chequeNumberCtrl = TextEditingController();
  final _bankNameCtrl = TextEditingController();
  final _chequeDateCtrl = TextEditingController();
  final _purposeCtrl = TextEditingController();
  final _dateCtrl = TextEditingController();
  final _receiverNameCtrl = TextEditingController();
  bool _seeded = false;

  @override
  void dispose() {
    for (final c in [
      _receiptNumberCtrl,
      _receivedFromCtrl,
      _amountCtrl,
      _chequeNumberCtrl,
      _bankNameCtrl,
      _chequeDateCtrl,
      _purposeCtrl,
      _dateCtrl,
      _receiverNameCtrl,
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  void _seed(CashReceipt r) {
    _receiptNumberCtrl.text = r.receiptNumber;
    _receivedFromCtrl.text = r.receivedFrom;
    _amountCtrl.text = r.amount;
    _chequeNumberCtrl.text = r.chequeNumber;
    _bankNameCtrl.text = r.bankName;
    _chequeDateCtrl.text = r.chequeDate;
    _purposeCtrl.text = r.purpose;
    _dateCtrl.text = r.date;
    _receiverNameCtrl.text = r.receiverName;
    _seeded = true;
  }

  Widget _field({
    required TextEditingController controller,
    required String label,
    String? hint,
    required IconData icon,
    required ValueChanged<String> onChanged,
    String? Function(String?)? validator,
    TextDirection direction = TextDirection.rtl,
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
    return BlocConsumer<CashReceiptFormCubit, CashReceiptFormState>(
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
        final cubit = context.read<CashReceiptFormCubit>();
        final receipt = state.receipt;
        if (!_seeded) _seed(receipt);
        final isGenerating = state.status == CashReceiptFormStatus.generating;

        return Scaffold(
          appBar: AppBar(
            title: Text(
              widget.isDuplicate
                  ? AppStrings.cashReceiptEditFormTitle
                  : AppStrings.cashReceiptFormTitle,
            ),
          ),
          body: Form(
            key: _formKey,
            child: ListView(
              padding: EdgeInsets.all(16.w),
              children: [
                const AppSectionHeader(
                  title: AppStrings.sectionCashReceiptInfo,
                ),
                SizedBox(height: 12.h),
                AppCard(
                  child: Column(
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: _field(
                              controller: _receiptNumberCtrl,
                              label: AppStrings.receiptNumberLabel,
                              hint: AppStrings.receiptNumberHint,
                              icon: Icons.numbers_outlined,
                              direction: TextDirection.ltr,
                              keyboardType: TextInputType.number,
                              onChanged: (v) =>
                                  cubit.updateReceipt(receiptNumber: v),
                            ),
                          ),
                          SizedBox(width: 10.w),
                          Expanded(
                            child: _field(
                              controller: _dateCtrl,
                              label: AppStrings.receiptDateLabel,
                              icon: Icons.calendar_month_outlined,
                              direction: TextDirection.ltr,
                              onChanged: (v) => cubit.updateReceipt(date: v),
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 12.h),
                      _field(
                        controller: _receivedFromCtrl,
                        label: AppStrings.receiptReceivedFromLabel,
                        hint: AppStrings.receiptReceivedFromHint,
                        icon: Icons.business_outlined,
                        validator: (v) =>
                            AppValidators.requiredField(v, 'استلمنا من السادة'),
                        onChanged: (v) => cubit.updateReceipt(receivedFrom: v),
                      ),
                      SizedBox(height: 12.h),
                      _field(
                        controller: _purposeCtrl,
                        label: AppStrings.receiptPurposeLabel,
                        hint: AppStrings.receiptPurposeHint,
                        icon: Icons.description_outlined,
                        keyboardType: TextInputType.multiline,
                        maxLines: 3,
                        minLines: 1,
                        validator: (v) =>
                            AppValidators.requiredField(v, 'وذلك نظير'),
                        onChanged: (v) => cubit.updateReceipt(purpose: v),
                      ),
                      SizedBox(height: 12.h),
                      _field(
                        controller: _receiverNameCtrl,
                        label: AppStrings.receiptReceiverLabel,
                        hint: AppStrings.receiptReceiverHint,
                        icon: Icons.person_outline,
                        validator: (v) =>
                            AppValidators.requiredField(v, 'المستلم'),
                        onChanged: (v) => cubit.updateReceipt(receiverName: v),
                      ),
                    ],
                  ),
                ),
                SizedBox(height: 18.h),
                const AppSectionHeader(
                  title: AppStrings.sectionCashReceiptAmount,
                ),
                SizedBox(height: 12.h),
                AppCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _field(
                        controller: _amountCtrl,
                        label: AppStrings.receiptAmountLabel,
                        hint: AppStrings.receiptAmountHint,
                        icon: Icons.payments_outlined,
                        direction: TextDirection.ltr,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        validator: (v) => (v == null || v.trim().isEmpty)
                            ? 'حقل "المبلغ" مطلوب'
                            : AppValidators.optionalPositiveNumber(
                                v.replaceAll(',', ''),
                                fieldLabel: 'المبلغ',
                              ),
                        onChanged: (v) => cubit.updateReceipt(amount: v),
                      ),
                      SizedBox(height: 12.h),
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
                              '${AppStrings.receiptAmountInWordsLabel}:',
                              style: Theme.of(context).textTheme.bodySmall
                                  ?.copyWith(color: AppTheme.textSecondary),
                            ),
                            SizedBox(height: 4.h),
                            Text(
                              receipt.amountValue > 0
                                  ? receipt.amountInWords
                                  : 'هيتكتب بالحروف تلقائيًا بعد إدخال المبلغ',
                              style: Theme.of(context).textTheme.titleMedium
                                  ?.copyWith(
                                    fontWeight: FontWeight.w700,
                                    color: AppTheme.primaryColor,
                                  ),
                            ),
                          ],
                        ),
                      ),
                      SizedBox(height: 16.h),
                      Text(
                        AppStrings.receiptPaymentMethodLabel,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      SizedBox(height: 8.h),
                      Wrap(
                        spacing: 8.w,
                        children: [
                          ChoiceChip(
                            label: const Text(AppStrings.receiptCashLabel),
                            selected: !receipt.isCheque,
                            onSelected: (_) => cubit.updateReceipt(
                              paymentMethod: CashReceiptPaymentMethod.cash,
                            ),
                          ),
                          ChoiceChip(
                            label: const Text(AppStrings.receiptChequeLabel),
                            selected: receipt.isCheque,
                            onSelected: (_) => cubit.updateReceipt(
                              paymentMethod: CashReceiptPaymentMethod.cheque,
                            ),
                          ),
                        ],
                      ),
                      if (receipt.isCheque) ...[
                        SizedBox(height: 12.h),
                        Row(
                          children: [
                            Expanded(
                              child: _field(
                                controller: _chequeNumberCtrl,
                                label: AppStrings.receiptChequeNumberLabel,
                                icon: Icons.confirmation_number_outlined,
                                direction: TextDirection.ltr,
                                keyboardType: TextInputType.number,
                                validator: (v) =>
                                    AppValidators.requiredField(v, 'رقم الشيك'),
                                onChanged: (v) =>
                                    cubit.updateReceipt(chequeNumber: v),
                              ),
                            ),
                            SizedBox(width: 10.w),
                            Expanded(
                              child: _field(
                                controller: _chequeDateCtrl,
                                label: AppStrings.receiptChequeDateLabel,
                                icon: Icons.calendar_month_outlined,
                                direction: TextDirection.ltr,
                                onChanged: (v) =>
                                    cubit.updateReceipt(chequeDate: v),
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 12.h),
                        _field(
                          controller: _bankNameCtrl,
                          label: AppStrings.receiptBankLabel,
                          icon: Icons.account_balance_outlined,
                          validator: (v) =>
                              AppValidators.requiredField(v, 'البنك'),
                          onChanged: (v) => cubit.updateReceipt(bankName: v),
                        ),
                      ],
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
                            AppRouter.cashReceiptPdfPreview,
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
