import 'package:equatable/equatable.dart';

/// The person authorized to receive the pump test certificate.
///
/// [idImagePath] is empty when the bundled default ID-card image
/// (extracted from the company Word template) should be used. A non-empty
/// value is an absolute path to a user-picked image copied into the app's
/// documents storage.
class AuthorizedPersonInfo extends Equatable {
  const AuthorizedPersonInfo({
    required this.name,
    required this.nationalId,
    this.idImagePath = '',
  });

  /// Name from the original Word template. The national ID is intentionally
  /// left empty here: it falls back to the applicant defaults in settings
  /// (same person) so the value lives in exactly one place in the codebase.
  static const AuthorizedPersonInfo initialDefaults = AuthorizedPersonInfo(
    name: 'أحمد حمدي محمد عثمان',
    nationalId: '',
  );

  final String name;
  final String nationalId;
  final String idImagePath;

  bool get usesDefaultIdImage => idImagePath.trim().isEmpty;

  AuthorizedPersonInfo copyWith({
    String? name,
    String? nationalId,
    String? idImagePath,
  }) {
    return AuthorizedPersonInfo(
      name: name ?? this.name,
      nationalId: nationalId ?? this.nationalId,
      idImagePath: idImagePath ?? this.idImagePath,
    );
  }

  Map<String, dynamic> toJson() => {
    'name': name,
    'nationalId': nationalId,
    'idImagePath': idImagePath,
  };

  factory AuthorizedPersonInfo.fromJson(Map<String, dynamic> json) {
    return AuthorizedPersonInfo(
      name: json['name'] as String? ?? '',
      nationalId: json['nationalId'] as String? ?? '',
      idImagePath: json['idImagePath'] as String? ?? '',
    );
  }

  @override
  List<Object?> get props => [name, nationalId, idImagePath];
}
