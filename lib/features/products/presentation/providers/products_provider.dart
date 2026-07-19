import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/providers/core_providers.dart';
import '../../data/models/product.dart';
import '../../data/models/product_action_history.dart';
import '../../data/products_api.dart';

final productsApiProvider = Provider<ProductsApi>((ref) {
  return ProductsApi(ref.watch(apiClientProvider));
});

final activeProductsProvider = FutureProvider.autoDispose<List<Product>>((ref) async {
  final result = await ref.watch(productsApiProvider).getActiveProducts();
  return result.items;
});

final productSearchQueryProvider = StateProvider.autoDispose<String>((ref) => '');

/// `null` = all statuses, otherwise filters to just that status.
final productStatusFilterProvider = StateProvider.autoDispose<ProductStatus?>((ref) => null);

final productsListProvider = FutureProvider.autoDispose<List<Product>>((ref) async {
  final search = ref.watch(productSearchQueryProvider);
  final statusFilter = ref.watch(productStatusFilterProvider);
  // The backend's `activeOnly` query param only filters when true (there's no
  // server-side "inactive only" option), so an inactive-only filter is applied
  // client-side after fetching the full (search-filtered) result set.
  final result = await ref.watch(productsApiProvider).getProducts(
        search: search.isEmpty ? null : search,
        activeOnly: statusFilter == ProductStatus.active ? true : null,
      );
  if (statusFilter == ProductStatus.inactive) {
    return result.items.where((p) => p.status == ProductStatus.inactive).toList();
  }
  return result.items;
});

final productActionHistoryProvider =
    FutureProvider.autoDispose.family<List<ProductActionHistoryEntry>, String>((ref, productId) {
  return ref.watch(productsApiProvider).getHistory(productId);
});
