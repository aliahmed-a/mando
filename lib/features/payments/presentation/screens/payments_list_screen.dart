import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/network/api_exception.dart';
import '../../../../core/router/routes.dart';
import '../../../../core/utils/formatters.dart';
import '../../data/models/payment.dart';
import '../providers/payments_provider.dart';

class PaymentsListScreen extends ConsumerWidget {
  const PaymentsListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final paymentsAsync = ref.watch(paymentsHistoryProvider);

    return RefreshIndicator(
      onRefresh: () async {
        ref.invalidate(paymentsHistoryProvider);
        await ref.read(paymentsHistoryProvider.future);
      },
      child: paymentsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) {
          final message = error is ApiException ? error.message : 'Failed to load payments.';
          return _MessageState(icon: Icons.error_outline_rounded, message: message, isError: true);
        },
        data: (payments) {
          if (payments.isEmpty) {
            return const _MessageState(icon: Icons.payments_outlined, message: 'No payments yet');
          }
          return ListView.builder(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
            itemCount: payments.length,
            itemBuilder: (context, index) => _PaymentTile(payment: payments[index]),
          );
        },
      ),
    );
  }
}

MaterialColor _statusColor(PaymentStatus status) => switch (status) {
      PaymentStatus.pending => Colors.orange,
      PaymentStatus.approved => Colors.green,
      PaymentStatus.rejected => Colors.red,
      PaymentStatus.reversed => Colors.grey,
    };

class _PaymentTile extends StatelessWidget {
  const _PaymentTile({required this.payment});

  final Payment payment;

  @override
  Widget build(BuildContext context) {
    final color = _statusColor(payment.status);

    return Card(
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: color.shade50,
          child: Icon(Icons.payments_outlined, color: color.shade700),
        ),
        title: Text(payment.paymentNumber),
        subtitle: Text('${payment.customerName} · ${AppFormat.dateTime(payment.createdAtUtc)}'),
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
        onTap: () => context.push(Routes.paymentDetail(payment.id), extra: payment),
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
