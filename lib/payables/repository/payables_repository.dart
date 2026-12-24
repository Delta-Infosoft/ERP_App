// payables_repository.dart
// Fetches live Payables data via `ReceivablesRepository` (`party_outstanding` side: "payable" & `party_dues`)
// and maps it into the existing CustomerModel / ReceivablesModel shapes so the UI stays unchanged.

import 'package:erp_app/CONSTANT/api_client.dart';
import 'package:erp_app/receivables/model/customer_model.dart';
import 'package:erp_app/receivables/model/receivables_model.dart';
import 'package:erp_app/receivables/repository/receivables_repository.dart';

class PayablesRepository {
  PayablesRepository({ApiClient? api})
    : _shared = ReceivablesRepository(api: api);

  final ReceivablesRepository _shared;

  /// Pending bills (`party_outstanding` + `party_dues`) for Payables.
  Future<ReceivablesModel> getPayables({
    String? partyId,
    String partyName = '',
  }) => _shared.fetchOutstanding(
    side: 'payable',
    partyId: partyId,
    partyName: partyName,
  );

  /// Parties for the Payables dropdown.
  Future<CustomerModel> getParties() => _shared.fetchParties(side: 'payable');
}
