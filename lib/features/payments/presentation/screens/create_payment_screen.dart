import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/api_exception.dart';
import '../../../../core/widgets/discard_changes_guard.dart';
import '../../../../core/widgets/error_banner.dart';
import '../../../dashboard/presentation/providers/dashboard_provider.dart';
import '../../../visits/presentation/providers/visits_provider.dart';
import '../../data/models/payment.dart';
import '../providers/payments_provider.dart';

class CreatePaymentScreen extends ConsumerStatefulWidget {
  const CreatePaymentScreen({super.key, required this.visitId});

  final String visitId;

  @override
  ConsumerState<CreatePaymentScreen> createState() => _CreatePaymentScreenState();
}

class _CreatePaymentScreenState extends ConsumerState<CreatePaymentScreen> {
  final _formKey = GlobalKey<FormState>();
  final _amountController = TextEditingController();
  final _referenceController = TextEditingController();
  final _notesController = TextEditingController();
  PaymentMethod _method = PaymentMethod.cash;
  bool _isSubmitting = false;
  String? _errorMessage;

  /// Flipped by the first submit attempt: errors stay hidden until then, after
  /// which every field re-checks itself live. That also covers switching the
  /// method — reference is only required for non-cash, and the stale error used
  /// to sit there until the next submit.
  bool _autovalidate = false;

  bool get _isDirty =>
      _amountController.text.trim().isNotEmpty ||
      _referenceController.text.trim().isNotEmpty ||
      _notesController.text.trim().isNotEmpty;

  @override
  void dispose() {
    _amountController.dispose();
    _referenceController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    setState(() => _autovalidate = true);
    if (!(_formKey.currentState?.validate() ?? false)) return;

    setState(() {
      _isSubmitting = true;
      _errorMessage = null;
    });

    try {
      await ref
          .read(paymentsApiProvider)
          .create(
            visitId: widget.visitId,
            amount: double.parse(_amountController.text),
            paymentMethod: _method,
            reference: _referenceController.text.trim(),
            notes: _notesController.text.trim(),
          );
      ref.invalidate(visitTimelineProvider(widget.visitId));
      ref.invalidate(dashboardSummaryProvider);
      ref.invalidate(paymentsHistoryProvider);
      if (!mounted) return;
      Navigator.of(context).pop(true);
    } on ApiException catch (e) {
      setState(() => _errorMessage = e.message);
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return DiscardChangesGuard(
      isDirty: () => _isDirty && !_isSubmitting,
      title: 'Discard this payment?',
      child: Scaffold(
        appBar: AppBar(title: const Text('New Payment')),
        body: Padding(
          padding: const EdgeInsets.all(20),
          child: Form(
            key: _formKey,
            autovalidateMode: _autovalidate ? AutovalidateMode.always : AutovalidateMode.disabled,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TextFormField(
                  controller: _amountController,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  decoration: const InputDecoration(labelText: 'Amount', prefixText: r'$ '),
                  validator: (value) {
                    final amount = double.tryParse(value ?? '');
                    if (amount == null || amount <= 0) return 'Enter a valid amount';
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                Text('Method', style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 8),
                SegmentedButton<PaymentMethod>(
                  segments: const [
                    ButtonSegment(value: PaymentMethod.cash, label: Text('Cash')),
                    ButtonSegment(value: PaymentMethod.bankTransfer, label: Text('Bank')),
                    ButtonSegment(value: PaymentMethod.electronicPayment, label: Text('E-Pay')),
                  ],
                  selected: {_method},
                  onSelectionChanged: (value) => setState(() => _method = value.first),
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _referenceController,
                  decoration: const InputDecoration(labelText: 'Reference'),
                  validator: (value) {
                    if (_method.requiresReference && (value == null || value.trim().isEmpty)) {
                      return 'Reference is required for non-cash payments';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _notesController,
                  decoration: const InputDecoration(labelText: 'Notes (optional)'),
                  maxLines: 3,
                ),
                const SizedBox(height: 20),
                if (_errorMessage != null) ...[ErrorBanner(message: _errorMessage!), const SizedBox(height: 16)],
                FilledButton(
                  onPressed: _isSubmitting ? null : _submit,
                  child: _isSubmitting
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(strokeWidth: 2.4, color: Colors.white),
                        )
                      : const Text('Submit Payment'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
