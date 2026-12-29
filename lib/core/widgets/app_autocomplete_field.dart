// ignore_for_file: deprecated_member_use
// (material.dart import matches the rest of the codebase.)

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:thehammer_docs/app/theme/app_theme.dart';

/// A [TextFormField] with a dropdown of suggestions from previously saved
/// documents, styled like the rest of the app (RTL-friendly).
///
/// Typing freely works exactly like a plain field: [onChanged] fires for
/// every keystroke. Picking a suggestion writes its display text into
/// [controller], fires [onChanged] with that text, then [onSelected] so
/// the caller can fill related fields.
class AppAutocompleteField<T extends Object> extends StatefulWidget {
  const AppAutocompleteField({
    super.key,
    required this.controller,
    required this.optionsBuilder,
    required this.displayStringForOption,
    required this.onChanged,
    this.onSelected,
    this.subtitleForOption,
    this.decoration = const InputDecoration(),
    this.validator,
    this.textDirection = TextDirection.rtl,
    this.textAlign = TextAlign.start,
    this.keyboardType,
    this.maxLines = 1,
    this.minLines,
  });

  final TextEditingController controller;

  /// Suggestions for the current query text. Return empty to hide the
  /// dropdown (e.g. empty query, no matches, or exact current value).
  final List<T> Function(String query) optionsBuilder;

  final String Function(T option) displayStringForOption;
  final String? Function(T option)? subtitleForOption;
  final ValueChanged<String> onChanged;
  final ValueChanged<T>? onSelected;
  final InputDecoration decoration;
  final FormFieldValidator<String>? validator;
  final TextDirection textDirection;
  final TextAlign textAlign;
  final TextInputType? keyboardType;
  final int maxLines;
  final int? minLines;

  @override
  State<AppAutocompleteField<T>> createState() =>
      _AppAutocompleteFieldState<T>();
}

class _AppAutocompleteFieldState<T extends Object>
    extends State<AppAutocompleteField<T>> {
  final FocusNode _focusNode = FocusNode();

  @override
  void dispose() {
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        return RawAutocomplete<T>(
          textEditingController: widget.controller,
          focusNode: _focusNode,
          displayStringForOption: widget.displayStringForOption,
          optionsBuilder: (value) => widget.optionsBuilder(value.text),
          onSelected: (option) {
            final text = widget.displayStringForOption(option);
            widget.controller.value = TextEditingValue(
              text: text,
              selection: TextSelection.collapsed(offset: text.length),
            );
            widget.onChanged(text);
            widget.onSelected?.call(option);
          },
          fieldViewBuilder: (context, controller, focusNode, onSubmitted) {
            return TextFormField(
              controller: controller,
              focusNode: focusNode,
              textDirection: widget.textDirection,
              textAlign: widget.textAlign,
              keyboardType: widget.keyboardType,
              maxLines: widget.maxLines,
              minLines: widget.minLines,
              decoration: widget.decoration.suffixIcon == null
                  ? widget.decoration.copyWith(
                      suffixIcon: const Icon(
                        Icons.history,
                        size: 18,
                        color: AppTheme.textSecondary,
                      ),
                    )
                  : widget.decoration,
              validator: widget.validator,
              onChanged: widget.onChanged,
              onFieldSubmitted: (_) => onSubmitted(),
            );
          },
          optionsViewBuilder: (context, onSelected, options) {
            return Align(
              alignment: AlignmentDirectional.topStart,
              child: Material(
                elevation: 4,
                color: AppTheme.surfaceColor,
                borderRadius: BorderRadius.circular(10.r),
                clipBehavior: Clip.antiAlias,
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    maxWidth: constraints.maxWidth,
                    maxHeight: 240.h,
                  ),
                  child: ListView.builder(
                    padding: EdgeInsets.zero,
                    shrinkWrap: true,
                    itemCount: options.length,
                    itemBuilder: (context, index) {
                      final option = options.elementAt(index);
                      final subtitle = widget.subtitleForOption?.call(option);
                      return ListTile(
                        dense: true,
                        leading: const Icon(
                          Icons.history,
                          size: 18,
                          color: AppTheme.accentColor,
                        ),
                        title: Text(
                          widget.displayStringForOption(option),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontFamily: 'Tajawal',
                            fontSize: 14.sp,
                            color: AppTheme.textPrimary,
                          ),
                        ),
                        subtitle: (subtitle == null || subtitle.isEmpty)
                            ? null
                            : Text(
                                subtitle,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontFamily: 'Tajawal',
                                  fontSize: 12.sp,
                                  color: AppTheme.textSecondary,
                                ),
                              ),
                        onTap: () => onSelected(option),
                      );
                    },
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }
}
