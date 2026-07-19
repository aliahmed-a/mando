import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/api_exception.dart';
import '../../../../core/utils/formatters.dart';
import '../../data/models/payment_action_history.dart';
import '../providers/payments_provider.dart';

class PaymentActionHistoryScreen extends ConsumerWidget {
  const PaymentActionHistoryScreen({super.key, required this.paymentId});

  final String paymentId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final historyAsync = ref.watch(paymentActionHistoryProvider(paymentId));

    return Scaffold(
      appBar: AppBar(title: const Text('Payment History')),
      body: RefreshIndicator(
        onRefresh: () async {
          ref.invalidate(paymentActionHistoryProvider(paymentId));
          await ref.read(paymentActionHistoryProvider(paymentId).future);
        },
        child: historyAsync.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (error, _) {
            final message = error is ApiException ? error.message : 'Failed to load history.';
            return ListView(
              children: [
                const SizedBox(height: 100),
                Icon(Icons.error_outline_rounded, size: 48, color: Theme.of(context).colorScheme.error),
                const SizedBox(height: 12),
                Text(message, textAlign: TextAlign.center),
              ],
            );
          },
          data: (entries) {
            if (entries.isEmpty) {
              return ListView(
                children: const [
                  SizedBox(height: 100),
                  Icon(Icons.history_rounded, size: 48, color: Colors.black26),
                  SizedBox(height: 12),
                  Text('No history yet', textAlign: TextAlign.center),
                ],
              );
            }
            return ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: entries.length,
              itemBuilder: (context, index) => _PaymentHistoryTile(entry: entries[index]),
            );
          },
        ),
      ),
    );
  }
}

class _PaymentHistoryTile extends StatelessWidget {
  const _PaymentHistoryTile({required this.entry});

  final PaymentActionHistoryEntry entry;

  @override
  Widget build(BuildContext context) {
    final icon = switch (entry.actionType) {
      PaymentActionType.submitted => Icons.hourglass_top_rounded,
      PaymentActionType.approved => Icons.check_circle_outline,
      PaymentActionType.rejected => Icons.highlight_off_rounded,
      PaymentActionType.reversed => Icons.undo_rounded,
    };
    final color = switch (entry.actionType) {
      PaymentActionType.submitted => Colors.orange,
      PaymentActionType.approved => Colors.green,
      PaymentActionType.rejected => Colors.red,
      PaymentActionType.reversed => Colors.grey,
    };

    final statusLine = entry.previousStatus != null
        ? '${entry.previousStatus!.label} → ${entry.newStatus.label}'
        : entry.newStatus.label;

    return Card(
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 8),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CircleAvatar(backgroundColor: color.shade50, child: Icon(icon, color: color.shade700)),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(entry.actionType.label, style: const TextStyle(fontWeight: FontWeight.w600)),
                  const SizedBox(height: 4),
                  Text(statusLine),
                  if (entry.balanceBeforeAction != null && entry.balanceAfterAction != null) ...[
                    const SizedBox(height: 2),
                    Text(
                      'Balance: ${AppFormat.currency(entry.balanceBeforeAction!)} → '
                      '${AppFormat.currency(entry.balanceAfterAction!)}',
                    ),
                  ],
                  if (entry.comment != null && entry.comment!.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Text(entry.comment!, style: const TextStyle(fontStyle: FontStyle.italic)),
                  ],
                  const SizedBox(height: 6),
                  Text(
                    '${entry.performedByUserName} · ${AppFormat.dateTime(entry.actionAtUtc)}',
                    style: const TextStyle(color: Colors.black54, fontSize: 12),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
