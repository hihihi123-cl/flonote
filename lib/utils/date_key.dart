String entryDateKey(DateTime dateTime) {
  final y = dateTime.year;
  final m = dateTime.month;
  final d = dateTime.day;
  return '$y-${m < 10 ? '0$m' : m}-${d < 10 ? '0$d' : d}';
}
