class City {
  const City({
    required this.name,
    required this.region,
    required this.summary,
    required this.history,
    required this.geography,
    required this.landmarks,
    required this.culture,
    required this.accentHex,
  });

  final String name;
  final String region;
  final String summary;
  final String history;
  final String geography;
  final List<String> landmarks;
  final List<String> culture;
  final int accentHex;
}
