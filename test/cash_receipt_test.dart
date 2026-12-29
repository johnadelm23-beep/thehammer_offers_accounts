import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:thehammer_docs/core/constants/app_constants.dart';
import 'package:thehammer_docs/features/cash_receipt/domain/entities/cash_receipt.dart';
import 'package:thehammer_docs/features/cash_receipt/presentation/cubit/cash_receipt_form_cubit.dart';
import 'package:thehammer_docs/features/documents_history/domain/entities/document_record.dart';
import 'package:thehammer_docs/features/documents_history/domain/repositories/document_history_repository.dart';
import 'package:thehammer_docs/features/settings/domain/entities/app_settings.dart';
import 'package:thehammer_docs/features/settings/domain/repositories/settings_repository.dart';
import 'package:thehammer_docs/services/document_generator/cash_receipt_pdf_generator.dart';
import 'package:thehammer_docs/services/document_generator/document_generator.dart';
import 'package:thehammer_docs/services/file_service/pdf_file_service.dart';

class _InMemorySettingsRepo implements SettingsRepository {
  AppSettings _current = AppSettings.initial;
  @override
  Future<AppSettings> loadSettings() async => _current;
  @override
  Future<void> saveSettings(AppSettings settings) async => _current = settings;
  @override
  Future<AppSettings> resetToDefaults() async => _current = AppSettings.initial;
}

class _InMemoryHistoryRepo implements DocumentHistoryRepository {
  final Map<String, DocumentRecord> _store = {};
  @override
  Future<void> saveDocument(DocumentRecord record) async =>
      _store[record.id] = record;
  @override
  Future<List<DocumentRecord>> getDocuments({
    String query = '',
    DocumentDateFilter dateFilter = DocumentDateFilter.all,
  }) async => _store.values.toList();
  @override
  Future<List<DocumentRecord>> getRecentDocuments({int limit = 5}) async =>
      _store.values.take(limit).toList();
  @override
  Future<DocumentsStats> getStats() async =>
      DocumentsStats(totalCount: _store.length, thisMonthCount: _store.length);
  @override
  Future<DocumentRecord?> getById(String id) async => _store[id];
  @override
  Future<void> deleteDocument(DocumentRecord record) async =>
      _store.remove(record.id);
}

class _FakeGenerator implements DocumentGenerator<CashReceipt> {
  @override
  Future<Uint8List> generatePdf(CashReceipt input) async =>
      Uint8List.fromList([37, 80, 68, 70]);
}

