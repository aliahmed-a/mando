import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/api_exception.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/initials_avatar.dart';
import '../../data/models/customer_financial_ledger.dart';
import '../providers/customers_provider.dart';

class CustomerFinancialLedgerScreen extends ConsumerWidget {
  const CustomerFinancialLedgerScreen({super.key, required this.customerId});

  final String customerId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ledgerAsync = ref.watch(customerFinancialLedgerProvider(customerId));

    return Scaffold(
      appBar: AppBar(title: const Text('Financial Ledger')),
      body: RefreshIndicator(
        onRefresh: () async {
          ref.invalidate(customerFinancialLedgerProvider(customerId));
          await ref.read(customerFinancialLedgerProvider(customerId).future);
        },
        child: ledgerAsync.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (error, _) {
            final message = error is ApiException ? error.message : 'Failed to load ledger.';
            return ListView(
              children: [const SizedBox(height: 120), Center(child: Text(message))],
            );
          },
          data: (ledger) => ListView(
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
                          InitialsAvatar(name: ledger.customerName),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              ledger.customerName,
                              style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text('Code: ${ledger.customerCode}', style: const TextStyle(color: Colors.black54)),
                      const Divider(height: 24),
                      _BalanceRow('Net Change', ledger.netChangeInRange),
                      const Divider(height: 20),
                      _BalanceRow('Current Balance', ledger.currentBalance, emphasize: true),
                      if (ledger.isTruncated) ...[
                        const SizedBox(height: 8),
                        Text(
                          'Showing ${ledger.returnedEntries} of ${ledger.totalEntriesInRange} entries',
                          style: const TextStyle(color: Colors.black54, fontSize: 12),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Text(
                'Entries (${ledger.entries.length})',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 8),
              if (ledger.entries.isEmpty)
                const Text('No entries yet', style: TextStyle(color: Colors.black54))
              else
                ...ledger.entries.reversed.map((e) => _LedgerEntryTile(entry: e)),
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

class _LedgerEntryTile extends StatelessWidget {
  const _LedgerEntryTile({required this.entry});

  final CustomerFinancialLedgerEntry entry;

  @override
  Widget build(BuildContext context) {
    final isCredit = entry.deltaAmount < 0;
    final amountColor = isCredit ? Colors.green.shade700 : Colors.black87;
    final icon = switch (entry.entryType) {
      CustomerFinancialLedgerEntryType.openingBalanceApplied => Icons.flag_outlined,
      CustomerFinancialLedgerEntryType.openingBalanceAdjusted => Icons.tune_outlined,
      CustomerFinancialLedgerEntryType.orderBooked => Icons.receipt_long_outlined,
      CustomerFinancialLedgerEntryType.approvedPaymentApplied => Icons.payments_outlined,
    };

    final badgeColor = isCredit ? Colors.green : Colors.indigo;

    return Card(
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: badgeColor.shade50,
          child: Icon(icon, color: badgeColor.shade700),
        ),
        title: Text(entry.referenceNumber ?? entry.entryType.label),
        subtitle: Text(
          '${entry.description}\n${AppFormat.dateTime(entry.occurredAtUtc)}'
          '${entry.actorUserName != null ? ' · ${entry.actorUserName}' : ''}',
        ),
        isThreeLine: true,
        trailing: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              '${isCredit ? '' : '+'}${AppFormat.currency(entry.deltaAmount)}',
              style: TextStyle(fontWeight: FontWeight.w600, color: amountColor),
            ),
            Text('Bal: ${AppFormat.currency(entry.runningBalance)}', style: const TextStyle(fontSize: 11, color: Colors.black54)),
          ],
        ),
      ),
    );
  }
}
