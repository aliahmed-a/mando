import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/api_exception.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/error_banner.dart';
import '../../../dashboard/presentation/providers/dashboard_provider.dart';
import '../../../products/data/models/product.dart';
import '../../../products/presentation/providers/products_provider.dart';
import '../../../visits/presentation/providers/visits_provider.dart';
import '../../data/models/order.dart';
import '../../data/orders_api.dart';
import '../providers/orders_provider.dart';

class CreateOrderScreen extends ConsumerStatefulWidget {
  const CreateOrderScreen({super.key, required this.visitId});

  final String visitId;

  @override
  ConsumerState<CreateOrderScreen> createState() => _CreateOrderScreenState();
}

class _CreateOrderScreenState extends ConsumerState<CreateOrderScreen> {
  final Map<String, double> _quantities = {};
  PaymentType _paymentType = PaymentType.credit;
  final _notesController = TextEditingController();
  bool _isSubmitting = false;
  String? _errorMessage;

  @override
  void dispose() {
    _notesController.dispose();
    super.dispose();
  }

  double _totalFor(List<Product> products) {
    var total = 0.0;
    for (final product in products) {
      final quantity = _quantities[product.id];
      if (quantity != null) total += quantity * product.unitPrice;
    }
    return total;
  }

  Future<void> _submit(List<Product> products) async {
    final items = _quantities.entries
        .where((e) => e.value > 0)
        .map((e) => OrderItemRequest(productId: e.key, quantity: e.value))
        .toList();

    if (items.isEmpty) {
      setState(() => _errorMessage = 'Add at least one product.');
      return;
    }

    setState(() {
      _isSubmitting = true;
      _errorMessage = null;
    });

    try {
      await ref.read(ordersApiProvider).create(
            visitId: widget.visitId,
            paymentType: _paymentType,
            items: items,
            notes: _notesController.text.trim(),
          );
      ref.invalidate(visitTimelineProvider(widget.visitId));
      ref.invalidate(dashboardSummaryProvider);
      ref.invalidate(ordersHistoryProvider);
      if (!mounted) return;
      Navigator.of(context).pop(true);
    } on ApiException catch (e) {
      setState(() => _errorMessage = e.message);
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final productsAsync = ref.watch(activeProductsProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('New Order')),
      body: productsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) {
          final message = error is ApiException ? error.message : 'Failed to load products.';
          return Center(child: Text(message));
        },
        data: (products) {
          if (products.isEmpty) {
            return const Center(child: Text('No active products available.'));
          }
          final total = _totalFor(products);

          return Column(
            children: [
              Expanded(
                child: ListView.separated(
                  padding: const EdgeInsets.all(16),
                  itemCount: products.length,
                  separatorBuilder: (_, __) => const Divider(height: 1),
                  itemBuilder: (context, index) => _ProductRow(
                    product: products[index],
                    quantity: _quantities[products[index].id] ?? 0,
                    onChanged: (value) => setState(() => _quantities[products[index].id] = value),
                  ),
                ),
              ),
              SafeArea(
                top: false,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      SegmentedButton<PaymentType>(
                        segments: const [
                          ButtonSegment(value: PaymentType.credit, label: Text('Credit')),
                          ButtonSegment(value: PaymentType.cash, label: Text('Cash')),
                        ],
                        selected: {_paymentType},
                        onSelectionChanged: (value) => setState(() => _paymentType = value.first),
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: _notesController,
                        decoration: const InputDecoration(labelText: 'Notes (optional)'),
                      ),
                      const SizedBox(height: 12),
                      if (_errorMessage != null) ...[
                        ErrorBanner(message: _errorMessage!),
                        const SizedBox(height: 12),
                      ],
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('Total', style: Theme.of(context).textTheme.titleMedium),
                          Text(
                            AppFormat.currency(total),
                            style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      FilledButton(
                        onPressed: _isSubmitting ? null : () => _submit(products),
                        child: _isSubmitting
                            ? const SizedBox(
                                height: 20,
                                width: 20,
                                child: CircularProgressIndicator(strokeWidth: 2.4, color: Colors.white),
                              )
                            : const Text('Submit Order'),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _ProductRow extends StatelessWidget {
  const _ProductRow({required this.product, required this.quantity, required this.onChanged});

  final Product product;
  final double quantity;
  final ValueChanged<double> onChanged;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(product.name, style: const TextStyle(fontWeight: FontWeight.w600)),
                Text(AppFormat.currency(product.unitPrice), style: const TextStyle(color: Colors.black54)),
              ],
            ),
          ),
          IconButton(
            icon: const Icon(Icons.remove_circle_outline),
            onPressed: quantity > 0 ? () => onChanged((quantity - 1).clamp(0, double.infinity)) : null,
          ),
          SizedBox(
            width: 28,
            child: Text(AppFormat.quantity(quantity), textAlign: TextAlign.center),
          ),
          IconButton(
            icon: const Icon(Icons.add_circle_outline),
            onPressed: () => onChanged(quantity + 1),
          ),
        ],
      ),
    );
  }
}
