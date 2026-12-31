import 'package:equatable/equatable.dart';
import 'package:thehammer_docs/core/utils/amount_in_words.dart';
import 'package:thehammer_docs/core/utils/validators.dart';

/// Price offer (عرض سعر) mirroring the company Word template
/// `price_offer_template.docx`: a single item row whose total is
/// calculated automatically (qty x unit price), with the subtotal shown
/// as a number and in Arabic words. Tax is excluded, as in the template.
class PriceOffer extends Equatable {
  PriceOffer({
    required this.id,
    String? date,
    this.offerNumber = '',
    this.project = '',
    this.subject = defaultSubject,
    this.attn = '',
    this.tel = '',
    this.email = '',
    this.rev = '',
    this.capacityGpm = defaultCapacityGpm,
    this.pressureBar = defaultPressureBar,
    this.electricMotorHp = defaultElectricMotorHp,
    this.dieselEngineHp = defaultDieselEngineHp,
    this.jockeyPumpHp = defaultJockeyPumpHp,
    this.brand = defaultBrand,
    this.brandArabic = defaultBrandArabic,
    this.countryOfOrigin = defaultCountryOfOrigin,
    this.countryOfOriginArabic = defaultCountryOfOriginArabic,
    this.itemDescription = defaultItemDescription,
    this.extraItem = '',
    this.unit = defaultUnit,
    this.qty = '1',
    this.unitPrice = '',
    this.capacityTestPrice = '',
    this.pipesTestPrice = '',
    this.faucetTestPrice = '',
    this.footerPhone = defaultFooterPhone,
    this.footerAddress = defaultFooterAddress,
    this.language = defaultLanguage,
    DateTime? createdAt,
  }) : date = date ?? _today(),
       createdAt = createdAt ?? DateTime.now();

  static String _today() {
    final now = DateTime.now();
    String two(int v) => v.toString().padLeft(2, '0');
    return '${two(now.day)} / ${two(now.month)} / ${now.year}';
  }

  static const String defaultLanguage = 'ar';
  static const String defaultSubject =
      'توريد مجموعة طلمبات إطفاء حريق 250 جالون/دقيقة عند ضغط 8 بار';
  static const String defaultSubjectEnglish =
      'SUPPLY FIRE FIGHTING PUMP SET 250 GPM @ 8 BAR';
  static const String defaultCapacityGpm = '250';
  static const String defaultPressureBar = '8';
  static const String defaultElectricMotorHp = '40';
  static const String defaultDieselEngineHp = '58';
  static const String defaultJockeyPumpHp = '3';
  static const String defaultUnit = 'Set';
  static const String defaultBrand = 'THE HAMMER';
  static const String defaultBrandArabic = 'THE HAMMER';
  static const String defaultCountryOfOrigin = 'Italy';
  static const String defaultCountryOfOriginArabic = 'إيطالي';

  /// Quick brand/country presets: (brand, brandArabic, country,
  /// countryArabic adjective). Picking one fills the four fields at
  /// once; every field stays freely editable afterwards for any other
  /// brand/country.
  static const List<(String, String, String, String)> brandPresets = [
    (
      defaultBrand,
      defaultBrandArabic,
      defaultCountryOfOrigin,
      defaultCountryOfOriginArabic,
    ),
    ('Fire Shield', 'Fire Shield', 'China', 'صيني'),
  ];
  static const String defaultFooterPhone = '01014296300 - 01212597432';
  static const String defaultFooterAddress =
      '21 شارع الألفي - محل 41 - الأزبكية - القاهرة - مصر';
  static const String footerEmails =
      'info@thehammer.uk  |  moamen@ietfsystem.com';
  static const String footerWebsites =
      'www.thehammer.uk  |  www.ietfsystem.com';

  /// Clickable footer links (label, destination) for the generated PDF.
  static const List<(String, String)> footerEmailLinks = [
    ('info@thehammer.uk', 'mailto:info@thehammer.uk'),
    ('moamen@ietfsystem.com', 'mailto:moamen@ietfsystem.com'),
  ];
  static const List<(String, String)> footerWebsiteLinks = [
    ('www.thehammer.uk', 'https://www.thehammer.uk'),
    ('www.ietfsystem.com', 'https://www.ietfsystem.com'),
  ];

