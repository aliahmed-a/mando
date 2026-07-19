import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/api_exception.dart';
import '../../../../core/utils/formatters.dart';
import '../../data/models/visit.dart' show VisitOutcome;
import '../../data/models/visit_action_history.dart';
import '../providers/visits_provider.dart';

class VisitActionHistoryScreen extends ConsumerWidget {
  const VisitActionHistoryScreen({super.key, required this.visitId});

  final String visitId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final historyAsync = ref.watch(visitActionHistoryProvider(visitId));

    return Scaffold(
      appBar: AppBar(title: const Text('Visit History')),
      body: RefreshIndicator(
        onRefresh: () async {
          ref.invalidate(visitActionHistoryProvider(visitId));
          await ref.read(visitActionHistoryProvider(visitId).future);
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
              itemBuilder: (context, index) => _VisitHistoryTile(entry: entries[index]),
            );
          },
        ),
      ),
    );
  }
}

class _VisitHistoryTile extends StatelessWidget {
  const _VisitHistoryTile({required this.entry});

  final VisitActionHistoryEntry entry;

  @override
  Widget build(BuildContext context) {
    final icon = switch (entry.actionType) {
      VisitActionType.started => Icons.play_arrow_rounded,
      VisitActionType.completed => Icons.flag_rounded,
      VisitActionType.cancelled => Icons.cancel_outlined,
    };
    final color = switch (entry.actionType) {
      VisitActionType.started => Colors.teal,
      VisitActionType.completed => Colors.green,
      VisitActionType.cancelled => Colors.red,
    };

    final statusLine = entry.previousStatus != null
        ? '${entry.previousStatus!.label} → ${entry.newStatus.label}'
        : entry.newStatus.label;
    final outcomeLine = entry.newOutcome != VisitOutcome.pending ? 'Outcome: ${entry.newOutcome.label}' : null;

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
                  if (outcomeLine != null) ...[
                    const SizedBox(height: 2),
                    Text(outcomeLine),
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
