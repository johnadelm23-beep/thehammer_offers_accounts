import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:thehammer_docs/app/router/app_router.dart';
import 'package:thehammer_docs/app/theme/app_theme.dart';
import 'package:thehammer_docs/core/di/injection_container.dart';
import 'package:thehammer_docs/core/platform/browser_notification.dart';
import 'package:thehammer_docs/core/utils/validators.dart';
import 'package:thehammer_docs/core/widgets/app_card.dart';
import 'package:thehammer_docs/core/widgets/app_empty_state.dart';
import 'package:thehammer_docs/features/accounts/data/accounts_repository.dart';
import 'package:thehammer_docs/features/accounts/domain/client_invoice.dart';
import 'package:thehammer_docs/features/cash_receipt/domain/entities/cash_receipt.dart';

String _fmtDate(DateTime d) =>
    '${d.day.toString().padLeft(2, '0')} / ${d.month.toString().padLeft(2, '0')} / ${d.year}';

double? _parseMoney(String v) => double.tryParse(
  AppValidators.normalizeDigits(v.trim()).replaceAll(',', ''),
);

class AccountsScreen extends StatefulWidget {
  const AccountsScreen({super.key});
  @override
  State<AccountsScreen> createState() => _AccountsScreenState();
}

class _AccountsScreenState extends State<AccountsScreen> {
  List<ClientInvoice> _invoices = [];
  bool _loading = true;

