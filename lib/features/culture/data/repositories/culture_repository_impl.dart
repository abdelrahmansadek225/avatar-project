import 'package:culture_egypt/features/culture/data/models/city_model.dart';
import 'package:culture_egypt/features/culture/domain/entities/city.dart';
import 'package:culture_egypt/features/culture/domain/repositories/culture_repository.dart';

class CultureRepositoryImpl implements CultureRepository {
  @override
  Future<List<City>> getFeaturedCities() async {
    await Future<void>.delayed(const Duration(milliseconds: 450));
    return _cities;
  }
}

const _cities = <CityModel>[
  CityModel(
    name: 'Cairo',
    region: 'Greater Cairo',
    summary: 'Egyptian capital where medieval streets meet a modern skyline.',
    history:
        'Cairo grew into a political and cultural center after its Fatimid founding in the 10th century.',
    geography:
        'Built along the Nile near the Delta, with desert plateaus framing the city.',
    landmarks: ['Pyramids of Giza', 'Egyptian Museum', 'Khan el-Khalili'],
    culture: ['Traditional bazaars', 'Islamic architecture', 'Nile cruises'],
    accentHex: 0xFFD6A437,
  ),
  CityModel(
    name: 'Luxor',
    region: 'Upper Egypt',
    summary: 'An open-air museum of temples, tombs, and ancient Thebes.',
    history:
        'Luxor preserves the heart of ancient Thebes, a capital of the New Kingdom.',
    geography:
        'The Nile divides temple-rich east bank from the necropolis on the west bank.',
    landmarks: ['Karnak Temple', 'Valley of the Kings', 'Luxor Temple'],
    culture: ['Felucca rides', 'Archaeology trails', 'Handmade alabaster'],
    accentHex: 0xFF123C73,
  ),
  CityModel(
    name: 'Alexandria',
    region: 'Mediterranean Coast',
    summary: 'A sea-facing city shaped by Greco-Roman history and libraries.',
    history:
        'Founded by Alexander the Great, Alexandria became a legendary center of learning.',
    geography:
        'Stretches along the Mediterranean with harbors, beaches, and coastal districts.',
    landmarks: ['Bibliotheca Alexandrina', 'Qaitbay Citadel', 'Montaza Palace'],
    culture: ['Seafood cuisine', 'Corniche walks', 'Cosmopolitan heritage'],
    accentHex: 0xFF7EA6D9,
  ),
];
