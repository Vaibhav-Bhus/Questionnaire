import 'package:flutter/material.dart';

/// A reusable form text field widget encapsulating the project's
/// visual decoration rules, icons, and validation structures.
class CustomTextField extends StatelessWidget {
  /// Controls the text being edited.
  final TextEditingController controller;
  
  /// The text to display as the floating label.
  final String labelText;

  /// Icon to display before the text input field.
  final IconData prefixIcon;

  /// Optional function that returns an error string based on the current value.
  final String? Function(String?)? validator;

  /// The type of keyboard to use for editing the text.
  final TextInputType keyboardType;

  /// Whether to hide the text being edited (e.g., for passwords).
  final bool obscureText;

  const CustomTextField({
    super.key,
    required this.controller,
    required this.labelText,
    required this.prefixIcon,
    this.validator,
    this.keyboardType = TextInputType.text,
    this.obscureText = false,
  });

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      decoration: InputDecoration(
        labelText: labelText,
        prefixIcon: Icon(prefixIcon),
      ),
      keyboardType: keyboardType,
      obscureText: obscureText,
      validator: validator,
    );
  }
}
