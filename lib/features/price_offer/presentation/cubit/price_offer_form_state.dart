import 'dart:typed_data';

import 'package:equatable/equatable.dart';
import 'package:thehammer_docs/features/price_offer/domain/entities/price_offer.dart';

enum PriceOfferFormStatus { editing, generating, previewReady, error }

class PriceOfferFormState extends Equatable {
  const PriceOfferFormState({
    required this.offer,
    this.status = PriceOfferFormStatus.editing,
    this.generatedPdfBytes,
    this.errorMessage,
    this.savedRecordId,
    this.savedPdfPath,
    this.isSaving = false,
  });

  final PriceOffer offer;
  final PriceOfferFormStatus status;
  final Uint8List? generatedPdfBytes;
  final String? errorMessage;
  final String? savedRecordId;
  final String? savedPdfPath;
  final bool isSaving;

  bool get isSaved => savedRecordId != null && savedPdfPath != null;

  PriceOfferFormState copyWith({
    PriceOffer? offer,
    PriceOfferFormStatus? status,
    Uint8List? generatedPdfBytes,
    String? errorMessage,
    String? savedRecordId,
    String? savedPdfPath,
    bool? isSaving,
    bool clearSavedState = false,
  }) {
    return PriceOfferFormState(
      offer: offer ?? this.offer,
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
    offer,
    status,
    generatedPdfBytes,
    errorMessage,
    savedRecordId,
    savedPdfPath,
    isSaving,
  ];
}
