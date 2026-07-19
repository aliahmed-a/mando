import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/network/api_exception.dart';
import '../../../../core/router/routes.dart';
import '../../../../core/utils/formatters.dart';
import '../../../payments/presentation/providers/payments_provider.dart';
import '../../data/models/notification.dart';
import '../providers/notifications_provider.dart';

class NotificationsListScreen extends ConsumerWidget {
  const NotificationsListScreen({super.key});

  Future<void> _refresh(WidgetRef ref) async {
    ref.invalidate(notificationsHistoryProvider);
    ref.invalidate(unreadSummaryProvider);
    await ref.read(notificationsHistoryProvider.future);
  }

  Future<void> _markAllAsRead(BuildContext context, WidgetRef ref) async {
    try {
      await ref.read(notificationsApiProvider).markAllAsRead();
      ref.invalidate(notificationsHistoryProvider);
      ref.invalidate(unreadSummaryProvider);
    } on ApiException catch (e) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.message)));
    }
  }

  Future<void> _openNotification(BuildContext context, WidgetRef ref, AppNotification notification) async {
    if (!notification.isRead) {
      try {
        await ref.read(notificationsApiProvider).markAsRead(notification.id);
        ref.invalidate(notificationsHistoryProvider);
        ref.invalidate(unreadSummaryProvider);
      } on ApiException {
        // Non-fatal: still let the user open the referenced payment.
      }
    }

    final paymentId = notification.paymentId;
    if (paymentId == null) return;

    try {
      final payment = await ref.read(paymentsApiProvider).getPayment(paymentId);
      if (!context.mounted) return;
      context.push(Routes.paymentDetail(payment.id), extra: payment);
    } on ApiException catch (e) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.message)));
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notificationsAsync = ref.watch(notificationsHistoryProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Notifications'),
        actions: [
          IconButton(
            icon: const Icon(Icons.done_all),
            tooltip: 'Mark all as read',
            onPressed: () => _markAllAsRead(context, ref),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () => _refresh(ref),
        child: notificationsAsync.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (error, _) {
            final message = error is ApiException ? error.message : 'Failed to load notifications.';
            return ListView(
              children: [
                const SizedBox(height: 100),
                Icon(Icons.error_outline_rounded, size: 48, color: Theme.of(context).colorScheme.error),
                const SizedBox(height: 12),
                Text(message, textAlign: TextAlign.center),
              ],
            );
          },
          data: (notifications) {
            if (notifications.isEmpty) {
              return ListView(
                children: const [
                  SizedBox(height: 100),
                  Icon(Icons.notifications_none_rounded, size: 48, color: Colors.black26),
                  SizedBox(height: 12),
                  Text('No notifications yet', textAlign: TextAlign.center),
                ],
              );
            }
            return ListView.builder(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
              itemCount: notifications.length,
              itemBuilder: (context, index) {
                final notification = notifications[index];
                return _NotificationTile(
                  notification: notification,
                  onTap: () => _openNotification(context, ref, notification),
                );
              },
            );
          },
        ),
      ),
    );
  }
}

class _NotificationTile extends StatelessWidget {
  const _NotificationTile({required this.notification, required this.onTap});

  final AppNotification notification;
  final VoidCallback onTap;

  static const _icons = {
    NotificationType.paymentSubmitted: Icons.hourglass_top_rounded,
    NotificationType.paymentApproved: Icons.check_circle_outline,
    NotificationType.paymentRejected: Icons.highlight_off_rounded,
    NotificationType.paymentReversed: Icons.undo_rounded,
  };

  static const _colors = {
    NotificationType.paymentSubmitted: Colors.orange,
    NotificationType.paymentApproved: Colors.green,
    NotificationType.paymentRejected: Colors.red,
    NotificationType.paymentReversed: Colors.grey,
  };

  @override
  Widget build(BuildContext context) {
    final color = _colors[notification.type] ?? Colors.blueGrey;
    final isUnread = !notification.isRead;

    return Card(
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 8),
      color: isUnread ? color.shade50 : null,
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: Colors.white,
          child: Icon(_icons[notification.type] ?? Icons.notifications_outlined, color: color.shade700),
        ),
        title: Text(
          notification.title,
          style: TextStyle(fontWeight: isUnread ? FontWeight.w700 : FontWeight.w400),
        ),
        subtitle: Text('${notification.message}\n${AppFormat.dateTime(notification.createdAtUtc)}'),
        isThreeLine: true,
        trailing: isUnread ? Icon(Icons.circle, size: 10, color: color.shade600) : null,
        onTap: onTap,
      ),
    );
  }
}
