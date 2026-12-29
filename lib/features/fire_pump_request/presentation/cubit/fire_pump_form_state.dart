import 'dart:typed_data';

import 'package:equatable/equatable.dart';
import 'package:thehammer_docs/features/fire_pump_request/domain/entities/fire_pump_request.dart';
import 'package:thehammer_docs/features/fire_pump_request/domain/entities/pump_component.dart';

enum FirePumpFormStatus { editing, generating, previewReady, error }

class FirePumpFormState extends Equatable {
  const FirePumpFormState({
    required this.request,
    this.currentSectionIndex = 0,
    this.status = FirePumpFormStatus.editing,
    this.generatedPdfBytes,
    this.errorMessage,
    this.savedRecordId,
    this.savedPdfPath,
    this.isSaving = false,
  });

  final FirePumpRequest request;
  final int currentSectionIndex;
  final FirePumpFormStatus status;
  final Uint8List? generatedPdfBytes;
  final String? errorMessage;
  final String? savedRecordId;
  final String? savedPdfPath;
  final bool isSaving;

  bool get isSaved => savedRecordId != null && savedPdfPath != null;

  PumpComponent componentAt(int index) => request.components[index];

  FirePumpFormState copyWith({
    FirePumpRequest? request,
    int? currentSectionIndex,
    FirePumpFormStatus? status,
    Uint8List? generatedPdfBytes,
    String? errorMessage,
    String? savedRecordId,
    String? savedPdfPath,
    bool? isSaving,
    bool clearSavedState = false,
  }) {
    return FirePumpFormState(
      request: request ?? this.request,
      currentSectionIndex: currentSectionIndex ?? this.currentSectionIndex,
      status: status ?? this.status,
      generatedPdfBytes: generatedPdfBytes ?? this.generatedPdfBytes,
      errorMessage: errorMessage,
      savedRecordId:
          clearSavedState ? null : (savedRecordId ?? this.savedRecordId),
      savedPdfPath:
          clearSavedState ? null : (savedPdfPath ?? this.savedPdfPath),
      isSaving: isSaving ?? this.isSaving,
    );
  }

  @override
  List<Object?> get props => [
        request,
        currentSectionIndex,
        status,
        generatedPdfBytes,
        errorMessage,
        savedRecordId,
        savedPdfPath,
        isSaving,
      ];
}

