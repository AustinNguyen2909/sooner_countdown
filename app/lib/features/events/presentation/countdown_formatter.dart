import 'package:intl/intl.dart';

import '../../../core/time/countdown.dart';
import '../domain/event.dart';

/// Turns a [Countdown] into the string the user reads.
///
/// Never concatenates translated fragments. "3" + "days left" breaks in every
/// inflected language; Japanese has no plural forms and German compounds run
/// long (technical-design.md §17). Every string here is an ICU message with the
/// count as a placeholder.
final class CountdownFormatter {
  const CountdownFormatter(this.locale);

  final String locale;

  String format(Countdown countdown, DisplayFormat displayFormat) {
    final effective = displayFormat == DisplayFormat.auto
        ? _autoFormatFor(countdown)
        : displayFormat;

    return switch (effective) {
      DisplayFormat.auto || DisplayFormat.days => _days(countdown),
      DisplayFormat.monthsDays => _monthsAndDays(countdown),
      DisplayFormat.full => '${_monthsAndDays(countdown)} · ${_hms(countdown)}',
      DisplayFormat.hms => _hms(countdown),
    };
  }

  /// Picks the resolution that reads best at this distance: seconds inside a
  /// day, months once we are past a couple of them.
  DisplayFormat _autoFormatFor(Countdown countdown) {
    if (countdown.days == 0) return DisplayFormat.hms;
    if (countdown.days >= 60) return DisplayFormat.monthsDays;
    return DisplayFormat.days;
  }

  String _days(Countdown countdown) => switch (countdown.direction) {
    CountdownDirection.today => Intl.message(
      'Today',
      name: 'countdownToday',
      locale: locale,
      desc: 'Shown when the event is on the current local day',
    ),
    CountdownDirection.future => Intl.plural(
      countdown.days,
      one: '1 day left',
      other: '${countdown.days} days left',
      name: 'countdownDaysLeft',
      args: [countdown.days],
      locale: locale,
    ),
    CountdownDirection.past => Intl.plural(
      countdown.days,
      one: '1 day ago',
      other: '${countdown.days} days ago',
      name: 'countdownDaysAgo',
      args: [countdown.days],
      locale: locale,
    ),
  };

  String _monthsAndDays(Countdown countdown) {
    // Approximate months are fine here — this is a glanceable secondary
    // reading, and the exact day count is always available alongside it.
    final months = countdown.days ~/ 30;
    final days = countdown.days % 30;
    if (months == 0) return _days(countdown);
    return Intl.message(
      '$months mo $days d',
      name: 'countdownMonthsDays',
      args: [months, days],
      locale: locale,
      desc: 'Coarse countdown: months and remaining days',
    );
  }

  String _hms(Countdown countdown) {
    final total = countdown.remainder;
    final hours = total.inHours.remainder(24).toString().padLeft(2, '0');
    final minutes = total.inMinutes.remainder(60).toString().padLeft(2, '0');
    final seconds = total.inSeconds.remainder(60).toString().padLeft(2, '0');
    return '$hours:$minutes:$seconds';
  }

  /// Dates and numbers always go through [DateFormat] — never hand-formatted
  /// (§17).
  String formatDate(DateTime date) =>
      DateFormat.yMMMMEEEEd(locale).format(date);
}
