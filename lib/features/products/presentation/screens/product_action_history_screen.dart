import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/api_exception.dart';
import '../../../../core/utils/formatters.dart';
import '../../data/models/product_action_history.dart';
import '../providers/products_provider.dart';

class ProductActionHistoryScreen extends ConsumerWidget {
  const ProductActionHistoryScreen({super.key, required this.productId, required this.productName});

  final String productId;
  final String productName;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final historyAsync = ref.watch(productActionHistoryProvider(productId));

    return Scaffold(
      appBar: AppBar(title: Text('$productName · History')),
      body: RefreshIndicator(
        onRefresh: () async {
          ref.invalidate(productActionHistoryProvider(productId));
          await ref.read(productActionHistoryProvider(productId).future);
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
              itemBuilder: (context, index) => _ProductHistoryTile(entry: entries[index]),
            );
          },
        ),
      ),
    );
  }
}

List<String> _diffLines(ProductActionHistoryEntry entry) {
  final lines = <String>[];

  if (entry.previousName != null && entry.previousName != entry.newName) {
    lines.add('Name: ${entry.previousName} → ${entry.newName}');
  }
  if (entry.previousCode != null && entry.previousCode != entry.newCode) {
    lines.add('Code: ${entry.previousCode} → ${entry.newCode}');
  }
  if (entry.previousUnitPrice != null && entry.previousUnitPrice != entry.newUnitPrice) {
    lines.add(
      'Unit Price: ${AppFormat.currency(entry.previousUnitPrice!)} → ${AppFormat.currency(entry.newUnitPrice)}',
    );
  }
  if (entry.previousStatus != null && entry.previousStatus != entry.newStatus) {
    lines.add('Status: ${entry.previousStatus!.label} → ${entry.newStatus.label}');
  }
  if (lines.isEmpty && entry.actionType == ProductActionType.created) {
    lines.add('${entry.newName} (${entry.newCode}) created at ${AppFormat.currency(entry.newUnitPrice)}');
  }

  return lines;
}

class _ProductHistoryTile extends StatelessWidget {
  const _ProductHistoryTile({required this.entry});

  final ProductActionHistoryEntry entry;

  @override
  Widget build(BuildContext context) {
    final icon = switch (entry.actionType) {
      ProductActionType.created => Icons.add_box_outlined,
      ProductActionType.updated => Icons.edit_outlined,
      ProductActionType.statusChanged => Icons.toggle_on_outlined,
    };
    final color = switch (entry.actionType) {
      ProductActionType.created => Colors.teal,
      ProductActionType.updated => Colors.indigo,
      ProductActionType.statusChanged => Colors.orange,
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
