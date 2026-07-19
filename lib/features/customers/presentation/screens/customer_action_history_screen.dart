import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/api_exception.dart';
import '../../../../core/utils/formatters.dart';
import '../../data/models/customer_action_history.dart';
import '../providers/customers_provider.dart';

class CustomerActionHistoryScreen extends ConsumerWidget {
  const CustomerActionHistoryScreen({super.key, required this.customerId});

  final String customerId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final historyAsync = ref.watch(customerActionHistoryProvider(customerId));

    return Scaffold(
      appBar: AppBar(title: const Text('Customer History')),
      body: RefreshIndicator(
        onRefresh: () async {
          ref.invalidate(customerActionHistoryProvider(customerId));
          await ref.read(customerActionHistoryProvider(customerId).future);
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
              itemBuilder: (context, index) => _CustomerHistoryTile(entry: entries[index]),
            );
          },
        ),
      ),
    );
  }
}

List<String> _diffLines(CustomerActionHistoryEntry entry) {
  final lines = <String>[];

  if (entry.previousName != null && entry.previousName != entry.newName) {
    lines.add('Name: ${entry.previousName} → ${entry.newName}');
  }
  if (entry.previousCode != null && entry.previousCode != entry.newCode) {
    lines.add('Code: ${entry.previousCode} → ${entry.newCode}');
  }
  if (entry.previousStatus != null && entry.previousStatus != entry.newStatus) {
    lines.add('Status: ${entry.previousStatus!.label} → ${entry.newStatus.label}');
  }
  if (entry.previousAssignedSalesRepId != null && entry.previousAssignedSalesRepId != entry.newAssignedSalesRepId) {
    lines.add('Rep: ${entry.previousAssignedSalesRepName} → ${entry.newAssignedSalesRepName}');
  }
  if (entry.previousCreditLimit != null && entry.previousCreditLimit != entry.newCreditLimit) {
    lines.add(
      'Credit Limit: ${AppFormat.currency(entry.previousCreditLimit!)} → ${AppFormat.currency(entry.newCreditLimit)}',
    );
  }
  if (entry.previousOpeningBalance != null && entry.previousOpeningBalance != entry.newOpeningBalance) {
    lines.add(
      'Opening Balance: ${AppFormat.currency(entry.previousOpeningBalance!)} → '
      '${AppFormat.currency(entry.newOpeningBalance)}',
    );
  }
  if (lines.isEmpty && entry.actionType == CustomerActionType.created) {
    lines.add('${entry.newName} (${entry.newCode}) created');
  }

  return lines;
}

class _CustomerHistoryTile extends StatelessWidget {
  const _CustomerHistoryTile({required this.entry});

  final CustomerActionHistoryEntry entry;

  @override
  Widget build(BuildContext context) {
    final icon = switch (entry.actionType) {
      CustomerActionType.created => Icons.person_add_outlined,
      CustomerActionType.updated => Icons.edit_outlined,
      CustomerActionType.statusChanged => Icons.toggle_on_outlined,
      CustomerActionType.financialSettingsAdjusted => Icons.tune_outlined,
    };
    final color = switch (entry.actionType) {
      CustomerActionType.created => Colors.teal,
      CustomerActionType.updated => Colors.indigo,
      CustomerActionType.statusChanged => Colors.orange,
      CustomerActionType.financialSettingsAdjusted => Colors.indigo,
    };
    final diffLines = _diffLines(entry);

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
                  for (final line in diffLines) ...[
                    const SizedBox(height: 4),
                    Text(line),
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
