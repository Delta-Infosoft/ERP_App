// otp_screen.dart
// Second step of sign-in: authenticator app or WhatsApp code (6 boxes + keypad, the
// last digit verifies on its own), or a recovery code.

import 'package:erp_app/CONSTANT/app_status_bar.dart';
import 'package:erp_app/CONSTANT/app_theme.dart';
import 'package:erp_app/common/widget/app_text_field.dart';
import 'package:erp_app/common/widget/primary_button.dart';
import 'package:erp_app/common/widget/responsive_center.dart';
import 'package:erp_app/credential/Login/viewmodel/mfa_viewmodel.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

class OtpScreen extends StatelessWidget {
  const OtpScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final MfaViewModel vm = Get.isRegistered<MfaViewModel>()
        ? Get.find<MfaViewModel>()
        : Get.put(MfaViewModel());
    final b = AppBrand.of(context);

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: b.isDark ? kStatusBarLight : kStatusBarDark,
      child: Scaffold(
        backgroundColor: b.tint(0.10),
        body: SafeArea(
          child: ResponsiveCenter(
            maxWidth: 480,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Back + title
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      Material(
                        color: b.surface,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                          side: BorderSide(color: b.tint(0.20)),
                        ),
                        child: InkWell(
                          borderRadius: BorderRadius.circular(12),
                          onTap: vm.back,
                          child: SizedBox(
                            width: 40,
                            height: 40,
                            child: Icon(
                              Icons.chevron_left_rounded,
                              color: b.brand,
                              size: 26,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Text(
                        'Two-step sign-in',
                        style: b.font(size: 16, weight: FontWeight.w700),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: LayoutBuilder(
                    builder: (context, box) => SingleChildScrollView(
                      child: ConstrainedBox(
                        constraints: BoxConstraints(minHeight: box.maxHeight),
                        child: IntrinsicHeight(
                          child: Column(
                            children: [
                              Padding(
                                padding: const EdgeInsets.fromLTRB(
                                  24,
                                  8,
                                  24,
                                  8,
                                ),
                                child: Obx(() => _Prompt(vm: vm, brand: b)),
                              ),
                              const Spacer(),
                              Obx(
                                () => vm.isRecovery
                                    ? const SizedBox.shrink()
                                    : Padding(
                                        padding: const EdgeInsets.fromLTRB(
                                          24,
                                          16,
                                          24,
                                          28,
                                        ),
                                        child: _Keypad(vm: vm, brand: b),
                                      ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Method choice, instructions and the code itself.
class _Prompt extends StatelessWidget {
  final MfaViewModel vm;
  final AppBrand brand;

  const _Prompt({required this.vm, required this.brand});

  @override
  Widget build(BuildContext context) {
    final b = brand;
    final method = vm.method.value;
    final sentTo = vm.sentTo.value;
    final text = switch (method) {
      'whatsapp' =>
        sentTo.isEmpty
            ? 'Send a code on WhatsApp to ${vm.whatsappTo}'
            : 'We sent a code on WhatsApp to $sentTo',
      'recovery' => 'Enter one of the recovery codes you saved',
      _ => 'Enter the 6-digit code from your authenticator app',
    };
    return Column(
      children: [
        if (vm.methods.length > 1) ...[
          Wrap(
            alignment: WrapAlignment.center,
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final m in vm.methods)
                ChoiceChip(
                  label: Text(MfaViewModel.label(m)),
                  selected: m == method,
                  onSelected: (_) => vm.choose(m),
                  showCheckmark: false,
                  selectedColor: b.tint(0.20),
                  backgroundColor: b.surface,
                  side: BorderSide(color: b.tint(0.20)),
                  labelStyle: b.font(size: 13, weight: FontWeight.w600),
                ),
            ],
          ),
          const SizedBox(height: 18),
        ],
        Text(
          'Enter verification code',
          textAlign: TextAlign.center,
          style: b.font(size: 22, weight: FontWeight.w700),
        ),
        const SizedBox(height: 10),
        Text(
          text,
          textAlign: TextAlign.center,
          style: b.font(size: 13, color: b.textMuted),
        ),
        const SizedBox(height: 26),
        if (vm.isRecovery) ...[
          AppTextField(
            controller: vm.recoveryController,
            hint: 'Recovery code',
            textInputAction: TextInputAction.done,
            onSubmitted: (_) => vm.verify(),
          ),
          const SizedBox(height: 16),
          PrimaryButton(
            label: 'Verify & sign in',
            isLoading: vm.isLoading.value,
            onPressed: vm.verify,
          ),
        ] else ...[
          _OtpBoxes(vm: vm, brand: b),
          const SizedBox(height: 20),
          if (vm.isLoading.value)
            SizedBox(
              width: 22,
              height: 22,
              child: CircularProgressIndicator(
                strokeWidth: 2.4,
                color: b.brand,
              ),
            )
          else if (method == 'whatsapp')
            TextButton(
              onPressed: vm.sendCode,
              child: Text(
                sentTo.isEmpty ? 'Send code' : 'Send code again',
                style: b.font(
                  size: 13,
                  weight: FontWeight.w600,
                  color: b.brand,
                ),
              ),
            ),
        ],
      ],
    );
  }
}

class _OtpBoxes extends StatelessWidget {
  final MfaViewModel vm;
  final AppBrand brand;

  const _OtpBoxes({required this.vm, required this.brand});

  @override
  Widget build(BuildContext context) {
    final b = brand;
    return Obx(() {
      final code = vm.otp.value;
      return FittedBox(
        fit: BoxFit.scaleDown,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: List.generate(MfaViewModel.codeLength, (i) {
            final active = i == code.length;
            return Container(
              width: 46,
              height: 56,
              margin: EdgeInsets.only(
                right: i == MfaViewModel.codeLength - 1 ? 0 : 8,
              ),
              decoration: BoxDecoration(
                color: b.surface,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: active ? b.brand : b.tint(0.20),
                  width: 1.5,
                ),
              ),
              alignment: Alignment.center,
              child: Text(
                i < code.length ? code[i] : '',
                style: b.font(size: 24, weight: FontWeight.w700),
              ),
            );
          }),
        ),
      );
    });
  }
}

/// 1–9, blank, 0, delete — 3 columns.
class _Keypad extends StatelessWidget {
  final MfaViewModel vm;
  final AppBrand brand;

  const _Keypad({required this.vm, required this.brand});

  static const List<String> _keys = [
    '1',
    '2',
    '3',
    '4',
    '5',
    '6',
    '7',
    '8',
    '9',
    '',
    '0',
    'del',
  ];

  @override
  Widget build(BuildContext context) {
    final b = brand;
    final rows = <Widget>[];
    for (var r = 0; r < 4; r++) {
      if (r > 0) rows.add(const SizedBox(height: 10));
      rows.add(
        Row(
          children: [
            for (var c = 0; c < 3; c++) ...[
              if (c > 0) const SizedBox(width: 10),
              Expanded(child: _key(_keys[r * 3 + c], b)),
            ],
          ],
        ),
      );
    }
    return Column(mainAxisSize: MainAxisSize.min, children: rows);
  }

  Widget _key(String k, AppBrand b) {
    if (k.isEmpty) return const SizedBox(height: 52);
    final isDel = k == 'del';
    return Semantics(
      button: true,
      label: isDel ? 'Delete digit' : k,
      child: Material(
        color: b.isDark ? b.surface : Colors.white.withValues(alpha: 0.7),
        borderRadius: BorderRadius.circular(14),
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: () => isDel ? vm.deleteDigit() : vm.pressDigit(k),
          child: SizedBox(
            height: 52,
            child: Center(
              child: isDel
                  ? Icon(Icons.backspace_outlined, size: 22, color: b.text)
                  : Text(k, style: b.font(size: 22, weight: FontWeight.w600)),
            ),
          ),
        ),
      ),
    );
  }
}
