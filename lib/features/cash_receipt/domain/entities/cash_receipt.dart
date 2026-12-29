import 'package:equatable/equatable.dart';
import 'package:thehammer_docs/core/utils/amount_in_words.dart';
import 'package:thehammer_docs/core/utils/validators.dart';

/// How the money was received, as printed on the paper receipt:
/// «نقدًا / شيك رقم ... على بنك ... بتاريخ ...».
enum CashReceiptPaymentMethod { cash, cheque }

/// Cash receipt (إيصال استلام نقدية) matching the printed company
/// receipt book: جنيه/قرش amount boxes, receipt number, received-from,
/// amount in Arabic words (auto-generated from the numeric amount),
/// cash/cheque details, purpose, date, and receiver signature line.
class CashReceipt extends Equatable {
  CashReceipt({
    required this.id,
    this.receiptNumber = '',
    this.receivedFrom = '',
    this.amount = '',
    this.paymentMethod = CashReceiptPaymentMethod.cash,
    this.chequeNumber = '',
    this.bankName = '',
    this.chequeDate = '',
    this.purpose = '',
    String? date,
    this.receiverName = '',
    this.invoiceTotal = 0,
    this.remainingAfter = 0,
    DateTime? createdAt,
  }) : date = date ?? _today(),
       createdAt = createdAt ?? DateTime.now();

  static String _today() {
    final now = DateTime.now();
    String two(int v) => v.toString().padLeft(2, '0');
    return '${two(now.day)} / ${two(now.month)} / ${now.year}';
  }

  final String id;
  final String receiptNumber;

  /// استلمنا من السادة / اسم المستلم منه.
  final String receivedFrom;

  /// Numeric amount in EGP, as typed (Arabic-Indic digits allowed).
  final String amount;
  final CashReceiptPaymentMethod paymentMethod;
  final String chequeNumber;
  final String bankName;
  final String chequeDate;

  /// وذلك نظير.
  final String purpose;

  /// تحريرًا في.
  final String date;

  /// المستلم (اللي بيوقع).
  final String receiverName;
  final double invoiceTotal;
  final double remainingAfter;
  bool get hasAccountSummary => invoiceTotal > 0;
  String get formattedInvoiceTotal => AmountInWords.formatMoney(invoiceTotal);
  String get formattedRemainingAfter =>
      AmountInWords.formatMoney(remainingAfter);
  final DateTime createdAt;

  bool get isCheque => paymentMethod == CashReceiptPaymentMethod.cheque;

  double get amountValue =>
      double.tryParse(
        AppValidators.normalizeDigits(amount.trim()).replaceAll(',', ''),
      ) ??
      0;

  /// Whole pounds for the جنيه box.
  int get poundsPart => (amountValue * 100).round() ~/ 100;

  /// Piasters (0-99) for the قرش box.
  int get piastersPart => (amountValue * 100).round() % 100;

  String get formattedAmount => AmountInWords.formatMoney(amountValue);

  /// مبلغ وقدره, auto-generated: «فقط ... جنيه مصري لا غير».
  String get amountInWords => AmountInWords.egpInWords(amountValue);

  CashReceipt copyWith({
    String? id,
    String? receiptNumber,
    String? receivedFrom,
    String? amount,
    CashReceiptPaymentMethod? paymentMethod,
    String? chequeNumber,
    String? bankName,
    String? chequeDate,
    String? purpose,
    String? date,
    String? receiverName,
    double? invoiceTotal,
    double? remainingAfter,
    DateTime? createdAt,
  }) {
    return CashReceipt(
      id: id ?? this.id,
      receiptNumber: receiptNumber ?? this.receiptNumber,
      receivedFrom: receivedFrom ?? this.receivedFrom,
      amount: amount ?? this.amount,
      paymentMethod: paymentMethod ?? this.paymentMethod,
      chequeNumber: chequeNumber ?? this.chequeNumber,
      bankName: bankName ?? this.bankName,
      chequeDate: chequeDate ?? this.chequeDate,
      purpose: purpose ?? this.purpose,
      date: date ?? this.date,
      receiverName: receiverName ?? this.receiverName,
      invoiceTotal: invoiceTotal ?? this.invoiceTotal,
      remainingAfter: remainingAfter ?? this.remainingAfter,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'receiptNumber': receiptNumber,
    'receivedFrom': receivedFrom,
    'amount': amount,
    'paymentMethod': paymentMethod.name,
    'chequeNumber': chequeNumber,
    'bankName': bankName,
    'chequeDate': chequeDate,
    'purpose': purpose,
    'date': date,
    'receiverName': receiverName,
    'invoiceTotal': invoiceTotal,
    'remainingAfter': remainingAfter,
    'createdAt': createdAt.toIso8601String(),
  };

  factory CashReceipt.fromJson(Map<String, dynamic> json) {
    return CashReceipt(
      id: json['id'] as String? ?? '',
      receiptNumber: json['receiptNumber'] as String? ?? '',
      receivedFrom: json['receivedFrom'] as String? ?? '',
      amount: json['amount'] as String? ?? '',
      paymentMethod: json['paymentMethod'] == 'cheque'
          ? CashReceiptPaymentMethod.cheque
          : CashReceiptPaymentMethod.cash,
      chequeNumber: json['chequeNumber'] as String? ?? '',
      bankName: json['bankName'] as String? ?? '',
      chequeDate: json['chequeDate'] as String? ?? '',
      purpose: json['purpose'] as String? ?? '',
      date: json['date'] as String? ?? '',
      receiverName: json['receiverName'] as String? ?? '',
      invoiceTotal: (json['invoiceTotal'] as num?)?.toDouble() ?? 0,
      remainingAfter: (json['remainingAfter'] as num?)?.toDouble() ?? 0,
      createdAt:
          DateTime.tryParse(json['createdAt'] as String? ?? '') ??
          DateTime.now(),
    );
  }

  @override
  List<Object?> get props => [
    id,
    receiptNumber,
    receivedFrom,
    amount,
    paymentMethod,
    chequeNumber,
    bankName,
    chequeDate,
    purpose,
    date,
    receiverName,
    invoiceTotal,
    remainingAfter,
    createdAt,
  ];
}
