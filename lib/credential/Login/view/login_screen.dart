// login_screen.dart
// Sign in, as on the web: client name, username and password.

import 'package:erp_app/CONSTANT/app_status_bar.dart';
import 'package:erp_app/CONSTANT/app_color.dart';
import 'package:erp_app/CONSTANT/app_theme.dart';
import 'package:erp_app/common/widget/app_text_field.dart';
import 'package:erp_app/common/widget/delta_logo.dart';
import 'package:erp_app/common/widget/primary_button.dart';
import 'package:erp_app/common/widget/responsive_center.dart';
import 'package:erp_app/credential/Login/view/widget/login_footer.dart';
import 'package:erp_app/credential/Login/view/widget/login_header.dart';
import 'package:erp_app/credential/Login/viewmodel/login_viewmodel.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

class LoginScreen extends StatelessWidget {
  const LoginScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final LoginViewModel vm = Get.isRegistered<LoginViewModel>()
        ? Get.find<LoginViewModel>()
        : Get.put(LoginViewModel());
    final b = AppBrand.of(context);

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: kStatusBarLight,
      child: GestureDetector(
        onTap: () => FocusScope.of(context).unfocus(),
        child: Scaffold(
          backgroundColor: b.surface,
          body: Stack(
            children: [
              CustomScrollView(
                slivers: [
                  const SliverToBoxAdapter(child: LoginHeader()),
                  // Form scrolls normally (keyboard can never squeeze it).
                  SliverToBoxAdapter(
                    child: ResponsiveCenter(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(24, 22, 24, 0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const DeltaLogo(),
                            const SizedBox(height: 14),
                            Text(
                              'Sign in to Delta iERP',
                              style: b.font(size: 20, weight: FontWeight.w700),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'One sign-in for every application you have access to.',
                              style: b.font(size: 13, color: b.textMuted),
                            ),
                            const SizedBox(height: 14),
                            _Label('Client name', brand: b),
                            AppTextField(
                              controller: vm.clientController,
                              hint: 'Enter your client name',
                            ),
                            const SizedBox(height: 14),
                            _Label('Username', brand: b),
                            AppTextField(
                              controller: vm.userController,
                              hint: 'Enter your username',
                            ),
                            const SizedBox(height: 14),
                            _Label('Password', brand: b),
                            Obx(
                              () => AppTextField(
                                controller: vm.passwordController,
                                hint: 'Enter your password',
                                obscureText: vm.hidePassword.value,
                                textInputAction: TextInputAction.done,
                                onSubmitted: (_) => vm.signIn(),
                                suffixIcon: IconButton(
                                  onPressed: vm.togglePassword,
                                  tooltip: vm.hidePassword.value
                                      ? 'Show password'
                                      : 'Hide password',
                                  icon: Icon(
                                    vm.hidePassword.value
                                        ? Icons.visibility_outlined
                                        : Icons.visibility_off_outlined,
                                    size: 20,
                                    color: AppColors.hintText,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 4),
                            Align(
                              alignment: Alignment.centerRight,
                              child: TextButton(
                                onPressed: vm.forgotPassword,
                                child: Text(
                                  'Forgot password?',
                                  style: b.font(
                                    size: 13,
                                    weight: FontWeight.w600,
                                    color: b.brand,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 8),
                            Obx(
                              () => PrimaryButton(
                                label: 'Sign in',
                                isLoading: vm.isLoading.value,
                                onPressed: vm.signIn,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  // Footer sits at the bottom on tall screens, follows the form on short ones.
                  SliverFillRemaining(
                    hasScrollBody: false,
                    child: ResponsiveCenter(
                      child: Padding(
                        padding: EdgeInsets.fromLTRB(
                          24,
                          28,
                          24,
                          16 + MediaQuery.paddingOf(context).bottom,
                        ),
                        child: Align(
                          alignment: Alignment.bottomCenter,
                          child: Obx(
                            () => LoginFooter(appVersion: vm.appVersion.value),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              // Fixed header-coloured strip behind the status bar.
              Positioned(
                top: 0,
                left: 0,
                right: 0,
                height: MediaQuery.paddingOf(context).top,
                child: ColoredBox(color: b.header),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Label extends StatelessWidget {
  final String text;
  final AppBrand brand;

  const _Label(this.text, {required this.brand});

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 6),
    child: Text(text, style: brand.font(size: 12, color: brand.textMuted)),
  );
}
