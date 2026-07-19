import '../../../core/network/api_client.dart';
import '../../../core/network/paged_result.dart';
import 'models/product.dart';
import 'models/product_action_history.dart';

class ProductsApi {
  const ProductsApi(this._client);

  final ApiClient _client;

  Future<PagedResult<Product>> getActiveProducts({int pageNumber = 1, int pageSize = 100}) => runApiCall(() async {
        final response = await _client.dio.get(
          '/products',
          queryParameters: {'pageNumber': pageNumber, 'pageSize': pageSize, 'activeOnly': true},
        );
        final envelope = response.data as Map<String, dynamic>;
        return PagedResult.fromJson(envelope['data'] as Map<String, dynamic>, Product.fromJson);
      });

  Future<PagedResult<Product>> getProducts({
    String? search,
    bool? activeOnly,
    int pageNumber = 1,
    int pageSize = 50,
  }) =>
      runApiCall(() async {
        final response = await _client.dio.get(
          '/products',
          queryParameters: {
            'pageNumber': pageNumber,
            'pageSize': pageSize,
            if (search != null && search.isNotEmpty) 'search': search,
            if (activeOnly != null) 'activeOnly': activeOnly,
          },
        );
        final envelope = response.data as Map<String, dynamic>;
        return PagedResult.fromJson(envelope['data'] as Map<String, dynamic>, Product.fromJson);
      });

  Future<List<ProductActionHistoryEntry>> getHistory(String productId) => runApiCall(() async {
        final response = await _client.dio.get('/products/$productId/history');
        final envelope = response.data as Map<String, dynamic>;
        return (envelope['data'] as List)
            .map((e) => ProductActionHistoryEntry.fromJson(e as Map<String, dynamic>))
            .toList();
      });
}