  /// Default single-item description (Arabic block), verbatim from the
  /// Word template. Fully editable.
  static const String defaultItemDescription =
      'توريد مجموعة طلمبات إطفاء حريق كاملة قدرة 250 جالون/دقيقة عند ضغط 8 بار — شاملة الآتي:\n'
      '• طلمبة حريق ديزل احتياطية ماركة THE HAMMER إيطالي مزودة بمحرك ديزل إيطالي THE HAMMER قدرة 58 حصان + تانك سولار وبطاريات.\n'
      '• طلمبة حريق كهرباء رئيسية ماركة THE HAMMER إيطالي مزودة بمحرك كهرباء إيطالي THE HAMMER قدرة 40 حصان.\n'
      '• طلمبة جوكي تعويضية رأسية إيطالي قدرة 3 حصان.\n'
      '• لوحات تحكم وتشغيل وحماية أوتوماتيكية منفصلة (لوحة للديزل + لوحة للكهرباء + لوحة للجوكي).\n'
      '• هيدرات السحب والطرد من المواسير السيملس جدول 40.\n'
      '• محابس بوابة للسحب والطرد تركي OS&Y + محابس عدم رجوع تركي + وصلات مرنة.\n'
      '• محبس بوابة + محبس عدم رجوع لخط طلمبة الجوكي.\n'
      '• بريشر سويتش + عداد ضغط + شاسيه حديد مجمع للوحدات.\n'
      '• الغرفة شاملة جميع الإكسسوارات (تيهات، كيعان، فلانشات، وصلات ومواسير جدول 40) ومجمعة وجاهزة على التشغيل.';

  /// English counterpart of [defaultItemDescription].
  static const String defaultItemDescriptionEnglish =
      'SUPPLY THE HAMMER FIRE PUMP SET — 250 GPM @ 8 BAR\n'
      '• Main Electric Pump: THE HAMMER Centrifugal Fire Pump (Italy), 250 GPM @ 8 Bar, coupled with THE HAMMER Electric Motor (Italy), 40 HP, Non-UL.\n'
      '• Standby Diesel Pump: THE HAMMER Centrifugal Fire Pump (Italy), 250 GPM @ 8 Bar, coupled with THE HAMMER Diesel Engine (Italy), 58 HP, Non-UL, complete with Fuel Tank & Batteries.\n'
      '• Jockey Pump: Vertical Multistage Jockey Pump (Italy), 3 HP.\n'
      '• Control Panels: Dedicated Automatic Control & Protection Panel for each pump (Electric, Diesel & Jockey).';

  /// Canonical display form for a spec value: Arabic-Indic digits become
  /// ASCII, and a trailing `.0` is dropped (8.0 -> 8) while real decimals
  /// are kept (8.5 -> 8.5). Non-numeric input is returned trimmed.
  static String formatSpecValue(String value) {
    final normalized = AppValidators.normalizeDigits(value.trim());
    final parsed = double.tryParse(normalized);
    if (parsed == null) return normalized;
    if (parsed == parsed.truncateToDouble()) {
      return parsed.toInt().toString();
    }
    var text = parsed.toString();
    while (text.contains('.') && text.endsWith('0')) {
      text = text.substring(0, text.length - 1);
    }
    if (text.endsWith('.')) text = text.substring(0, text.length - 1);
    return text;
  }

  static String generatedSubject({
    required String capacityGpm,
    required String pressureBar,
    String language = defaultLanguage,
  }) => language == 'en'
      ? 'SUPPLY FIRE FIGHTING PUMP SET ${formatSpecValue(capacityGpm)} GPM @ '
            '${formatSpecValue(pressureBar)} BAR'
      : 'توريد مجموعة طلمبات إطفاء حريق ${formatSpecValue(capacityGpm)} '
            'جالون/دقيقة عند ضغط ${formatSpecValue(pressureBar)} بار';

