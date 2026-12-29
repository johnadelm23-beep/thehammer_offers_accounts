import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:thehammer_docs/app/theme/app_theme.dart';

class AppCard extends StatelessWidget {
  const AppCard({
    super.key,
    required this.child,
    this.padding,
    this.margin,
    this.onTap,
    this.borderColor,
    this.backgroundColor,
  });

  final Widget child;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;
  final VoidCallback? onTap;
  final Color? borderColor;
  final Color? backgroundColor;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(14.r);
    final shape = RoundedRectangleBorder(
      borderRadius: radius,
      side: BorderSide(
        color: borderColor ?? AppTheme.borderColor,
        width: 1,
      ),
    );
    final inner = Padding(
      padding: padding ?? EdgeInsets.all(16.w),
      child: child,
    );

    final card = Material(
      color: backgroundColor ?? AppTheme.surfaceColor,
      shape: shape,
      clipBehavior: Clip.antiAlias,
      child: onTap == null
          ? inner
          : InkWell(
              onTap: onTap,
              borderRadius: radius,
              child: inner,
            ),
    );

    if (margin == null) return card;
    return Padding(padding: margin!, child: card);
  }
}
