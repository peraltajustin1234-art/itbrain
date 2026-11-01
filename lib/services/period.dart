/// Keys that name the weekly and monthly duel boards in Firestore.
/// A new week or month gives a new key, so the board starts empty.
String _two(int n) => n.toString().padLeft(2, '0');

/// The week starts on Monday.
String weekKey([DateTime? now]) {
  final d = now ?? DateTime.now();
  final monday = DateTime(d.year, d.month, d.day - (d.weekday - 1));
  return 'week-${monday.year}-${_two(monday.month)}-${_two(monday.day)}';
}


String monthKey([DateTime? now]) {
  final d = now ?? DateTime.now();
  return 'month-${d.year}-${_two(d.month)}';
}