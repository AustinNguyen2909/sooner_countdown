import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/providers.dart';
import '../domain/feedback_ticket.dart';

class FeedbackFormView extends ConsumerStatefulWidget {
  const FeedbackFormView({super.key, this.category});

  final FeedbackCategory? category;

  @override
  ConsumerState<FeedbackFormView> createState() => _FeedbackFormViewState();
}

class _FeedbackFormViewState extends ConsumerState<FeedbackFormView> {
  final _message = TextEditingController();
  final _email = TextEditingController();
  late FeedbackCategory _category = widget.category ?? FeedbackCategory.bug;

  Diagnostics? _diagnostics;
  bool _showDiagnostics = false;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _collect();
  }

  Future<void> _collect() async {
    final events = await ref.read(eventRepositoryProvider).watchActive().first;
    final reminders = ref.read(notificationSchedulerProvider).lastReport;

    final diagnostics = await ref
        .read(diagnosticsCollectorProvider)
        .collect(
          eventCount: events.length,
          premium: ref.read(entitlementRepositoryProvider).hasPremium,
          // Whether widgets are installed is only knowable from the native side,
          // which is not wired yet — reported as zero rather than guessed.
          widgetsInstalled: 0,
          sync: ref.read(syncEngineProvider).currentStatus,
          remindersRequested: reminders?.requested,
          remindersScheduled: reminders?.scheduled,
        );

    if (mounted) setState(() => _diagnostics = diagnostics);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Send feedback'),
        actions: [
          TextButton(
            onPressed: _message.text.trim().isEmpty || _busy ? null : _submit,
            child: const Text('Send'),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          DropdownButtonFormField<FeedbackCategory>(
            initialValue: _category,
            decoration: const InputDecoration(labelText: 'What is this about?'),
            items: [
              for (final category in FeedbackCategory.values)
                DropdownMenuItem(
                  value: category,
                  child: Text(_label(category)),
                ),
            ],
            onChanged: (value) =>
                setState(() => _category = value ?? _category),
          ),
          const SizedBox(height: 16),

          TextField(
            controller: _message,
            maxLines: 6,
            maxLength: FeedbackTicket.maxMessageLength,
            decoration: const InputDecoration(
              labelText: 'What happened?',
              alignLabelWithHint: true,
            ),
            onChanged: (_) => setState(() {}),
          ),

          TextField(
            controller: _email,
            keyboardType: TextInputType.emailAddress,
            decoration: const InputDecoration(
              labelText: 'Email (optional)',
              helperText: 'Only if you want a reply.',
            ),
          ),

          const SizedBox(height: 24),

          // The payload is shown to the user before submission. If we would be
          // uncomfortable showing it, it does not belong in there (§14.2).
          if (_diagnostics != null)
            Card(
              child: Column(
                children: [
                  SwitchListTile(
                    title: const Text('Attach diagnostics'),
                    subtitle: const Text(
                      'Counts, versions and permission states. '
                      'No countdown titles, notes, or personal details.',
                    ),
                    value: _showDiagnostics,
                    onChanged: (value) =>
                        setState(() => _showDiagnostics = value),
                  ),
                  if (_showDiagnostics)
                    Padding(
                      padding: const EdgeInsets.all(16),
                      child: SelectableText(
                        const JsonEncoder.withIndent('  ')
                            .convert(_diagnostics!.toJson()),
                        style: const TextStyle(
                          fontFamily: 'monospace',
                          fontSize: 11,
                        ),
                      ),
                    ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Future<void> _submit() async {
    final diagnostics = _diagnostics;
    if (diagnostics == null) return;

    setState(() => _busy = true);

    final email = _email.text.trim();
    final result = await ref
        .read(feedbackRemoteServiceProvider)
        .submit(
          FeedbackTicket(
            category: _category,
            message: _message.text.trim(),
            email: email.isEmpty ? null : email,
            diagnostics: diagnostics,
          ),
        );

    if (!mounted) return;
    setState(() => _busy = false);

    Navigator.of(context).pop();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          result.isOk
              ? 'Thanks. We read every one of these.'
              : 'Could not send that. Please try again.',
        ),
      ),
    );
  }

  String _label(FeedbackCategory category) => switch (category) {
    FeedbackCategory.bug => 'Something is broken',
    FeedbackCategory.widgetNotUpdating => 'A widget is not updating',
    FeedbackCategory.notificationMissed => 'A reminder did not arrive',
    FeedbackCategory.billing => 'Billing or subscription',
    FeedbackCategory.featureRequest => 'A feature request',
    FeedbackCategory.other => 'Something else',
  };

  @override
  void dispose() {
    _message.dispose();
    _email.dispose();
    super.dispose();
  }
}
