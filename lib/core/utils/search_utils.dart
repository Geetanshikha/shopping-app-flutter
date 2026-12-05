/// Returns the items where every word in [query] appears in the text
/// returned by [searchableText]. An empty query returns all items.
List<T> filterBySearch<T>(
  List<T> items,
  String query,
  String Function(T item) searchableText,
) {
  final trimmed = query.trim().toLowerCase();
  if (trimmed.isEmpty) return items;

  final terms = trimmed.split(RegExp(r'\s+'));
  return items.where((item) {
    final text = searchableText(item).toLowerCase();
    return terms.every(text.contains);
  }).toList();
}
