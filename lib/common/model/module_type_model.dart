// module_type_model.dart
// Accounting modules (Sales, Receivables, Bank, …): title, icon and colours, as the prototype shows them.
// The Home dashboard and the module screens use this registry; the API sends only the keys.

import 'package:erp_app/common/widget/app_icon.dart';
import 'package:flutter/material.dart';

class ModuleTypeModel {
  final String key;
  final String title;
  final String sub;
  final String icon;
  final Color bg;
  final Color fg;

  const ModuleTypeModel({
    required this.key,
    required this.title,
    required this.sub,
    required this.icon,
    required this.bg,
    required this.fg,
  });

  static const Map<String, ModuleTypeModel> all = {
    'sales': ModuleTypeModel(
      key: 'sales',
      title: 'Sales',
      sub: 'Track your business sales',
      icon: AppIcons.cart,
      bg: Color(0xFFFDECEC),
      fg: Color(0xFFB42318),
    ),
    'receivables': ModuleTypeModel(
      key: 'receivables',
      title: 'Receivables',
      sub: 'Money customers owe you',
      icon: AppIcons.coins,
      bg: Color(0xFFE3F5F3),
      fg: Color(0xFF0F766E),
    ),
    'purchase': ModuleTypeModel(
      key: 'purchase',
      title: 'Purchase',
      sub: 'Track your purchases',
      icon: AppIcons.tag,
      bg: Color(0xFFF1ECFE),
      fg: Color(0xFF6D28D9),
    ),
    'payables': ModuleTypeModel(
      key: 'payables',
      title: 'Payables',
      sub: 'Money you owe suppliers',
      icon: AppIcons.users,
      bg: Color(0xFFFFF4DB),
      fg: Color(0xFF8A4B06),
    ),
    'so': ModuleTypeModel(
      key: 'so',
      title: 'Sales Order',
      sub: 'Track customer orders',
      icon: AppIcons.indent,
      bg: Color(0xFFE3F5F3),
      fg: Color(0xFF0F766E),
    ),
    'receipt': ModuleTypeModel(
      key: 'receipt',
      title: 'Receipt',
      sub: 'Money received',
      icon: AppIcons.receive,
      bg: Color(0xFFE5F5EA),
      fg: Color(0xFF166534),
    ),
    'payment': ModuleTypeModel(
      key: 'payment',
      title: 'Payment',
      sub: 'Money paid out',
      icon: AppIcons.pay,
      bg: Color(0xFFFCE9F3),
      fg: Color(0xFFBE185D),
    ),
    'bank': ModuleTypeModel(
      key: 'bank',
      title: 'Bank',
      sub: 'Bank balances',
      icon: AppIcons.bank,
      bg: Color(0xFFE8F1FF),
      fg: Color(0xFF1D4ED8),
    ),
    'cash': ModuleTypeModel(
      key: 'cash',
      title: 'Cash',
      sub: 'Cash in hand',
      icon: AppIcons.cash,
      bg: Color(0xFFFFEDE3),
      fg: Color(0xFFB23A0B),
    ),
    'credit': ModuleTypeModel(
      key: 'credit',
      title: 'Credit Note',
      sub: 'Credit notes issued',
      icon: AppIcons.creditNote,
      bg: Color(0xFFFFF1E6),
      fg: Color(0xFF9A4A0B),
    ),
    'debit': ModuleTypeModel(
      key: 'debit',
      title: 'Debit Note',
      sub: 'Debit notes raised',
      icon: AppIcons.debitNote,
      bg: Color(0xFFF1ECFE),
      fg: Color(0xFF5B21B6),
    ),
  };

  static ModuleTypeModel of(String key) =>
      all[key] ??
      ModuleTypeModel(
        key: key,
        title: key,
        sub: '',
        icon: AppIcons.file,
        bg: const Color(0xFFF0F1F5),
        fg: const Color(0xFF4A5068),
      );
}
