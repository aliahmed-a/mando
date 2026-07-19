import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:go_router/go_router.dart';

import '../../../../core/network/api_exception.dart';
import '../../../../core/router/routes.dart';
import '../../../../core/utils/formatters.dart';
import '../../data/models/product.dart';
import '../providers/products_provider.dart';

class ProductsListScreen extends ConsumerStatefulWidget {
  const ProductsListScreen({super.key});

  @override
  ConsumerState<ProductsListScreen> createState() => _ProductsListScreenState();
}

class _ProductsListScreenState extends ConsumerState<ProductsListScreen> {
  final _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final productsAsync = ref.watch(productsListProvider);
    final statusFilter = ref.watch(productStatusFilterProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Products')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: TextField(
              controller: _searchController,
              decoration: const InputDecoration(
                hintText: 'Search products',
                prefixIcon: Icon(Icons.search_rounded),
                isDense: true,
              ),
              onChanged: (value) => ref.read(productSearchQueryProvider.notifier).state = value,
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: SegmentedButton<ProductStatus?>(
              segments: const [
                ButtonSegment(value: null, label: Text('All')),
                ButtonSegment(value: ProductStatus.active, label: Text('Active')),
                ButtonSegment(value: ProductStatus.inactive, label: Text('Inactive')),
              ],
              selected: {statusFilter},
              onSelectionChanged: (value) => ref.read(productStatusFilterProvider.notifier).state = value.first,
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: RefreshIndicator(
              onRefresh: () async {
                ref.invalidate(productsListProvider);
                await ref.read(productsListProvider.future);
              },
              child: productsAsync.when(
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (error, _) {
                  final message = error is ApiException ? error.message : 'Failed to load products.';
                  return _MessageState(icon: Icons.error_outline_rounded, message: message, isError: true);
                },
                data: (products) {
                  if (products.isEmpty) {
                    return const _MessageState(icon: Icons.inventory_2_outlined, message: 'No products found');
                  }
                  return ListView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
                    itemCount: products.length,
                    itemBuilder: (context, index) => _ProductTile(product: products[index]),
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ProductTile extends StatelessWidget {
  const _ProductTile({required this.product});

  final Product product;

  @override
  Widget build(BuildContext context) {
    final isActive = product.status == ProductStatus.active;

    return Card(
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: isActive ? Colors.blue.shade50 : Colors.grey.shade200,
          child: Icon(Icons.inventory_2_outlined, color: isActive ? Colors.blue.shade700 : Colors.grey),
        ),
        title: Text(product.name),
        subtitle: Text(
          [product.code, if (product.description != null && product.description!.isNotEmpty) product.description]
              .join(' · '),
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
        isThreeLine: product.description != null && product.description!.isNotEmpty,
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(AppFormat.currency(product.unitPrice), style: const TextStyle(fontWeight: FontWeight.w600)),
                if (!isActive) ...[
                  const SizedBox(height: 4),
                  Chip(
                    label: Text(product.status.label, style: const TextStyle(fontSize: 11)),
                    visualDensity: VisualDensity.compact,
                    materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    padding: EdgeInsets.zero,
                  ),
                ],
              ],
            ),
            const Icon(Icons.chevron_right_rounded),
          ],
        ),
        onTap: () => context.push(Routes.productHistory(product.id), extra: product.name),
      ),
    );
  }
}

class _MessageState extends StatelessWidget {
  const _MessageState({required this.icon, required this.message, this.isError = false});

  final IconData icon;
  final String message;
  final bool isError;

  @override
  Widget build(BuildContext context) {
    return ListView(
      children: [
        const SizedBox(height: 100),
        Icon(
          icon,
          size: 48,
          color: isError ? Theme.of(context).colorScheme.error : Colors.black26,
        ),
        const SizedBox(height: 12),
        Text(message, textAlign: TextAlign.center),
      ],
    );
  }
}
