import 'package:flutter/material.dart';
import 'package:thehammer_docs/features/accounts/presentation/accounts_screen.dart';
import 'package:thehammer_docs/features/cash_receipt/domain/entities/cash_receipt.dart';
import 'package:thehammer_docs/features/cash_receipt/presentation/cubit/cash_receipt_form_cubit.dart';
import 'package:thehammer_docs/features/cash_receipt/presentation/screens/cash_receipt_form_screen.dart';
import 'package:thehammer_docs/features/cash_receipt/presentation/screens/cash_receipt_pdf_preview_screen.dart';
import 'package:thehammer_docs/features/documents_history/domain/entities/document_record.dart';
import 'package:thehammer_docs/features/documents_history/presentation/screens/document_details_screen.dart';
import 'package:thehammer_docs/features/documents_history/presentation/screens/documents_history_screen.dart';
import 'package:thehammer_docs/features/home/presentation/screens/home_screen.dart';
import 'package:thehammer_docs/features/price_offer/domain/entities/price_offer.dart';
import 'package:thehammer_docs/features/price_offer/presentation/cubit/price_offer_form_cubit.dart';
import 'package:thehammer_docs/features/price_offer/presentation/screens/price_offer_form_screen.dart';
import 'package:thehammer_docs/features/price_offer/presentation/screens/price_offer_pdf_preview_screen.dart';
import 'package:thehammer_docs/features/settings/presentation/screens/settings_screen.dart';
import 'package:thehammer_docs/features/splash/presentation/screens/splash_screen.dart';

class AppRouter {
  AppRouter._();

  static const String splash = '/splash';
  static const String home = '/';
  static const String accounts = '/accounts';
  // Removed sections kept as constants so legacy history code compiles;
  // they have no route case and fall through to home.
  static const String firePumpForm = '/removed-fire-pump';
  static const String pdfPreview = '/removed-pdf-preview';
  static const String authorizationForm = '/removed-authorization';
  static const String authorizationPdfPreview =
      '/removed-authorization-preview';
  static const String priceOfferForm = '/price-offer-form';
  static const String priceOfferPdfPreview = '/price-offer-pdf-preview';
  static const String cashReceiptForm = '/cash-receipt-form';
  static const String cashReceiptPdfPreview = '/cash-receipt-pdf-preview';
  static const String history = '/history';
  static const String documentDetails = '/document-details';
  static const String settings = '/settings';

  static Route<dynamic> onGenerateRoute(RouteSettings routeSettings) {
    switch (routeSettings.name) {
      case splash:
        return MaterialPageRoute(builder: (_) => const SplashScreen());

      case home:
        return MaterialPageRoute(builder: (_) => const HomeScreen());

      case accounts:
        return MaterialPageRoute(builder: (_) => const AccountsScreen());

      case priceOfferForm:
        final initial = routeSettings.arguments as PriceOffer?;
        return MaterialPageRoute(
          builder: (_) => PriceOfferFormScreen(
            initialOffer: initial,
            isDuplicate: initial != null,
          ),
        );

      case priceOfferPdfPreview:
        final cubit = routeSettings.arguments as PriceOfferFormCubit;
        return MaterialPageRoute(
          builder: (_) => PriceOfferPdfPreviewScreen(formCubit: cubit),
        );

      case cashReceiptForm:
        final initial = routeSettings.arguments as CashReceipt?;
        return MaterialPageRoute(
          builder: (_) => CashReceiptFormScreen(
            initialReceipt: initial,
            isDuplicate: initial != null,
          ),
        );

      case cashReceiptPdfPreview:
        final cubit = routeSettings.arguments as CashReceiptFormCubit;
        return MaterialPageRoute(
          builder: (_) => CashReceiptPdfPreviewScreen(formCubit: cubit),
        );

      case history:
        return MaterialPageRoute(
          builder: (_) => const DocumentsHistoryScreen(),
        );

      case documentDetails:
        final record = routeSettings.arguments as DocumentRecord;
        return MaterialPageRoute(
          builder: (_) => DocumentDetailsScreen(record: record),
        );

      case settings:
        return MaterialPageRoute(builder: (_) => const SettingsScreen());

      default:
        return MaterialPageRoute(builder: (_) => const HomeScreen());
    }
  }
}
