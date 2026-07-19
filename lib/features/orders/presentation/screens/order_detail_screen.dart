import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/network/api_exception.dart';
import '../../../../core/router/routes.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/error_banner.dart';
import '../../../dashboard/presentation/providers/dashboard_provider.dart';
import '../../../visits/presentation/providers/visits_provider.dart';
import '../../data/models/order.dart';
import '../providers/orders_provider.dart';

class OrderDetailScreen extends ConsumerStatefulWidget {
  const OrderDetailScreen({super.key, required this.order});

  final Order order;

  @override
  ConsumerState<OrderDetailScreen> createState() => _OrderDetailScreenState();
}

class _OrderDetailScreenState extends ConsumerState<OrderDetailScreen> {
  late Order _order = widget.order;
  bool _isCancelling = false;
  String? _errorMessage;

  Future<void> _cancel() async {
    final reason = await _promptForReason();
    if (reason == null || reason.trim().isEmpty) return;

    setState(() {
      _isCancelling = true;
      _errorMessage = null;
    });

    try {
      final updated = await ref.read(ordersApiProvider).cancel(
            orderId: _order.id,
            reason: reason.trim(),
            rowVersion: _order.rowVersion,
          );
      ref.invalidate(ordersHistoryProvider);
      ref.invalidate(visitTimelineProvider(_order.visitId));
      ref.invalidate(dashboardSummaryProvider);
      if (!mounted) return;
      setState(() => _order = updated);
    } on ApiException catch (e) {
      setState(() => _errorMessage = e.message);
    } finally {
      if (mounted) setState(() => _isCancelling = false);
    }
  }

  Future<String?> _promptForReason() {
    final controller = TextEditingController();
    return showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Cancel Order'),
        content: TextField(
          controller: controller,
          autofocus: true,
          decoration: const InputDecoration(labelText: 'Reason'),
          maxLines: 2,
        ),
        actions: [
          TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text('Back')),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(controller.text),
            child: const Text('Cancel Order'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final order = _order;
    final isCancelled = order.status == OrderStatus.cancelled;
    final color = isCancelled ? Colors.grey : Colors.green;

    return Scaffold(
      appBar: AppBar(
        title: Text(order.orderNumber),
        actions: [
          IconButton(
            icon: const Icon(Icons.history),
            tooltip: 'History',
            onPressed: () => context.push(Routes.orderHistory(order.id)),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            elevation: 0,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      CircleAvatar(
                        backgroundColor: color.shade50,
                        child: Icon(Icons.receipt_long_rounded, color: color.shade700),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          order.customerName,
                          style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
                        ),
                      ),
                      Chip(
                        label: Text(order.status.label, style: TextStyle(color: color.shade800, fontSize: 12)),
                        backgroundColor: color.shade50,
                        visualDensity: VisualDensity.compact,
                        side: BorderSide.none,
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text('${order.paymentType.label} · ${AppFormat.dateTime(order.createdAtUtc)}'),
                  if (order.notes != null && order.notes!.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    Text(order.notes!, style: const TextStyle(fontStyle: FontStyle.italic)),
                  ],
                  if (isCancelled) ...[
                    const SizedBox(height: 8),
                    Text(
                      'Cancelled${order.cancelledByUserName != null ? ' by ${order.cancelledByUserName}' : ''}'
                      '${order.cancelledAtUtc != null ? ' · ${AppFormat.dateTime(order.cancelledAtUtc!)}' : ''}',
                      style: const TextStyle(color: Colors.black54),
                    ),
                    if (order.cancellationReason != null) ...[
                      const SizedBox(height: 4),
                      Text('Reason: ${order.cancellationReason}'),
                    ],
                  ],
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),
          Text('Items', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600)),
          const SizedBox(height: 8),
          ...order.items.map(
            (item) => Card(
              elevation: 0,
              margin: const EdgeInsets.only(bottom: 8),
              color: Theme.of(context).colorScheme.surfaceContainerHighest,
              child: ListTile(
                title: Text(item.productName),
                subtitle: Text('${AppFormat.quantity(item.quantity)} × ${AppFormat.currency(item.unitPrice)}'),
                trailing: Text(AppFormat.currency(item.lineTotal), style: const TextStyle(fontWeight: FontWeight.w600)),
              ),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Total', style: Theme.of(context).textTheme.titleMedium),
              Text(
                AppFormat.currency(order.totalAmount),
                style: Theme.of(context)
                    .textTheme
                    .headlineMedium
                    ?.copyWith(fontWeight: FontWeight.w700, color: AppTheme.teal800),
              ),
            ],
          ),
          if (_errorMessage != null) ...[
            const SizedBox(height: 16),
            ErrorBanner(message: _errorMessage!),
          ],
          if (!isCancelled) ...[
            const SizedBox(height: 24),
            OutlinedButton.icon(
              onPressed: _isCancelling ? null : _cancel,
              icon: _isCancelling
                  ? const SizedBox(height: 16, width: 16, child: CircularProgressIndicator(strokeWidth: 2))
                  : const Icon(Icons.cancel_outlined),
              label: Text(_isCancelling ? 'Cancelling...' : 'Cancel Order'),
              style: OutlinedButton.styleFrom(foregroundColor: Theme.of(context).colorScheme.error),
            ),
          ],
        ],
      ),
    );
  }
}
