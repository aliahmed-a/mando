import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/routes.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/formatters.dart';
import '../../data/models/payment.dart';

class PaymentDetailScreen extends StatelessWidget {
  const PaymentDetailScreen({super.key, required this.payment});

  final Payment payment;

  MaterialColor get _color => switch (payment.status) {
        PaymentStatus.pending => Colors.orange,
        PaymentStatus.approved => Colors.green,
        PaymentStatus.rejected => Colors.red,
        PaymentStatus.reversed => Colors.grey,
      };

  @override
  Widget build(BuildContext context) {
    final color = _color;

    return Scaffold(
      appBar: AppBar(
        title: Text(payment.paymentNumber),
        actions: [
          IconButton(
            icon: const Icon(Icons.history),
            tooltip: 'History',
            onPressed: () => context.push(Routes.paymentHistory(payment.id)),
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
                        child: Icon(Icons.payments_rounded, color: color.shade700),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          payment.customerName,
                          style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
                        ),
                      ),
                      Chip(
                        label: Text(payment.status.label, style: TextStyle(color: color.shade800, fontSize: 12)),
                        backgroundColor: color.shade50,
                        visualDensity: VisualDensity.compact,
                        side: BorderSide.none,
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text('${payment.paymentMethod.label} · ${AppFormat.dateTime(payment.createdAtUtc)}'),
                  if (payment.reference != null && payment.reference!.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    Text('Reference: ${payment.reference}'),
                  ],
                  if (payment.notes != null && payment.notes!.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    Text(payment.notes!, style: const TextStyle(fontStyle: FontStyle.italic)),
                  ],
                  if (payment.reviewedByUserName != null) ...[
                    const SizedBox(height: 8),
                    Text(
                      'Reviewed by ${payment.reviewedByUserName}'
                      '${payment.reviewedAtUtc != null ? ' · ${AppFormat.dateTime(payment.reviewedAtUtc!)}' : ''}',
                      style: const TextStyle(color: Colors.black54),
                    ),
                  ],
                  if (payment.status == PaymentStatus.rejected && payment.rejectionReason != null) ...[
                    const SizedBox(height: 4),
                    Text('Reason: ${payment.rejectionReason}'),
                  ],
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Amount', style: Theme.of(context).textTheme.titleMedium),
              Text(
                AppFormat.currency(payment.amount),
                style: Theme.of(context)
                    .textTheme
                    .headlineMedium
                    ?.copyWith(fontWeight: FontWeight.w700, color: AppTheme.teal800),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
