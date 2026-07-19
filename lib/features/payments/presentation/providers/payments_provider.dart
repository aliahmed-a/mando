import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/providers/core_providers.dart';
import '../../data/models/payment.dart';
import '../../data/models/payment_action_history.dart';
import '../../data/payments_api.dart';

final paymentsApiProvider = Provider<PaymentsApi>((ref) {
  return PaymentsApi(ref.watch(apiClientProvider));
});

final paymentsHistoryProvider = FutureProvider.autoDispose<List<Payment>>((ref) async {
  final result = await ref.watch(paymentsApiProvider).getPayments();
  return result.items;
});

final paymentActionHistoryProvider =
    FutureProvider.autoDispose.family<List<PaymentActionHistoryEntry>, String>((ref, paymentId) {
  return ref.watch(paymentsApiProvider).getHistory(paymentId);
});
