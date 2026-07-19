import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/network/api_exception.dart';
import '../../../../core/router/routes.dart';
import '../../../../core/utils/formatters.dart';
import '../../data/models/visit.dart';
import '../providers/visits_provider.dart';

class VisitsHistoryScreen extends ConsumerWidget {
  const VisitsHistoryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final visitsAsync = ref.watch(visitHistoryProvider);
    final activeVisit = ref.watch(activeVisitProvider).valueOrNull;

    return Scaffold(
      body: RefreshIndicator(
        onRefresh: () async {
          ref.invalidate(visitHistoryProvider);
          await ref.read(visitHistoryProvider.future);
        },
        child: visitsAsync.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (error, _) {
            final message = error is ApiException ? error.message : 'Failed to load visits.';
            return _MessageState(icon: Icons.error_outline_rounded, message: message, isError: true);
          },
          data: (visits) {
            if (visits.isEmpty) {
              return const _MessageState(icon: Icons.route_outlined, message: 'No visits yet');
            }
            return ListView.builder(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
              itemCount: visits.length,
              itemBuilder: (context, index) => _VisitTile(visit: visits[index]),
            );
          },
        ),
      ),
      floatingActionButton: activeVisit == null
          ? FloatingActionButton.extended(
              onPressed: () => context.push(Routes.startVisit),
              icon: const Icon(Icons.add_location_alt_rounded),
              label: const Text('Start Visit'),
            )
          : null,
    );
  }
}

class _VisitTile extends StatelessWidget {
  const _VisitTile({required this.visit});

  final Visit visit;

  @override
  Widget build(BuildContext context) {
    final color = switch (visit.status) {
      VisitStatus.inProgress => Colors.blue,
      VisitStatus.completed => Colors.green,
      VisitStatus.cancelled => Colors.grey,
    };

    return Card(
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: color.shade50,
          child: Icon(Icons.storefront_rounded, color: color.shade700),
        ),
        title: Text(visit.customerName),
        subtitle: Text(AppFormat.dateTime(visit.checkInAtUtc)),
        trailing: Chip(
          label: Text(visit.status.label, style: TextStyle(color: color.shade800, fontSize: 11)),
          backgroundColor: color.shade50,
          visualDensity: VisualDensity.compact,
          side: BorderSide.none,
        ),
        onTap: () => context.push(Routes.visitDetail(visit.id)),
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
