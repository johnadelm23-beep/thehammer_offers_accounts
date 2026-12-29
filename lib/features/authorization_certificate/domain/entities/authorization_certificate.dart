import 'package:equatable/equatable.dart';
import 'package:thehammer_docs/features/authorization_certificate/domain/entities/authorized_person_info.dart';

/// Authorization letter (تفويض) allowing [authorizedPerson] to receive the
/// pump test certificate for a project, mirroring the company Word template
/// `authorization_certificate_template.docx`.
class AuthorizationCertificate extends Equatable {
  AuthorizationCertificate({
    required this.id,
    this.projectNumber = '',
    this.projectName = '',
    this.pumpsDescription = '',
    this.authorizedPerson = AuthorizedPersonInfo.initialDefaults,
    this.companyName = defaultCompanyName,
    this.commercialRegister = defaultCommercialRegister,
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  static const String defaultCompanyName =
      'المؤسسة الدولية للهندسة والتجارة وأنظمة الأطفاء';
  static const String defaultCommercialRegister = '425718';

  final String id;
  final String projectNumber;
  final String projectName;
  final String pumpsDescription;
  final AuthorizedPersonInfo authorizedPerson;
  final String companyName;
  final String commercialRegister;
  final DateTime createdAt;

  AuthorizationCertificate copyWith({
    String? id,
    String? projectNumber,
    String? projectName,
    String? pumpsDescription,
    AuthorizedPersonInfo? authorizedPerson,
    String? companyName,
    String? commercialRegister,
    DateTime? createdAt,
  }) {
    return AuthorizationCertificate(
      id: id ?? this.id,
      projectNumber: projectNumber ?? this.projectNumber,
      projectName: projectName ?? this.projectName,
      pumpsDescription: pumpsDescription ?? this.pumpsDescription,
      authorizedPerson: authorizedPerson ?? this.authorizedPerson,
      companyName: companyName ?? this.companyName,
      commercialRegister: commercialRegister ?? this.commercialRegister,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'projectNumber': projectNumber,
    'projectName': projectName,
    'pumpsDescription': pumpsDescription,
    'authorizedPerson': authorizedPerson.toJson(),
    'companyName': companyName,
    'commercialRegister': commercialRegister,
    'createdAt': createdAt.toIso8601String(),
  };

  factory AuthorizationCertificate.fromJson(Map<String, dynamic> json) {
    final rawPerson = json['authorizedPerson'];
    final person = rawPerson is Map<String, dynamic>
        ? AuthorizedPersonInfo.fromJson(rawPerson)
        : AuthorizedPersonInfo.initialDefaults;

    return AuthorizationCertificate(
      id: json['id'] as String? ?? '',
      projectNumber: json['projectNumber'] as String? ?? '',
      projectName: json['projectName'] as String? ?? '',
      pumpsDescription: json['pumpsDescription'] as String? ?? '',
      authorizedPerson: person,
      companyName: json['companyName'] as String? ?? defaultCompanyName,
      commercialRegister:
          json['commercialRegister'] as String? ?? defaultCommercialRegister,
      createdAt:
          DateTime.tryParse(json['createdAt'] as String? ?? '') ??
          DateTime.now(),
    );
  }

  @override
  List<Object?> get props => [
    id,
    projectNumber,
    projectName,
    pumpsDescription,
    authorizedPerson,
    companyName,
    commercialRegister,
    createdAt,
  ];
}
