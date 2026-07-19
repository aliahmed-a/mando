import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';

import '../../../../core/network/api_exception.dart';
import '../../../../core/router/routes.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/initials_avatar.dart';
import '../../../dashboard/presentation/providers/dashboard_provider.dart';
import '../../../payments/data/models/payment.dart' show PaymentStatus;
import '../../data/models/visit.dart';
import '../../data/models/visit_image.dart';
import '../../data/models/visit_timeline.dart';
import '../providers/visits_provider.dart';
import 'end_visit_screen.dart';

class VisitDetailScreen extends ConsumerWidget {
  const VisitDetailScreen({super.key, required this.visitId});

  final String visitId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final timelineAsync = ref.watch(visitTimelineProvider(visitId));
    final isActiveVisit = ref.watch(activeVisitProvider).valueOrNull?.id == visitId;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Visit'),
        actions: [
          IconButton(
            icon: const Icon(Icons.history),
            tooltip: 'History',
            onPressed: () => context.push(Routes.visitHistory(visitId)),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          ref.invalidate(visitTimelineProvider(visitId));
          await ref.read(visitTimelineProvider(visitId).future);
        },
        child: timelineAsync.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (error, _) {
            final message = error is ApiException ? error.message : 'Failed to load visit.';
            return ListView(
              children: [const SizedBox(height: 120), Center(child: Text(message))],
            );
          },
          data: (timeline) => ListView(
            padding: const EdgeInsets.all(16),
            children: [
              _VisitHeader(timeline: timeline),
              const SizedBox(height: 24),
              if (isActiveVisit)
                _ActiveVisitActions(
                  visitId: visitId,
                  canCancel: timeline.orders.isEmpty && timeline.payments.isEmpty,
                ),
              const SizedBox(height: 16),
              _SectionHeader('Orders (${timeline.orders.length})'),
              if (timeline.orders.isEmpty)
                const Text('No orders yet', style: TextStyle(color: Colors.black54))
              else
                ...timeline.orders.map((o) => _OrderTile(order: o)),
              const SizedBox(height: 20),
              _SectionHeader('Payments (${timeline.payments.length})'),
              if (timeline.payments.isEmpty)
                const Text('No payments yet', style: TextStyle(color: Colors.black54))
              else
                ...timeline.payments.map((p) => _PaymentTile(payment: p)),
              const SizedBox(height: 20),
              _VisitPhotosSection(visitId: visitId, isActiveVisit: isActiveVisit),
            ],
          ),
        ),
      ),
    );
  }
}

class _VisitPhotosSection extends ConsumerWidget {
  const _VisitPhotosSection({required this.visitId, required this.isActiveVisit});

  final String visitId;
  final bool isActiveVisit;

  Future<void> _addPhoto(BuildContext context, WidgetRef ref) async {
    final source = await showModalBottomSheet<ImageSource>(
      context: context,
      builder: (context) => SafeArea(
        child: Wrap(
          children: [
            ListTile(
              leading: const Icon(Icons.photo_camera_outlined),
              title: const Text('Take Photo'),
              onTap: () => Navigator.of(context).pop(ImageSource.camera),
            ),
            ListTile(
              leading: const Icon(Icons.photo_library_outlined),
              title: const Text('Choose from Gallery'),
              onTap: () => Navigator.of(context).pop(ImageSource.gallery),
            ),
          ],
        ),
      ),
    );
    if (source == null) return;

    final picked = await ImagePicker().pickImage(source: source, maxWidth: 1920, imageQuality: 85);
    if (picked == null) return;
    if (!context.mounted) return;

    try {
      await ref.read(visitsApiProvider).uploadImage(visitId: visitId, file: File(picked.path));
      ref.invalidate(visitImagesProvider(visitId));
    } on ApiException catch (e) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.message)));
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final imagesAsync = ref.watch(visitImagesProvider(visitId));
    final count = imagesAsync.valueOrNull?.length ?? 0;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Photos ($count)',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
            ),
            if (isActiveVisit && count < 5)
              TextButton.icon(
                onPressed: () => _addPhoto(context, ref),
                icon: const Icon(Icons.add_a_photo_outlined, size: 18),
                label: const Text('Add'),
              ),
          ],
        ),
        imagesAsync.when(
          loading: () => const Padding(
            padding: EdgeInsets.symmetric(vertical: 16),
            child: Center(child: CircularProgressIndicator()),
          ),
          error: (error, _) {
            final message = error is ApiException ? error.message : 'Failed to load photos.';
            return Padding(padding: const EdgeInsets.symmetric(vertical: 8), child: Text(message));
          },
          data: (images) {
            if (images.isEmpty) {
              return const Padding(
                padding: EdgeInsets.symmetric(vertical: 8),
                child: Text('No photos yet', style: TextStyle(color: Colors.black54)),
              );
            }
            return GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              padding: const EdgeInsets.only(top: 8),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3,
                crossAxisSpacing: 8,
                mainAxisSpacing: 8,
              ),
              itemCount: images.length,
              itemBuilder: (context, index) => _VisitImageThumbnail(
                image: images[index],
                visitId: visitId,
                isActiveVisit: isActiveVisit,
              ),
            );
          },
        ),
      ],
    );
  }
}

