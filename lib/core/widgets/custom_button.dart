import 'package:flutter/material.dart';

import '../constants/app_colors.dart';

/// A reusable elevated button to ensure styling consistency
/// and provide out-of-the-box loading state functionality.
class CustomButton extends StatelessWidget {
  /// The text displayed on the button.
  final String text;

  /// The callback executed when the button is pressed.
  /// If [isLoading] is true or [onPressed] is null, the button is disabled.
  final VoidCallback? onPressed;

  /// Whether the button should display a loading indicator instead of [text].
  final bool isLoading;

  /// Optional fixed width for the button. Defaults to double.infinity.
  final double? width;

  const CustomButton({
    super.key,
    required this.text,
    required this.onPressed,
    this.isLoading = false,
    this.width,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width ?? double.infinity,
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          disabledBackgroundColor: AppColors.primary.withValues(alpha: 0.5),
        ),
        onPressed: isLoading ? null : onPressed,
        child: isLoading
            ? const SizedBox(
                height: 20,
                width: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                ),
              )
            : Text(text),
      ),
    );
  }
}
