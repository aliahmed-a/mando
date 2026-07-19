import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/api_exception.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/initials_avatar.dart';
import '../../data/models/customer_credit_profile.dart';
import '../providers/customers_provider.dart';

class CustomerCreditProfileScreen extends ConsumerWidget {
  const CustomerCreditProfileScreen({super.key, required this.customerId});

  final String customerId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profileAsync = ref.watch(customerCreditProfileProvider(customerId));

    return Scaffold(
      appBar: AppBar(title: const Text('Credit Profile')),
      body: RefreshIndicator(
        onRefresh: () async {
          ref.invalidate(customerCreditProfileProvider(customerId));
          await ref.read(customerCreditProfileProvider(customerId).future);
        },
        child: profileAsync.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (error, _) {
            final message = error is ApiException ? error.message : 'Failed to load credit profile.';
            return ListView(
              children: [const SizedBox(height: 120), Center(child: Text(message))],
            );
          },
          data: (profile) => ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Row(
                children: [
                  InitialsAvatar(name: profile.customerName),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      profile.customerName,
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
                    ),
                  ),
                  _ExposureChip(level: profile.exposureLevel),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                'Code: ${profile.customerCode} · Rep: ${profile.assignedSalesRepName}',
                style: const TextStyle(color: Colors.black54),
              ),
              const SizedBox(height: 16),
              Card(
                elevation: 0,
                color: _exposureColor(profile.exposureLevel).shade50,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(
                        profile.requiresAdministrativeAttention ? Icons.warning_amber_rounded : Icons.check_circle_outline,
                        color: _exposureColor(profile.exposureLevel).shade700,
                      ),
                      const SizedBox(width: 12),
                      Expanded(child: Text(profile.recommendedAction)),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Card(
                elevation: 0,
                color: Theme.of(context).colorScheme.surfaceContainerHighest,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      _BalanceRow('Opening Balance', profile.openingBalance),
                      _BalanceRow('Total Orders', profile.totalOrders),
                      _BalanceRow('Approved Payments', -profile.approvedPayments),
                      const Divider(height: 20),
                      _BalanceRow('Current Balance', profile.currentBalance, emphasize: true),
                      const Divider(height: 20),
                      _BalanceRow('Credit Limit', profile.creditLimit),
                      if (profile.remainingCredit != null) _BalanceRow('Remaining Credit', profile.remainingCredit!),
                      if (profile.creditUtilizationRatio != null)
                        _PercentRow('Credit Utilization', profile.creditUtilizationRatio!),
                      if (profile.overLimitAmount != null)
                        _BalanceRow('Over Limit', profile.overLimitAmount!, valueColor: Colors.red.shade700),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Text('Permissions', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600)),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  _FlagChip(label: 'Start Visit', value: profile.canStartVisit),
                  _FlagChip(label: 'Create Order', value: profile.canCreateOrder),
                  _FlagChip(label: 'Create Payment', value: profile.canCreatePayment),
                  if (profile.hasInProgressVisit)
                    const Chip(label: Text('Visit In Progress'), visualDensity: VisualDensity.compact),
                ],
              ),
              const SizedBox(height: 16),
              Text('Payments', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600)),
              const SizedBox(height: 8),
              Card(
                elevation: 0,
                color: Theme.of(context).colorScheme.surfaceContainerHighest,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Pending: ${profile.pendingPaymentsCount} (${AppFormat.currency(profile.pendingPaymentsAmount)})'),
                      if (profile.approvalBlockedPendingPaymentsCount > 0) ...[
                        const SizedBox(height: 4),
                        Text(
                          'Approval-blocked: ${profile.approvalBlockedPendingPaymentsCount} '
                          '(${AppFormat.currency(profile.approvalBlockedPendingPaymentsAmount)})',
                          style: TextStyle(color: Colors.red.shade700),
                        ),
                      ],
                      const SizedBox(height: 8),
                      if (profile.lastOrderDateUtc != null)
                        Text('Last Order: ${AppFormat.dateTime(profile.lastOrderDateUtc!)}'),
                      if (profile.lastApprovedPaymentDateUtc != null)
                        Text(
                          'Last Approved Payment: ${AppFormat.dateTime(profile.lastApprovedPaymentDateUtc!)}'
                          '${profile.daysSinceLastApprovedPayment != null ? ' (${profile.daysSinceLastApprovedPayment} days ago)' : ''}',
                        ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

MaterialColor _exposureColor(CustomerCreditExposureLevel level) => switch (level) {
      CustomerCreditExposureLevel.settledOrCredit => Colors.green,
      CustomerCreditExposureLevel.outstandingWithinLimit => Colors.blue,
      CustomerCreditExposureLevel.nearCreditLimit => Colors.orange,
      CustomerCreditExposureLevel.overCreditLimit => Colors.red,
      CustomerCreditExposureLevel.unboundedExposure => Colors.deepPurple,
    };

class _ExposureChip extends StatelessWidget {
  const _ExposureChip({required this.level});

  final CustomerCreditExposureLevel level;

  @override
  Widget build(BuildContext context) {
    final color = _exposureColor(level);
    return Chip(
      label: Text(level.label, style: TextStyle(color: color.shade800, fontSize: 11)),
      backgroundColor: color.shade50,
      visualDensity: VisualDensity.compact,
      side: BorderSide.none,
    );
  }
}

class _FlagChip extends StatelessWidget {
  const _FlagChip({required this.label, required this.value});

  final String label;
  final bool value;

  @override
  Widget build(BuildContext context) {
    final color = value ? Colors.green : Colors.red;
    return Chip(
      avatar: Icon(value ? Icons.check_circle : Icons.cancel, size: 16, color: color.shade700),
      label: Text(label, style: TextStyle(color: color.shade800, fontSize: 12)),
      backgroundColor: color.shade50,
      visualDensity: VisualDensity.compact,
      side: BorderSide.none,
    );
  }
}

class _BalanceRow extends StatelessWidget {
  const _BalanceRow(this.label, this.value, {this.emphasize = false, this.valueColor});

  final String label;
  final double value;
  final bool emphasize;
  final Color? valueColor;

  @override
  Widget build(BuildContext context) {
    final baseStyle = emphasize
        ? Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)
        : Theme.of(context).textTheme.bodyMedium;
    final valueStyle = valueColor != null ? baseStyle?.copyWith(color: valueColor) : baseStyle;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: baseStyle),
          Text(AppFormat.currency(value), style: valueStyle),
        ],
      ),
    );
  }
}

class _PercentRow extends StatelessWidget {
  const _PercentRow(this.label, this.ratio);

  final String label;
  final double ratio;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label),
          Text('${(ratio * 100).toStringAsFixed(1)}%'),
        ],
      ),
    );
  }
}
