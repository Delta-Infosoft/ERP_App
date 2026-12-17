// doc_type_model.dart
// Document types (Indent, PO, SO, GRN, …): their name, icon and colours, as the prototype shows them.
// Approvals and Entry both use this registry; the API sends only the codes.

import 'package:erp_app/common/widget/app_icon.dart';
import 'package:flutter/material.dart';

class DocTypeModel {
  final String code;
  final String name;
  final String short; // label on small tiles: "Indent", "PO"
  final Color soft; // approval card background
  final Color line; // approval card border
  final String desc;
  final String icon;
  final Color bg;
  final Color fg;
  final bool
  hasRate; // false: the form has no rate (Indent, Production, Challan)

  const DocTypeModel({
    required this.code,
    required this.name,
    required this.short,
    required this.soft,
    required this.line,
    required this.desc,
    required this.icon,
    required this.bg,
    required this.fg,
    this.hasRate = true,
  });

  static const Map<String, DocTypeModel> all = {
    'IND': DocTypeModel(
      code: 'IND',
      short: 'Indent',
      soft: Color(0xFFF6F7FF),
      line: Color(0xFFDDE0FB),
      name: 'Indent',
      desc: 'Raise material requirement',
      icon: AppIcons.indent,
      bg: Color(0xFFEEF0FF),
      fg: Color(0xFF4338CA),
      hasRate: false,
    ),
    'PO': DocTypeModel(
      code: 'PO',
      short: 'PO',
      soft: Color(0xFFF8F5FF),
      line: Color(0xFFE4DAFC),
      name: 'Purchase Order',
      desc: 'Order material from a supplier',
      icon: AppIcons.tag,
      bg: Color(0xFFF1ECFE),
      fg: Color(0xFF6D28D9),
    ),
    'SO': DocTypeModel(
      code: 'SO',
      short: 'SO',
      soft: Color(0xFFF4F8FF),
      line: Color(0xFFD6E4FD),
      name: 'Sales Order',
      desc: 'Book a customer order',
      icon: AppIcons.cart,
      bg: Color(0xFFE8F1FF),
      fg: Color(0xFF1D4ED8),
    ),
    'GRN': DocTypeModel(
      code: 'GRN',
      short: 'GRN',
      soft: Color(0xFFF3FAF5),
      line: Color(0xFFCFEAD8),
      name: 'Goods Receipt Note',
      desc: 'Receive material against a PO',
      icon: AppIcons.truck,
      bg: Color(0xFFE5F5EA),
      fg: Color(0xFF166534),
    ),
    'RC': DocTypeModel(
      code: 'RC',
      short: 'RC',
      soft: Color(0xFFFFFAEE),
      line: Color(0xFFF6E3B5),
      name: 'Rate Contract',
      desc: 'Fix item rates for a period',
      icon: AppIcons.sign,
      bg: Color(0xFFFFF4DB),
      fg: Color(0xFF8A4B06),
    ),
  };

  static DocTypeModel of(String code) =>
      all[code] ??
      DocTypeModel(
        code: code,
        name: code,
        short: code,
        soft: const Color(0xFFFFFFFF),
        line: const Color(0xFFE4E8EC),
        desc: '',
        icon: AppIcons.file,
        bg: const Color(0xFFF0F1F5),
        fg: const Color(0xFF4A5068),
      );
}
