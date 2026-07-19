import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/network/api_exception.dart';
import '../../../../core/router/routes.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/initials_avatar.dart';
import '../../../visits/presentation/providers/visits_provider.dart';
import '../../data/models/customer.dart';
import '../providers/customers_provider.dart';

class CustomerDetailScreen extends ConsumerWidget {
  const CustomerDetailScreen({super.key, required this.customer});

  final Customer customer;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final balanceAsync = ref.watch(customerBalanceProvider(customer.id));
    final activeVisit = ref.watch(activeVisitProvider).valueOrNull;
    final canStartVisit = activeVisit == null && customer.status == CustomerStatus.active;

    return Scaffold(
      appBar: AppBar(title: Text(customer.name)),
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
                      InitialsAvatar(name: customer.name),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          customer.name,
                          style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  _InfoRow(icon: Icons.badge_outlined, label: 'Code', value: customer.code),
                  if (customer.contactPersonName != null)
                    _InfoRow(icon: Icons.person_outline, label: 'Contact', value: customer.contactPersonName!),
                  if (customer.phoneNumber != null)
                    _InfoRow(icon: Icons.phone_outlined, label: 'Phone', value: customer.phoneNumber!),
                  if (customer.address != null)
                    _InfoRow(icon: Icons.location_on_outlined, label: 'Address', value: customer.address!),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text('Balance', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600)),
          const SizedBox(height: 8),
          balanceAsync.when(
            loading: () => const Padding(
              padding: EdgeInsets.symmetric(vertical: 24),
              child: Center(child: CircularProgressIndicator()),
            ),
            error: (error, _) {
              final message = error is ApiException ? error.message : 'Could not load balance.';
              return Padding(padding: const EdgeInsets.symmetric(vertical: 16), child: Text(message));
            },
            data: (balance) => Card(
              elevation: 0,
              color: Theme.of(context).colorScheme.surfaceContainerHighest,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    _BalanceRow('Opening Balance', balance.openingBalance),
                    _BalanceRow('Total Orders', balance.totalOrders),
                    _BalanceRow('Approved Payments', -balance.approvedPayments),
                    const Divider(height: 20),
                    _BalanceRow('Current Balance', balance.currentBalance, emphasize: true),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text('Credit Limit: ${AppFormat.currency(customer.creditLimit)}'),
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Financial Details',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
              ),
              TextButton.icon(
                onPressed: () => context.push(Routes.customerHistory(customer.id)),
                icon: const Icon(Icons.history, size: 18),
                label: const Text('History'),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => context.push(Routes.customerStatement(customer.id)),
                  icon: const Icon(Icons.receipt_long_outlined, size: 18),
                  label: const Text('Statement'),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => context.push(Routes.customerLedger(customer.id)),
                  icon: const Icon(Icons.account_balance_outlined, size: 18),
                  label: const Text('Ledger'),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => context.push(Routes.customerCreditProfile(customer.id)),
                  icon: const Icon(Icons.credit_score_outlined, size: 18),
                  label: const Text('Credit'),
                ),
              ),
            ],
          ),
        ],
      ),
      floatingActionButton: canStartVisit
          ? FloatingActionButton.extended(
              onPressed: () => context.push(Routes.startVisit, extra: customer),
              icon: const Icon(Icons.add_location_alt_rounded),
              label: const Text('Start Visit'),
            )
          : null,
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.icon, required this.label, required this.value});

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Icon(icon, size: 18, color: Colors.black54),
          const SizedBox(width: 10),
          Text('$label: ', style: const TextStyle(color: Colors.black54)),
          Expanded(child: Text(value)),
        ],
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
