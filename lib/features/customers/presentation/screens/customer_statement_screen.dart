import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/api_exception.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/initials_avatar.dart';
import '../../../payments/data/models/payment.dart' show PaymentStatus;
import '../../data/models/customer_statement.dart';
import '../providers/customers_provider.dart';

class CustomerStatementScreen extends ConsumerWidget {
  const CustomerStatementScreen({super.key, required this.customerId});

  final String customerId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final statementAsync = ref.watch(customerStatementProvider(customerId));

    return Scaffold(
      appBar: AppBar(title: const Text('Statement')),
      body: RefreshIndicator(
        onRefresh: () async {
          ref.invalidate(customerStatementProvider(customerId));
          await ref.read(customerStatementProvider(customerId).future);
        },
        child: statementAsync.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (error, _) {
            final message = error is ApiException ? error.message : 'Failed to load statement.';
            return ListView(
              children: [const SizedBox(height: 120), Center(child: Text(message))],
            );
          },
          data: (statement) => ListView(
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
                          InitialsAvatar(name: statement.customerName),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              statement.customerName,
                              style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Code: ${statement.customerCode} · Rep: ${statement.assignedSalesRepName}',
                        style: const TextStyle(color: Colors.black54),
                      ),
                      const Divider(height: 24),
                      _BalanceRow('Opening Balance', statement.openingBalance),
                      _BalanceRow('Total Orders', statement.totalOrders),
                      _BalanceRow('Approved Payments', -statement.approvedPayments),
                      const Divider(height: 20),
                      _BalanceRow('Current Balance', statement.currentBalance, emphasize: true),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Text(
                'Recent Orders (${statement.ordersCount})',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 8),
              if (statement.recentOrders.isEmpty)
                const Text('No orders yet', style: TextStyle(color: Colors.black54))
              else
                ...statement.recentOrders.map((o) => _StatementOrderTile(order: o)),
              const SizedBox(height: 20),
              Text(
                'Recent Payments (${statement.paymentsCount})',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 8),
              if (statement.recentPayments.isEmpty)
                const Text('No payments yet', style: TextStyle(color: Colors.black54))
              else
                ...statement.recentPayments.map((p) => _StatementPaymentTile(payment: p)),
            ],
          ),
        ),
      ),
    );
  }
}

class _BalanceRow extends StatelessWidget {
  const _BalanceRow(this.label, this.value, {this.emphasize = false});

  final String label;
  final double value;
  final bool emphasize;

  @override
  Widget build(BuildContext context) {
    final style = emphasize
        ? Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)
        : Theme.of(context).textTheme.bodyMedium;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: style),
          Text(AppFormat.currency(value), style: style),
        ],
      ),
    );
  }
}

class _StatementOrderTile extends StatelessWidget {
  const _StatementOrderTile({required this.order});

  final CustomerStatementOrder order;

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: Colors.green.shade50,
          child: Icon(Icons.receipt_long_rounded, color: Colors.green.shade700),
        ),
        title: Text(order.orderNumber),
        subtitle: Text(AppFormat.dateTime(order.createdAtUtc)),
        trailing: Text(
          AppFormat.currency(order.totalAmount),
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
      ),
    );
  }
}

class _StatementPaymentTile extends StatelessWidget {
  const _StatementPaymentTile({required this.payment});

  final CustomerStatementPayment payment;

  @override
  Widget build(BuildContext context) {
    final color = switch (payment.status) {
      PaymentStatus.pending => Colors.orange,
      PaymentStatus.approved => Colors.green,
      PaymentStatus.rejected => Colors.red,
      PaymentStatus.reversed => Colors.grey,
    };

    return Card(
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: color.shade50,
          child: Icon(Icons.payments_rounded, color: color.shade700),
        ),
        title: Text(payment.paymentNumber),
        subtitle: Text('${payment.paymentMethod.label} · ${AppFormat.dateTime(payment.createdAtUtc)}'),
        trailing: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(AppFormat.currency(payment.amount), style: const TextStyle(fontWeight: FontWeight.w600)),
            Chip(
              label: Text(payment.status.label, style: TextStyle(color: color.shade800, fontSize: 11)),
              backgroundColor: color.shade50,
              visualDensity: VisualDensity.compact,
              side: BorderSide.none,
              padding: EdgeInsets.zero,
            ),
          ],
        ),
      ),
    );
  }
}
