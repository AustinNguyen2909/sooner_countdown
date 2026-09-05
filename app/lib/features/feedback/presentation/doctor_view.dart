import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/providers.dart';
import '../data/doctor_service.dart';

/// Runs *before* offering to file a ticket, and deflects the largest expected
/// support category (technical-design.md §14.3).
///
/// Only if the user is still stuck does the flow offer to submit a ticket,
/// prefilled with everything the doctor learned.
class DoctorView extends ConsumerStatefulWidget {
  const DoctorView({super.key});

  @override
  ConsumerState<DoctorView> createState() => _DoctorViewState();
}

class _DoctorViewState extends ConsumerState<DoctorView> {
  List<DoctorCheck>? _checks;
  bool _testFired = false;

  @override
  void initState() {
    super.initState();
    unawaited(_run());
  }

  Future<void> _run() async {
    final diagnostics = await ref
        .read(diagnosticsCollectorProvider)
        .collect(eventCount: 0, premium: false, widgetsInstalled: 0);
    final checks = await ref
        .read(doctorServiceProvider)
        .run(manufacturer: diagnostics.manufacturer);

    if (mounted) setState(() => _checks = checks);
  }

  @override
  Widget build(BuildContext context) {
    final checks = _checks;

    return Scaffold(
      appBar: AppBar(title: const Text('Check my setup')),
      body: checks == null
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              children: [
                for (final check in checks)
                  ListTile(
                    leading: Icon(
                      check.passed ? Icons.check_circle : Icons.error_outline,
                      color: check.passed
                          ? Colors.green
                          : Theme.of(context).colorScheme.error,
                    ),
                    title: Text(check.title),
                    subtitle: check.detail == null ? null : Text(check.detail!),
                    trailing: check.remedy == null
                        ? null
                        : TextButton(
                            onPressed: () async {
                              await check.remedy!();
                              await _run();
                            },
                            child: const Text('Fix'),
                          ),
                  ),

                const Divider(),

                // Step 5: the only check we cannot observe ourselves.
                ListTile(
                  leading: const Icon(Icons.notifications_active_outlined),
                  title: const Text('Send a test reminder'),
                  subtitle: Text(
                    _testFired
                        ? 'Sent. It should arrive within ten seconds.'
                        : 'Checks that reminders actually reach you.',
                  ),
                  trailing: TextButton(
                    onPressed: () async {
                      await ref
                          .read(doctorServiceProvider)
                          .fireTestNotification();
                      if (mounted) setState(() => _testFired = true);
                    },
                    child: const Text('Send'),
                  ),
                ),

                if (_testFired)
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const Text('Did it arrive?'),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            Expanded(
                              child: OutlinedButton(
                                onPressed: () => context.pop(),
                                child: const Text('Yes, all good'),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: FilledButton(
                                onPressed: () => unawaited(
                                  context.push(
                                    '/feedback?category=notification_missed',
                                  ),
                                ),
                                child: const Text('No'),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
              ],
            ),
    );
  }
}
