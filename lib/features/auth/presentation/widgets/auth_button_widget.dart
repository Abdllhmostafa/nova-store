import 'package:flutter/material.dart';
import 'package:nova_store/core/theme/theme.dart';

class AuthButtonWidget extends StatelessWidget {
  final String text;
  final VoidCallback? onPressed;
  final bool isLoading;
  final Color? backgroundColor;
  final Color? textColor;
  final double height;

  const AuthButtonWidget({
    super.key,
    required this.text,
    required this.onPressed,
    this.isLoading = false,
    this.backgroundColor,
    this.textColor,
    this.height = 52,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final fg = textColor ?? scheme.onPrimary;

    return SizedBox(
      height: height,
      width: double.infinity,
      child: ElevatedButton(
        style: backgroundColor != null || textColor != null
            ? ElevatedButton.styleFrom(
                backgroundColor: backgroundColor ?? scheme.primary,
                foregroundColor: fg,
                shape: const RoundedRectangleBorder(
                  borderRadius: AppRadius.control,
                ),
                elevation: 0,
              )
            : null,
        onPressed: isLoading ? null : onPressed,
        child: isLoading
            ? SizedBox(
                width: 22,
                height: 22,
                child: CircularProgressIndicator(strokeWidth: 2, color: fg),
              )
            : Text(text),
      ),
    );
  }
}
