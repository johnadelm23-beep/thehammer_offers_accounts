class AppStrings {
  AppStrings._();

  // Application Identity & Navigation
  static const String appTitle = 'العروض والحسابات';
  static const String appSubtitle = 'نظام أتمتة المستندات الهندسية والرسمية';
  static const String navHome = 'الرئيسية';
  static const String navHistory = 'سجل المستندات';
  static const String navSettings = 'الإعدادات';

  // Home Dashboard
  static const String welcomeTitle = 'مرحباً بك';
  static const String welcomeDescription =
      'إنشاء وطباعة ومشاركة الطلبات الرسمية المعتمدة بدقة عالية ودون اتصال بالإنترنت.';
  static const String createFirePumpRequest = 'إنشاء طلب اختبار مضخات حريق';
  static const String createFirePumpSubtitle =
      'نموذج رسمي موجه إلى معمل اختبار المضخات بالإدارة العامة للحماية المدنية';
  static const String startNewRequest = 'بدء طلب جديد';
  static const String createAuthorization = 'إنشاء تفويض استلام شهادة اختبار';
  static const String createAuthorizationSubtitle =
      'تفويض رسمي لاستلام شهادة اختبار الطلمبات من الإدارة العامة للحماية المدنية';
  static const String createPriceOffer = 'إنشاء عرض سعر';
  static const String createPriceOfferSubtitle =
      'عرض سعر رسمي بمجموعة طلمبات حريق مع حساب الإجمالي تلقائياً';
  static const String createCashReceipt = 'إنشاء إيصال استلام نقدية';
  static const String createCashReceiptSubtitle =
      'إيصال رسمي باستلام مبلغ نقدًا أو بشيك، بالمبلغ مكتوبًا بالحروف تلقائياً';
  static const String statsSectionTitle = 'إحصائيات المستندات';
  static const String totalDocuments = 'إجمالي المستندات';
  static const String thisMonthDocuments = 'مستندات هذا الشهر';
  static const String quickAccessTitle = 'الوصول السريع';
  static const String recentDocumentsTitle = 'أحدث المستندات';
  static const String viewAll = 'عرض الكل';
  static const String noRecentDocuments = 'لا توجد مستندات محفوظة حتى الآن';
  static const String noRecentDocumentsHint =
      'اضغط على "إنشاء طلب اختبار مضخات حريق" لبدء أول مستند.';

  // Form Sections & Titles
  static const String formScreenTitle = 'إنشاء طلب اختبار مضخات حريق';
  static const String editFormScreenTitle = 'إنشاء طلب من مستند سابق';
  static const String sectionProjectInfo = 'بيانات المشروع';
  static const String sectionPumpsComponents = 'بيانات المضخات والمكونات';
  static const String sectionApplicantInfo = 'بيانات مقدم الطلب';
  static const String electricSystemTitle = 'مجموعة المضخة الكهربائية';
  static const String dieselSystemTitle = 'مجموعة مضخة الديزل';

  // Project Fields
  static const String projectNameLabel = 'اسم المشروع *';
  static const String projectNameHint = 'أدخل اسم المشروع بالكامل';
  static const String projectAddressLabel = 'عنوان المشروع *';
  static const String projectAddressHint = 'أدخل عنوان المشروع تفصيلياً';
  static const String ownerNameLabel = 'اسم المالك';
  static const String ownerNameHint = 'أدخل اسم المالك أو الشركة المالكة';
  static const String requestingEntityLabel = 'الجهة الطالبة';
  static const String requestingEntityHint = 'أدخل اسم الجهة أو الشركة الطالبة';
  static const String consultantReportLabel = 'بيانات التقرير الاستشاري';
  static const String consultantReportHint =
      'رقم التقرير أو اسم المكتب الاستشاري';
  static const String requiredFlowGpmLabel = 'معدل التصرف المطلوب (GPM)';
  static const String requiredFlowGpmHint = 'مثال: 1000';
  static const String requiredPressureBarLabel = 'الضغط المطلوب (Bar)';
  static const String requiredPressureBarHint = 'مثال: 10.5';

  // Component Fields
  static const String brandLabel = 'اسم الماركة';
  static const String brandHint = 'مثال: Patterson';
  static const String modelLabel = 'الموديل';
  static const String modelHint = 'أدخل رقم الموديل';
  static const String countryLabel = 'بلد المنشأ';
  static const String countryHint = 'مثال: أمريكا';
  static const String serialLabel = 'السيريال';
  static const String serialHint = 'أدخل الرقم التسلسلي';
  static const String capacityGpmLabel = 'معدل التصرف (GPM)';
  static const String capacityBarLabel = 'الضغط (Bar)';
  static const String capacityHpLabel = 'القدرة (HP)';
  static const String capacityControlPanelLabel = 'القدرة (اختياري)';
  static const String capacityControlPanelHint = 'اتركه فارغاً إذا لم يتوفر';

  // Applicant Fields
  static const String representativeLabel = 'مقدم الطلب / الممثل';
  static const String representativeHint = 'اسم مقدم الطلب';
  static const String nationalIdLabel = 'رقم البطاقة';
  static const String nationalIdHint = 'أدخل الرقم القومي (14 رقم)';
  static const String phoneLabel = 'بيانات التواصل';
  static const String phoneHint = 'رقم الهاتف للتواصل';
  static const String applicantOverrideNote =
      'يتم تحميل هذه البيانات تلقائياً من الإعدادات، ويمكن تعديلها لهذا المستند فقط دون تغيير الإعدادات الافتراضية.';
  static const String loadDefaultsButton = 'استعادة القيم الافتراضية';

  // Authorization Certificate (تفويض)
  static const String authorizationFormTitle =
      'إنشاء تفويض استلام شهادة اختبار';
  static const String authorizationEditFormTitle = 'إنشاء تفويض من مستند سابق';
  static const String createAuthorizationForSameProject =
      'عمل تفويض لنفس المشروع';
  static const String sectionAuthorizedPerson = 'بيانات المفوَّض';
  static const String sectionAuthorizationCompany = 'بيانات الشركة المفوِّضة';
  static const String projectNumberLabel = 'رقم المشروع';
  static const String projectNumberHint = 'أدخل رقم المشروع';
  static const String pumpsDescriptionLabel = 'الطلمبات *';
  static const String pumpsDescriptionHint =
      'مثال: مجموعة مضخات حريق كهرباء وديزل';
  static const String authorizedNameLabel = 'اسم المفوَّض *';
  static const String authorizedNameHint = 'اسم الشخص المفوَّض باستلام الشهادة';
  static const String authorizedNationalIdLabel = 'الرقم القومي للمفوَّض *';
  static const String authorizationCompanyNameLabel = 'اسم الشركة *';
  static const String commercialRegisterLabel = 'رقم السجل التجاري';
  static const String commercialRegisterHint = 'أدخل رقم السجل التجاري';
  static const String authorizedIdImageLabel = 'صورة بطاقة المفوَّض';
  static const String authorizedIdImageDefaultNote =
      'الصورة الافتراضية من نموذج الشركة ستظهر في المستند. يمكنك استبدالها بصورة أخرى.';
  static const String authorizedIdImageCustomNote =
      'سيتم استخدام الصورة المختارة في هذا المستند بدلاً من الصورة الافتراضية.';
  static const String replaceIdImage = 'استبدال الصورة';
  static const String resetIdImage = 'استعادة الافتراضية';
  static const String authorizationOverrideNote =
      'يتم تحميل بيانات المفوَّض وصورة بطاقته تلقائياً من الإعدادات، ويمكن تعديلها لهذا المستند فقط دون تغيير الإعدادات الافتراضية.';
  static const String errorPickingImage = 'تعذر اختيار الصورة';
  static const String regenerateDocument = 'إعادة إنشاء ملف PDF';
  static const String documentRegeneratedSuccess =
      'تمت إعادة إنشاء ملف PDF بنجاح';

  // Price Offer (عرض سعر)
  static const String priceOfferFormTitle = 'إنشاء عرض سعر';
  static const String priceOfferEditFormTitle = 'إنشاء عرض سعر من مستند سابق';
  static const String sectionPriceOfferInfo = 'بيانات العرض';
  static const String sectionPriceOfferItem = 'بيانات البند والسعر';
  static const String offerDateLabel = 'التاريخ';
  static const String offerNumberLabel = 'رقم العرض';
  static const String offerNumberHint = 'مثال: 001';
  static const String offerProjectLabel = 'المشروع *';
  static const String offerSubjectLabel = 'الموضوع *';
  static const String offerAttnLabel = 'عناية (Attn)';
  static const String offerAttnHint = 'اسم الشخص أو الجهة الموجه إليها العرض';
  static const String offerTelLabel = 'التليفون';
  static const String offerEmailLabel = 'الإيميل';
  static const String offerRevLabel = 'REV';
  static const String offerCapacityLabel = 'القدرة (GPM) *';
  static const String offerPressureLabel = 'الضغط (Bar) *';
  static const String offerElectricMotorLabel = 'المحرك الكهرباء (HP) *';
  static const String offerDieselEngineLabel = 'محرك الديزل (HP) *';
  static const String offerJockeyLabel = 'الجوكي (HP) *';
  static const String offerSpecsHint =
      'تغيير المواصفات أو تعديل القدرة والضغط في الموضوع (مثال: 1000 GPM @ 10 BAR) يحدّث وصف البند تلقائيًا، ويمكن تعديل الوصف يدويًا بعد ذلك';
  static const String offerBrandLabel = 'الماركة (English) *';
  static const String offerBrandHint = 'مثال: THE HAMMER أو Fire Shield';
  static const String offerBrandArabicLabel = 'الماركة بالعربي';
  static const String offerBrandArabicHint = 'مثال: مارين';
  static const String offerCountryLabel = 'بلد المنشأ (English) *';
  static const String offerCountryHint = 'مثال: Italy أو China';
  static const String offerCountryArabicLabel = 'بلد المنشأ بالعربي';
  static const String offerCountryArabicHint = 'مثال: إيطالي أو صيني';
  static const String offerBrandPresetsLabel = 'اختيار سريع للماركة والبلد:';
  static const String offerBrandHint2 =
      'تغيير الماركة أو بلد المنشأ يحدّث وصف البند كله تلقائيًا في العربي والإنجليزي';
  static const String offerDescriptionLabel = 'وصف البند *';
  static const String offerExtraItemLabel = 'بند إضافي (اختياري)';
  static const String offerExtraItemHint =
      'اكتب هنا أي حاجات إضافية عايز تضيفها في العرض، وسيبه فاضي لو مش محتاجه';
  static const String offerUnitLabel = 'الوحدة *';
  static const String offerQtyLabel = 'الكمية *';
  static const String offerUnitPriceLabel = 'سعر الوحدة (جنيه) *';
  static const String offerUnitPriceHint = 'مثال: 450000';
  static const String offerTotalLabel = 'الإجمالي';
  static const String offerExcludeTaxNote =
      'السعر غير شامل الضريبة (EXCLUDE TAX)';
  static const String settingsPriceOfferSection =
      'البيانات الافتراضية لعرض السعر';
  static const String offerFooterPhoneLabel = 'تليفون الشركة في تذييل العرض';
  static const String offerFooterAddressLabel = 'عنوان الشركة في تذييل العرض';

  // Cash Receipt (إيصال استلام نقدية)
  static const String cashReceiptFormTitle = 'إنشاء إيصال استلام نقدية';
  static const String cashReceiptEditFormTitle =
      'إنشاء إيصال استلام نقدية من مستند سابق';
  static const String sectionCashReceiptInfo = 'بيانات الإيصال';
  static const String sectionCashReceiptAmount = 'المبلغ وطريقة الاستلام';
  static const String receiptNumberLabel = 'رقم الإيصال';
  static const String receiptNumberHint = 'مثال: 001006';
  static const String receiptReceivedFromLabel = 'استلمنا من السادة *';
  static const String receiptReceivedFromHint = 'اسم الشركة أو الشخص اللي دفع';
  static const String receiptAmountLabel = 'المبلغ (جنيه) *';
  static const String receiptAmountHint = 'مثال: 200000';
  static const String receiptAmountInWordsLabel = 'مبلغ وقدره';
  static const String receiptPaymentMethodLabel = 'طريقة الاستلام';
  static const String receiptCashLabel = 'نقدًا';
  static const String receiptChequeLabel = 'شيك';
  static const String receiptChequeNumberLabel = 'شيك رقم';
  static const String receiptBankLabel = 'على بنك';
  static const String receiptChequeDateLabel = 'بتاريخ (تاريخ الشيك)';
  static const String receiptPurposeLabel = 'وذلك نظير *';
  static const String receiptPurposeHint =
      'سبب الاستلام، مثال: دفعة مقدمة عن مشروع...';
  static const String receiptDateLabel = 'تحريرًا في';
  static const String receiptReceiverLabel = 'المستلم *';
  static const String receiptReceiverHint = 'اسم المستلم اللي هيوقع';

  // Actions
  static const String nextStep = 'التالي';
  static const String previousStep = 'السابق';
  static const String generateAndPreview = 'إنشاء ومعاينة المستند';
  static const String previewScreenTitle = 'معاينة المستند';
  static const String saveDocument = 'حفظ المستند';
  static const String savedAlready = 'تم الحفظ';
  static const String share = 'مشاركة';
  static const String print = 'طباعة';
  static const String openExternal = 'فتح بتطبيق آخر';
  static const String edit = 'تعديل';
  static const String back = 'رجوع';
  static const String delete = 'حذف';
  static const String cancel = 'إلغاء';
  static const String confirm = 'تأكيد';
  static const String resetForm = 'إعادة تعيين النموذج';

  // Document History
  static const String historySearchHint = 'ابحث باسم المشروع أو اسم المالك...';
  static const String filterAll = 'الكل';
  static const String filterThisMonth = 'هذا الشهر';
  static const String filterLast30Days = 'آخر 30 يوماً';
  static const String noHistoryDocuments = 'لا توجد مستندات في السجل';
  static const String noHistorySearchResults =
      'لا توجد نتائج مطابقة لبحثك الحالي';
  static const String documentDetailsTitle = 'تفاصيل المستند';
  static const String duplicateAsNew = 'إنشاء طلب جديد من هذه البيانات';
  static const String deleteConfirmTitle = 'تأكيد الحذف';
  static const String deleteConfirmMessage =
      'سيتم حذف سجل المستند وملف PDF المحفوظ نهائياً من الجهاز. هل تريد المتابعة؟';
  static const String fileMissingWarning =
      'تعذر العثور على ملف PDF المحفوظ على الجهاز، يمكنك إعادة إنشائه من بيانات المستند.';

  // Settings
  static const String settingsApplicantSection =
      'البيانات الافتراضية لمقدم الطلب';
  static const String settingsCompanySection = 'بيانات الشركة والتفضيلات';
  static const String settingsAuthorizedSection =
      'البيانات الافتراضية للمفوَّض (التفويض)';
  static const String companyNameLabel = 'اسم الشركة (اختياري)';
  static const String companyNameHint = 'أدخل اسم الشركة';
  static const String autoSaveOnShareLabel = 'حفظ تلقائي في السجل عند المشاركة';
  static const String autoSaveOnShareSubtitle =
      'تخزين نسخة من المستند في السجل تلقائياً عند مشاركته أو طباعته';
  static const String saveSettings = 'حفظ الإعدادات';
  static const String restoreDefaults = 'استعادة الافتراضيات الأساسية';
  static const String settingsSavedMessage = 'تم حفظ الإعدادات بنجاح';

  // Status & Validation Messages
  static const String documentSavedSuccess =
      'تم حفظ ملف PDF وإضافته إلى سجل المستندات بنجاح';
  static const String documentDeletedSuccess = 'تم حذف المستند بنجاح';
  static const String errorGeneric =
      'حدث خطأ غير متوقع، يرجى المحاولة مرة أخرى';
  static const String errorPdfGeneration = 'تعذر إنشاء ملف PDF';
  static const String errorSavingFile = 'تعذر حفظ ملف PDF على الجهاز';
  static const String errorSharingFile = 'تعذر مشاركة ملف PDF';
  static const String errorPrintingFile = 'تعذر طباعة المستند';
  static const String errorOpeningFile = 'لا يوجد تطبيق متاح لفتح ملف PDF';
  static const String fixValidationErrors =
      'يرجى مراجعة الحقول المطلوبة وإصلاح الأخطاء قبل المتابعة';
}
