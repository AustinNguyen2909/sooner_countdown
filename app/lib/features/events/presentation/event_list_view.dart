import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/providers.dart';
import '../../../app/theme.dart';
import '../../../core/time/ticker.dart';
import '../domain/event.dart';
import 'countdown_formatter.dart';
import 'event_list_controller.dart';

/// The list screen. Full-bleed coloured rows, emoji left, title and date, large
/// day count right — the pattern the reference product established
/// (business-analysis.md §2.3).
class EventListView extends ConsumerWidget {
  const EventListView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final events = ref.watch(eventListProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Sooner'),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings_outlined),
            onPressed: () => unawaited(context.push('/settings')),
          ),
          IconButton(
            icon: const Icon(Icons.add),
            // No ad may appear in, interrupt, or follow this flow (§13.2);
            // `surfaceForLocation` derives that from the route itself.
            onPressed: () => unawaited(context.push('/event/new')),
          ),
        ],
      ),
      body: events.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => _ErrorState(error: error),
        data: (state) =>
            state.isEmpty ? const _EmptyState() : _EventSections(state: state),
      ),
    );
  }
}

class _EventSections extends StatelessWidget {
  const _EventSections({required this.state});

  final EventListState state;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
      children: [
        for (final event in state.upcoming) EventRow(event: event),
        if (state.past.isNotEmpty) ...[
          const Padding(
            padding: EdgeInsets.fromLTRB(4, 24, 4, 8),
            child: Text(
              'PAST',
              style: TextStyle(letterSpacing: 1.2, fontSize: 12),
            ),
          ),
          for (final event in state.past) EventRow(event: event),
        ],
      ],
    );
  }
}

/// One row. Watches the ticker rather than owning a timer, so the whole list
/// recomputes once per interval instead of once per row (§3.2).
class EventRow extends ConsumerWidget {
  const EventRow({super.key, required this.event});

  final Event event;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.watch(tickerProvider);

    final calculator = ref.watch(countdownCalculatorProvider);
    final locale = Localizations.localeOf(context).toLanguageTag();
    final formatter = CountdownFormatter(locale);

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

    final foreground = SoonerTheme.onEventColour(event.colour);
    final target = event.localDate ?? event.instantUtc!.toLocal();

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      color: Color(event.colour),
      child: InkWell(
        onTap: () => unawaited(context.push('/event/${event.id}')),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
          child: Row(
            children: [
              if (event.emoji != null)
                Padding(
                  padding: const EdgeInsets.only(right: 14),
                  child: Text(
                    event.emoji!,
                    style: const TextStyle(fontSize: 28),
                  ),
                ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      event.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: foreground,
                        fontSize: 17,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      formatter.formatDate(target),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: foreground.withValues(alpha: 0.75),
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Text(
                formatter.format(countdown, event.displayFormat),
                style: TextStyle(
                  color: foreground,
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Padding(
        padding: EdgeInsets.all(32),
        child: Text(
          'Nothing to look forward to yet.\nAdd your first countdown.',
          textAlign: TextAlign.center,
        ),
      ),
    );
  }
}

class _ErrorState extends StatelessWidget {
  const _ErrorState({required this.error});

  final Object error;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Text(
          'Could not load your countdowns.\n$error',
          textAlign: TextAlign.center,
        ),
      ),
    );
  }
}
