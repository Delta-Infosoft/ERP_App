// app_text_field.dart
// Rounded outlined text field used on sign-in and forms.

import 'package:erp_app/CONSTANT/app_color.dart';
import 'package:erp_app/CONSTANT/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class AppTextField extends StatelessWidget {
  final TextEditingController controller;
  final String hint;
  final TextInputType keyboardType;
  final List<TextInputFormatter>? inputFormatters;
  final ValueChanged<String>? onChanged;
  final TextInputAction textInputAction;
  final Color borderColor;
  final bool obscureText;
  final Widget? suffixIcon;
  final ValueChanged<String>? onSubmitted;

  const AppTextField({
    super.key,
    required this.controller,
    this.hint = '',
    this.keyboardType = TextInputType.text,
    this.inputFormatters,
    this.onChanged,
    this.textInputAction = TextInputAction.next,
    this.borderColor = AppColors.inputBorder,
    this.obscureText = false,
    this.suffixIcon,
    this.onSubmitted,
  });

  @override
  Widget build(BuildContext context) {
    final b = AppBrand.of(context);
    OutlineInputBorder border(Color c, double w) => OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: BorderSide(color: c, width: w),
    );
    return SizedBox(
      height: 48,
      child: TextField(
        controller: controller,
        keyboardType: keyboardType,
        inputFormatters: inputFormatters,
        onChanged: onChanged,
        onSubmitted: onSubmitted,
        obscureText: obscureText,
        autocorrect: false,
        enableSuggestions: !obscureText,
        textInputAction: textInputAction,
        style: b.font(size: 15, color: b.text),
        decoration: InputDecoration(
          hintText: hint,
          suffixIcon: suffixIcon,
          hintStyle: b.font(size: 15, color: AppColors.hintText),
          filled: true,
          fillColor: b.surface,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 14,
            vertical: 13,
          ),
          enabledBorder: border(borderColor, 1),
          focusedBorder: border(b.brand, 2),
        ),
      ),
    );
  }
}
