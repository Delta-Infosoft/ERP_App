// settings_screen.dart
// Settings (Denim layout): preview card, Amount Display Format, Date Format Options.

import 'package:erp_app/CONSTANT/app_theme.dart';
import 'package:erp_app/common/utils/amount_format.dart';
import 'package:erp_app/common/widget/outstanding/outstanding_header.dart';
import 'package:erp_app/common/widget/responsive_center.dart';
import 'package:erp_app/settings/viewmodel/settings_viewmodel.dart';
import 'package:erp_app/theme/viewmodel/theme_viewmodel.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final SettingsViewModel vm = Get.put(SettingsViewModel());

    return Scaffold(
      backgroundColor: AppBrand.of(context).background,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const OutstandingHeader(
            title: 'Settings',
            subtitle: 'Display preferences',
          ),
          Expanded(
            child: SafeArea(
              top: false,
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 30),
                child: ResponsiveCenter(
                  maxWidth: 600,
                  child: Obx(
                    () => Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _PreviewCard(
                          amount: vm.previewAmountText,
                          date: vm.previewDateText,
                        ),
                        const SizedBox(height: 24),
                        const _SectionHeader(
                          title: 'Amount Display Format',
                          icon: Icons.payments_outlined,
                        ),
                        const SizedBox(height: 12),
                        _ChoiceField(
                          value: vm.amountFormat.value,
                          example: vm.amountExample(vm.amountFormat.value),
                          sheetTitle: 'Select Amount Format',
                          options: AmountFormat.amountFormats,
                          exampleOf: vm.amountExample,
                          onSelected: vm.setAmountFormat,
                        ),
                        const SizedBox(height: 24),
                        const _SectionHeader(
                          title: 'Date Format Options',
                          icon: Icons.calendar_month_outlined,
                        ),
                        const SizedBox(height: 12),
                        _ChoiceField(
                          value: vm.dateFormat.value,
                          example: vm.dateExample(vm.dateFormat.value),
                          sheetTitle: 'Select Date Format',
                          options: AmountFormat.dateFormats,
                          exampleOf: vm.dateExample,
                          onSelected: vm.setDateFormat,
                        ),
                        const SizedBox(height: 24),
                        const _SectionHeader(
                          title: 'Appearance',
                          icon: Icons.brightness_6_outlined,
                        ),
                        const SizedBox(height: 12),
                        Obx(() {
                          final themes = ThemeViewModel.to;
                          String label(ThemeMode m) => switch (m) {
                            ThemeMode.light => 'Light',
                            ThemeMode.dark => 'Dark',
                            ThemeMode.system => 'System',
                          };
                          return _ChoiceField(
                            value: label(themes.mode.value),
                            example: themes.mode.value == ThemeMode.system
                                ? '(follows your phone)'
                                : '',
                            sheetTitle: 'Select Appearance',
                            options: const ['System', 'Light', 'Dark'],
                            exampleOf: (o) =>
                                o == 'System' ? '(follows your phone)' : '',
                            onSelected: (o) => themes.setMode(switch (o) {
                              'Light' => ThemeMode.light,
                              'Dark' => ThemeMode.dark,
                              _ => ThemeMode.system,
                            }),
                          );
                        }),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Brand gradient card: PREVIEW AMOUNT and PREVIEW DATE in the chosen formats.
class _PreviewCard extends StatelessWidget {
  final String amount;
  final String date;

  const _PreviewCard({required this.amount, required this.date});

  @override
  Widget build(BuildContext context) {
    final b = AppBrand.of(context);
    Widget label(String t) => Text(
      t,
      style: b.font(
        size: 10,
        weight: FontWeight.w700,
        color: b.onBrand.withValues(alpha: 0.5),
        letterSpacing: 1,
      ),
    );
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [b.brand, b.accent],
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: b.brand.withValues(alpha: 0.3),
            blurRadius: 16,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          label('PREVIEW AMOUNT'),
          const SizedBox(height: 6),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              amount,
              maxLines: 1,
              style: b.font(
                size: 22,
                weight: FontWeight.w800,
                color: b.onBrand,
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 14),
            child: Divider(height: 1, color: b.onBrand.withValues(alpha: 0.15)),
          ),
          label('PREVIEW DATE'),
          const SizedBox(height: 6),
          Text(
            date,
            style: b.font(size: 15, weight: FontWeight.w600, color: b.onBrand),
          ),
        ],
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;
  final IconData icon;

  const _SectionHeader({required this.title, required this.icon});

  @override
  Widget build(BuildContext context) {
    final b = AppBrand.of(context);
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: b.tint(0.10),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, size: 18, color: b.brand),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            title,
            style: b.font(size: 15, weight: FontWeight.w700, color: b.text),
          ),
        ),
      ],
    );
  }
}

/// White field showing the current choice; tapping opens a sheet with every choice and its example.
class _ChoiceField extends StatelessWidget {
  final String value;
  final String example;
  final String sheetTitle;
  final List<String> options;
  final String Function(String) exampleOf;
  final ValueChanged<String> onSelected;

  const _ChoiceField({
    required this.value,
    required this.example,
    required this.sheetTitle,
    required this.options,
    required this.exampleOf,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    final b = AppBrand.of(context);
    return Material(
      color: b.surface,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: () => _open(context),
        child: Container(
          constraints: const BoxConstraints(minHeight: 54),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: b.border),
          ),
          child: Row(
            children: [
              Expanded(
                child: Text.rich(
                  TextSpan(
                    children: [
                      TextSpan(
                        text: value,
                        style: b.font(size: 14, weight: FontWeight.w600),
                      ),
                      TextSpan(
                        text: '  $example',
                        style: b.font(size: 13, color: b.textMuted),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Icon(Icons.keyboard_arrow_down_rounded, color: b.textMuted),
            ],
          ),
        ),
      ),
    );
  }

  void _open(BuildContext context) {
    final b = AppBrand.of(context);
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: b.surface,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (sheet) => SafeArea(
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.sizeOf(sheet).height * 0.8,
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const SizedBox(height: 12),
                Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: b.border,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  sheetTitle,
                  style: b.font(
                    size: 18,
                    weight: FontWeight.w700,
                    color: b.text,
                  ),
                ),
                const SizedBox(height: 8),
                for (final o in options)
                  ListTile(
                    title: Text(
                      '$o  ${exampleOf(o)}',
                      style: b.font(size: 14, weight: FontWeight.w500),
                    ),
                    trailing: o == value
                        ? Icon(Icons.check_circle_rounded, color: b.brand)
                        : null,
                    onTap: () {
                      Navigator.of(sheet).pop();
                      onSelected(o);
                    },
                  ),
                const SizedBox(height: 8),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
