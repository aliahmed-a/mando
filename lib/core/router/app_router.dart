import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/auth/presentation/providers/auth_provider.dart';
import '../../features/auth/presentation/screens/login_screen.dart';
import '../../features/customers/data/models/customer.dart';
import '../../features/customers/presentation/screens/customer_action_history_screen.dart';
import '../../features/customers/presentation/screens/customer_credit_profile_screen.dart';
import '../../features/customers/presentation/screens/customer_detail_screen.dart';
import '../../features/customers/presentation/screens/customer_financial_ledger_screen.dart';
import '../../features/customers/presentation/screens/customer_statement_screen.dart';
import '../../features/notifications/presentation/screens/notifications_list_screen.dart';
import '../../features/orders/data/models/order.dart';
import '../../features/orders/presentation/screens/create_order_screen.dart';
import '../../features/orders/presentation/screens/order_action_history_screen.dart';
import '../../features/orders/presentation/screens/order_detail_screen.dart';
import '../../features/payments/data/models/payment.dart';
import '../../features/payments/presentation/screens/create_payment_screen.dart';
import '../../features/payments/presentation/screens/payment_action_history_screen.dart';
import '../../features/payments/presentation/screens/payment_detail_screen.dart';
import '../../features/products/presentation/screens/product_action_history_screen.dart';
import '../../features/products/presentation/screens/products_list_screen.dart';
import '../../features/shell/presentation/screens/salesrep_shell.dart';
import '../../features/visits/presentation/screens/start_visit_screen.dart';
import '../../features/visits/presentation/screens/visit_action_history_screen.dart';
import '../../features/visits/presentation/screens/visit_detail_screen.dart';
import '../widgets/splash_screen.dart';
import 'routes.dart';

/// Bridges auth-state changes into a [Listenable] so go_router re-evaluates
/// its redirect logic whenever the signed-in user changes.
class _RouterRefreshNotifier extends ChangeNotifier {
  _RouterRefreshNotifier(Ref ref) {
    ref.listen(authControllerProvider, (_, __) => notifyListeners());
  }
}

final _routerRefreshProvider = Provider<_RouterRefreshNotifier>((ref) {
  final notifier = _RouterRefreshNotifier(ref);
  ref.onDispose(notifier.dispose);
  return notifier;
});

final appRouterProvider = Provider<GoRouter>((ref) {
  final refreshNotifier = ref.watch(_routerRefreshProvider);

  return GoRouter(
    initialLocation: Routes.splash,
    refreshListenable: refreshNotifier,
    redirect: (context, state) {
      final authState = ref.read(authControllerProvider);
      final isRestoringSession = authState.isLoading && !authState.hasValue;
      final isLoggedIn = authState.valueOrNull != null;

      final goingToSplash = state.matchedLocation == Routes.splash;
      final goingToLogin = state.matchedLocation == Routes.login;

      if (isRestoringSession) {
        return goingToSplash ? null : Routes.splash;
      }
      if (!isLoggedIn) {
        return goingToLogin ? null : Routes.login;
      }
      if (goingToLogin || goingToSplash) {
        return Routes.home;
      }
      return null;
    },
    routes: [
      GoRoute(path: Routes.splash, builder: (context, state) => const SplashScreen()),
      GoRoute(path: Routes.login, builder: (context, state) => const LoginScreen()),
      GoRoute(path: Routes.home, builder: (context, state) => const SalesRepShell()),
      GoRoute(path: Routes.notifications, builder: (context, state) => const NotificationsListScreen()),
      GoRoute(path: Routes.products, builder: (context, state) => const ProductsListScreen()),
      GoRoute(
        path: Routes.customerDetailPattern,
        builder: (context, state) => CustomerDetailScreen(customer: state.extra as Customer),
      ),
      GoRoute(
        path: Routes.startVisit,
        builder: (context, state) => StartVisitScreen(initialCustomer: state.extra as Customer?),
      ),
      GoRoute(
        path: Routes.visitDetailPattern,
        builder: (context, state) => VisitDetailScreen(visitId: state.pathParameters['id']!),
      ),
      GoRoute(
        path: Routes.newOrderPattern,
        builder: (context, state) => CreateOrderScreen(visitId: state.pathParameters['id']!),
      ),
      GoRoute(
        path: Routes.newPaymentPattern,
        builder: (context, state) => CreatePaymentScreen(visitId: state.pathParameters['id']!),
      ),
      GoRoute(
        path: Routes.orderDetailPattern,
        builder: (context, state) => OrderDetailScreen(order: state.extra as Order),
      ),
      GoRoute(
        path: Routes.paymentDetailPattern,
        builder: (context, state) => PaymentDetailScreen(payment: state.extra as Payment),
      ),
      GoRoute(
        path: Routes.customerStatementPattern,
        builder: (context, state) => CustomerStatementScreen(customerId: state.pathParameters['id']!),
      ),
      GoRoute(
        path: Routes.customerLedgerPattern,
        builder: (context, state) => CustomerFinancialLedgerScreen(customerId: state.pathParameters['id']!),
      ),
      GoRoute(
        path: Routes.customerCreditProfilePattern,
        builder: (context, state) => CustomerCreditProfileScreen(customerId: state.pathParameters['id']!),
      ),
      GoRoute(
        path: Routes.visitHistoryPattern,
        builder: (context, state) => VisitActionHistoryScreen(visitId: state.pathParameters['id']!),
      ),
      GoRoute(
        path: Routes.orderHistoryPattern,
        builder: (context, state) => OrderActionHistoryScreen(orderId: state.pathParameters['id']!),
      ),
      GoRoute(
        path: Routes.paymentHistoryPattern,
        builder: (context, state) => PaymentActionHistoryScreen(paymentId: state.pathParameters['id']!),
      ),
      GoRoute(
        path: Routes.customerHistoryPattern,
        builder: (context, state) => CustomerActionHistoryScreen(customerId: state.pathParameters['id']!),
      ),
      GoRoute(
        path: Routes.productHistoryPattern,
        builder: (context, state) => ProductActionHistoryScreen(
          productId: state.pathParameters['id']!,
          productName: state.extra as String,
        ),
      ),
    ],
  );
});
