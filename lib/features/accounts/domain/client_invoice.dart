import 'package:equatable/equatable.dart';
import 'package:thehammer_docs/core/utils/amount_in_words.dart';

class InvoicePayment extends Equatable {
  const InvoicePayment({
    required this.id,
    required this.amount,
    required this.date,
    this.note = '',
  });
  final String id;
  final double amount;
  final DateTime date;
  final String note;
  String get formattedAmount => AmountInWords.formatMoney(amount);
  Map<String, dynamic> toJson() => {
    'id': id,
    'amount': amount,
    'date': date.toIso8601String(),
    'note': note,
  };
  factory InvoicePayment.fromJson(Map<String, dynamic> j) => InvoicePayment(
    id: j['id'] as String? ?? '',
    amount: (j['amount'] as num?)?.toDouble() ?? 0,
    date: DateTime.tryParse(j['date'] as String? ?? '') ?? DateTime.now(),
    note: j['note'] as String? ?? '',
  );
  @override
  List<Object?> get props => [id, amount, date, note];
}

/// Client account invoice: total, payments recorded over time, remaining.
class ClientInvoice extends Equatable {
  ClientInvoice({
    required this.id,
    required this.clientName,
    required this.total,
    this.description = '',
    List<InvoicePayment>? payments,
    DateTime? createdAt,
  }) : payments = payments ?? const [],
       createdAt = createdAt ?? DateTime.now();
  final String id;
  final String clientName;
  final double total;
  final String description;
  final List<InvoicePayment> payments;
  final DateTime createdAt;

  double get paidTotal => payments.fold(0, (s, p) => s + p.amount);
  double get remaining => (total - paidTotal).clamp(0, double.infinity);
  bool get isSettled => remaining <= 0;
  String get formattedTotal => AmountInWords.formatMoney(total);
  String get formattedPaid => AmountInWords.formatMoney(paidTotal);
  String get formattedRemaining => AmountInWords.formatMoney(remaining);

  /// Returns invoice with [payment] deducted, or null if invalid/overpay.
  ClientInvoice? addPayment(InvoicePayment payment) {
    if (payment.amount <= 0 || payment.amount > remaining) return null;
    return copyWith(payments: [...payments, payment]);
  }

  ClientInvoice copyWith({List<InvoicePayment>? payments}) => ClientInvoice(
    id: id,
    clientName: clientName,
    total: total,
    description: description,
    payments: payments ?? this.payments,
    createdAt: createdAt,
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'clientName': clientName,
    'total': total,
    'description': description,
    'payments': payments.map((p) => p.toJson()).toList(),
    'createdAt': createdAt.toIso8601String(),
  };
  factory ClientInvoice.fromJson(Map<String, dynamic> j) => ClientInvoice(
    id: j['id'] as String? ?? '',
    clientName: j['clientName'] as String? ?? '',
    total: (j['total'] as num?)?.toDouble() ?? 0,
    description: j['description'] as String? ?? '',
    payments: ((j['payments'] as List?) ?? [])
        .whereType<Map<String, dynamic>>()
        .map(InvoicePayment.fromJson)
        .toList(),
    createdAt:
        DateTime.tryParse(j['createdAt'] as String? ?? '') ?? DateTime.now(),
  );
  @override
  List<Object?> get props => [
    id,
    clientName,
    total,
    description,
    payments,
    createdAt,
  ];
}