class _VisitImageThumbnail extends ConsumerWidget {
  const _VisitImageThumbnail({required this.image, required this.visitId, required this.isActiveVisit});

  final VisitImage image;
  final String visitId;
  final bool isActiveVisit;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bytesAsync = ref.watch(visitImageBytesProvider(image.id));

    return InkWell(
      borderRadius: BorderRadius.circular(8),
      onTap: () => Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => _VisitImageViewerScreen(image: image, visitId: visitId, isActiveVisit: isActiveVisit),
        ),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: bytesAsync.when(
          loading: () => Container(
            color: Theme.of(context).colorScheme.surfaceContainerHighest,
            child: const Center(child: CircularProgressIndicator(strokeWidth: 2)),
          ),
          error: (_, __) => Container(
            color: Theme.of(context).colorScheme.surfaceContainerHighest,
            child: const Center(child: Icon(Icons.broken_image_outlined)),
          ),
          data: (bytes) => Image.memory(bytes, fit: BoxFit.cover, width: double.infinity, height: double.infinity),
        ),
      ),
    );
  }
}

class _VisitImageViewerScreen extends ConsumerWidget {
  const _VisitImageViewerScreen({required this.image, required this.visitId, required this.isActiveVisit});

  final VisitImage image;
  final String visitId;
  final bool isActiveVisit;

  Future<void> _delete(BuildContext context, WidgetRef ref) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Photo'),
        content: const Text('This photo will be permanently deleted.'),
        actions: [
          TextButton(onPressed: () => Navigator.of(context).pop(false), child: const Text('Cancel')),
          TextButton(onPressed: () => Navigator.of(context).pop(true), child: const Text('Delete')),
        ],
      ),
    );
    if (confirmed != true) return;
    if (!context.mounted) return;

    try {
      await ref.read(visitsApiProvider).deleteImage(image.id);
      ref.invalidate(visitImagesProvider(visitId));
      if (!context.mounted) return;
      Navigator.of(context).pop();
    } on ApiException catch (e) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.message)));
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bytesAsync = ref.watch(visitImageBytesProvider(image.id));

    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        title: Text(image.uploadedByUserName, style: const TextStyle(fontSize: 16)),
        actions: [
          if (isActiveVisit)
            IconButton(
              icon: const Icon(Icons.delete_outline),
              tooltip: 'Delete',
              onPressed: () => _delete(context, ref),
            ),
        ],
      ),
      body: Center(
        child: bytesAsync.when(
          loading: () => const CircularProgressIndicator(color: Colors.white),
          error: (error, _) {
            final message = error is ApiException ? error.message : 'Failed to load photo.';
            return Text(message, style: const TextStyle(color: Colors.white));
          },
          data: (bytes) => InteractiveViewer(child: Image.memory(bytes)),
        ),
      ),
    );
  }
}

class _VisitHeader extends StatelessWidget {
  const _VisitHeader({required this.timeline});

  final VisitTimeline timeline;

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                InitialsAvatar(name: timeline.customerName),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    timeline.customerName,
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
                  ),
                ),
                _StatusChip(status: timeline.status),
              ],
            ),
            const SizedBox(height: 12),
            Text('Checked in: ${AppFormat.dateTime(timeline.checkInAtUtc)}'),
            if (timeline.checkOutAtUtc != null) Text('Checked out: ${AppFormat.dateTime(timeline.checkOutAtUtc!)}'),
            if (timeline.status != VisitStatus.inProgress) ...[
              const SizedBox(height: 4),
              Text('Outcome: ${timeline.outcome.label}'),
            ],
            if (timeline.notes != null && timeline.notes!.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(timeline.notes!, style: const TextStyle(fontStyle: FontStyle.italic)),
            ],
          ],
        ),
      ),
    );
  }
}

class _ActiveVisitActions extends ConsumerWidget {
  const _ActiveVisitActions({required this.visitId, required this.canCancel});

  final String visitId;
  final bool canCancel;

