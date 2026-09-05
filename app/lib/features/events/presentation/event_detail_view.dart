import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/providers.dart';
import '../../../app/theme.dart';
import '../../../core/time/ticker.dart';
import '../../paywall/domain/entitlement.dart';
import '../domain/event.dart';
import 'countdown_formatter.dart';
import 'event_editor_controller.dart';

/// Detail screen: the event's colour fills the whole screen, giant emoji,
/// title, date, then a coarse unit and a fine unit — the pattern the reference
/// product established (business-analysis.md §2.3).
class EventDetailView extends ConsumerWidget {
  const EventDetailView({super.key, required this.eventId});

  final String eventId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final event = ref.watch(eventByIdProvider(eventId));

    return event.when(
      loading: () =>
          const Scaffold(body: Center(child: CircularProgressIndicator())),
      error: (error, _) => Scaffold(
        appBar: AppBar(),
        body: Center(child: Text('$error')),
      ),
      data: (value) => value == null
          ? Scaffold(
              appBar: AppBar(),
              body: const Center(child: Text('Event not found')),
            )
          : _Detail(event: value),
    );
  }
}

class _Detail extends ConsumerWidget {
  const _Detail({required this.event});

  final Event event;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Second resolution while this screen is open; the ticker drops back to a
    // minute when it closes (§3.2).
    ref.watch(tickerProvider);

    final calculator = ref.watch(countdownCalculatorProvider);
    final locale = Localizations.localeOf(context).toLanguageTag();
    final formatter = CountdownFormatter(locale);
    final foreground = SoonerTheme.onEventColour(event.colour);

    final countdown = switch (event.kind) {
      EventKind.allDay => calculator.forAllDay(
        event.localDate!,
        workweek: event.workweekMask,
      ),
      EventKind.timed => calculator.forInstant(
        event.instantUtc!,
        workweek: event.workweekMask,
      ),
    };

    return Scaffold(
      backgroundColor: Color(event.colour),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        foregroundColor: foreground,
        actions: [
          IconButton(
            icon: const Icon(Icons.ios_share),
            onPressed: () => _share(context, ref),
          ),
          IconButton(
            icon: const Icon(Icons.edit),
            onPressed: () => unawaited(context.push('/event/${event.id}/edit')),
          ),
          IconButton(
            icon: const Icon(Icons.delete_outline),
            onPressed: () => _delete(context, ref),
          ),
        ],
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (event.emoji != null)
                Text(event.emoji!, style: const TextStyle(fontSize: 72)),
              const SizedBox(height: 12),
              Text(
                event.title,
                style: TextStyle(
                  color: foreground,
                  fontSize: 32,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                formatter.formatDate(
                  event.localDate ?? event.instantUtc!.toLocal(),
                ),
                style: TextStyle(color: foreground.withValues(alpha: 0.75)),
              ),
              const Spacer(),
              _Tile(
                label: event.workingDaysOnly ? 'Working days' : 'Remaining',
                value: formatter.format(countdown, DisplayFormat.monthsDays),
                foreground: foreground,
              ),
              const SizedBox(height: 12),
              if (event.kind == EventKind.timed)
                _Tile(
                  label: 'Down to the second',
                  value: formatter.format(countdown, DisplayFormat.hms),
                  foreground: foreground,
                ),
              const Spacer(),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _share(BuildContext context, WidgetRef ref) async {
    final entitlement = ref.read(entitlementRepositoryProvider);
    if (!entitlement.allows(PremiumFeature.sharing)) {
      unawaited(context.push('/paywall'));
      return;
    }

    final result = await ref.read(shareRepositoryProvider).share(event.id);
    if (!context.mounted) return;

    await result.fold<Future<void>>(
      ok: (url) => showDialog<void>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Share this countdown'),
          content: SelectableText(url),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Done'),
            ),
          ],
        ),
      ),
      err: (error) async => ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not create a link: ${error.error}')),
      ),
    );
  }

  Future<void> _delete(BuildContext context, WidgetRef ref) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete this countdown?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Keep'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;

    final syncEnabled = ref
        .read(entitlementRepositoryProvider)
        .allows(PremiumFeature.sync);
    await ref
        .read(eventRepositoryProvider)
        .delete(event.id, syncEnabled: syncEnabled);

    if (context.mounted) context.pop();
  }
}

class _Tile extends StatelessWidget {
  const _Tile({
    required this.label,
    required this.value,
    required this.foreground,
  });

  final String label;
  final String value;
  final Color foreground;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: foreground.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label.toUpperCase(),
            style: TextStyle(
              color: foreground.withValues(alpha: 0.7),
              fontSize: 11,
              letterSpacing: 1.2,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            value,
            style: TextStyle(
              color: foreground,
              fontSize: 28,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}
