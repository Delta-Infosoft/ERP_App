// otp_screen.dart
// OTP verification: 4 boxes + on-screen keypad. The 4th digit verifies on its own.

import 'package:erp_app/CONSTANT/app_status_bar.dart';
import 'package:erp_app/CONSTANT/app_theme.dart';
import 'package:erp_app/common/widget/responsive_center.dart';
import 'package:erp_app/credential/Login/viewmodel/login_viewmodel.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

class OtpScreen extends StatelessWidget {
  const OtpScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final LoginViewModel vm = Get.find<LoginViewModel>();
    final b = AppBrand.of(context);

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: kStatusBarDark,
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
                          onTap: vm.backFromOtp,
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
                        'OTP verification',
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
                                child: Column(
                                  children: [
                                    Text(
                                      'Enter verification code',
                                      textAlign: TextAlign.center,
                                      style: b.font(
                                        size: 22,
                                        weight: FontWeight.w700,
                                      ),
                                    ),
                                    const SizedBox(height: 10),
                                    Text(
                                      'We have sent a 4-digit OTP to +91 ${vm.maskedMobile}',
                                      textAlign: TextAlign.center,
                                      style: b.font(
                                        size: 13,
                                        color: b.textMuted,
                                      ),
                                    ),
                                    const SizedBox(height: 26),
                                    _OtpBoxes(vm: vm, brand: b),
                                    const SizedBox(height: 20),
                                    Wrap(
                                      alignment: WrapAlignment.center,
                                      crossAxisAlignment:
                                          WrapCrossAlignment.center,
                                      children: [
                                        Text(
                                          "Didn't receive the OTP? ",
                                          style: b.font(
                                            size: 13,
                                            color: b.textMuted,
                                          ),
                                        ),
                                        InkWell(
                                          onTap: vm.resendOtp,
                                          borderRadius: BorderRadius.circular(
                                            6,
                                          ),
                                          child: Container(
                                            constraints: const BoxConstraints(
                                              minHeight: 28,
                                            ),
                                            alignment: Alignment.center,
                                            child: Text(
                                              'Resend OTP',
                                              style: b.font(
                                                size: 13,
                                                weight: FontWeight.w600,
                                                color: b.brand,
                                              ),
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 10),
                                    Text(
                                      'Demo: any 4 digits work',
                                      style: b.font(
                                        size: 12,
                                        color: b.textMuted,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const Spacer(),
                              Padding(
                                padding: const EdgeInsets.fromLTRB(
                                  24,
                                  16,
                                  24,
                                  28,
                                ),
                                child: _Keypad(vm: vm, brand: b),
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

class _OtpBoxes extends StatelessWidget {
  final LoginViewModel vm;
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
          children: List.generate(LoginViewModel.otpLength, (i) {
            final active = i == code.length;
            return Container(
              width: 56,
              height: 60,
              margin: EdgeInsets.only(
                right: i == LoginViewModel.otpLength - 1 ? 0 : 12,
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
  final LoginViewModel vm;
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
        color: Colors.white.withValues(alpha: 0.7),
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
