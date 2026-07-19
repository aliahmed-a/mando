import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/network/api_exception.dart';
import '../../../../core/router/routes.dart';
import '../../../../core/utils/formatters.dart';
import '../../data/models/order.dart';
import '../providers/orders_provider.dart';

class OrdersListScreen extends ConsumerWidget {
  const OrdersListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ordersAsync = ref.watch(ordersHistoryProvider);

    return RefreshIndicator(
      onRefresh: () async {
        ref.invalidate(ordersHistoryProvider);
        await ref.read(ordersHistoryProvider.future);
      },
      child: ordersAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) {
          final message = error is ApiException ? error.message : 'Failed to load orders.';
          return _MessageState(icon: Icons.error_outline_rounded, message: message, isError: true);
        },
        data: (orders) {
          if (orders.isEmpty) {
            return const _MessageState(icon: Icons.receipt_long_outlined, message: 'No orders yet');
          }
          return ListView.builder(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
            itemCount: orders.length,
            itemBuilder: (context, index) => _OrderTile(order: orders[index]),
          );
        },
      ),
    );
  }
}

class _OrderTile extends StatelessWidget {
  const _OrderTile({required this.order});

  final Order order;

  @override
  Widget build(BuildContext context) {
    final isCancelled = order.status == OrderStatus.cancelled;
    final color = isCancelled ? Colors.grey : Colors.green;

    return Card(
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: color.shade50,
          child: Icon(Icons.receipt_long_outlined, color: color.shade700),
        ),
        title: Text(order.orderNumber),
        subtitle: Text('${order.customerName} · ${AppFormat.dateTime(order.createdAtUtc)}'),
        trailing: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(AppFormat.currency(order.totalAmount), style: const TextStyle(fontWeight: FontWeight.w600)),
            Chip(
              label: Text(order.status.label, style: TextStyle(color: color.shade800, fontSize: 11)),
              backgroundColor: color.shade50,
              visualDensity: VisualDensity.compact,
              side: BorderSide.none,
              padding: EdgeInsets.zero,
            ),
          ],
        ),
        onTap: () => context.push(Routes.orderDetail(order.id), extra: order),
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
