import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:thehammer_docs/core/constants/app_constants.dart';
import 'package:thehammer_docs/core/utils/id_image_data.dart';
import 'package:thehammer_docs/features/authorization_certificate/domain/entities/authorization_certificate.dart';
import 'package:thehammer_docs/features/cash_receipt/domain/entities/cash_receipt.dart';
import 'package:thehammer_docs/features/documents_history/domain/entities/document_record.dart';
import 'package:thehammer_docs/features/documents_history/domain/services/document_pdf_service.dart';
import 'package:thehammer_docs/features/fire_pump_request/domain/entities/fire_pump_request.dart';
import 'package:thehammer_docs/features/price_offer/domain/entities/price_offer.dart';
import 'package:thehammer_docs/services/document_generator/document_generator.dart';
import 'package:thehammer_docs/services/file_service/pdf_file_service.dart';

class _FakeGenerator<T> implements DocumentGenerator<T> {
  _FakeGenerator(this.bytes);

  final Uint8List bytes;
  T? lastInput;

  @override
  Future<Uint8List> generatePdf(T input) async {
    lastInput = input;
    return bytes;
  }
}

void main() {
  group('IdImageData (web inline ID image)', () {
    test('encode/decode round-trips bytes', () {
      final bytes = Uint8List.fromList([1, 2, 3, 250, 0, 99]);
      final uri = IdImageData.encode(bytes, mimeType: 'image/png');
      expect(IdImageData.isDataUri(uri), isTrue);
      expect(IdImageData.tryDecode(uri), bytes);
    });

    test('file paths and garbage are not data URIs', () {
      expect(IdImageData.isDataUri('/data/user/0/id.jpg'), isFalse);
      expect(IdImageData.tryDecode('/data/user/0/id.jpg'), isNull);
      expect(IdImageData.tryDecode('data:image/jpeg;base64,!!!'), isNull);
      expect(IdImageData.tryDecode(''), isNull);
    });
  });

  group('DocumentPdfService (web history without file path)', () {
    test('regenerates PDF bytes from payload when pdfPath is empty', () async {
      final request = FirePumpRequest(id: '1', projectName: 'مشروع تجريبي');
      final record = DocumentRecord(
        id: '1',
        documentType: AppConstants.firePumpDocType,
        projectName: request.projectName,
        ownerName: '',
        requestingEntity: '',
        createdAt: DateTime(2026),
        pdfPath: '',
        payloadJson: jsonEncode(request.toJson()),
      );
      final firePump = _FakeGenerator<FirePumpRequest>(
        Uint8List.fromList([37, 80, 68, 70]),
      );
      final service = DocumentPdfService(
        firePumpGenerator: firePump,
        authorizationGenerator: _FakeGenerator<AuthorizationCertificate>(
          Uint8List(0),
        ),
        priceOfferGenerator: _FakeGenerator<PriceOffer>(Uint8List(0)),
        cashReceiptGenerator: _FakeGenerator<CashReceipt>(Uint8List(0)),
        fileService: PdfFileService(),
      );

      expect(service.hasPayload(record), isTrue);
      final bytes = await service.bytesFor(record);
      expect(bytes, [37, 80, 68, 70]);
      expect(firePump.lastInput?.projectName, 'مشروع تجريبي');
      expect(service.baseNameFor(record), 'مشروع تجريبي');
    });

    test('returns null for a corrupt payload', () async {
      final record = DocumentRecord(
        id: '2',
        documentType: AppConstants.firePumpDocType,
        projectName: 'x',
        ownerName: '',
        requestingEntity: '',
        createdAt: DateTime(2026),
        pdfPath: '',
        payloadJson: 'not json',
      );
      final service = DocumentPdfService(
        firePumpGenerator: _FakeGenerator<FirePumpRequest>(Uint8List(0)),
        authorizationGenerator: _FakeGenerator<AuthorizationCertificate>(
          Uint8List(0),
        ),
        priceOfferGenerator: _FakeGenerator<PriceOffer>(Uint8List(0)),
        cashReceiptGenerator: _FakeGenerator<CashReceipt>(Uint8List(0)),
        fileService: PdfFileService(),
      );
      expect(await service.bytesFor(record), isNull);
    });
  });
}