  static final RegExp _generatedSubjectPattern = RegExp(
    r'^(SUPPLY FIRE FIGHTING PUMP SET \S+ GPM @ \S+ BAR|'
    r'توريد مجموعة طلمبات إطفاء حريق \S+ جالون/دقيقة عند ضغط \S+ بار)$',
  );

  /// True while the subject still follows the auto-generated pattern, so a
  /// spec change may safely refresh it. A manually edited subject that no
  /// longer matches is left untouched.
  static bool isGeneratedSubject(String subject) =>
      _generatedSubjectPattern.hasMatch(subject.trim());

  /// Capacity/pressure pattern inside a subject, e.g. `1000 GPM @ 10 BAR`,
  /// `1000 GPM and 10 bar` or `1000GPM@10Bar`. Groups: 1 = capacity,
  /// 2 = separator (kept verbatim when rewriting), 3 = pressure,
  /// 4 = trailing ` BAR` part (kept verbatim).
  static final RegExp _subjectSpecsPattern = RegExp(
    r'(\d+(?:\.\d+)?)(\s*GPM\b[^0-9]{0,20}?)(\d+(?:\.\d+)?)(\s*BAR\b)',
    caseSensitive: false,
  );

  static final RegExp _arabicSubjectSpecsPattern = RegExp(
    r'(\d+(?:\.\d+)?)(\s*جالون/دقيقة[^0-9]{0,20}?)(\d+(?:\.\d+)?)(\s*بار)',
  );

  /// Parses capacity (GPM) and pressure (Bar) out of a manually edited
  /// subject so the spec fields and the generated description can follow
  /// it. Accepts Arabic-Indic digits and decimals. Returns null when the
  /// subject has no such pattern or the values are not positive, in which
  /// case the specs must be left unchanged.
  static ({String capacityGpm, String pressureBar})? parseSubjectSpecs(
    String subject,
  ) {
    final normalized = AppValidators.normalizeDigits(
      subject,
    ).replaceAll('٫', '.');
    var match = _subjectSpecsPattern.firstMatch(normalized);
    match ??= _arabicSubjectSpecsPattern.firstMatch(normalized);
    if (match == null) return null;
    final capacity = double.tryParse(match.group(1)!);
    final pressure = double.tryParse(match.group(3)!);
    if (capacity == null || pressure == null) return null;
    if (capacity <= 0 || pressure <= 0) return null;
    return (
      capacityGpm: formatSpecValue(match.group(1)!),
      pressureBar: formatSpecValue(match.group(3)!),
    );
  }

  /// Rewrites the capacity/pressure numbers inside [subject] with the
  /// given spec values, preserving the surrounding wording and style
  /// (e.g. `1000 GPM and 10 bar` -> `500 GPM and 10 bar`). A subject
  /// without the pattern is returned unchanged.
  static String replaceSubjectSpecs(
    String subject, {
    required String capacityGpm,
    required String pressureBar,
  }) {
    final normalized = AppValidators.normalizeDigits(
      subject,
    ).replaceAll('٫', '.');
    final pattern = _subjectSpecsPattern.hasMatch(normalized)
        ? _subjectSpecsPattern
        : _arabicSubjectSpecsPattern;
    if (!pattern.hasMatch(normalized)) return subject;
    return normalized.replaceFirstMapped(
      pattern,
      (m) =>
          '${formatSpecValue(capacityGpm)}${m.group(2)}'
          '${formatSpecValue(pressureBar)}${m.group(4)}',
    );
  }

