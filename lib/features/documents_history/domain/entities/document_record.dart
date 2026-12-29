import 'dart:convert';

import 'package:equatable/equatable.dart';
import 'package:thehammer_docs/core/constants/app_constants.dart';
import 'package:thehammer_docs/features/authorization_certificate/domain/entities/authorization_certificate.dart';
import 'package:thehammer_docs/features/cash_receipt/domain/entities/cash_receipt.dart';
import 'package:thehammer_docs/features/fire_pump_request/domain/entities/fire_pump_request.dart';
import 'package:thehammer_docs/features/price_offer/domain/entities/price_offer.dart';

class DocumentRecord extends Equatable {
  const DocumentRecord({
    required this.id,
    required this.documentType,
    required this.projectName,
    required this.ownerName,
    required this.requestingEntity,
    required this.createdAt,
    required this.pdfPath,
    required this.payloadJson,
  });

  final String id;
  final String documentType;
  final String projectName;

  /// Fire-pump: project owner. Authorization: authorized person's name.
  /// Price offer: attn (addressee).
  final String ownerName;

  /// Fire-pump: requesting entity. Authorization: authorizing company.
  /// Price offer: offer number label / subject.
  final String requestingEntity;
  final DateTime createdAt;
  final String pdfPath;
  final String payloadJson;

  bool get isAuthorization => documentType == AppConstants.authorizationDocType;

  bool get isFirePump => documentType == AppConstants.firePumpDocType;

  bool get isPriceOffer => documentType == AppConstants.priceOfferDocType;

  bool get isCashReceipt => documentType == AppConstants.cashReceiptDocType;

  String get documentTitle => isAuthorization
      ? AppConstants.authorizationDocTitle
      : isPriceOffer
      ? AppConstants.priceOfferDocTitle
      : isCashReceipt
      ? AppConstants.cashReceiptDocTitle
      : AppConstants.firePumpDocTitle;

  FirePumpRequest? decodeFirePumpRequest() {
    if (!isFirePump) return null;
    try {
      final decoded = jsonDecode(payloadJson);
      if (decoded is Map<String, dynamic>) {
        return FirePumpRequest.fromJson(decoded);
      }
    } catch (_) {}
    return null;
  }

  AuthorizationCertificate? decodeAuthorizationCertificate() {
    if (!isAuthorization) return null;
    try {
      final decoded = jsonDecode(payloadJson);
      if (decoded is Map<String, dynamic>) {
        return AuthorizationCertificate.fromJson(decoded);
      }
    } catch (_) {}
    return null;
  }

  PriceOffer? decodePriceOffer() {
    if (!isPriceOffer) return null;
    try {
      final decoded = jsonDecode(payloadJson);
      if (decoded is Map<String, dynamic>) {
        return PriceOffer.fromJson(decoded);
      }
    } catch (_) {}
    return null;
  }

  CashReceipt? decodeCashReceipt() {
    if (!isCashReceipt) return null;
    try {
      final decoded = jsonDecode(payloadJson);
      if (decoded is Map<String, dynamic>) {
        return CashReceipt.fromJson(decoded);
      }
    } catch (_) {}
    return null;
  }

  DocumentRecord copyWith({String? pdfPath}) {
    return DocumentRecord(
      id: id,
      documentType: documentType,
      projectName: projectName,
      ownerName: ownerName,
      requestingEntity: requestingEntity,
      createdAt: createdAt,
      pdfPath: pdfPath ?? this.pdfPath,
      payloadJson: payloadJson,
    );
  }

  @override
  List<Object?> get props => [
    id,
    documentType,
    projectName,
    ownerName,
    requestingEntity,
    createdAt,
    pdfPath,
    payloadJson,
  ];
}

class DocumentsStats extends Equatable {
  const DocumentsStats({
    required this.totalCount,
    required this.thisMonthCount,
  });

  final int totalCount;
  final int thisMonthCount;

  @override
  List<Object?> get props => [totalCount, thisMonthCount];
}
