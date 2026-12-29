import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:thehammer_docs/app/router/app_router.dart';
import 'package:thehammer_docs/app/theme/app_theme.dart';
import 'package:thehammer_docs/core/constants/app_strings.dart';
import 'package:thehammer_docs/core/di/injection_container.dart';
import 'package:thehammer_docs/features/documents_history/presentation/cubit/history_cubit.dart';
import 'package:thehammer_docs/features/home/presentation/cubit/home_cubit.dart';
import 'package:thehammer_docs/features/settings/presentation/cubit/settings_cubit.dart';

class App extends StatelessWidget {
  const App({super.key, this.initialRoute = AppRouter.splash});

  final String initialRoute;

  /// Phone-first layout: on wide screens (web/desktop) the app is
  /// centered in a phone-width column instead of stretching full width.
  static const double maxContentWidth = 560;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth > maxContentWidth
            ? maxContentWidth
            : constraints.maxWidth;
        final mediaQuery = MediaQuery.of(context);
        return ColoredBox(
          color: AppTheme.primaryColor,
          child: Center(
            child: SizedBox(
              width: width,
              child: MediaQuery(
                data: mediaQuery.copyWith(
                  size: Size(width, mediaQuery.size.height),
                ),
                child: _buildApp(constraints.maxWidth),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildApp(double screenWidth) {
    // ScreenUtil scales from the full screen width, so on wide screens
    // widen the design size proportionally: .w units then match the
    // centered maxContentWidth column instead of the whole window.
    final designWidth = screenWidth > maxContentWidth
        ? 390 * screenWidth / maxContentWidth
        : 390.0;
    return ScreenUtilInit(
      designSize: Size(designWidth, 844),
      minTextAdapt: true,
      splitScreenMode: true,
      builder: (_, _) {
        return MultiBlocProvider(
          providers: [
            BlocProvider<HomeCubit>.value(value: sl<HomeCubit>()),
            BlocProvider<HistoryCubit>.value(value: sl<HistoryCubit>()),
            BlocProvider<SettingsCubit>.value(value: sl<SettingsCubit>()),
          ],
          child: MaterialApp(
            title: AppStrings.appTitle,
            debugShowCheckedModeBanner: false,
            theme: AppTheme.buildTheme(),
            locale: const Locale('ar'),
            supportedLocales: const [Locale('ar')],
            localizationsDelegates: const [
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            builder: (context, child) {
              return Directionality(
                textDirection: TextDirection.rtl,
                child: child ?? const SizedBox.shrink(),
              );
            },
            initialRoute: initialRoute,
            onGenerateRoute: AppRouter.onGenerateRoute,
          ),
        );
      },
    );
  }
}
