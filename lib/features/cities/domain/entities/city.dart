class City {
  const City({
    required this.id,
    required this.name,
    required this.image,
    required this.shortDescription,
    required this.history,
    required this.geography,
    required this.famousPlaces,
    required this.tourismInformation,
    this.population = 'Population data unavailable',
    this.touristAttractions = const [],
  });

  final String id;
  final String name;
  final String image;
  final String shortDescription;
  final String history;
  final String geography;
  final List<String> famousPlaces;
  final String tourismInformation;
  final String population;
  final List<String> touristAttractions;
}
