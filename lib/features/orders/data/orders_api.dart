import '../../../core/network/api_client.dart';
import '../../../core/network/paged_result.dart';
import 'models/order.dart';
import 'models/order_action_history.dart';

class OrderItemRequest {
  const OrderItemRequest({required this.productId, required this.quantity});

  final String productId;
  final double quantity;

  Map<String, dynamic> toJson() => {'productId': productId, 'quantity': quantity};
}

class OrdersApi {
  const OrdersApi(this._client);

  final ApiClient _client;

  Future<Order> create({
    required String visitId,
    required PaymentType paymentType,
    required List<OrderItemRequest> items,
    String? notes,
  }) =>
      runApiCall(() async {
        final response = await _client.dio.post(
          '/orders',
          data: {
            'visitId': visitId,
            'paymentType': paymentType.value,
            'items': items.map((e) => e.toJson()).toList(),
            if (notes != null && notes.isNotEmpty) 'notes': notes,
          },
        );
        final envelope = response.data as Map<String, dynamic>;
        return Order.fromJson(envelope['data'] as Map<String, dynamic>);
      });

  Future<PagedResult<Order>> getOrders({int pageNumber = 1, int pageSize = 50}) => runApiCall(() async {
        final response = await _client.dio.get(
          '/orders',
          queryParameters: {'pageNumber': pageNumber, 'pageSize': pageSize},
        );
        final envelope = response.data as Map<String, dynamic>;
        return PagedResult.fromJson(envelope['data'] as Map<String, dynamic>, Order.fromJson);
      });

  Future<Order> cancel({required String orderId, required String reason, required String rowVersion}) =>
      runApiCall(() async {
        final response = await _client.dio.patch(
          '/orders/$orderId/cancel',
          data: {'reason': reason, 'rowVersion': rowVersion},
        );
        final envelope = response.data as Map<String, dynamic>;
        return Order.fromJson(envelope['data'] as Map<String, dynamic>);
      });

  Future<List<OrderActionHistoryEntry>> getHistory(String orderId) => runApiCall(() async {
        final response = await _client.dio.get('/orders/$orderId/history');
        final envelope = response.data as Map<String, dynamic>;
        return (envelope['data'] as List)
            .map((e) => OrderActionHistoryEntry.fromJson(e as Map<String, dynamic>))
            .toList();
      });
}
