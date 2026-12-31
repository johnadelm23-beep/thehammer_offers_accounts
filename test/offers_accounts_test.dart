import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:thehammer_docs/features/accounts/domain/client_invoice.dart';
import 'package:thehammer_docs/features/cash_receipt/domain/entities/cash_receipt.dart';
import 'package:thehammer_docs/features/price_offer/domain/entities/price_offer.dart';

void main() {
  test('brand presets: THE HAMMER Italian and Fire Shield Chinese', () {
    expect(PriceOffer.brandPresets[0].$1, 'THE HAMMER');
    expect(PriceOffer.brandPresets[0].$4, 'إيطالي');
    expect(PriceOffer.brandPresets[1].$1, 'Fire Shield');
    expect(PriceOffer.brandPresets[1].$3, 'China');
    expect(PriceOffer.brandPresets[1].$4, 'صيني');
  });

  test('offer phones are the new numbers', () {
    expect(PriceOffer.defaultFooterPhone, contains('01014296300'));
    expect(PriceOffer.defaultFooterPhone, contains('01212597432'));
  });

  test('pumps + pipes + faucet test prices added into group total', () {
    final offer = PriceOffer(
      id: '1',
      qty: '1',
      unitPrice: '10000',
      capacityTestPrice: '1500',
      pipesTestPrice: '500',
      faucetTestPrice: '300',
    );
    expect(offer.testsTotal, 2300);
    expect(offer.totalPrice, 12300);
    expect(offer.subtotal, 12300);
    final decoded = PriceOffer.fromJson(
      jsonDecode(jsonEncode(offer.toJson())) as Map<String, dynamic>,
    );
    expect(decoded.capacityTestPrice, '1500');
    expect(decoded.pipesTestPrice, '500');
    expect(decoded.faucetTestPrice, '300');
    expect(decoded.totalPrice, 12300);
  });

  test('due date optional: reminder only when due/overdue and unsettled', () {
    final noDue = ClientInvoice(id: '1', clientName: 'أ', total: 100);
    expect(noDue.dueDate, isNull);
    expect(noDue.needsReminder, isFalse);
    final today = DateTime.now();
    final dueToday = ClientInvoice(
      id: '2',
      clientName: 'ب',
      total: 100,
      dueDate: today,
    );
    expect(dueToday.isDueToday, isTrue);
    expect(dueToday.needsReminder, isTrue);
    final overdue = dueToday.copyWith(
      dueDate: today.subtract(const Duration(days: 2)),
    );
    expect(overdue.isOverdue, isTrue);
    final cleared = overdue.copyWith(clearDueDate: true);
    expect(cleared.dueDate, isNull);
    final decoded = ClientInvoice.fromJson(
      jsonDecode(jsonEncode(dueToday.toJson())) as Map<String, dynamic>,
    );
    expect(decoded.dueDate?.day, today.day);
    final oldPayload = ClientInvoice.fromJson(
      jsonDecode(jsonEncode(noDue.toJson())) as Map<String, dynamic>,
    );
    expect(oldPayload.dueDate, isNull);
  });

  test('account: 10000 invoice, pay 1000, remaining 9000, history kept', () {
    var inv = ClientInvoice(id: 'a', clientName: 'عميل', total: 10000);
    expect(inv.remaining, 10000);
    inv = inv.addPayment(
      InvoicePayment(id: 'p1', amount: 1000, date: DateTime(2026, 12, 29)),
    )!;
    expect(inv.paidTotal, 1000);
    expect(inv.remaining, 9000);
    expect(inv.payments.length, 1);
    // Overpay rejected, zero rejected.
    expect(
      inv.addPayment(
        InvoicePayment(id: 'p2', amount: 9001, date: DateTime.now()),
      ),
      isNull,
    );
    expect(
      inv.addPayment(InvoicePayment(id: 'p3', amount: 0, date: DateTime.now())),
      isNull,
    );
    inv = inv.addPayment(
      InvoicePayment(id: 'p4', amount: 9000, date: DateTime.now()),
    )!;
    expect(inv.remaining, 0);
    expect(inv.isSettled, isTrue);
    final decoded = ClientInvoice.fromJson(
      jsonDecode(jsonEncode(inv.toJson())) as Map<String, dynamic>,
    );
    expect(decoded.payments.length, 2);
    expect(decoded.remaining, 0);
  });

  test('receipt carries account summary total/paid/remaining', () {
    final r = CashReceipt(
      id: 'r',
      receivedFrom: 'عميل',
      amount: '1000',
      invoiceTotal: 10000,
      remainingAfter: 9000,
    );
    expect(r.hasAccountSummary, isTrue);
    expect(r.formattedInvoiceTotal, contains('10'));
    final decoded = CashReceipt.fromJson(
      jsonDecode(jsonEncode(r.toJson())) as Map<String, dynamic>,
    );
    expect(decoded.invoiceTotal, 10000);
    expect(decoded.remainingAfter, 9000);
  });
}
