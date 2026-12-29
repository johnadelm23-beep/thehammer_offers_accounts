import 'dart:typed_data';

import 'package:equatable/equatable.dart';
import 'package:thehammer_docs/features/cash_receipt/domain/entities/cash_receipt.dart';

enum CashReceiptFormStatus { editing, generating, previewReady, error }

class CashReceiptFormState extends Equatable {
  const CashReceiptFormState({
    required this.receipt,
    this.status = CashReceiptFormStatus.editing,
    this.generatedPdfBytes,
    this.errorMessage,
    this.savedRecordId,
    this.savedPdfPath,
    this.isSaving = false,
  });

  final CashReceipt receipt;
  final CashReceiptFormStatus status;
  final Uint8List? generatedPdfBytes;
  final String? errorMessage;
  final String? savedRecordId;
  final String? savedPdfPath;
  final bool isSaving;

  bool get isSaved => savedRecordId != null && savedPdfPath != null;

  CashReceiptFormState copyWith({
    CashReceipt? receipt,
    CashReceiptFormStatus? status,
    Uint8List? generatedPdfBytes,
    String? errorMessage,
    String? savedRecordId,
    String? savedPdfPath,
    bool? isSaving,
    bool clearSavedState = false,
  }) {
    return CashReceiptFormState(
      receipt: receipt ?? this.receipt,
      status: status ?? this.status,
      generatedPdfBytes: generatedPdfBytes ?? this.generatedPdfBytes,
      errorMessage: errorMessage,
      savedRecordId: clearSavedState
          ? null
          : (savedRecordId ?? this.savedRecordId),
      savedPdfPath: clearSavedState
          ? null
          : (savedPdfPath ?? this.savedPdfPath),
      isSaving: isSaving ?? this.isSaving,
    );
  }

  @override
  List<Object?> get props => [
    receipt,
    status,
    generatedPdfBytes,
    errorMessage,
    savedRecordId,
    savedPdfPath,
    isSaving,
  ];
}
