import 'dart:typed_data';

import 'package:equatable/equatable.dart';
import 'package:thehammer_docs/features/authorization_certificate/domain/entities/authorization_certificate.dart';

enum AuthorizationFormStatus { editing, generating, previewReady, error }

class AuthorizationFormState extends Equatable {
  const AuthorizationFormState({
    required this.certificate,
    this.status = AuthorizationFormStatus.editing,
    this.generatedPdfBytes,
    this.errorMessage,
    this.savedRecordId,
    this.savedPdfPath,
    this.isSaving = false,
  });

  final AuthorizationCertificate certificate;
  final AuthorizationFormStatus status;
  final Uint8List? generatedPdfBytes;
  final String? errorMessage;
  final String? savedRecordId;
  final String? savedPdfPath;
  final bool isSaving;

  bool get isSaved => savedRecordId != null && savedPdfPath != null;

  AuthorizationFormState copyWith({
    AuthorizationCertificate? certificate,
    AuthorizationFormStatus? status,
    Uint8List? generatedPdfBytes,
    String? errorMessage,
    String? savedRecordId,
    String? savedPdfPath,
    bool? isSaving,
    bool clearSavedState = false,
  }) {
    return AuthorizationFormState(
      certificate: certificate ?? this.certificate,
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
    certificate,
    status,
    generatedPdfBytes,
    errorMessage,
    savedRecordId,
    savedPdfPath,
    isSaving,
  ];
}