  /// The template item description with the pump-set specs substituted in
  /// every place they appear (English block first, then Arabic block).
  /// With the default specs this is exactly [defaultItemDescription].
  static String generatedItemDescription({
    required String capacityGpm,
    required String pressureBar,
    required String electricMotorHp,
    required String dieselEngineHp,
    required String jockeyPumpHp,
    String brand = defaultBrand,
    String brandArabic = defaultBrandArabic,
    String countryOfOrigin = defaultCountryOfOrigin,
    String countryOfOriginArabic = defaultCountryOfOriginArabic,
    String language = defaultLanguage,
  }) {
    final gpm = formatSpecValue(capacityGpm);
    final bar = formatSpecValue(pressureBar);
    final electric = formatSpecValue(electricMotorHp);
    final diesel = formatSpecValue(dieselEngineHp);
    final jockey = formatSpecValue(jockeyPumpHp);
    final brandText = brand.trim().isEmpty ? defaultBrand : brand.trim();
    final brandArText = brandArabic.trim().isEmpty
        ? brandText
        : brandArabic.trim();
    final countryText = countryOfOrigin.trim().isEmpty
        ? defaultCountryOfOrigin
        : countryOfOrigin.trim();
    final countryArText = countryOfOriginArabic.trim().isEmpty
        ? countryText
        : countryOfOriginArabic.trim();
    if (language == 'en') {
      return 'SUPPLY $brandText FIRE PUMP SET — $gpm GPM @ $bar BAR\n'
          '• Main Electric Pump: $brandText Centrifugal Fire Pump ($countryText), $gpm GPM @ $bar Bar, coupled with $brandText Electric Motor ($countryText), $electric HP, Non-UL.\n'
          '• Standby Diesel Pump: $brandText Centrifugal Fire Pump ($countryText), $gpm GPM @ $bar Bar, coupled with $brandText Diesel Engine ($countryText), $diesel HP, Non-UL, complete with Fuel Tank & Batteries.\n'
          '• Jockey Pump: Vertical Multistage Jockey Pump ($countryText), $jockey HP.\n'
          '• Control Panels: Dedicated Automatic Control & Protection Panel for each pump (Electric, Diesel & Jockey).';
    }
    return 'توريد مجموعة طلمبات إطفاء حريق كاملة قدرة $gpm جالون/دقيقة عند ضغط $bar بار — شاملة الآتي:\n'
        '• طلمبة حريق ديزل احتياطية ماركة $brandArText $countryArText مزودة بمحرك ديزل $countryArText $brandArText قدرة $diesel حصان + تانك سولار وبطاريات.\n'
        '• طلمبة حريق كهرباء رئيسية ماركة $brandArText $countryArText مزودة بمحرك كهرباء $countryArText $brandArText قدرة $electric حصان.\n'
        '• طلمبة جوكي تعويضية رأسية $countryArText قدرة $jockey حصان.\n'
        '• لوحات تحكم وتشغيل وحماية أوتوماتيكية منفصلة (لوحة للديزل + لوحة للكهرباء + لوحة للجوكي).\n'
        '• هيدرات السحب والطرد من المواسير السيملس جدول 40.\n'
        '• محابس بوابة للسحب والطرد تركي OS&Y + محابس عدم رجوع تركي + وصلات مرنة.\n'
        '• محبس بوابة + محبس عدم رجوع لخط طلمبة الجوكي.\n'
        '• بريشر سويتش + عداد ضغط + شاسيه حديد مجمع للوحدات.\n'
        '• الغرفة شاملة جميع الإكسسوارات (تيهات، كيعان، فلانشات، وصلات ومواسير جدول 40) ومجمعة وجاهزة على التشغيل.';
  }

  final String id;
  final String date;
  final String offerNumber;
  final String project;
  final String subject;
  final String attn;
  final String tel;
  final String email;
  final String rev;
  final String capacityGpm;
  final String pressureBar;
  final String electricMotorHp;
  final String dieselEngineHp;
  final String jockeyPumpHp;
  final String brand;
  final String brandArabic;
  final String countryOfOrigin;
  final String countryOfOriginArabic;
  final String itemDescription;

  /// Optional extra item/notes line (بند إضافي). Empty by default and
  /// omitted from the PDF when empty.
  final String extraItem;
  final String unit;
  final String qty;
  final String unitPrice;
  final String capacityTestPrice;
  final String pipesTestPrice;
  final String faucetTestPrice;
  final String footerPhone;
  final String footerAddress;

  /// Offer language: 'ar' (default) or 'en'.
  final String language;
  final DateTime createdAt;

  bool get isEnglish => language == 'en';
  bool get isArabic => !isEnglish;

  double get qtyValue =>
      double.tryParse(AppValidators.normalizeDigits(qty.trim())) ?? 0;
  double get unitPriceValue =>
      double.tryParse(
        AppValidators.normalizeDigits(unitPrice.trim()).replaceAll(',', ''),
      ) ??
      0;