  AccountsRepository get _repo => sl<AccountsRepository>();

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    List<ClientInvoice> list = [];
    try {
      list = await _repo.loadAll();
    } catch (_) {}
    if (mounted)
      setState(() {
        _invoices = list;
        _loading = false;
      });
  }

  Future<void> _createInvoice() async {
    final nameCtrl = TextEditingController();
    final totalCtrl = TextEditingController();
    final descCtrl = TextEditingController();
    DateTime? dueDate;
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: const Text('فاتورة عميل جديدة'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameCtrl,
                decoration: const InputDecoration(labelText: 'اسم العميل'),
              ),
              TextField(
                controller: totalCtrl,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: const InputDecoration(
                  labelText: 'إجمالي الفاتورة (جنيه)',
                ),
              ),
              TextField(
                controller: descCtrl,
                decoration: const InputDecoration(
                  labelText: 'البيان / وذلك نظير (اختياري)',
                ),
              ),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.notifications_outlined),
                title: Text(
                  dueDate == null
                      ? 'معاد الدفع (اختياري - للتذكير)'
                      : 'معاد الدفع: ${_fmtDate(dueDate!)}',
                ),
                trailing: dueDate == null
                    ? const Icon(Icons.calendar_month_outlined)
                    : IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () => setDialogState(() => dueDate = null),
                      ),
                onTap: () async {
                  final picked = await showDatePicker(
                    context: ctx,
                    initialDate: dueDate ?? DateTime.now(),
                    firstDate: DateTime(2020),
                    lastDate: DateTime(2100),
                  );
                  if (picked != null) {
                    setDialogState(() => dueDate = picked);
                  }
                },
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('إلغاء'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('حفظ الفاتورة'),
            ),
          ],
        ),
      ),
    );
    if (ok != true) return;
    final total = _parseMoney(totalCtrl.text);
    if (nameCtrl.text.trim().isEmpty || total == null || total <= 0) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('اكتب اسم العميل وإجمالي فاتورة صحيح')),
        );
      }
      return;
    }
    await _repo.save(
      ClientInvoice(
        id: DateTime.now().microsecondsSinceEpoch.toString(),
        clientName: nameCtrl.text.trim(),
        total: total,
        description: descCtrl.text.trim(),
        dueDate: dueDate,
      ),
    );
    await _load();
  }

  Future<void> _openInvoice(ClientInvoice invoice) async {
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => _InvoiceDetailsScreen(invoice: invoice, repo: _repo),
      ),
    );
    await _load();
  }

  @override
  Widget build(BuildContext context) {
    final totalRemaining = _invoices.fold<double>(0, (s, i) => s + i.remaining);
    return Scaffold(
      appBar: AppBar(title: const Text('الحسابات')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _createInvoice,
        icon: const Icon(Icons.add),
        label: const Text('فاتورة جديدة'),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: EdgeInsets.all(16.w),
              children: [
                AppCard(
                  backgroundColor: AppTheme.primaryColor,
                  borderColor: AppTheme.primaryColor,
                  child: Text(
                    'إجمالي المتبقي عند العملاء: ${totalRemaining.toStringAsFixed(totalRemaining % 1 == 0 ? 0 : 2)} جنيه',
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                      fontSize: 16,
                    ),
                  ),
                ),
                if (kIsWeb) ...[
                  SizedBox(height: 10.h),
                  OutlinedButton.icon(
                    onPressed: () async {
                      final granted =
                          await requestBrowserNotificationPermission();
                      if (!mounted) return;
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            granted
                                ? 'تمام، إشعارات المتصفح مفعلة وهتجيلك تنبيهات معاد الدفع'
                                : 'المتصفح رفض الإشعارات، التذكير هيظهر جوه التطبيق بس',
                          ),
                        ),
                      );
                    },
                    icon: const Icon(Icons.notifications_active_outlined),
                    label: const Text('تفعيل إشعارات معاد الدفع في المتصفح'),
                  ),
                ],
                SizedBox(height: 14.h),
                if (_invoices.isEmpty)
                  const AppCard(
                    child: AppEmptyState(
                      icon: Icons.account_balance_wallet_outlined,
                      title: 'لا توجد فواتير عملاء بعد',
                      subtitle:
                          'اضغط «فاتورة جديدة» وسجّل إجمالي فاتورة العميل، وبعدها سجّل كل دفعة وهيتخصم من المتبقي تلقائيًا',
                    ),
                  )
                else
                  for (final inv in _invoices)
                    Padding(
                      padding: EdgeInsets.only(bottom: 10.h),
                      child: AppCard(
                        onTap: () => _openInvoice(inv),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    inv.clientName,
                                    style: Theme.of(context)
                                        .textTheme
                                        .titleMedium
                                        ?.copyWith(
                                          fontWeight: FontWeight.w700,
                                          color: AppTheme.primaryColor,
                                        ),
                                  ),
                                ),
                                Chip(
                                  label: Text(
                                    inv.isSettled
                                        ? 'خالصة'
                                        : 'متبقي ${inv.formattedRemaining} جنيه',
                                  ),
                                ),
                              ],
                            ),
                            SizedBox(height: 6.h),
                            Text(
                              'الإجمالي: ${inv.formattedTotal} جنيه  •  المسدد: ${inv.formattedPaid} جنيه  •  دفعات: ${inv.payments.length}',
                              style: Theme.of(context).textTheme.bodySmall
                                  ?.copyWith(color: AppTheme.textSecondary),
                            ),
                            if (inv.dueDate != null && !inv.isSettled)
                              Padding(
                                padding: EdgeInsets.only(top: 4.h),
                                child: Text(
                                  inv.isOverdue
                                      ? '⚠ معاد الدفع فات من ${-(inv.daysUntilDue ?? 0)} يوم (${_fmtDate(inv.dueDate!)})'
                                      : inv.isDueToday
                                      ? '🔔 معاد الدفع النهاردة (${_fmtDate(inv.dueDate!)})'
                                      : 'معاد الدفع: ${_fmtDate(inv.dueDate!)} (بعد ${inv.daysUntilDue} يوم)',
                                  style: TextStyle(
                                    fontWeight: FontWeight.w700,
                                    color: inv.needsReminder
                                        ? Colors.red
                                        : AppTheme.textSecondary,
                                  ),
                                ),
                              ),
                            if (inv.description.isNotEmpty)
                              Text(
                                inv.description,
                                style: Theme.of(context).textTheme.bodySmall
                                    ?.copyWith(color: AppTheme.textSecondary),
                              ),
                          ],
                        ),
                      ),
                    ),
                SizedBox(height: 70.h),
              ],
            ),
    );
  }
}

class _InvoiceDetailsScreen extends StatefulWidget {
  const _InvoiceDetailsScreen({required this.invoice, required this.repo});
  final ClientInvoice invoice;
  final AccountsRepository repo;
  @override
  State<_InvoiceDetailsScreen> createState() => _InvoiceDetailsScreenState();
}

class _InvoiceDetailsScreenState extends State<_InvoiceDetailsScreen> {
  late ClientInvoice _invoice;
  @override
  void initState() {
    super.initState();
    _invoice = widget.invoice;
  }

