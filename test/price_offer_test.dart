import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:thehammer_docs/core/constants/app_constants.dart';
import 'package:thehammer_docs/core/utils/amount_in_words.dart';
import 'package:thehammer_docs/features/documents_history/domain/entities/document_record.dart';
import 'package:thehammer_docs/features/documents_history/domain/repositories/document_history_repository.dart';
import 'package:thehammer_docs/features/price_offer/domain/entities/price_offer.dart';
import 'package:thehammer_docs/features/price_offer/presentation/cubit/price_offer_form_cubit.dart';
import 'package:thehammer_docs/features/settings/domain/entities/app_settings.dart';
import 'package:thehammer_docs/features/settings/domain/repositories/settings_repository.dart';
import 'package:thehammer_docs/services/document_generator/document_generator.dart';
import 'package:thehammer_docs/services/document_generator/price_offer_pdf_generator.dart';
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

class _FakeGenerator implements DocumentGenerator<PriceOffer> {
  @override
  Future<Uint8List> generatePdf(PriceOffer input) async =>
      Uint8List.fromList([37, 80, 68, 70]);
}

PriceOffer _sample() => PriceOffer(
  id: 'offer-1',
  date: '17 / 12 / 2026',
  offerNumber: '001',
  project: 'مشروع اختبار',
  attn: 'مهندس الاختبار',
  qty: '2',
  unitPrice: '450000',
  createdAt: DateTime(2026, 12, 17),
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('AmountInWords', () {
    test('integer words', () {
      expect(AmountInWords.integerToArabic(0), 'صفر');
      expect(AmountInWords.integerToArabic(5), 'خمسة');
      expect(AmountInWords.integerToArabic(21), 'واحد وعشرون');
      expect(AmountInWords.integerToArabic(115), 'مائة وخمسة عشر');
      expect(AmountInWords.integerToArabic(1000), 'ألف');
      expect(AmountInWords.integerToArabic(2000), 'ألفان');
      expect(AmountInWords.integerToArabic(5000), 'خمسة آلاف');
      expect(AmountInWords.integerToArabic(1250), 'ألف ومائتان وخمسون');
      expect(AmountInWords.integerToArabic(100000), 'مائة ألفاً');
      expect(AmountInWords.integerToArabic(900000), 'تسعمائة ألفاً');
      expect(AmountInWords.integerToArabic(1000000), 'مليون');
      expect(AmountInWords.integerToArabic(2500000), 'مليونان وخمسمائة ألفاً');
    });

    test('EGP phrase with and without piasters', () {
      expect(
        AmountInWords.egpInWords(900000),
        'فقط تسعمائة ألفاً جنيه مصري لا غير',
      );
      expect(
        AmountInWords.egpInWords(1500.50),
        'فقط ألف وخمسمائة جنيه مصري وخمسون قرشاً لا غير',
      );
      expect(AmountInWords.egpInWords(0), 'فقط صفر جنيه مصري لا غير');
    });

    test('money formatting', () {
      expect(AmountInWords.formatMoney(900000), '900,000');
      expect(AmountInWords.formatMoney(1234.5), '1,234.50');
      expect(AmountInWords.formatMoney(0), '0');
    });
  });

  group('PriceOffer totals', () {
    test('total = qty x unit price, subtotal matches', () {
      final offer = _sample();
      expect(offer.totalPrice, 900000);
      expect(offer.subtotal, 900000);
      expect(offer.formattedTotal, '900,000');
      expect(offer.formattedUnitPrice, '450,000');
      expect(offer.subtotalInWords, contains('تسعمائة'));
    });

    test('decimal qty and Arabic-Indic digits', () {
      final offer = _sample().copyWith(qty: '١.٥', unitPrice: '1000');
      expect(offer.totalPrice, 1500);
    });

    test('JSON round-trip and record decoding', () {
      final offer = _sample();
      final decoded = PriceOffer.fromJson(
        jsonDecode(jsonEncode(offer.toJson())) as Map<String, dynamic>,
      );
      expect(decoded, offer);
      final record = DocumentRecord(
        id: offer.id,
        documentType: AppConstants.priceOfferDocType,
        projectName: offer.project,
        ownerName: offer.attn,
        requestingEntity: 'عرض رقم 001',
        createdAt: offer.createdAt,
        pdfPath: '',
        payloadJson: jsonEncode(offer.toJson()),
      );
      expect(record.isPriceOffer, isTrue);
      expect(record.documentTitle, AppConstants.priceOfferDocTitle);
      expect(record.decodePriceOffer(), offer);
      expect(record.decodeFirePumpRequest(), isNull);
      expect(record.decodeAuthorizationCertificate(), isNull);
    });

    test('defaults match template subject/unit/footer', () {
      final offer = PriceOffer(id: 'x');
      expect(offer.subject, PriceOffer.defaultSubject);
      expect(offer.unit, 'Set');
      expect(offer.qty, '1');
      expect(offer.language, 'ar');
      expect(offer.itemDescription, contains('250 جالون/دقيقة'));
      expect(offer.itemDescription, isNot(contains('Main Electric Pump')));
      expect(offer.footerPhone, PriceOffer.defaultFooterPhone);
    });
  });

  group('PriceOffer specs generation', () {
    test('defaults generate exactly the template description/subject', () {
      expect(
        PriceOffer.generatedItemDescription(
          capacityGpm: '250',
          pressureBar: '8',
          electricMotorHp: '40',
          dieselEngineHp: '58',
          jockeyPumpHp: '3',
        ),
        PriceOffer.defaultItemDescription,
      );
      expect(
        PriceOffer.generatedSubject(capacityGpm: '250', pressureBar: '8'),
        PriceOffer.defaultSubject,
      );
      final offer = PriceOffer(id: 'x');
      expect(offer.capacityGpm, '250');
      expect(offer.pressureBar, '8');
      expect(offer.electricMotorHp, '40');
      expect(offer.dieselEngineHp, '58');
      expect(offer.jockeyPumpHp, '3');
    });

    test('specs substituted in every English and Arabic place', () {
      final descEn = PriceOffer.generatedItemDescription(
        capacityGpm: '500',
        pressureBar: '10',
        electricMotorHp: '75',
        dieselEngineHp: '110',
        jockeyPumpHp: '5',
        language: 'en',
      );
      final desc = PriceOffer.generatedItemDescription(
        capacityGpm: '500',
        pressureBar: '10',
        electricMotorHp: '75',
        dieselEngineHp: '110',
        jockeyPumpHp: '5',
      );
      expect(descEn, isNot(contains('طلمبة')));
      expect(desc, isNot(contains('Main Electric Pump')));
      expect(descEn, contains('FIRE PUMP SET — 500 GPM @ 10 BAR'));
      expect(
        descEn,
        contains(
          'Main Electric Pump: THE HAMMER Centrifugal Fire Pump (Italy), '
          '500 GPM @ 10 Bar, coupled with THE HAMMER Electric Motor '
          '(Italy), 75 HP',
        ),
      );
      expect(
        descEn,
        contains(
          'Standby Diesel Pump: THE HAMMER Centrifugal Fire Pump (Italy), '
          '500 GPM @ 10 Bar, coupled with THE HAMMER Diesel Engine '
          '(Italy), 110 HP',
        ),
      );
      expect(
        descEn,
        contains('Jockey Pump: Vertical Multistage Jockey Pump (Italy), 5 HP.'),
      );
      expect(desc, contains('قدرة 500 جالون/دقيقة عند ضغط 10 بار'));
      expect(desc, contains('محرك ديزل إيطالي THE HAMMER قدرة 110 حصان'));
      expect(desc, contains('محرك كهرباء إيطالي THE HAMMER قدرة 75 حصان'));
      expect(desc, contains('طلمبة جوكي تعويضية رأسية إيطالي قدرة 5 حصان'));
      expect(desc, isNot(contains('250')));
      expect(descEn, isNot(contains('58')));
      // Fixed template lines stay untouched.
      expect(desc, contains('هيدرات السحب والطرد من المواسير السيملس جدول 40'));
    });

    test('decimal and Arabic-Indic spec values are formatted', () {
      expect(PriceOffer.formatSpecValue('8.0'), '8');
      expect(PriceOffer.formatSpecValue('8.50'), '8.5');
      expect(PriceOffer.formatSpecValue('٥٠٠'), '500');
      expect(
        PriceOffer.generatedSubject(
          capacityGpm: '500',
          pressureBar: '10.0',
          language: 'en',
        ),
        'SUPPLY FIRE FIGHTING PUMP SET 500 GPM @ 10 BAR',
      );
      expect(
        PriceOffer.generatedSubject(capacityGpm: '500', pressureBar: '10'),
        'توريد مجموعة طلمبات إطفاء حريق 500 جالون/دقيقة عند ضغط 10 بار',
      );
    });

    test('old payload without spec fields loads with defaults', () {
      final oldJson = _sample().toJson()
        ..remove('capacityGpm')
        ..remove('pressureBar')
        ..remove('electricMotorHp')
        ..remove('dieselEngineHp')
        ..remove('jockeyPumpHp');
      final decoded = PriceOffer.fromJson(oldJson);
      expect(decoded.capacityGpm, '250');
      expect(decoded.pressureBar, '8');
      expect(decoded.electricMotorHp, '40');
      expect(decoded.dieselEngineHp, '58');
      expect(decoded.jockeyPumpHp, '3');
      expect(decoded.itemDescription, _sample().itemDescription);
    });

    test('spec fields persist in JSON round-trip (duplicate-as-new)', () {
      final offer = _sample().copyWith(
        capacityGpm: '750',
        pressureBar: '12',
        electricMotorHp: '100',
        dieselEngineHp: '150',
        jockeyPumpHp: '7.5',
      );
      final decoded = PriceOffer.fromJson(
        jsonDecode(jsonEncode(offer.toJson())) as Map<String, dynamic>,
      );
      expect(decoded, offer);
    });
  });

  group('PriceOffer subject specs parsing', () {
    test('parses capacity/pressure variants', () {
      for (final (subject, gpm, bar) in [
        ('SUPPLY FIRE FIGHTING PUMP SET 1000 GPM @ 10 BAR', '1000', '10'),
        ('1000 GPM and 10 bar', '1000', '10'),
        ('1000GPM@10Bar', '1000', '10'),
        ('عرض ٧٥٠ GPM @ ١٢ BAR', '750', '12'),
        ('500.5 GPM @ 8.5 BAR', '500.5', '8.5'),
        ('500 GPM @ ١٠٫٥ BAR', '500', '10.5'),
        ('Pump set 250 gpm @ 8.0 bar please', '250', '8'),
      ]) {
        final parsed = PriceOffer.parseSubjectSpecs(subject);
        expect(parsed, isNotNull, reason: subject);
        expect(parsed!.capacityGpm, gpm, reason: subject);
        expect(parsed.pressureBar, bar, reason: subject);
      }
    });

    test('no pattern or non-positive values return null', () {
      expect(PriceOffer.parseSubjectSpecs('موضوع يدوي'), isNull);
      expect(PriceOffer.parseSubjectSpecs('1000 GPM only'), isNull);
      expect(PriceOffer.parseSubjectSpecs('10 BAR only'), isNull);
      expect(PriceOffer.parseSubjectSpecs('0 GPM @ 10 BAR'), isNull);
      expect(PriceOffer.parseSubjectSpecs('1000 GPM @ 0 BAR'), isNull);
      expect(PriceOffer.parseSubjectSpecs(''), isNull);
    });

    test('replaceSubjectSpecs rewrites numbers, keeps wording', () {
      expect(
        PriceOffer.replaceSubjectSpecs(
          '1000 GPM and 10 bar',
          capacityGpm: '500',
          pressureBar: '12',
        ),
        '500 GPM and 12 bar',
      );
      expect(
        PriceOffer.replaceSubjectSpecs(
          PriceOffer.defaultSubject,
          capacityGpm: '1000',
          pressureBar: '10',
        ),
        'توريد مجموعة طلمبات إطفاء حريق 1000 جالون/دقيقة عند ضغط 10 بار',
      );
      expect(
        PriceOffer.replaceSubjectSpecs(
          'موضوع يدوي',
          capacityGpm: '500',
          pressureBar: '12',
        ),
        'موضوع يدوي',
      );
    });
  });

  group('PriceOfferFormCubit', () {
    test('validation requires project and unit price', () {
      final cubit = PriceOfferFormCubit(
        pdfGenerator: _FakeGenerator(),
        settingsRepository: _InMemorySettingsRepo(),
        historyRepository: _InMemoryHistoryRepo(),
        fileService: PdfFileService(),
        initialOffer: PriceOffer(id: 'x'),
      );
      expect(cubit.validateOffer(), contains('المشروع'));
      cubit.updateOffer(project: 'مشروع');
      expect(cubit.validateOffer(), contains('سعر الوحدة'));
      cubit.updateOffer(unitPrice: '100');
      expect(cubit.validateOffer(), isNull);
      cubit.close();
    });

    test('spec change regenerates description and generated subject', () {
      final cubit = PriceOfferFormCubit(
        pdfGenerator: _FakeGenerator(),
        settingsRepository: _InMemorySettingsRepo(),
        historyRepository: _InMemoryHistoryRepo(),
        fileService: PdfFileService(),
        initialOffer: PriceOffer(id: 'x'),
      );
      cubit.updateOffer(capacityGpm: '500');
      expect(cubit.state.offer.capacityGpm, '500');
      expect(
        cubit.state.offer.subject,
        'توريد مجموعة طلمبات إطفاء حريق 500 جالون/دقيقة عند ضغط 8 بار',
      );
      expect(
        cubit.state.offer.itemDescription,
        contains('قدرة 500 جالون/دقيقة عند ضغط 8 بار'),
      );
      expect(
        cubit.state.offer.itemDescription,
        contains('قدرة 500 جالون/دقيقة'),
      );
      cubit.updateOffer(pressureBar: '10', electricMotorHp: '75');
      expect(
        cubit.state.offer.subject,
        'توريد مجموعة طلمبات إطفاء حريق 500 جالون/دقيقة عند ضغط 10 بار',
      );
      expect(cubit.state.offer.itemDescription, contains('قدرة 75 حصان'));
      expect(cubit.state.offer.itemDescription, contains('قدرة 75 حصان'));
      cubit.close();
    });

    test('manual description/subject edits survive until next spec change', () {
      final cubit = PriceOfferFormCubit(
        pdfGenerator: _FakeGenerator(),
        settingsRepository: _InMemorySettingsRepo(),
        historyRepository: _InMemoryHistoryRepo(),
        fileService: PdfFileService(),
        initialOffer: PriceOffer(id: 'x'),
      );
      cubit.updateOffer(itemDescription: 'وصف يدوي', subject: 'موضوع يدوي');
      cubit.updateOffer(project: 'مشروع');
      expect(cubit.state.offer.itemDescription, 'وصف يدوي');
      expect(cubit.state.offer.subject, 'موضوع يدوي');
      // Next spec change regenerates the description, but the manually
      // edited subject no longer matches the pattern and is preserved.
      cubit.updateOffer(dieselEngineHp: '110');
      expect(cubit.state.offer.itemDescription, contains('قدرة 110 حصان'));
      expect(cubit.state.offer.subject, 'موضوع يدوي');
      cubit.close();
    });

    test('subject edit with GPM/Bar updates specs and description', () {
      final cubit = PriceOfferFormCubit(
        pdfGenerator: _FakeGenerator(),
        settingsRepository: _InMemorySettingsRepo(),
        historyRepository: _InMemoryHistoryRepo(),
        fileService: PdfFileService(),
        initialOffer: PriceOffer(id: 'x'),
      );
      cubit.updateOffer(
        subject: 'SUPPLY FIRE FIGHTING PUMP SET 1000 GPM @ 10 BAR',
      );
      var offer = cubit.state.offer;
      expect(offer.capacityGpm, '1000');
      expect(offer.pressureBar, '10');
      // Motor HP specs stay as they were.
      expect(offer.electricMotorHp, '40');
      expect(offer.dieselEngineHp, '58');
      expect(offer.jockeyPumpHp, '3');
      expect(offer.itemDescription, isNot(contains('1000 GPM')));
      expect(
        offer.itemDescription,
        contains('قدرة 1000 جالون/دقيقة عند ضغط 10 بار'),
      );
      expect(offer.itemDescription, contains('قدرة 40 حصان'));
      // Subject kept exactly as typed (no feedback loop / rewrite).
      expect(offer.subject, 'SUPPLY FIRE FIGHTING PUMP SET 1000 GPM @ 10 BAR');

      // Loose wording variant also syncs, subject verbatim.
      cubit.updateOffer(subject: '1000 GPM and 12 bar');
      offer = cubit.state.offer;
      expect(offer.capacityGpm, '1000');
      expect(offer.pressureBar, '12');
      expect(offer.subject, '1000 GPM and 12 bar');
      expect(offer.itemDescription, contains('قدرة 1000 جالون/دقيقة عند ضغط 12 بار'));

      // Arabic-Indic digits in the subject sync too.
      cubit.updateOffer(subject: '٧٥٠GPM@٩Bar');
      offer = cubit.state.offer;
      expect(offer.capacityGpm, '750');
      expect(offer.pressureBar, '9');
      expect(offer.itemDescription, contains('قدرة 750 جالون/دقيقة عند ضغط 9 بار'));
      cubit.close();
    });

    test('subject edit without pattern leaves specs and description', () {
      final cubit = PriceOfferFormCubit(
        pdfGenerator: _FakeGenerator(),
        settingsRepository: _InMemorySettingsRepo(),
        historyRepository: _InMemoryHistoryRepo(),
        fileService: PdfFileService(),
        initialOffer: PriceOffer(id: 'x'),
      );
      final before = cubit.state.offer.itemDescription;
      cubit.updateOffer(subject: 'موضوع يدوي من غير أرقام');
      expect(cubit.state.offer.capacityGpm, '250');
      expect(cubit.state.offer.pressureBar, '8');
      expect(cubit.state.offer.itemDescription, before);
      cubit.close();
    });

    test('spec edit rewrites subject numbers, keeps its wording', () {
      final cubit = PriceOfferFormCubit(
        pdfGenerator: _FakeGenerator(),
        settingsRepository: _InMemorySettingsRepo(),
        historyRepository: _InMemoryHistoryRepo(),
        fileService: PdfFileService(),
        initialOffer: PriceOffer(id: 'x'),
      );
      cubit.updateOffer(subject: '1000 GPM and 10 bar');
      cubit.updateOffer(capacityGpm: '500');
      expect(cubit.state.offer.subject, '500 GPM and 10 bar');
      expect(cubit.state.offer.itemDescription, contains('قدرة 500 جالون/دقيقة عند ضغط 10 بار'));
      cubit.updateOffer(electricMotorHp: '75');
      expect(cubit.state.offer.subject, '500 GPM and 10 bar');
      expect(cubit.state.offer.itemDescription, contains('قدرة 75 حصان'));
      cubit.close();
    });

    test('invalid spec does not regenerate and fails validation', () {
      final cubit = PriceOfferFormCubit(
        pdfGenerator: _FakeGenerator(),
        settingsRepository: _InMemorySettingsRepo(),
        historyRepository: _InMemoryHistoryRepo(),
        fileService: PdfFileService(),
        initialOffer: _sample(),
      );
      final before = cubit.state.offer.itemDescription;
      cubit.updateOffer(capacityGpm: '');
      expect(cubit.state.offer.itemDescription, before);
      expect(cubit.validateOffer(), contains('القدرة'));
      cubit.updateOffer(capacityGpm: '0');
      expect(cubit.validateOffer(), contains('القدرة'));
      cubit.close();
    });

    test('save stores price_offer record searchable by project', () async {
      final history = _InMemoryHistoryRepo();
      final tempDir = await Directory.systemTemp.createTemp('offer_test');
      addTearDown(() => tempDir.delete(recursive: true));
      final cubit = PriceOfferFormCubit(
        pdfGenerator: _FakeGenerator(),
        settingsRepository: _InMemorySettingsRepo(),
        historyRepository: history,
        fileService: PdfFileService(
          documentsDirectoryProvider: () async => tempDir,
        ),
        initialOffer: _sample(),
      );
      expect(await cubit.generatePreviewPdf(), isTrue);
      final saved = await cubit.saveGeneratedDocument();
      expect(saved, isNotNull);
      expect(saved!.documentType, AppConstants.priceOfferDocType);
      expect(saved.projectName, 'مشروع اختبار');
      expect(saved.decodePriceOffer()!.totalPrice, 900000);
      await cubit.close();
    });
  });

  group('PriceOfferPdfGenerator', () {
    test('generates a one-page PDF from fake data', () async {
      final bytes = await PriceOfferPdfGenerator().generatePdf(_sample());
      expect(bytes.length, greaterThan(10000));
      expect(String.fromCharCodes(bytes.take(4)), '%PDF');
    });

    test('footer emails and websites are clickable link annotations', () async {
      final bytes = await PriceOfferPdfGenerator().generatePdf(_sample());
      final raw = String.fromCharCodes(bytes);
      expect(raw, contains('/Annots'));
      expect(raw, contains('/URI'));
      expect(raw, contains('mailto:info@thehammer.uk'));
      expect(raw, contains('mailto:moamen@ietfsystem.com'));
      expect(raw, contains('https://www.thehammer.uk'));
      expect(raw, contains('https://www.ietfsystem.com'));
    });
  });

  group('PriceOffer brand/country and extra item', () {
    test('Fire Shield (Chinese) preset regenerates every brand/country line', () {
      final descEn = PriceOffer.generatedItemDescription(
        capacityGpm: '250',
        pressureBar: '8',
        electricMotorHp: '40',
        dieselEngineHp: '58',
        jockeyPumpHp: '3',
        language: 'en',
        brand: 'Fire Shield',
        brandArabic: 'Fire Shield',
        countryOfOrigin: 'China',
        countryOfOriginArabic: 'صيني',
      );
      final desc = PriceOffer.generatedItemDescription(
        capacityGpm: '250',
        pressureBar: '8',
        electricMotorHp: '40',
        dieselEngineHp: '58',
        jockeyPumpHp: '3',
        brand: 'Fire Shield',
        brandArabic: 'Fire Shield',
        countryOfOrigin: 'China',
        countryOfOriginArabic: 'صيني',
      );
      expect(descEn, contains('SUPPLY Fire Shield FIRE PUMP SET'));
      expect(descEn, contains('Fire Shield Centrifugal Fire Pump (China)'));
      expect(descEn, contains('Fire Shield Electric Motor (China)'));
      expect(descEn, contains('Fire Shield Diesel Engine (China)'));
      expect(descEn, contains('Jockey Pump (China)'));
      expect(desc, contains('ماركة Fire Shield صيني'));
      expect(desc, contains('محرك ديزل صيني Fire Shield'));
      expect(desc, contains('محرك كهرباء صيني Fire Shield'));
      expect(desc, contains('رأسية صيني'));
      expect(desc, isNot(contains('THE HAMMER')));
      expect(descEn, isNot(contains('Italy')));
      expect(desc, isNot(contains('إيطالي')));
    });

    test('cubit brand edit syncs description; spec edit keeps brand', () {
      final cubit = PriceOfferFormCubit(
        pdfGenerator: _FakeGenerator(),
        settingsRepository: _InMemorySettingsRepo(),
        historyRepository: _InMemoryHistoryRepo(),
        fileService: PdfFileService(),
        initialOffer: PriceOffer(id: 'x'),
      );
      final preset = PriceOffer.brandPresets[1];
      cubit.updateOffer(
        brand: preset.$1,
        brandArabic: preset.$2,
        countryOfOrigin: preset.$3,
        countryOfOriginArabic: preset.$4,
      );
      expect(cubit.state.offer.itemDescription, contains('Fire Shield'));
      expect(cubit.state.offer.itemDescription, contains('Fire Shield صيني'));
      // A later spec change must not revert to THE HAMMER / Italy.
      cubit.updateOffer(capacityGpm: '500');
      expect(cubit.state.offer.itemDescription, contains('Fire Shield'));
      expect(cubit.state.offer.itemDescription, contains('500 جالون/دقيقة'));
      expect(cubit.state.offer.itemDescription, isNot(contains('THE HAMMER')));
      // And back to the default preset.
      final hammer = PriceOffer.brandPresets[0];
      cubit.updateOffer(
        brand: hammer.$1,
        brandArabic: hammer.$2,
        countryOfOrigin: hammer.$3,
        countryOfOriginArabic: hammer.$4,
      );
      expect(cubit.state.offer.itemDescription, contains('THE HAMMER'));
      expect(cubit.state.offer.itemDescription, contains('إيطالي'));
      cubit.close();
    });

    test('brand/country and extra item persist; old payload defaults', () {
      final offer = _sample().copyWith(
        brand: 'Fire Shield',
        brandArabic: 'Fire Shield',
        countryOfOrigin: 'China',
        countryOfOriginArabic: 'صيني',
        extraItem: 'بند إضافي للاختبار',
      );
      final decoded = PriceOffer.fromJson(
        jsonDecode(jsonEncode(offer.toJson())) as Map<String, dynamic>,
      );
      expect(decoded, offer);

      final oldJson = _sample().toJson()
        ..remove('brand')
        ..remove('brandArabic')
        ..remove('countryOfOrigin')
        ..remove('countryOfOriginArabic')
        ..remove('extraItem');
      final old = PriceOffer.fromJson(oldJson);
      expect(old.brand, PriceOffer.defaultBrand);
      expect(old.countryOfOrigin, PriceOffer.defaultCountryOfOrigin);
      expect(old.extraItem, '');
    });

    test('PDF generates with and without the extra item', () async {
      final without = await PriceOfferPdfGenerator().generatePdf(_sample());
      final withExtra = await PriceOfferPdfGenerator().generatePdf(
        _sample().copyWith(extraItem: 'توريد إضافي: محابس إضافية'),
      );
      expect(String.fromCharCodes(without.take(4)), '%PDF');
      expect(String.fromCharCodes(withExtra.take(4)), '%PDF');
      expect(withExtra.length, greaterThan(without.length));
    });
  });

  group('PriceOffer language', () {
    test('language persists; old payload defaults Arabic', () {
      final offer = _sample().copyWith(language: 'en');
      final decoded = PriceOffer.fromJson(
        jsonDecode(jsonEncode(offer.toJson())) as Map<String, dynamic>,
      );
      expect(decoded.language, 'en');
      expect(decoded, offer);
      final old = PriceOffer.fromJson(_sample().toJson()..remove('language'));
      expect(old.language, 'ar');
    });

    test('cubit language switch regenerates subject and description', () {
      final cubit = PriceOfferFormCubit(
        pdfGenerator: _FakeGenerator(),
        settingsRepository: _InMemorySettingsRepo(),
        historyRepository: _InMemoryHistoryRepo(),
        fileService: PdfFileService(),
        initialOffer: PriceOffer(id: 'x'),
      );
      cubit.updateOffer(language: 'en');
      expect(cubit.state.offer.subject, PriceOffer.defaultSubjectEnglish);
      expect(
        cubit.state.offer.itemDescription,
        PriceOffer.defaultItemDescriptionEnglish,
      );
      cubit.updateOffer(language: 'ar');
      expect(cubit.state.offer.subject, PriceOffer.defaultSubject);
      expect(
        cubit.state.offer.itemDescription,
        PriceOffer.defaultItemDescription,
      );
      cubit.close();
    });

    test('English amount in words', () {
      expect(
        AmountInWords.egpInWordsEnglish(3000),
        'Only three thousand Egyptian pounds only',
      );
      expect(
        AmountInWords.egpInWordsEnglish(1250.5),
        contains('one thousand two hundred fifty'),
      );
    });

    test('PDF generates in both languages', () async {
      for (final lang in ['ar', 'en']) {
        final bytes = await PriceOfferPdfGenerator().generatePdf(
          _sample().copyWith(
            language: lang,
            subject: lang == 'en'
                ? PriceOffer.defaultSubjectEnglish
                : PriceOffer.defaultSubject,
            itemDescription: PriceOffer.generatedItemDescription(
              capacityGpm: '250',
              pressureBar: '8',
              electricMotorHp: '40',
              dieselEngineHp: '58',
              jockeyPumpHp: '3',
              language: lang,
            ),
          ),
        );
        expect(String.fromCharCodes(bytes.take(4)), '%PDF');
        expect(bytes.length, greaterThan(10000));
      }
    });
  });

  group('PriceOffer auto-increment number', () {
    test('new offer prefills last saved number + 1', () async {
      final history = _InMemoryHistoryRepo();
      for (final number in ['131', '133', '132']) {
        final saved = _sample().copyWith(id: 'saved-$number', offerNumber: number);
        await history.saveDocument(
          DocumentRecord(
            id: saved.id,
            documentType: AppConstants.priceOfferDocType,
            projectName: saved.project,
            ownerName: '',
            requestingEntity: '',
            createdAt: DateTime(2026, 12, 29),
            pdfPath: '',
            payloadJson: jsonEncode(saved.toJson()),
          ),
        );
      }
      final cubit = PriceOfferFormCubit(
        pdfGenerator: _FakeGenerator(),
        settingsRepository: _InMemorySettingsRepo(),
        historyRepository: history,
        fileService: PdfFileService(),
        initialOffer: PriceOffer(id: 'x'),
      );
      expect(await cubit.nextOfferNumber(), '134');
      await cubit.initializeDefaults();
      expect(cubit.state.offer.offerNumber, '134');
      // Still editable afterwards.
      cubit.updateOffer(offerNumber: '200');
      expect(cubit.state.offer.offerNumber, '200');
      cubit.close();
    });

    test('first offer starts at 1', () async {
      final cubit = PriceOfferFormCubit(
        pdfGenerator: _FakeGenerator(),
        settingsRepository: _InMemorySettingsRepo(),
        historyRepository: _InMemoryHistoryRepo(),
        fileService: PdfFileService(),
        initialOffer: PriceOffer(id: 'x'),
      );
      await cubit.initializeDefaults();
      expect(cubit.state.offer.offerNumber, '1');
      cubit.close();
    });
  });
}
