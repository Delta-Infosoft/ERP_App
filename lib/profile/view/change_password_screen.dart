// change_password_screen.dart
// Change my password (opened from Profile).

import 'package:erp_app/CONSTANT/app_theme.dart';
import 'package:erp_app/common/widget/app_text_field.dart';
import 'package:erp_app/common/widget/app_ui.dart';
import 'package:erp_app/common/widget/primary_button.dart';
import 'package:erp_app/common/widget/responsive_center.dart';
import 'package:erp_app/profile/viewmodel/change_password_viewmodel.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class ChangePasswordScreen extends StatelessWidget {
  const ChangePasswordScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final ChangePasswordViewModel vm = Get.put(ChangePasswordViewModel());
    final b = AppBrand.of(context);

    return GestureDetector(
      onTap: () => FocusScope.of(context).unfocus(),
      child: Scaffold(
        backgroundColor: b.surface,
        body: Column(
          children: [
            const DetailHeader(title: 'Change password'),
            Expanded(
              child: SingleChildScrollView(
                padding: EdgeInsets.fromLTRB(
                  24,
                  22,
                  24,
                  24 + MediaQuery.paddingOf(context).bottom,
                ),
                child: ResponsiveCenter(
                  child: Obx(() {
                    final hide = vm.hidePassword.value;
                    final eye = IconButton(
                      onPressed: vm.togglePassword,
                      tooltip: hide ? 'Show password' : 'Hide password',
                      icon: Icon(
                        hide
                            ? Icons.visibility_outlined
                            : Icons.visibility_off_outlined,
                        size: 20,
                        color: b.hintText,
                      ),
                    );
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          'You stay signed in on this phone. '
                          'You are signed out everywhere else.',
                          style: b.font(size: 13, color: b.textMuted),
                        ),
                        const SizedBox(height: 16),
                        _label('Current password', b),
                        AppTextField(
                          controller: vm.currentController,
                          hint: 'Enter your current password',
                          obscureText: hide,
                          suffixIcon: eye,
                        ),
                        const SizedBox(height: 14),
                        _label('New password', b),
                        AppTextField(
                          controller: vm.passwordController,
                          hint: 'Enter a new password',
                          obscureText: hide,
                        ),
                        const SizedBox(height: 14),
                        _label('Confirm new password', b),
                        AppTextField(
                          controller: vm.confirmController,
                          hint: 'Enter it again',
                          obscureText: hide,
                          textInputAction: TextInputAction.done,
                          onSubmitted: (_) => vm.save(),
                        ),
                        const SizedBox(height: 20),
                        PrimaryButton(
                          label: 'Change password',
                          isLoading: vm.isLoading.value,
                          onPressed: vm.save,
                        ),
                      ],
                    );
                  }),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _label(String text, AppBrand b) => Padding(
    padding: const EdgeInsets.only(bottom: 6),
    child: Text(text, style: b.font(size: 12, color: b.textMuted)),
  );
}
