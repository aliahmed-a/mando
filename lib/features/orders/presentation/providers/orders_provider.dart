import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/providers/core_providers.dart';
import '../../data/models/order.dart';
import '../../data/models/order_action_history.dart';
import '../../data/orders_api.dart';

final ordersApiProvider = Provider<OrdersApi>((ref) {
  return OrdersApi(ref.watch(apiClientProvider));
});

final ordersHistoryProvider = FutureProvider.autoDispose<List<Order>>((ref) async {
  final result = await ref.watch(ordersApiProvider).getOrders();
  return result.items;
});

final orderActionHistoryProvider =
    FutureProvider.autoDispose.family<List<OrderActionHistoryEntry>, String>((ref, orderId) {
  return ref.watch(ordersApiProvider).getHistory(orderId);
});
