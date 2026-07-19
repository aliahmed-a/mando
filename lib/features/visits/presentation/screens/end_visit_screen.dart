import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/location/location_service.dart';
import '../../../../core/network/api_exception.dart';
import '../../../../core/widgets/error_banner.dart';
import '../../../dashboard/presentation/providers/dashboard_provider.dart';
import '../providers/visits_provider.dart';
import '../../data/models/visit.dart';

class EndVisitScreen extends ConsumerStatefulWidget {
  const EndVisitScreen({super.key});

  @override
  ConsumerState<EndVisitScreen> createState() => _EndVisitScreenState();
}

class _EndVisitScreenState extends ConsumerState<EndVisitScreen> {
  VisitOutcome _outcome = VisitOutcome.successful;
  final _notesController = TextEditingController();
  bool _isSubmitting = false;
  String? _errorMessage;

  static const _outcomes = [
    VisitOutcome.successful,
    VisitOutcome.noOrder,
    VisitOutcome.customerUnavailable,
    VisitOutcome.cancelled,
  ];

  @override
  void dispose() {
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    setState(() {
      _isSubmitting = true;
      _errorMessage = null;
    });

    try {
      await ref
          .read(activeVisitProvider.notifier)
          .end(outcome: _outcome, notes: _notesController.text.trim());
      ref.invalidate(dashboardSummaryProvider);
      if (!mounted) return;
      Navigator.of(context).pop(true);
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
      appBar: AppBar(title: const Text('End Visit')),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('Outcome', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            ..._outcomes.map(
              (outcome) => RadioListTile<VisitOutcome>(
                value: outcome,
                groupValue: _outcome,
                onChanged: (value) => setState(() => _outcome = value!),
                title: Text(outcome.label),
                contentPadding: EdgeInsets.zero,
              ),
            ),
            const SizedBox(height: 12),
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
              "We'll grab your current location to confirm you're still at the customer's site.",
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
                  : const Icon(Icons.flag_rounded),
              label: Text(_isSubmitting ? 'Ending visit...' : 'End Visit'),
            ),
          ],
        ),
      ),
    );
  }
}
