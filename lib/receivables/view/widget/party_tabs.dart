// party_tabs.dart
// A party's two tabs, as on the web: its open bills and its ledger statement.

import 'package:erp_app/CONSTANT/app_theme.dart';
import 'package:erp_app/common/utils/number_extension.dart';
import 'package:erp_app/common/widget/app_loader.dart';
import 'package:erp_app/common/widget/open_document.dart';
import 'package:erp_app/receivables/viewmodel/party_ledger_viewmodel.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class PartyTabs extends StatelessWidget {
  final String partyId;
  final Widget bills;

  const PartyTabs({super.key, required this.partyId, required this.bills});

  @override
  Widget build(BuildContext context) {
    // Without the party's id there is no statement to ask for.
    if (partyId.isEmpty) return bills;
    return DefaultTabController(
      length: 2,
      child: Column(
        children: [
          TabBar(
            labelColor: kBrandColor,
            unselectedLabelColor: Colors.blueGrey[500],
            indicatorColor: kBrandColor,
            labelStyle: appTextStyle(fontSize: 13, fontWeight: FontWeight.w800),
            unselectedLabelStyle: appTextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
            tabs: const [
              Tab(text: 'All open bills'),
              Tab(text: 'Ledger statement'),
            ],
          ),
          Expanded(
            child: TabBarView(
              children: [
                bills,
                _PartyLedger(partyId: partyId),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Built when the tab is first opened, then kept, so it asks the server once.
class _PartyLedger extends StatefulWidget {
  final String partyId;

  const _PartyLedger({required this.partyId});

  @override
  State<_PartyLedger> createState() => _PartyLedgerState();
}

class _PartyLedgerState extends State<_PartyLedger>
    with AutomaticKeepAliveClientMixin {
  late final PartyLedgerViewModel vm = PartyLedgerViewModel(
    partyId: widget.partyId,
  )..onStart();

  @override
  bool get wantKeepAlive => true;

  @override
  void dispose() {
    vm.onDelete();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return Obx(() {
      if (vm.isLoading.value) return const AppLoader();
      if (vm.error.value.isNotEmpty) {
        return Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  vm.error.value,
                  textAlign: TextAlign.center,
                  style: appTextStyle(fontSize: 14),
                ),
                TextButton(onPressed: vm.load, child: const Text('Try again')),
              ],
            ),
          ),
        );
      }
      final lines = vm.lines;
      return ListView.builder(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 100),
        itemCount: lines.length + 2,
        itemBuilder: (context, index) {
          if (index == 0) {
            return _card([_row('Opening balance', _balance(vm.opening))]);
          }
          if (index == lines.length + 1) {
            return _card([
              _row('Total debit', _money(vm.totalDebit, true)),
              _row('Total credit', _money(vm.totalCredit, false)),
              _row('Closing balance', _balance(vm.closing)),
            ]);
          }
          return _entry(lines[index - 1]);
        },
      );
    });
  }

  Widget _entry(PartyLedgerLine line) {
    final e = line.entry;
    final debit = double.tryParse(e.drAmt) ?? 0;
    final credit = double.tryParse(e.crAmt) ?? 0;
    final date = e.transactionDt.split(' ').first;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => openDocument(
        documentType: e.documentType,
        documentId: e.transactionId,
        number: e.transactionNo,
        date: date,
        type: e.transactionTypeName,
        amount: (debit > 0 ? debit : credit).toFormattedCurrency(),
      ),
      child: _card([
        _row(
          e.transactionNo,
          debit > 0 ? _money(debit, true) : _money(credit, false),
          strong: true,
        ),
        const SizedBox(height: 4),
        Text(
          [
            date,
            e.transactionTypeName,
            e.lgrName,
          ].where((t) => t.isNotEmpty).join(' · '),
          style: appTextStyle(fontSize: 12, color: Colors.blueGrey[600]),
        ),
        if (e.narration.isNotEmpty)
          Text(
            e.narration,
            style: appTextStyle(fontSize: 12, color: Colors.blueGrey[400]),
          ),
        const Divider(height: 16),
        _row('Balance', _balance(line.balance)),
      ]),
    );
  }

  static Widget _card(List<Widget> children) => Container(
    margin: const EdgeInsets.only(bottom: 10),
    padding: const EdgeInsets.all(14),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: children,
    ),
  );

  static Widget _row(String label, Widget value, {bool strong = false}) => Row(
    children: [
      Expanded(
        child: Text(
          label,
          style: appTextStyle(
            fontSize: strong ? 14 : 13,
            fontWeight: strong ? FontWeight.w900 : FontWeight.w600,
          ),
        ),
      ),
      const SizedBox(width: 8),
      value,
    ],
  );

  /// Debit reads "Dr" in red and credit "Cr" in green, as elsewhere in the app.
  static Widget _money(double value, bool debit) => Text(
    '₹ ${value.toFormattedCurrency()} ${debit ? 'Dr' : 'Cr'}',
    style: appTextStyle(
      fontSize: 13,
      fontWeight: FontWeight.w900,
      color: debit ? Colors.red : Colors.green,
    ),
  );

  static Widget _balance(double value) => _money(value.abs(), value >= 0);
}
