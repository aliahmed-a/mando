import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/api_exception.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/discard_changes_guard.dart';
import '../../../../core/widgets/error_banner.dart';
import '../../../dashboard/presentation/providers/dashboard_provider.dart';
import '../../../products/data/models/product.dart';
import '../../../products/presentation/providers/products_provider.dart';
import '../../../visits/presentation/providers/visits_provider.dart';
import '../../data/models/order.dart';
import '../../data/orders_api.dart';
import '../providers/orders_provider.dart';

/// Below this many products the list fits on a screen or two and a search box
/// is just another thing between the rep and the order.
const _searchThreshold = 8;

class CreateOrderScreen extends ConsumerStatefulWidget {
  const CreateOrderScreen({super.key, required this.visitId});

  final String visitId;

  @override
  ConsumerState<CreateOrderScreen> createState() => _CreateOrderScreenState();
}

class _CreateOrderScreenState extends ConsumerState<CreateOrderScreen> {
  final Map<String, double> _quantities = {};

  /// One controller per product that's been touched, so the quantity can be
  /// typed as well as stepped. Created lazily — a rep ordering three lines
  /// shouldn't pay for a controller per product in the catalogue.
  final Map<String, TextEditingController> _quantityControllers = {};

  PaymentType _paymentType = PaymentType.credit;
  final _notesController = TextEditingController();
  final _searchController = TextEditingController();
  String _search = '';
  bool _isSubmitting = false;
  String? _errorMessage;

  bool get _isDirty => _quantities.values.any((q) => q > 0) || _notesController.text.trim().isNotEmpty;

  @override
  void dispose() {
    for (final controller in _quantityControllers.values) {
      controller.dispose();
    }
    _notesController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  TextEditingController _controllerFor(String productId) {
    return _quantityControllers.putIfAbsent(
      productId,
      () => TextEditingController(text: _formatQuantity(_quantities[productId] ?? 0)),
    );
  }

  /// Keeps whole numbers whole — a rep typing 12 shouldn't get "12.0" back.
  static String _formatQuantity(double value) {
    if (value <= 0) return '';
    return value == value.roundToDouble() ? value.toInt().toString() : value.toString();
  }

  void _setQuantity(String productId, double value, {bool syncField = true}) {
    final clamped = value < 0 ? 0.0 : value;
    setState(() {
      if (clamped == 0) {
        _quantities.remove(productId);
      } else {
        _quantities[productId] = clamped;
      }
      // A stepper press has to write back into the field; a keystroke must not,
      // or the cursor jumps to the start on every character.
      if (syncField) {
        _quantityControllers[productId]?.text = _formatQuantity(clamped);
      }
    });
  }

  double _totalFor(List<Product> products) {
    var total = 0.0;
    for (final product in products) {
      final quantity = _quantities[product.id];
      if (quantity != null) total += quantity * product.unitPrice;
    }
    return total;
  }

  List<Product> _visibleProducts(List<Product> products) {
    if (_search.isEmpty) return products;
    return products
        .where((p) => p.name.toLowerCase().contains(_search) || p.code.toLowerCase().contains(_search))
        .toList();
  }

  Future<void> _submit() async {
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

    return DiscardChangesGuard(
      isDirty: () => _isDirty && !_isSubmitting,
      child: Scaffold(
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

            final visible = _visibleProducts(products);
            final total = _totalFor(products);
            final lineCount = _quantities.values.where((q) => q > 0).length;

            return Column(
              children: [
                if (products.length > _searchThreshold)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                    child: TextField(
                      controller: _searchController,
                      textInputAction: TextInputAction.search,
                      decoration: InputDecoration(
                        hintText: 'Search products',
                        prefixIcon: const Icon(Icons.search),
                        suffixIcon: _search.isEmpty
                            ? null
                            : IconButton(
                                icon: const Icon(Icons.close),
                                onPressed: () {
                                  _searchController.clear();
                                  setState(() => _search = '');
                                },
                              ),
                      ),
                      onChanged: (value) => setState(() => _search = value.trim().toLowerCase()),
                    ),
                  ),
                Expanded(
                  child: visible.isEmpty
                      ? const Center(child: Text('No products match that search.'))
                      : ListView.separated(
                          padding: const EdgeInsets.all(16),
                          itemCount: visible.length,
                          separatorBuilder: (_, __) => const Divider(height: 1),
                          itemBuilder: (context, index) {
                            final product = visible[index];
                            return _ProductRow(
                              product: product,
                              quantity: _quantities[product.id] ?? 0,
                              controller: _controllerFor(product.id),
                              onStep: (value) => _setQuantity(product.id, value),
                              onTyped: (value) => _setQuantity(product.id, value, syncField: false),
                            );
                          },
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
                            // Line count matters once the list is filtered or
                            // scrolled: the total alone doesn't tell the rep
                            // whether the thing they just typed registered.
                            Text(
                              lineCount == 0
                                  ? 'Total'
                                  : lineCount == 1
                                      ? '1 product'
                                      : '$lineCount products',
                              style: Theme.of(context).textTheme.titleMedium,
                            ),
                            Text(
                              AppFormat.currency(total),
                              style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        FilledButton(
                          onPressed: _isSubmitting ? null : _submit,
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
      ),
    );
  }
}

class _ProductRow extends StatelessWidget {
  const _ProductRow({
    required this.product,
    required this.quantity,
    required this.controller,
    required this.onStep,
    required this.onTyped,
  });

  final Product product;
  final double quantity;
  final TextEditingController controller;
  final ValueChanged<double> onStep;
  final ValueChanged<double> onTyped;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(product.name, style: const TextStyle(fontWeight: FontWeight.w600)),
                Text(
                  AppFormat.currency(product.unitPrice),
                  style: TextStyle(color: theme.colorScheme.onSurfaceVariant),
                ),
              ],
            ),
          ),
          IconButton(
            icon: const Icon(Icons.remove_circle_outline),
            onPressed: quantity > 0 ? () => onStep(quantity - 1) : null,
          ),
          // Typed rather than stepped-only: reaching 50 used to take 50 taps.
          SizedBox(
            width: 56,
            child: TextField(
              controller: controller,
              textAlign: TextAlign.center,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9.]'))],
              decoration: InputDecoration(
                isDense: true,
                hintText: '0',
                contentPadding: const EdgeInsets.symmetric(horizontal: 4, vertical: 10),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
              ),
              // Selects what's there so the first keystroke replaces it rather
              // than appending to the existing amount.
              onTap: () => controller.selection = TextSelection(
                baseOffset: 0,
                extentOffset: controller.text.length,
              ),
              onChanged: (value) => onTyped(double.tryParse(value) ?? 0),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.add_circle_outline),
            onPressed: () => onStep(quantity + 1),
          ),
        ],
      ),
    );
  }
}
