import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/providers/core_providers.dart';
import '../../data/customers_api.dart';
import '../../data/models/customer.dart';
import '../../data/models/customer_action_history.dart';
import '../../data/models/customer_balance.dart';
import '../../data/models/customer_credit_profile.dart';
import '../../data/models/customer_financial_ledger.dart';
import '../../data/models/customer_statement.dart';

final customersApiProvider = Provider<CustomersApi>((ref) {
  return CustomersApi(ref.watch(apiClientProvider));
});

final customerSearchQueryProvider = StateProvider.autoDispose<String>((ref) => '');

final customersProvider = FutureProvider.autoDispose<List<Customer>>((ref) async {
  final search = ref.watch(customerSearchQueryProvider);
  final api = ref.watch(customersApiProvider);
  final result = await api.getCustomers(search: search.isEmpty ? null : search);
  return result.items;
});

final customerBalanceProvider = FutureProvider.autoDispose.family<CustomerBalance, String>((ref, customerId) {
  return ref.watch(customersApiProvider).getBalance(customerId);
});

final customerStatementProvider = FutureProvider.autoDispose.family<CustomerStatement, String>((ref, customerId) {
  return ref.watch(customersApiProvider).getStatement(customerId);
});

final customerFinancialLedgerProvider =
    FutureProvider.autoDispose.family<CustomerFinancialLedger, String>((ref, customerId) {
  return ref.watch(customersApiProvider).getFinancialLedger(customerId);
});

final customerCreditProfileProvider =
    FutureProvider.autoDispose.family<CustomerCreditProfile, String>((ref, customerId) {
  return ref.watch(customersApiProvider).getCreditProfile(customerId);
});

final customerActionHistoryProvider =
    FutureProvider.autoDispose.family<List<CustomerActionHistoryEntry>, String>((ref, customerId) {
  return ref.watch(customersApiProvider).getHistory(customerId);
});
