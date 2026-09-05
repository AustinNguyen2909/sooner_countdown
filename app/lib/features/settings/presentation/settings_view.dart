import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/providers.dart';
import '../../../core/sync/sync_status.dart';
import '../../paywall/domain/entitlement.dart';

class SettingsView extends ConsumerWidget {
  const SettingsView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final entitlement = ref.watch(entitlementRepositoryProvider);
    final sync = ref.watch(syncStatusProvider);
    final reminders = ref.watch(notificationSchedulerProvider).lastReport;

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        children: [
          if (!entitlement.hasPremium)
            ListTile(
              leading: const Icon(Icons.workspace_premium_outlined),
              title: const Text('Sooner Premium'),
              subtitle: const Text('Sync, sharing, widget styles, no ads'),
              onTap: () => unawaited(context.push('/paywall')),
            )
          else
            ListTile(
              leading: const Icon(Icons.check_circle_outline),
              title: const Text('Premium active'),
              subtitle: Text(
                entitlement.current.isLifetime
                    ? 'Lifetime'
                    : entitlement.current.isTrial
                    ? 'Free trial'
                    : 'Subscription',
              ),
            ),

          // Restore must be reachable without an account, per App Store
          // guideline 3.1.1 (§13.1).
          ListTile(
            leading: const Icon(Icons.restore),
            title: const Text('Restore purchases'),
            onTap: () => _restore(context, ref),
          ),

          const Divider(),
          _SyncTile(status: sync.value ?? const SyncStatus()),

          const Divider(),
          // Surface honestly: if the configuration exceeds what the window can
          // cover, say which reminders are actually scheduled (§8.3, point 4).
          if (reminders != null)
            ListTile(
              leading: const Icon(Icons.notifications_outlined),
              title: const Text('Reminders'),
              subtitle: Text(
                reminders.isComplete
                    ? '${reminders.scheduled} scheduled'
                    : '${reminders.scheduled} of ${reminders.requested} scheduled. '
                          'The rest are queued and will be scheduled automatically.',
              ),
            ),

          ListTile(
            leading: const Icon(Icons.medical_services_outlined),
            title: const Text('Reminders or widgets not working?'),
            subtitle: const Text('Run a quick check'),
            onTap: () => unawaited(context.push('/doctor')),
          ),

          const Divider(),
          ListTile(
            leading: const Icon(Icons.mail_outline),
            title: const Text('Send feedback'),
            onTap: () => unawaited(context.push('/feedback')),
          ),
          ListTile(
            leading: const Icon(Icons.group_add_outlined),
            title: const Text('Join a shared countdown'),
            onTap: () => unawaited(context.push('/join')),
          ),
        ],
      ),
    );
  }

  Future<void> _restore(BuildContext context, WidgetRef ref) async {
    final result = await ref.read(entitlementRepositoryProvider).restore();
    if (!context.mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          result.valueOrNull?.isPremium ?? false
              ? 'Premium restored.'
              : 'No previous purchases found.',
        ),
      ),
    );
  }
}

class _SyncTile extends ConsumerWidget {
  const _SyncTile({required this.status});

  final SyncStatus status;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final entitlement = ref.watch(entitlementRepositoryProvider);

    if (!entitlement.allows(PremiumFeature.sync)) {
      return const ListTile(
        leading: Icon(Icons.cloud_off_outlined),
        title: Text('Sync'),
        subtitle: Text('Your countdowns are stored on this device only.'),
      );
    }

    return ListTile(
      leading: Icon(
        status.needsAttention ? Icons.cloud_off : Icons.cloud_done_outlined,
      ),
      title: const Text('Sync'),
      subtitle: Text(_describe(status)),
      // After ten consecutive failures we offer a prefilled ticket rather than
      // leaving the user to guess (§6.2).
      trailing: status.needsAttention
          ? TextButton(
              onPressed: () =>
                  unawaited(context.push('/feedback?category=bug')),
              child: const Text('Report'),
            )
          : null,
    );
  }

  String _describe(SyncStatus status) => switch (status.phase) {
    SyncPhase.disabled => 'Not enabled',
    SyncPhase.syncing => 'Syncing…',
    SyncPhase.failing =>
      'Sync has failed ${status.consecutiveFailures} times. '
          '${status.pendingOperations} changes are waiting.',
    SyncPhase.idle =>
      status.lastSyncAt == null
          ? 'Waiting to sync'
          : 'Last synced ${status.lastSyncAt!.toLocal()}',
  };
}
