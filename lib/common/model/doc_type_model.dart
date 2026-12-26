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

  /// Types with no entry above arrive as the server's name ("VendorApplication").
  /// They are shown with spaces, and by a short code where one fits a card.
  static String _spaced(String code) =>
      code.replaceAllMapped(RegExp('([a-z])([A-Z])'), (m) => '${m[1]} ${m[2]}');

  /// Master records that can wait for approval. Kept apart from [all], which
  /// holds the forms of the app.
  static const Map<String, DocTypeModel> _masters = {
    'Ledger': DocTypeModel(
      code: 'Ledger',
      short: 'Ledger',
      name: 'Ledger / Party',
      soft: Color(0xFFF2FAF9),
      line: Color(0xFFC9E9E5),
      desc: '',
      icon: AppIcons.ledger,
      bg: Color(0xFFE2F4F1),
      fg: Color(0xFF0F766E),
    ),
    'VendorApplication': DocTypeModel(
      code: 'Vendor',
      short: 'Vendor',
      name: 'Vendor Application',
      soft: Color(0xFFFDF5F8),
      line: Color(0xFFF7D5E2),
      desc: '',
      icon: AppIcons.users,
      bg: Color(0xFFFCE8F0),
      fg: Color(0xFFBE185D),
    ),
  };

  static DocTypeModel of(String code) =>
      all[code] ??
      _masters[code] ??
      DocTypeModel(
        code: _spaced(code),
        name: _spaced(code),
        short: _spaced(code),
        soft: const Color(0xFFFFFFFF),
        line: const Color(0xFFE4E8EC),
        desc: '',
        icon: AppIcons.file,
        bg: const Color(0xFFF0F1F5),
        fg: const Color(0xFF4A5068),
      );
}
