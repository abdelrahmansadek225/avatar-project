/// Single source of truth for bundled city image asset paths.
class CityImages {
  CityImages._();

  static const String directory = 'assets/images/cities';

  static String assetPath(String cityId) =>
      _assetPaths[cityId] ?? '$directory/$cityId.jpg';

  static const Map<String, String> _assetPaths = {
    'alexandria': '$directory/alexandria.jpg',
    'aswan': '$directory/aswan.jpg',
    'asyut': '$directory/asyut.jpg',
    'assiut': '$directory/asyut.jpg',
    'beheira': '$directory/beheira.jpg',
    'beni-suef': '$directory/beni-suef.jpg',
    'cairo': '$directory/cairo.jpg',
    'dahab': '$directory/dahab.jpg',
    'dakahlia': '$directory/dakahlia.jpg',
    'damietta': '$directory/damietta.jpg',
    'faiyum': '$directory/faiyum.jpg',
    'fayoum': '$directory/faiyum.jpg',
    'gharbia': '$directory/gharbia.jpg',
    'giza': '$directory/giza.jpg',
    'hurghada': '$directory/hurghada.jpg',
    'ismailia': '$directory/ismailia.jpg',
    'kafr-el-sheikh': '$directory/kafr-el-sheikh.jpg',
    'luxor': '$directory/luxor.jpg',
    'matrouh': '$directory/matrouh.jpg',
    'minya': '$directory/minya.jpg',
    'monufia': '$directory/monufia.jpg',
    'new-valley': '$directory/new-valley.jpg',
    'north-sinai': '$directory/north-sinai.jpg',
    'port-said': '$directory/port-said.jpg',
    'qalyubia': '$directory/qalyubiya.jpg',
    'qalyubiya': '$directory/qalyubiya.jpg',
    'qena': '$directory/qena.jpg',
    'red-sea': '$directory/red-sea.jpg',
    'sharm-el-sheikh': '$directory/sharm-el-sheikh.jpg',
    'sharqia': '$directory/sharqia.jpg',
    'sohag': '$directory/sohag.jpg',
    'south-sinai': '$directory/south-sinai.jpg',
    'suez': '$directory/suez.jpg',
  };
}
