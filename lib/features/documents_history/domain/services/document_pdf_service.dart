import 'dart:typed_data';

import 'package:thehammer_docs/features/authorization_certificate/domain/entities/authorization_certificate.dart';
import 'package:thehammer_docs/features/cash_receipt/domain/entities/cash_receipt.dart';
import 'package:thehammer_docs/features/documents_history/domain/entities/document_record.dart';
import 'package:thehammer_docs/features/fire_pump_request/domain/entities/fire_pump_request.dart';
import 'package:thehammer_docs/features/price_offer/domain/entities/price_offer.dart';
import 'package:thehammer_docs/services/document_generator/document_generator.dart';
import 'package:thehammer_docs/services/file_service/pdf_file_service.dart';

/// Resolves the PDF bytes for a saved document: the stored file on
/// mobile, or regenerated from the saved payload (the only option on
/// web, where history records have no file path).
class DocumentPdfService {
  DocumentPdfService({
    required this._firePumpGenerator,
    required this._authorizationGenerator,
    required this._priceOfferGenerator,
    required this._cashReceiptGenerator,
    required this._fileService,
  });

  final DocumentGenerator<FirePumpRequest> _firePumpGenerator;
  final DocumentGenerator<AuthorizationCertificate> _authorizationGenerator;
  final DocumentGenerator<PriceOffer> _priceOfferGenerator;
  final DocumentGenerator<CashReceipt> _cashReceiptGenerator;
  final PdfFileService _fileService;

  String baseNameFor(DocumentRecord record) => record.isAuthorization
      ? 'تفويض استلام شهادة - ${record.projectName}'
      : record.isPriceOffer
      ? 'عرض سعر - ${record.projectName}'
      : record.isCashReceipt
      ? 'إيصال استلام نقدية - ${record.projectName}'
      : record.projectName;

  bool hasPayload(DocumentRecord record) =>
      record.decodeFirePumpRequest() != null ||
      record.decodeAuthorizationCertificate() != null ||
      record.decodePriceOffer() != null ||
      record.decodeCashReceipt() != null;

  Future<Uint8List?> bytesFor(DocumentRecord record) async {
    final stored = await _fileService.readPdfBytes(record.pdfPath);
    if (stored != null) return stored;
    return regenerateBytes(record);
  }

  Future<Uint8List?> regenerateBytes(DocumentRecord record) async {
    if (record.isAuthorization) {
      final certificate = record.decodeAuthorizationCertificate();
      if (certificate == null) return null;
      return _authorizationGenerator.generatePdf(certificate);
    }
    if (record.isPriceOffer) {
      final offer = record.decodePriceOffer();
      if (offer == null) return null;
      return _priceOfferGenerator.generatePdf(offer);
    }
    if (record.isCashReceipt) {
      final receipt = record.decodeCashReceipt();
      if (receipt == null) return null;
      return _cashReceiptGenerator.generatePdf(receipt);
    }
    final request = record.decodeFirePumpRequest();
    if (request == null) return null;
    return _firePumpGenerator.generatePdf(request);
  }
}
