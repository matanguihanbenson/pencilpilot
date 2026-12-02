/// The plain date a saved drawing is labelled with. One function, because the
/// library card, the gallery card and the full-screen viewer all show the same
/// fact and none of them should format it its own way.
String shortDateLabel(DateTime date) {
  final month = date.month.toString().padLeft(2, '0');
  final day = date.day.toString().padLeft(2, '0');
  return '${date.year}-$month-$day';
}
