import '../../../core/network/api_client.dart';
import '../../../core/network/paged_result.dart';
import 'models/payment.dart';
import 'models/payment_action_history.dart';

class PaymentsApi {
  const PaymentsApi(this._client);

  final ApiClient _client;

  Future<Payment> create({
    required String visitId,
    required double amount,
    required PaymentMethod paymentMethod,
    String? reference,
    String? notes,
  }) =>
      runApiCall(() async {
        final response = await _client.dio.post(
          '/payments',
          data: {
            'visitId': visitId,
            'amount': amount,
            'paymentMethod': paymentMethod.value,
            if (reference != null && reference.isNotEmpty) 'reference': reference,
            if (notes != null && notes.isNotEmpty) 'notes': notes,
          },
        );
        final envelope = response.data as Map<String, dynamic>;
        return Payment.fromJson(envelope['data'] as Map<String, dynamic>);
      });

  Future<PagedResult<Payment>> getPayments({int pageNumber = 1, int pageSize = 50}) => runApiCall(() async {
        final response = await _client.dio.get(
          '/payments',
          queryParameters: {'pageNumber': pageNumber, 'pageSize': pageSize},
        );
        final envelope = response.data as Map<String, dynamic>;
        return PagedResult.fromJson(envelope['data'] as Map<String, dynamic>, Payment.fromJson);
      });

  Future<Payment> getPayment(String id) => runApiCall(() async {
        final response = await _client.dio.get('/payments/$id');
        final envelope = response.data as Map<String, dynamic>;
        return Payment.fromJson(envelope['data'] as Map<String, dynamic>);
      });

  Future<List<PaymentActionHistoryEntry>> getHistory(String paymentId) => runApiCall(() async {
        final response = await _client.dio.get('/payments/$paymentId/history');
        final envelope = response.data as Map<String, dynamic>;
        return (envelope['data'] as List)
            .map((e) => PaymentActionHistoryEntry.fromJson(e as Map<String, dynamic>))
            .toList();
      });
}