  double _money(String v) =>
      double.tryParse(
        AppValidators.normalizeDigits(v.trim()).replaceAll(',', ''),
      ) ??
      0;
  double get capacityTestPriceValue => _money(capacityTestPrice);
  double get pipesTestPriceValue => _money(pipesTestPrice);
  double get faucetTestPriceValue => _money(faucetTestPrice);
  double get testsTotal =>
      capacityTestPriceValue + pipesTestPriceValue + faucetTestPriceValue;
  String get formattedCapacityTestPrice =>
      AmountInWords.formatMoney(capacityTestPriceValue);
  String get formattedPipesTestPrice =>
      AmountInWords.formatMoney(pipesTestPriceValue);
  String get formattedFaucetTestPrice =>
      AmountInWords.formatMoney(faucetTestPriceValue);

  /// Group total: qty x unit price + capacity test + pipes test prices.
  double get totalPrice => qtyValue * unitPriceValue + testsTotal;
  double get subtotal => totalPrice;

  String get formattedUnitPrice =>
      unitPrice.trim().isEmpty ? '' : AmountInWords.formatMoney(unitPriceValue);
  String get formattedTotal => AmountInWords.formatMoney(totalPrice);
  String get formattedSubtotal => formattedTotal;
  String get subtotalInWords => AmountInWords.egpInWords(subtotal);
  String get subtotalInWordsEnglish =>
      AmountInWords.egpInWordsEnglish(subtotal);