  Future<void> _cancelVisit(BuildContext context, WidgetRef ref) async {
    final notesController = TextEditingController();
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Cancel Visit'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('This visit will be cancelled. This cannot be undone.'),
            const SizedBox(height: 12),
            TextField(
              controller: notesController,
              autofocus: true,
              decoration: const InputDecoration(labelText: 'Notes (optional)'),
              maxLines: 2,
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.of(context).pop(false), child: const Text('Back')),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: FilledButton.styleFrom(backgroundColor: Theme.of(context).colorScheme.error),
            child: const Text('Cancel Visit'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    if (!context.mounted) return;

    try {
      await ref.read(activeVisitProvider.notifier).cancel(notes: notesController.text.trim());
      ref.invalidate(visitTimelineProvider(visitId));
      ref.invalidate(dashboardSummaryProvider);
    } on ApiException catch (e) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.message)));
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: () => context.push(Routes.newOrder(visitId)),
                icon: const Icon(Icons.add_shopping_cart_outlined),
                label: const Text('Order'),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: OutlinedButton.icon(
                onPressed: () => context.push(Routes.newPayment(visitId)),
                icon: const Icon(Icons.payments_outlined),
                label: const Text('Payment'),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: FilledButton.icon(
                onPressed: () async {
                  final ended = await Navigator.of(context).push<bool>(
                    MaterialPageRoute(builder: (_) => const EndVisitScreen()),
                  );
                  if (ended == true) {
                    ref.invalidate(visitTimelineProvider(visitId));
                  }
                },
                icon: const Icon(Icons.flag_rounded),
                label: const Text('End'),
              ),
            ),
          ],
        ),
        if (canCancel) ...[
          const SizedBox(height: 4),
          TextButton.icon(
            onPressed: () => _cancelVisit(context, ref),
            icon: Icon(Icons.block_outlined, size: 18, color: Theme.of(context).colorScheme.error),
            label: Text('Cancel Visit', style: TextStyle(color: Theme.of(context).colorScheme.error)),
          ),
        ],
      ],
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader(this.title);

  final String title;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(title, style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600)),
    );
  }
}

class _OrderTile extends StatelessWidget {
  const _OrderTile({required this.order});

  final VisitTimelineOrder order;

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: Colors.green.shade50,
          child: Icon(Icons.receipt_long_rounded, color: Colors.green.shade700),
        ),
        title: Text(order.orderNumber),
        subtitle: Text('${order.paymentType.label} · ${AppFormat.dateTime(order.createdAtUtc)}'),
        trailing: Text(
          AppFormat.currency(order.totalAmount),
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
      ),
    );
  }
}

class _PaymentTile extends StatelessWidget {
  const _PaymentTile({required this.payment});

  final VisitTimelinePayment payment;

  @override
  Widget build(BuildContext context) {
    final paymentColor = switch (payment.status) {
      PaymentStatus.pending => Colors.orange,
      PaymentStatus.approved => Colors.green,
      PaymentStatus.rejected => Colors.red,
      PaymentStatus.reversed => Colors.grey,
    };

    return Card(
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: paymentColor.shade50,
          child: Icon(Icons.payments_rounded, color: paymentColor.shade700),
        ),
        title: Text(payment.paymentNumber),
        subtitle: Text('${payment.paymentMethod.label} · ${AppFormat.dateTime(payment.createdAtUtc)}'),
        trailing: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(AppFormat.currency(payment.amount), style: const TextStyle(fontWeight: FontWeight.w600)),
            _PaymentStatusChip(status: payment.status),
          ],
        ),
      ),
    );
  }
}

class _StatusChip extends StatelessWidget {
  const _StatusChip({required this.status});

  final VisitStatus status;

  @override
  Widget build(BuildContext context) {
    final color = switch (status) {
      VisitStatus.inProgress => Colors.blue,
      VisitStatus.completed => Colors.green,
      VisitStatus.cancelled => Colors.grey,
    };
    return Chip(
      label: Text(status.label, style: TextStyle(color: color.shade800, fontSize: 12)),
      backgroundColor: color.shade50,
      visualDensity: VisualDensity.compact,
      side: BorderSide.none,
    );
  }
}

class _PaymentStatusChip extends StatelessWidget {
  const _PaymentStatusChip({required this.status});

  final PaymentStatus status;

  @override
  Widget build(BuildContext context) {
    final color = switch (status) {
      PaymentStatus.pending => Colors.orange,
      PaymentStatus.approved => Colors.green,
      PaymentStatus.rejected => Colors.red,
      PaymentStatus.reversed => Colors.grey,
    };
    return Chip(
      label: Text(status.label, style: TextStyle(color: color.shade800, fontSize: 11)),
      backgroundColor: color.shade50,
      visualDensity: VisualDensity.compact,
      side: BorderSide.none,
      padding: EdgeInsets.zero,
    );
  }
}