CashReceipt _sample() => CashReceipt(
  id: 'receipt-1',
  receiptNumber: '001006',
  receivedFrom: 'شركة التعاون للبترول',
  amount: '200000',
  purpose: 'دفعة مقدمة عن مشروع اختبار',
  date: '24 / 12 / 2026',
  receiverName: 'مستلم الاختبار',
  createdAt: DateTime(2026, 12, 24),
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('CashReceipt', () {
    test('amount boxes and words are generated from the amount', () {
      final receipt = _sample();
      expect(receipt.poundsPart, 200000);
      expect(receipt.piastersPart, 0);
      expect(receipt.formattedAmount, '200,000');
      expect(receipt.amountInWords, contains('مائتان'));
      expect(receipt.amountInWords, contains('لا غير'));

      final withPiasters = _sample().copyWith(amount: '١٥٠٠.٥٠');
      expect(withPiasters.poundsPart, 1500);
      expect(withPiasters.piastersPart, 50);
      expect(withPiasters.amountInWords, contains('قرشاً'));
    });

    test('JSON round-trip and record decoding (cash and cheque)', () {
      for (final receipt in [
        _sample(),
        _sample().copyWith(
          paymentMethod: CashReceiptPaymentMethod.cheque,
          chequeNumber: '12345',
          bankName: 'بنك الاختبار',
          chequeDate: '01 / 01 / 2027',
        ),
      ]) {
        final decoded = CashReceipt.fromJson(
          jsonDecode(jsonEncode(receipt.toJson())) as Map<String, dynamic>,
        );
        expect(decoded, receipt);
        final record = DocumentRecord(
          id: receipt.id,
          documentType: AppConstants.cashReceiptDocType,
          projectName: receipt.receivedFrom,
          ownerName: receipt.receiverName,
          requestingEntity: 'إيصال رقم 001006',
          createdAt: receipt.createdAt,
          pdfPath: '',
          payloadJson: jsonEncode(receipt.toJson()),
        );
        expect(record.isCashReceipt, isTrue);
        expect(record.documentTitle, AppConstants.cashReceiptDocTitle);
        expect(record.decodeCashReceipt(), receipt);
        expect(record.decodePriceOffer(), isNull);
      }
    });
  });

  group('CashReceiptFormCubit', () {
    CashReceiptFormCubit cubitWith(
      CashReceipt receipt, {
      DocumentHistoryRepository? history,
    }) {
      return CashReceiptFormCubit(
        pdfGenerator: _FakeGenerator(),
        settingsRepository: _InMemorySettingsRepo(),
        historyRepository: history ?? _InMemoryHistoryRepo(),
        fileService: PdfFileService(),
        initialReceipt: receipt,
      );
    }

    test('validation requires received-from, amount, purpose, receiver', () {
      final cubit = cubitWith(CashReceipt(id: 'x'));
      expect(cubit.validateReceipt(), contains('استلمنا من'));
      cubit.updateReceipt(receivedFrom: 'شركة');
      expect(cubit.validateReceipt(), contains('المبلغ'));
      cubit.updateReceipt(amount: '0');
      expect(cubit.validateReceipt(), contains('المبلغ'));
      cubit.updateReceipt(amount: '5000');
      expect(cubit.validateReceipt(), contains('نظير'));
      cubit.updateReceipt(purpose: 'دفعة');
      expect(cubit.validateReceipt(), contains('المستلم'));
      cubit.updateReceipt(receiverName: 'فلان');
      expect(cubit.validateReceipt(), isNull);
      cubit.close();
    });

    test('cheque payment requires cheque number and bank', () {
      final cubit = cubitWith(_sample());
      cubit.updateReceipt(paymentMethod: CashReceiptPaymentMethod.cheque);
      expect(cubit.validateReceipt(), contains('الشيك'));
      cubit.updateReceipt(chequeNumber: '999');
      expect(cubit.validateReceipt(), contains('البنك'));
      cubit.updateReceipt(bankName: 'بنك');
      expect(cubit.validateReceipt(), isNull);
      // Back to cash: cheque fields no longer block.
      cubit.updateReceipt(
        paymentMethod: CashReceiptPaymentMethod.cash,
        chequeNumber: '',
        bankName: '',
      );
      expect(cubit.validateReceipt(), isNull);
      cubit.close();
    });

    test(
      'save stores cash_receipt record searchable by received-from',
      () async {
        final history = _InMemoryHistoryRepo();
        final tempDir = await Directory.systemTemp.createTemp('receipt_test');
        addTearDown(() => tempDir.delete(recursive: true));
        final cubit = CashReceiptFormCubit(
          pdfGenerator: _FakeGenerator(),
          settingsRepository: _InMemorySettingsRepo(),
          historyRepository: history,
          fileService: PdfFileService(
            documentsDirectoryProvider: () async => tempDir,
          ),
          initialReceipt: _sample(),
        );
        expect(await cubit.generatePreviewPdf(), isTrue);
        final saved = await cubit.saveGeneratedDocument();
        expect(saved, isNotNull);
        expect(saved!.documentType, AppConstants.cashReceiptDocType);
        expect(saved.projectName, 'شركة التعاون للبترول');
        expect(saved.decodeCashReceipt()!.amountValue, 200000);
        await cubit.close();
      },
    );
  });

  group('CashReceiptPdfGenerator', () {
    test('generates a one-page official PDF (cash)', () async {
      final bytes = await CashReceiptPdfGenerator().generatePdf(_sample());
      expect(bytes.length, greaterThan(5000));
      expect(String.fromCharCodes(bytes.take(4)), '%PDF');
    });

    test('generates a PDF for cheque payment with piasters', () async {
      final bytes = await CashReceiptPdfGenerator().generatePdf(
        _sample().copyWith(
          amount: '1500.50',
          paymentMethod: CashReceiptPaymentMethod.cheque,
          chequeNumber: '12345',
          bankName: 'بنك الاختبار',
          chequeDate: '01 / 01 / 2027',
        ),
      );
      expect(bytes.length, greaterThan(5000));
      expect(String.fromCharCodes(bytes.take(4)), '%PDF');
    });
  });
}
