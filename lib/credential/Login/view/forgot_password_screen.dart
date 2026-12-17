// forgot_password_screen.dart
// Ask for an e-mailed code, then set a new password with it.

import 'package:erp_app/CONSTANT/app_color.dart';
import 'package:erp_app/CONSTANT/app_theme.dart';
import 'package:erp_app/common/widget/app_text_field.dart';
import 'package:erp_app/common/widget/app_ui.dart';
import 'package:erp_app/common/widget/primary_button.dart';
import 'package:erp_app/common/widget/responsive_center.dart';
import 'package:erp_app/credential/Login/viewmodel/forgot_password_viewmodel.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class ForgotPasswordScreen extends StatelessWidget {
  const ForgotPasswordScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final ForgotPasswordViewModel vm = Get.put(ForgotPasswordViewModel());
    final b = AppBrand.of(context);

    return GestureDetector(
      onTap: () => FocusScope.of(context).unfocus(),
      child: Scaffold(
        backgroundColor: b.surface,
        body: Column(
          children: [
            const DetailHeader(title: 'Forgot password'),
            Expanded(
              child: SingleChildScrollView(
                padding: EdgeInsets.fromLTRB(
                  24,
                  22,
                  24,
                  24 + MediaQuery.paddingOf(context).bottom,
                ),
                child: ResponsiveCenter(
                  child: Obx(
                    () => Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: vm.sentMessage.value.isEmpty
                          ? _askCode(vm, b)
                          : _newPassword(vm, b),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  List<Widget> _askCode(ForgotPasswordViewModel vm, AppBrand b) => [
    Text(
      'We will e-mail a code to the address saved for your username.',
      style: b.font(size: 13, color: b.textMuted),
    ),
    const SizedBox(height: 16),
    _label('Client name', b),
    AppTextField(
      controller: vm.clientController,
      hint: 'Enter your client name',
    ),
    const SizedBox(height: 14),
    _label('Username', b),
    AppTextField(
      controller: vm.userController,
      hint: 'Enter your username',
      textInputAction: TextInputAction.done,
      onSubmitted: (_) => vm.sendCode(),
    ),
    const SizedBox(height: 20),
    PrimaryButton(
      label: 'Send code',
      isLoading: vm.isLoading.value,
      onPressed: vm.sendCode,
    ),
  ];

  List<Widget> _newPassword(ForgotPasswordViewModel vm, AppBrand b) {
    final eye = IconButton(
      onPressed: vm.togglePassword,
      tooltip: vm.hidePassword.value ? 'Show password' : 'Hide password',
      icon: Icon(
        vm.hidePassword.value
            ? Icons.visibility_outlined
            : Icons.visibility_off_outlined,
        size: 20,
        color: AppColors.hintText,
      ),
    );
    return [
      Text(vm.sentMessage.value, style: b.font(size: 13, color: b.textMuted)),
      const SizedBox(height: 16),
      _label('Code from the e-mail', b),
      AppTextField(controller: vm.codeController, hint: 'Enter the code'),
      const SizedBox(height: 14),
      _label('New password', b),
      AppTextField(
        controller: vm.passwordController,
        hint: 'Enter a new password',
        obscureText: vm.hidePassword.value,
        suffixIcon: eye,
      ),
      const SizedBox(height: 14),
      _label('Confirm new password', b),
      AppTextField(
        controller: vm.confirmController,
        hint: 'Enter it again',
        obscureText: vm.hidePassword.value,
        textInputAction: TextInputAction.done,
        onSubmitted: (_) => vm.resetPassword(),
      ),
      const SizedBox(height: 20),
      PrimaryButton(
        label: 'Set new password',
        isLoading: vm.isLoading.value,
        onPressed: vm.resetPassword,
      ),
      const SizedBox(height: 8),
      Wrap(
        alignment: WrapAlignment.spaceBetween,
        children: [
          _link('Change username', vm.changeUser, b),
          _link('Send code again', vm.sendCode, b),
        ],
      ),
    ];
  }

  Widget _label(String text, AppBrand b) => Padding(
    padding: const EdgeInsets.only(bottom: 6),
    child: Text(text, style: b.font(size: 12, color: b.textMuted)),
  );

  Widget _link(String text, VoidCallback onTap, AppBrand b) => TextButton(
    onPressed: onTap,
    child: Text(
      text,
      style: b.font(size: 13, weight: FontWeight.w600, color: b.brand),
    ),
  );
}
