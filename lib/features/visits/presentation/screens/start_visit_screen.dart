import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/location/location_service.dart';
import '../../../../core/network/api_exception.dart';
import '../../../../core/router/routes.dart';
import '../../../../core/widgets/error_banner.dart';
import '../../../customers/data/models/customer.dart';
import '../../../customers/presentation/providers/customers_provider.dart';
import '../../../dashboard/presentation/providers/dashboard_provider.dart';
import '../providers/visits_provider.dart';

class StartVisitScreen extends ConsumerStatefulWidget {
  const StartVisitScreen({super.key, this.initialCustomer});

  final Customer? initialCustomer;

  @override
  ConsumerState<StartVisitScreen> createState() => _StartVisitScreenState();
}

class _StartVisitScreenState extends ConsumerState<StartVisitScreen> {
  late Customer? _customer = widget.initialCustomer;
  final _notesController = TextEditingController();
  bool _isSubmitting = false;
  String? _errorMessage;

  @override
  void dispose() {
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final customer = _customer;
    if (customer == null) return;

    setState(() {
      _isSubmitting = true;
      _errorMessage = null;
    });

    try {
      final visit = await ref
          .read(activeVisitProvider.notifier)
          .start(customerId: customer.id, notes: _notesController.text.trim());
      ref.invalidate(dashboardSummaryProvider);
      if (!mounted) return;
      context.pushReplacement(Routes.visitDetail(visit.id));
    } on LocationException catch (e) {
      setState(() => _errorMessage = e.message);
    } on ApiException catch (e) {
      setState(() => _errorMessage = e.message);
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Start Visit')),
      body: _customer == null ? _CustomerPicker(onSelected: (c) => setState(() => _customer = c)) : _buildConfirm(),
    );
  }

  Widget _buildConfirm() {
    final customer = _customer!;

    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (widget.initialCustomer == null)
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton.icon(
                onPressed: () => setState(() => _customer = null),
                icon: const Icon(Icons.arrow_back_rounded, size: 18),
                label: const Text('Change customer'),
              ),
            ),
          Card(
            elevation: 0,
            color: Theme.of(context).colorScheme.surfaceContainerHighest,
            child: ListTile(
              leading: const Icon(Icons.storefront_rounded),
              title: Text(customer.name),
              subtitle: Text(
                [customer.address, customer.city].where((e) => e != null && e.isNotEmpty).join(', '),
              ),
            ),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _notesController,
            decoration: const InputDecoration(labelText: 'Notes (optional)'),
            maxLines: 3,
          ),
          const SizedBox(height: 16),
          if (_errorMessage != null) ...[
            ErrorBanner(message: _errorMessage!),
            const SizedBox(height: 16),
          ],
          Text(
            "We'll grab your current location to confirm you're at the customer's site.",
            style: Theme.of(context).textTheme.bodySmall?.copyWith(color: Colors.black54),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 16),
          FilledButton.icon(
            onPressed: _isSubmitting ? null : _submit,
            icon: _isSubmitting
                ? const SizedBox(
                    height: 18,
                    width: 18,
                    child: CircularProgressIndicator(strokeWidth: 2.2, color: Colors.white),
                  )
                : const Icon(Icons.my_location_rounded),
            label: Text(_isSubmitting ? 'Getting location...' : 'Confirm Start Visit'),
          ),
        ],
      ),
    );
  }
}

class _CustomerPicker extends ConsumerWidget {
  const _CustomerPicker({required this.onSelected});

  final void Function(Customer) onSelected;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final customersAsync = ref.watch(customersProvider);

    return customersAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, _) {
        final message = error is ApiException ? error.message : 'Failed to load customers.';
        return Center(child: Text(message));
      },
      data: (customers) {
        final active = customers.where((c) => c.status == CustomerStatus.active).toList();
        if (active.isEmpty) {
          return const Center(child: Text('No active customers assigned to you.'));
        }
        return ListView.separated(
          itemCount: active.length,
          separatorBuilder: (_, __) => const Divider(height: 1),
          itemBuilder: (context, index) {
            final customer = active[index];
            return ListTile(
              leading: const Icon(Icons.storefront_outlined),
              title: Text(customer.name),
              subtitle: Text(
                [customer.city, customer.region].where((e) => e != null && e.isNotEmpty).join(' · '),
              ),
              onTap: () => onSelected(customer),
            );
          },
        );
      },
    );
  }
}
