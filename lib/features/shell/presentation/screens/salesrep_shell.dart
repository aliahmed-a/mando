import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/routes.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../../customers/presentation/screens/customers_list_screen.dart';
import '../../../dashboard/presentation/screens/dashboard_screen.dart';
import '../../../notifications/presentation/providers/notifications_provider.dart';
import '../../../orders/presentation/screens/orders_list_screen.dart';
import '../../../payments/presentation/screens/payments_list_screen.dart';
import '../../../visits/presentation/providers/visits_provider.dart';
import '../../../visits/presentation/screens/visits_history_screen.dart';

class SalesRepShell extends ConsumerStatefulWidget {
  const SalesRepShell({super.key});

  @override
  ConsumerState<SalesRepShell> createState() => _SalesRepShellState();
}

class _SalesRepShellState extends ConsumerState<SalesRepShell> {
  int _index = 0;

  static const _titles = ['Dashboard', 'Customers', 'Visits', 'Orders', 'Payments'];
  static const _tabs = [
    DashboardScreen(),
    CustomersListScreen(),
    VisitsHistoryScreen(),
    OrdersListScreen(),
    PaymentsListScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    final activeVisit = ref.watch(activeVisitProvider).valueOrNull;
    final unreadCount = ref.watch(unreadSummaryProvider).valueOrNull?.unreadCount ?? 0;

    return Scaffold(
      appBar: AppBar(
        title: Text(_titles[_index]),
        actions: [
          IconButton(
            icon: const Icon(Icons.inventory_2_outlined),
            tooltip: 'Products',
            onPressed: () => context.push(Routes.products),
          ),
          IconButton(
            icon: Badge(
              label: Text('$unreadCount'),
              isLabelVisible: unreadCount > 0,
              child: const Icon(Icons.notifications_outlined),
            ),
            tooltip: 'Notifications',
            onPressed: () async {
              await context.push(Routes.notifications);
              ref.invalidate(unreadSummaryProvider);
            },
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: 'Sign out',
            onPressed: () => ref.read(authControllerProvider.notifier).logout(),
          ),
        ],
      ),
      body: Column(
        children: [
          if (activeVisit != null)
            _ActiveVisitBanner(
              customerName: activeVisit.customerName,
              onTap: () => context.push(Routes.visitDetail(activeVisit.id)),
            ),
          Expanded(child: IndexedStack(index: _index, children: _tabs)),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (value) => setState(() => _index = value),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.dashboard_outlined), selectedIcon: Icon(Icons.dashboard), label: 'Dashboard'),
          NavigationDestination(icon: Icon(Icons.storefront_outlined), selectedIcon: Icon(Icons.storefront), label: 'Customers'),
          NavigationDestination(icon: Icon(Icons.route_outlined), selectedIcon: Icon(Icons.route), label: 'Visits'),
          NavigationDestination(icon: Icon(Icons.receipt_long_outlined), selectedIcon: Icon(Icons.receipt_long), label: 'Orders'),
          NavigationDestination(icon: Icon(Icons.payments_outlined), selectedIcon: Icon(Icons.payments), label: 'Payments'),
        ],
      ),
    );
  }
}

class _ActiveVisitBanner extends StatelessWidget {
  const _ActiveVisitBanner({required this.customerName, required this.onTap});

  final String customerName;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
      child: Material(
        color: colorScheme.primaryContainer,
        borderRadius: BorderRadius.circular(14),
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            child: Row(
              children: [
                Icon(Icons.storefront_rounded, color: colorScheme.onPrimaryContainer, size: 20),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Visit in progress · $customerName',
                    style: TextStyle(color: colorScheme.onPrimaryContainer, fontWeight: FontWeight.w600),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                Icon(Icons.chevron_right_rounded, color: colorScheme.onPrimaryContainer),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
