class SummaryData {
  final double total;
  final Map<String, double> byCategory;
  final List<String> names;
  final List<double> buckets;
  final double highest;
  final int highestIndex;

  const SummaryData({
    required this.total,
    required this.byCategory,
    required this.names,
    required this.buckets,
    required this.highest,
    required this.highestIndex,
  });
}