  Future<void> _setDueDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _invoice.dueDate ?? DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (picked == null) return;
    final updated = _invoice.copyWith(dueDate: picked);
    await widget.repo.save(updated);
    if (mounted) setState(() => _invoice = updated);
  }

  Future<void> _clearDueDate() async {
    final updated = _invoice.copyWith(clearDueDate: true);
    await widget.repo.save(updated);
    if (mounted) setState(() => _invoice = updated);
  }

  Future<void> _addPayment() async {
    final amountCtrl = TextEditingController();
    final noteCtrl = TextEditingController();
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('تسجيل دفعة - ${_invoice.clientName}'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('المتبقي حاليًا: ${_invoice.formattedRemaining} جنيه'),
            TextField(
              controller: amountCtrl,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              decoration: const InputDecoration(
                labelText: 'المبلغ المسدد الآن (جنيه)',
              ),
            ),
            TextField(
              controller: noteCtrl,
              decoration: const InputDecoration(labelText: 'ملاحظة (اختياري)'),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('إلغاء'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('تسجيل وخصم'),
          ),
        ],
      ),
    );
    if (ok != true) return;
    final amount = _parseMoney(amountCtrl.text);
    if (amount == null) return;
    final payment = InvoicePayment(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      amount: amount,
      date: DateTime.now(),
      note: noteCtrl.text.trim(),
    );
    final updated = _invoice.addPayment(payment);
    if (updated == null) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('المبلغ لازم يكون أكبر من صفر ومش أكبر من المتبقي'),
          ),
        );
      }
      return;
    }
    await widget.repo.save(updated);
    setState(() => _invoice = updated);
    if (!mounted) return;
    // Generate the new receipt showing total / paid now / remaining.
    final receipt = CashReceipt(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      receivedFrom: _invoice.clientName,
      amount: amount.toStringAsFixed(amount % 1 == 0 ? 0 : 2),
      purpose: _invoice.description.isEmpty
          ? 'سداد دفعة من فاتورة العميل'
          : _invoice.description,
      invoiceTotal: _invoice.total,
      remainingAfter: _invoice.remaining,
    );
    await Navigator.of(
      context,
    ).pushNamed(AppRouter.cashReceiptForm, arguments: receipt);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('حساب ${_invoice.clientName}')),
      floatingActionButton: _invoice.isSettled
          ? null
          : FloatingActionButton.extended(
              onPressed: _addPayment,
              icon: const Icon(Icons.payments_outlined),
              label: const Text('تسجيل دفعة'),
            ),
      body: ListView(
        padding: EdgeInsets.all(16.w),
        children: [
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('إجمالي الفاتورة: ${_invoice.formattedTotal} جنيه'),
                Text('إجمالي المسدد: ${_invoice.formattedPaid} جنيه'),
                Text(
                  'المتبقي: ${_invoice.formattedRemaining} جنيه',
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 16,
                  ),
                ),
                if (_invoice.description.isNotEmpty)
                  Text('البيان: ${_invoice.description}'),
                SizedBox(height: 8.h),
                Row(
                  children: [
                    const Icon(Icons.notifications_outlined, size: 20),
                    SizedBox(width: 6.w),
                    Expanded(
                      child: Text(
                        _invoice.dueDate == null
                            ? 'معاد الدفع: مش متحدد'
                            : 'معاد الدفع: ${_fmtDate(_invoice.dueDate!)}${_invoice.isOverdue
                                  ? ' (فات)'
                                  : _invoice.isDueToday
                                  ? ' (النهاردة)'
                                  : ''}',
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          color: _invoice.needsReminder ? Colors.red : null,
                        ),
                      ),
                    ),
                    TextButton(
                      onPressed: _setDueDate,
                      child: Text(
                        _invoice.dueDate == null ? 'تحديد معاد' : 'تغيير',
                      ),
                    ),
                    if (_invoice.dueDate != null)
                      TextButton(
                        onPressed: _clearDueDate,
                        child: const Text('إلغاء المعاد'),
                      ),
                  ],
                ),
              ],
            ),
          ),
          SizedBox(height: 14.h),
          Text(
            'سجل الدفعات',
            style: Theme.of(
              context,
            ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
          ),
          SizedBox(height: 8.h),
          if (_invoice.payments.isEmpty)
            const AppCard(child: Text('لسه مفيش دفعات مسجلة'))
          else
            for (final p in _invoice.payments.reversed)
              Padding(
                padding: EdgeInsets.only(bottom: 8.h),
                child: AppCard(
                  child: Row(
                    children: [
                      const Icon(Icons.receipt_long_outlined),
                      SizedBox(width: 10.w),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '${p.formattedAmount} جنيه',
                              style: const TextStyle(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            Text(
                              _fmtDate(p.date) +
                                  (p.note.isEmpty ? '' : ' - ${p.note}'),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          SizedBox(height: 70.h),
        ],
      ),
    );
  }
}
