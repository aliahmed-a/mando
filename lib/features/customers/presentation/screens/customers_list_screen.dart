import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/network/api_exception.dart';
import '../../../../core/router/routes.dart';
import '../../../../core/widgets/initials_avatar.dart';
import '../../data/models/customer.dart';
import '../providers/customers_provider.dart';

class CustomersListScreen extends ConsumerStatefulWidget {
  const CustomersListScreen({super.key});

  @override
  ConsumerState<CustomersListScreen> createState() => _CustomersListScreenState();
}

class _CustomersListScreenState extends ConsumerState<CustomersListScreen> {
  final _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final customersAsync = ref.watch(customersProvider);

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
          child: TextField(
            controller: _searchController,
            decoration: const InputDecoration(
              hintText: 'Search customers',
              prefixIcon: Icon(Icons.search_rounded),
              isDense: true,
            ),
            onChanged: (value) => ref.read(customerSearchQueryProvider.notifier).state = value,
          ),
        ),
        Expanded(
          child: RefreshIndicator(
            onRefresh: () async {
              ref.invalidate(customersProvider);
              await ref.read(customersProvider.future);
            },
            child: customersAsync.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (error, _) {
                final message = error is ApiException ? error.message : 'Something went wrong.';
                return _MessageState(icon: Icons.error_outline_rounded, message: message, isError: true);
              },
              data: (customers) {
                if (customers.isEmpty) {
                  return const _MessageState(icon: Icons.storefront_outlined, message: 'No customers found');
                }
                return ListView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
                  itemCount: customers.length,
                  itemBuilder: (context, index) => _CustomerTile(customer: customers[index]),
                );
              },
            ),
          ),
        ),
      ],
    );
  }
}

class _CustomerTile extends StatelessWidget {
  const _CustomerTile({required this.customer});

  final Customer customer;

  @override
  Widget build(BuildContext context) {
    final isActive = customer.status == CustomerStatus.active;

    return Card(
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: InitialsAvatar(name: customer.name, muted: !isActive),
        title: Text(customer.name),
        subtitle: Text([customer.city, customer.region].where((e) => e != null && e.isNotEmpty).join(' · ')),
        trailing: !isActive
            ? Chip(
                label: Text(customer.status.label, style: const TextStyle(fontSize: 11)),
                visualDensity: VisualDensity.compact,
                materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
              )
            : const Icon(Icons.chevron_right_rounded),
        onTap: () => context.push(Routes.customerDetail(customer.id), extra: customer),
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