  PriceOffer copyWith({
    String? id,
    String? date,
    String? offerNumber,
    String? project,
    String? subject,
    String? attn,
    String? tel,
    String? email,
    String? rev,
    String? capacityGpm,
    String? pressureBar,
    String? electricMotorHp,
    String? dieselEngineHp,
    String? jockeyPumpHp,
    String? brand,
    String? brandArabic,
    String? countryOfOrigin,
    String? countryOfOriginArabic,
    String? itemDescription,
    String? extraItem,
    String? unit,
    String? qty,
    String? unitPrice,
    String? capacityTestPrice,
    String? pipesTestPrice,
    String? faucetTestPrice,
    String? footerPhone,
    String? footerAddress,
    String? language,
    DateTime? createdAt,
  }) {
    return PriceOffer(
      id: id ?? this.id,
      date: date ?? this.date,
      offerNumber: offerNumber ?? this.offerNumber,
      project: project ?? this.project,
      subject: subject ?? this.subject,
      attn: attn ?? this.attn,
      tel: tel ?? this.tel,
      email: email ?? this.email,
      rev: rev ?? this.rev,
      capacityGpm: capacityGpm ?? this.capacityGpm,
      pressureBar: pressureBar ?? this.pressureBar,
      electricMotorHp: electricMotorHp ?? this.electricMotorHp,
      dieselEngineHp: dieselEngineHp ?? this.dieselEngineHp,
      jockeyPumpHp: jockeyPumpHp ?? this.jockeyPumpHp,
      brand: brand ?? this.brand,
      brandArabic: brandArabic ?? this.brandArabic,
      countryOfOrigin: countryOfOrigin ?? this.countryOfOrigin,
      countryOfOriginArabic:
          countryOfOriginArabic ?? this.countryOfOriginArabic,
      itemDescription: itemDescription ?? this.itemDescription,
      extraItem: extraItem ?? this.extraItem,
      unit: unit ?? this.unit,
      qty: qty ?? this.qty,
      unitPrice: unitPrice ?? this.unitPrice,
      capacityTestPrice: capacityTestPrice ?? this.capacityTestPrice,
      pipesTestPrice: pipesTestPrice ?? this.pipesTestPrice,
      faucetTestPrice: faucetTestPrice ?? this.faucetTestPrice,
      footerPhone: footerPhone ?? this.footerPhone,
      footerAddress: footerAddress ?? this.footerAddress,
      language: language ?? this.language,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'date': date,
    'offerNumber': offerNumber,
    'project': project,
    'subject': subject,
    'attn': attn,
    'tel': tel,
    'email': email,
    'rev': rev,
    'capacityGpm': capacityGpm,
    'pressureBar': pressureBar,
    'electricMotorHp': electricMotorHp,
    'dieselEngineHp': dieselEngineHp,
    'jockeyPumpHp': jockeyPumpHp,
    'brand': brand,
    'brandArabic': brandArabic,
    'countryOfOrigin': countryOfOrigin,
    'countryOfOriginArabic': countryOfOriginArabic,
    'itemDescription': itemDescription,
    'extraItem': extraItem,
    'unit': unit,
    'qty': qty,
    'unitPrice': unitPrice,
    'capacityTestPrice': capacityTestPrice,
    'pipesTestPrice': pipesTestPrice,
    'faucetTestPrice': faucetTestPrice,
    'footerPhone': footerPhone,
    'footerAddress': footerAddress,
    'language': language,
    'createdAt': createdAt.toIso8601String(),
  };

  factory PriceOffer.fromJson(Map<String, dynamic> json) {
    String specValue(String key, String fallback) {
      final value = json[key];
      if (value == null) return fallback;
      final text = value.toString().trim();
      return text.isEmpty ? fallback : text;
    }

    return PriceOffer(
      id: json['id'] as String? ?? '',
      date: json['date'] as String? ?? '',
      offerNumber: json['offerNumber'] as String? ?? '',
      project: json['project'] as String? ?? '',
      subject: json['subject'] as String? ?? defaultSubject,
      attn: json['attn'] as String? ?? '',
      tel: json['tel'] as String? ?? '',
      email: json['email'] as String? ?? '',
      rev: json['rev'] as String? ?? '',
      // Old saved offers have no spec fields; fall back to the template
      // defaults so they still load and duplicate correctly.
      capacityGpm: specValue('capacityGpm', defaultCapacityGpm),
      pressureBar: specValue('pressureBar', defaultPressureBar),
      electricMotorHp: specValue('electricMotorHp', defaultElectricMotorHp),
      dieselEngineHp: specValue('dieselEngineHp', defaultDieselEngineHp),
      jockeyPumpHp: specValue('jockeyPumpHp', defaultJockeyPumpHp),
      // Old saved offers have no brand/country; they were all the
      // default Italian THE HAMMER template.
      brand: specValue('brand', defaultBrand),
      brandArabic: specValue('brandArabic', defaultBrandArabic),
      countryOfOrigin: specValue('countryOfOrigin', defaultCountryOfOrigin),
      countryOfOriginArabic: specValue(
        'countryOfOriginArabic',
        defaultCountryOfOriginArabic,
      ),
      itemDescription:
          json['itemDescription'] as String? ?? defaultItemDescription,
      extraItem: json['extraItem'] as String? ?? '',
      unit: json['unit'] as String? ?? defaultUnit,
      qty: json['qty'] as String? ?? '1',
      unitPrice: json['unitPrice'] as String? ?? '',
      capacityTestPrice: json['capacityTestPrice'] as String? ?? '',
      pipesTestPrice: json['pipesTestPrice'] as String? ?? '',
      faucetTestPrice: json['faucetTestPrice'] as String? ?? '',
      footerPhone: json['footerPhone'] as String? ?? defaultFooterPhone,
      footerAddress: json['footerAddress'] as String? ?? defaultFooterAddress,
      language: json['language'] == 'en' ? 'en' : 'ar',
      createdAt:
          DateTime.tryParse(json['createdAt'] as String? ?? '') ??
          DateTime.now(),
    );
  }

  @override
  List<Object?> get props => [
    id,
    date,
    offerNumber,
    project,
    subject,
    attn,
    tel,
    email,
    rev,
    capacityGpm,
    pressureBar,
    electricMotorHp,
    dieselEngineHp,
    jockeyPumpHp,
    brand,
    brandArabic,
    countryOfOrigin,
    countryOfOriginArabic,
    itemDescription,
    extraItem,
    unit,
    qty,
    unitPrice,
    capacityTestPrice,
    pipesTestPrice,
    faucetTestPrice,
    footerPhone,
    footerAddress,
    language,
    createdAt,
  ];
}
