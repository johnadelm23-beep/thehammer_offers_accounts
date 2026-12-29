class AppConstants {
  AppConstants._();

  static const String appName = 'THEHAMMER Docs';
  static const String databaseName = 'thehammer_docs.db';
  static const int databaseVersion = 1;
  static const String generatedDocsDirName = 'generated_documents';

  static const String firePumpDocType = 'fire_pump_request';
  static const String firePumpDocTitle = 'طلب اختبار مضخات حريق';

  static const String authorizationDocType = 'authorization_certificate';
  static const String authorizationDocTitle = 'تفويض استلام شهادة اختبار';

  static const String priceOfferDocType = 'price_offer';
  static const String priceOfferDocTitle = 'عرض سعر';

  static const String cashReceiptDocType = 'cash_receipt';
  static const String cashReceiptDocTitle = 'إيصال استلام نقدية';

  /// Bundled default ID-card image extracted from the company Word template.
  static const String defaultAuthorizedIdImageAsset =
      'assets/images/authorized_id_default.png';
}
