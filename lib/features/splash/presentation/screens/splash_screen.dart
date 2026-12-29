import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:thehammer_docs/app/router/app_router.dart';
import 'package:thehammer_docs/app/theme/app_theme.dart';
import 'package:thehammer_docs/core/constants/app_strings.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({
    super.key,
    this.autoNavigate = true,
    this.displayDuration = const Duration(milliseconds: 1600),
  });

  final bool autoNavigate;
  final Duration displayDuration;

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    if (widget.autoNavigate) {
      _timer = Timer(widget.displayDuration, _goHome);
    }
  }

  void _goHome() {
    if (!mounted) return;
    Navigator.of(context).pushNamedAndRemoveUntil(
      AppRouter.home,
      (_) => false,
    );
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.splashBackground,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final maxHeight = constraints.maxHeight;
            final hammerSize = (maxHeight * 0.28).clamp(160.0, 240.0);
            final ietfsWidth = (constraints.maxWidth * 0.78).clamp(220.0, 340.0);

            return Padding(
              padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 24.h),
              child: Column(
                children: [
                  const Spacer(flex: 2),

                  // THEHAMMER official logo (placed on medium cool silver-slate
                  // surface so both white "THE" and crimson "HAMMER" remain crisp)
                  Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: 22.w,
                      vertical: 18.h,
                    ),
                    decoration: BoxDecoration(
                      // color: const Color(0xFFBAC6D4),
                      borderRadius: BorderRadius.circular(22.r),
                      // border: Border.all(
                      //   color: Colors.white.withValues(alpha: 0.35),
                      //   width: 1.2,
                      // ),
                    ),
                    child: SizedBox(
                      width: hammerSize,
                      // height: hammerSize,
                      child: ClipRRect(
                        borderRadius: BorderRadiusGeometry.circular(12),
                        child: Image.asset(
                          'assets/images/darkmodelogo.png',
                          fit: BoxFit.fill,
                        ),
                      ),
                    ),
                  ),
                  SizedBox(height: 20.h),

                  // IETFS official logo (placed on clean white card for crisp
                  // dark charcoal & red contrast)
                  Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: 20.w,
                      vertical: 14.h,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(18.r),
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.5),
                        width: 1,
                      ),
                    ),
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                        maxWidth: ietfsWidth,
                        maxHeight: 96.h,
                      ),
                      child: Image.asset(
                        'assets/images/IETFS_Logo.png',
                        fit: BoxFit.contain,
                      ),
                    ),
                  ),

                  SizedBox(height: 28.h),
                  Text(
                    AppStrings.appTitle,
                    textDirection: TextDirection.ltr,
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.8,
                        ),
                  ),
                  SizedBox(height: 6.h),
                  Text(
                    AppStrings.appSubtitle,
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: Colors.white.withValues(alpha: 0.9),
                        ),
                  ),

                  const Spacer(flex: 2),
                  SizedBox(
                    width: 26.w,
                    height: 26.w,
                    child: const CircularProgressIndicator(
                      strokeWidth: 2.5,
                      color: Colors.white,
                    ),
                  ),
                  SizedBox(height: 16.h),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

