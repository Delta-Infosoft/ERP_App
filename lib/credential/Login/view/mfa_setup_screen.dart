// mfa_setup_screen.dart
// First-time setup of two-step sign-in, then the recovery codes (shown once).

import 'package:erp_app/CONSTANT/app_theme.dart';
import 'package:erp_app/common/widget/app_text_field.dart';
import 'package:erp_app/common/widget/primary_button.dart';
import 'package:erp_app/common/widget/responsive_center.dart';
import 'package:erp_app/credential/Login/viewmodel/mfa_setup_viewmodel.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class MfaSetupScreen extends StatelessWidget {
  const MfaSetupScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final MfaSetupViewModel vm = Get.put(MfaSetupViewModel());
    final b = AppBrand.of(context);

    return Obx(() {
      final done = vm.recoveryCodes.isNotEmpty;
      return PopScope(
        // The codes are shown once: leave only with "Continue".
        canPop: !done,
        child: Scaffold(
          backgroundColor: b.surface,
          appBar: AppBar(
            backgroundColor: b.surface,
            elevation: 0,
            automaticallyImplyLeading: false,
            leading: done
                ? null
                : IconButton(
                    onPressed: vm.back,
                    tooltip: 'Back',
                    icon: Icon(Icons.chevron_left_rounded, color: b.brand),
                  ),
            title: Text(
              done ? 'Recovery codes' : 'Set up two-step sign-in',
              style: b.font(size: 16, weight: FontWeight.w700),
            ),
          ),
          body: SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
              child: ResponsiveCenter(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: done
                      ? _codes(vm, b)
                      : vm.method.value.isEmpty
                      ? _choose(vm, b)
                      : _confirm(vm, b),
                ),
              ),
            ),
          ),
        ),
      );
    });
  }

  List<Widget> _choose(MfaSetupViewModel vm, AppBrand b) => [
    Text(
      vm.step.message.isEmpty
          ? 'Your company asks for a second step at sign-in. Choose how to get the code.'
          : vm.step.message,
      style: b.font(size: 13, color: b.textMuted),
    ),
    for (final m in vm.methods) ...[
      const SizedBox(height: 14),
      PrimaryButton(
        label: m == 'whatsapp' ? 'Use WhatsApp' : 'Use an authenticator app',
        isLoading: vm.isLoading.value,
        onPressed: () => vm.start(m),
      ),
    ],
  ];

  List<Widget> _confirm(MfaSetupViewModel vm, AppBrand b) {
    final whatsapp = vm.method.value == 'whatsapp';
    final setup = vm.totp.value;
    final qr = vm.qrImage;
    return [
      Text(
        whatsapp ? 'We sent a code on WhatsApp to ${vm.sentTo.value}.' : 'Add this account in your authenticator app, then enter the code it shows.',
        style: b.font(size: 13, color: b.textMuted),
      ),
      if (!whatsapp && setup != null) ...[
        if (qr != null) ...[
          const SizedBox(height: 14),
          Center(
            // A QR code is read reliably only on white, also in dark mode.
            child: ColoredBox(
              color: Colors.white,
              child: Padding(
                padding: const EdgeInsets.all(8),
                child: Image.memory(qr, width: 180, height: 180),
              ),
            ),
          ),
        ],
        const SizedBox(height: 14),
        Text(
          'Key for ${setup.account}',
          style: b.font(size: 12, color: b.textMuted),
        ),
        const SizedBox(height: 4),
        SelectableText(
          setup.manualKey,
          style: b.font(size: 16, weight: FontWeight.w700),
        ),
        Align(
          alignment: Alignment.centerLeft,
          child: _link('Copy key', () => vm.copy(setup.manualKey), b),
        ),
      ],
      const SizedBox(height: 14),
      AppTextField(
        controller: vm.codeController,
        hint: 'Enter the code',
        keyboardType: TextInputType.number,
        textInputAction: TextInputAction.done,
        onSubmitted: (_) => vm.confirm(),
      ),
      const SizedBox(height: 16),
      PrimaryButton(
        label: 'Confirm',
        isLoading: vm.isLoading.value,
        onPressed: vm.confirm,
      ),
      const SizedBox(height: 8),
      Wrap(
        alignment: WrapAlignment.spaceBetween,
        children: [
          if (vm.methods.length > 1)
            _link('Use another method', vm.changeMethod, b),
          if (whatsapp) _link('Send code again', () => vm.start('whatsapp'), b),
        ],
      ),
    ];
  }

  List<Widget> _codes(MfaSetupViewModel vm, AppBrand b) => [
    Text(
      'Save these codes somewhere safe. Each one signs you in if you cannot get a code. They are shown only once.',
      style: b.font(size: 13, color: b.textMuted),
    ),
    const SizedBox(height: 16),
    for (final code in vm.recoveryCodes)
      Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: SelectableText(
          code,
          textAlign: TextAlign.center,
          style: b.font(size: 16, weight: FontWeight.w700),
        ),
      ),
    _link('Copy all', () => vm.copy(vm.recoveryCodes.join('\n')), b),
    const SizedBox(height: 12),
    PrimaryButton(label: 'Continue', onPressed: vm.finish),
  ];

  Widget _link(String text, VoidCallback onTap, AppBrand b) => TextButton(
    onPressed: onTap,
    child: Text(
      text,
      style: b.font(size: 13, weight: FontWeight.w600, color: b.brand),
    ),
  );
}
