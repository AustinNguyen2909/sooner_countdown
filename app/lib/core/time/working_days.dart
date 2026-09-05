/// Bitmask of the days that count as working days.
///
/// Mon = 1, Tue = 2, Wed = 4, Thu = 8, Fri = 16, Sat = 32, Sun = 64
/// (technical-design.md §4.1).
extension type const WorkweekMask(int bits) {
  /// Monday to Friday — the default.
  static const WorkweekMask monToFri = WorkweekMask(31);

  /// Every day. Equivalent to not counting working days at all.
  static const WorkweekMask everyDay = WorkweekMask(127);

  /// Whether [weekday] (as [DateTime.monday] … [DateTime.sunday]) counts.
  bool includes(int weekday) => bits & (1 << (weekday - 1)) != 0;

  bool get isEmpty => bits & 127 == 0;
}

/// Counts working days from [from] to [to], both normalised to local midnight.
///
/// The start day is exclusive and the target day inclusive, so "tomorrow, and
/// tomorrow is a Monday" counts as 1. Returns a negative count when [to] is in
/// the past. v1 does not subtract public holidays (§7.4) — the UI says
/// "working days", not "business days", for exactly this reason.
int countWorkingDays({
  required DateTime from,
  required DateTime to,
  required WorkweekMask workweek,
}) {
  if (workweek.isEmpty) return 0;

  final forward = !to.isBefore(from);
  final start = forward ? from : to;
  final end = forward ? to : from;

  // Walk on a UTC noon anchor so DST-shortened days cannot skip or repeat.
  var cursor = DateTime.utc(start.year, start.month, start.day, 12);
  final target = DateTime.utc(end.year, end.month, end.day, 12);

  var count = 0;
  while (cursor.isBefore(target)) {
    cursor = cursor.add(const Duration(days: 1));
    if (workweek.includes(cursor.weekday)) count++;
  }

  return forward ? count : -count;
}
