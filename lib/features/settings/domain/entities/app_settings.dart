import 'package:equatable/equatable.dart';
import 'package:thehammer_docs/features/authorization_certificate/domain/entities/authorization_certificate.dart';
import 'package:thehammer_docs/features/authorization_certificate/domain/entities/authorized_person_info.dart';
import 'package:thehammer_docs/features/fire_pump_request/domain/entities/applicant_info.dart';
import 'package:thehammer_docs/features/price_offer/domain/entities/price_offer.dart';

class AppSettings extends Equatable {
  const AppSettings({
    required this.defaultApplicant,
    this.defaultAuthorizedPerson = AuthorizedPersonInfo.initialDefaults,
    this.authorizationCompanyName = AuthorizationCertificate.defaultCompanyName,
    this.authorizationCommercialRegister =
        AuthorizationCertificate.defaultCommercialRegister,
    this.priceOfferFooterPhone = PriceOffer.defaultFooterPhone,
    this.priceOfferFooterAddress = PriceOffer.defaultFooterAddress,
    this.autoSaveOnExport = true,
  });

  static const AppSettings initial = AppSettings(
    defaultApplicant: ApplicantInfo.initialDefaults,
    autoSaveOnExport: true,
  );

  final ApplicantInfo defaultApplicant;

  /// Default authorized person for the authorization letter (تفويض).
  /// An empty national ID falls back to [defaultApplicant]'s national ID,
  /// and an empty [AuthorizedPersonInfo.idImagePath] means the bundled
  /// default ID-card image is used.
  final AuthorizedPersonInfo defaultAuthorizedPerson;
  final String authorizationCompanyName;
  final String authorizationCommercialRegister;
  final String priceOfferFooterPhone;
  final String priceOfferFooterAddress;
  final bool autoSaveOnExport;

  /// Authorized person with name/national ID filled from the applicant
  /// defaults when they were never customized.
  AuthorizedPersonInfo get effectiveAuthorizedPerson {
    final person = defaultAuthorizedPerson;
    return person.copyWith(
      name: person.name.trim().isEmpty
          ? defaultApplicant.representativeName
          : person.name,
      nationalId: person.nationalId.trim().isEmpty
          ? defaultApplicant.nationalId
          : person.nationalId,
    );
  }

  AppSettings copyWith({
    ApplicantInfo? defaultApplicant,
    AuthorizedPersonInfo? defaultAuthorizedPerson,
    String? authorizationCompanyName,
    String? authorizationCommercialRegister,
    String? priceOfferFooterPhone,
    String? priceOfferFooterAddress,
    bool? autoSaveOnExport,
  }) {
    return AppSettings(
      defaultApplicant: defaultApplicant ?? this.defaultApplicant,
      defaultAuthorizedPerson:
          defaultAuthorizedPerson ?? this.defaultAuthorizedPerson,
      authorizationCompanyName:
          authorizationCompanyName ?? this.authorizationCompanyName,
      authorizationCommercialRegister:
          authorizationCommercialRegister ??
          this.authorizationCommercialRegister,
      priceOfferFooterPhone:
          priceOfferFooterPhone ?? this.priceOfferFooterPhone,
      priceOfferFooterAddress:
          priceOfferFooterAddress ?? this.priceOfferFooterAddress,
      autoSaveOnExport: autoSaveOnExport ?? this.autoSaveOnExport,
    );
  }

  @override
  List<Object?> get props => [
    defaultApplicant,
    defaultAuthorizedPerson,
    authorizationCompanyName,
    authorizationCommercialRegister,
    priceOfferFooterPhone,
    priceOfferFooterAddress,
    autoSaveOnExport,
  ];
}
