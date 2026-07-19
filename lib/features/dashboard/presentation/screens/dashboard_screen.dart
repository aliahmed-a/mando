import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../../core/network/api_exception.dart';
import '../../../../core/router/routes.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/initials_avatar.dart';
import '../../../auth/data/models/current_user.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../../visits/presentation/providers/visits_provider.dart';
import '../../data/models/salesrep_dashboard_summary.dart';
import '../providers/dashboard_provider.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final summaryAsync = ref.watch(dashboardSummaryProvider);
    final activeVisit = ref.watch(activeVisitProvider).valueOrNull;
    final user = ref.watch(authControllerProvider).valueOrNull;

    ref.listen<AsyncValue<SalesRepDashboardSummary>>(dashboardSummaryProvider, (previous, next) {
      final previousData = previous?.valueOrNull;
      if (previousData != null && next.hasValue) {
        ref.read(previousDashboardSummaryProvider.notifier).state = previousData;
      }
    });
    final previousSummary = ref.watch(previousDashboardSummaryProvider);

    return RefreshIndicator(
      onRefresh: () async {
        ref.invalidate(dashboardSummaryProvider);
        await ref.read(dashboardSummaryProvider.future);
      },
      child: summaryAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => _ErrorState(error: error),
        data: (summary) => ListView(
          padding: const EdgeInsets.all(16),
          children: [
            if (user != null) _GreetingHeader(user: user),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: () => activeVisit != null
                  ? context.push(Routes.visitDetail(activeVisit.id))
                  : context.push(Routes.startVisit),
              icon: Icon(activeVisit != null ? Icons.storefront_rounded : Icons.add_location_alt_rounded),
              label: Text(activeVisit != null ? 'Continue Visit · ${activeVisit.customerName}' : 'Start Visit'),
            ),
            const SizedBox(height: 24),
            GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
              childAspectRatio: 1.5,
              children: [
                _StatCard(
                  label: 'My Customers',
                  value: '${summary.myCustomersCount}',
                  icon: Icons.storefront_outlined,
                  trend: previousSummary != null
                      ? summary.myCustomersCount - previousSummary.myCustomersCount
                      : null,
                ),
                _StatCard(
                  label: 'In-Progress Visits',
                  value: '${summary.myInProgressVisitsCount}',
                  icon: Icons.route_outlined,
                  trend: previousSummary != null
                      ? summary.myInProgressVisitsCount - previousSummary.myInProgressVisitsCount
                      : null,
                ),
                _StatCard(
                  label: 'Total Sales',
                  value: AppFormat.currency(summary.myTotalSales),
                  icon: Icons.trending_up_rounded,
                  color: Colors.green,
                  trend: previousSummary != null ? summary.myTotalSales - previousSummary.myTotalSales : null,
                  isCurrencyTrend: true,
                ),
                _StatCard(
                  label: 'Pending Payments',
                  value: '${summary.myPendingPaymentsCount}',
                  icon: Icons.hourglass_top_rounded,
                  color: Colors.amber,
                  trend: previousSummary != null
                      ? summary.myPendingPaymentsCount - previousSummary.myPendingPaymentsCount
                      : null,
                ),
              ],
            ),
            const SizedBox(height: 24),
            if (summary.recentVisits.isNotEmpty) ...[
              _SectionHeader('Recent Visits'),
              Card(
                elevation: 0,
                margin: EdgeInsets.zero,
                clipBehavior: Clip.antiAlias,
                child: Column(
                  children: [
                    for (final v in summary.recentVisits) ...[
                      if (v != summary.recentVisits.first) const Divider(height: 1),
                      ListTile(
                        leading: InitialsAvatar(name: v.customerName),
                        title: Text(v.customerName),
                        subtitle: Text(AppFormat.dateTime(v.checkInAtUtc)),
                        trailing: _StatusChip(status: v.status),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 20),
            ],
            if (summary.recentOrders.isNotEmpty) ...[
              _SectionHeader('Recent Orders'),
              Card(
                elevation: 0,
                margin: EdgeInsets.zero,
                clipBehavior: Clip.antiAlias,
                child: Column(
                  children: [
                    for (final o in summary.recentOrders) ...[
                      if (o != summary.recentOrders.first) const Divider(height: 1),
                      ListTile(
                        leading: const _IconBadge(icon: Icons.receipt_long_rounded, color: Colors.indigo),
                        title: Text('${o.orderNumber} · ${o.customerName}'),
                        subtitle: Text(AppFormat.dateTime(o.createdAtUtc)),
                        trailing: Text(
                          AppFormat.currency(o.totalAmount),
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 20),
            ],
            if (summary.recentPayments.isNotEmpty) ...[
              _SectionHeader('Recent Payments'),
              Card(
                elevation: 0,
                margin: EdgeInsets.zero,
                clipBehavior: Clip.antiAlias,
                child: Column(
                  children: [
                    for (final p in summary.recentPayments) ...[
                      if (p != summary.recentPayments.first) const Divider(height: 1),
                      ListTile(
                        leading: const _IconBadge(icon: Icons.payments_rounded, color: Colors.blue),
                        title: Text('${p.paymentNumber} · ${p.customerName}'),
                        subtitle: Text(AppFormat.dateTime(p.createdAtUtc)),
                        trailing: Text(
                          AppFormat.currency(p.amount),
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _GreetingHeader extends StatelessWidget {
  const _GreetingHeader({required this.user});

  final CurrentUser user;

  String get _greeting {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good morning';
    if (hour < 17) return 'Good afternoon';
    return 'Good evening';
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '$_greeting, ${user.fullName.split(' ').first}',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 2),
              Text(
                DateFormat('EEEE, MMM d').format(DateTime.now()),
                style: Theme.of(context).textTheme.bodySmall?.copyWith(color: Colors.black54),
              ),
            ],
          ),
        ),
        InitialsAvatar(name: user.fullName, radius: 22),
      ],
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.label,
    required this.value,
    required this.icon,
    this.color,
    this.trend,
    this.isCurrencyTrend = false,
  });

  final String label;
  final String value;
  final IconData icon;
  final MaterialColor? color;
  final num? trend;
  final bool isCurrencyTrend;

  @override
  Widget build(BuildContext context) {
    final tint = color;

    return Card(
      elevation: 0,
      color: tint?.shade50,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 20, color: tint?.shade700 ?? const Color(0xFF6B726F)),
            const SizedBox(height: 8),
            Text(
              value,
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: tint?.shade800,
                  ),
            ),
            const SizedBox(height: 2),
            Text(label, style: Theme.of(context).textTheme.bodySmall?.copyWith(color: tint?.shade700)),
            if (trend != null && trend != 0) _TrendBadge(delta: trend!, isCurrency: isCurrencyTrend),
          ],
        ),
      ),
    );
  }
}

class _TrendBadge extends StatelessWidget {
  const _TrendBadge({required this.delta, required this.isCurrency});

  final num delta;
  final bool isCurrency;

  @override
  Widget build(BuildContext context) {
    final isUp = delta > 0;
    final color = isUp ? Colors.green : Colors.blueGrey;
    final text = isCurrency
        ? '${isUp ? '+' : ''}${AppFormat.currency(delta.toDouble())}'
        : '${isUp ? '+' : ''}${delta.toInt()}';

    return Padding(
      padding: const EdgeInsets.only(top: 3),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(isUp ? Icons.arrow_upward_rounded : Icons.arrow_downward_rounded, size: 11, color: color.shade700),
          const SizedBox(width: 2),
          Flexible(
            child: Text(
              text,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(fontSize: 10, fontWeight: FontWeight.w600, color: color.shade700),
            ),
          ),
        ],
      ),
    );
  }
}

class _IconBadge extends StatelessWidget {
  const _IconBadge({required this.icon, required this.color});

  final IconData icon;
  final MaterialColor color;

  @override
  Widget build(BuildContext context) {
    return CircleAvatar(
      backgroundColor: color.shade50,
      child: Icon(icon, color: color.shade700, size: 20),
    );
  }
}

class _StatusChip extends StatelessWidget {
  const _StatusChip({required this.status});

  final String status;

  @override
  Widget build(BuildContext context) {
    final color = switch (status) {
      'InProgress' => Colors.teal,
      'Cancelled' => Colors.grey,
      _ => Colors.green,
    };

    return Chip(
      label: Text(status == 'InProgress' ? 'In Progress' : status, style: TextStyle(color: color.shade800, fontSize: 11)),
      backgroundColor: color.shade50,
      visualDensity: VisualDensity.compact,
      padding: const EdgeInsets.symmetric(horizontal: 8),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader(this.title);

  final String title;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 8, bottom: 8),
      child: Text(title, style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600)),
    );
  }
}

class _ErrorState extends StatelessWidget {
  const _ErrorState({required this.error});

  final Object error;

  @override
  Widget build(BuildContext context) {
    final message = error is ApiException ? (error as ApiException).message : 'Something went wrong.';
    return ListView(
      children: [
        const SizedBox(height: 120),
        Icon(Icons.error_outline_rounded, size: 48, color: Theme.of(context).colorScheme.error),
        const SizedBox(height: 12),
        Text(message, textAlign: TextAlign.center),
      ],
    );
  }
}
