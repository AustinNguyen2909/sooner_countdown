import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/providers.dart';
import '../../../core/time/clock.dart';
import '../domain/event.dart';

/// The list screen's state: the user's events, split into upcoming and past.
///
/// The split is derived from the materialised sort key rather than recomputed
/// per build, and the countdown numbers themselves are derived in the view from
/// the ticker — never stored (technical-design.md §5.1).
final class EventListState {
  const EventListState({required this.upcoming, required this.past});

  final List<Event> upcoming;
  final List<Event> past;

  bool get isEmpty => upcoming.isEmpty && past.isEmpty;
}

final eventListProvider = StreamProvider<EventListState>((ref) {
  final repository = ref.watch(eventRepositoryProvider);
  final clock = ref.watch(clockProvider);

  return repository.watchActive().map((events) {
    final todayMidnight = clock.localMidnightToday().toUtc();
    final upcoming = <Event>[];
    final past = <Event>[];

    for (final event in events) {
      final next = repository.nextOccurrenceUtc(event);
      if (next == null || next.isBefore(todayMidnight)) {
        past.add(event);
      } else {
        upcoming.add(event);
      }
    }

    return EventListState(upcoming: upcoming, past: past);
  });
});

/// Commands the list screen can issue. Kept off the state object so the view
/// never mutates state directly.
final class EventListController {
  const EventListController(this._ref);

  final Ref _ref;

  Future<void> delete(String id) =>
      _ref.read(eventRepositoryProvider).delete(id);

  Future<void> togglePin(Event event) => _ref
      .read(eventRepositoryProvider)
      .save(event.copyWith(isPinned: !event.isPinned));
}

final eventListControllerProvider = Provider<EventListController>(
  EventListController.new,
);
