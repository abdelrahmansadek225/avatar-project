import 'package:culture_egypt/features/cities/data/models/city_model.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('fromJson maps every city field', () {
    final model = CityModel.fromJson(const {
      'id': 'cairo',
      'name': 'Cairo',
      'image': 'assets/images/cities/cairo.jpg',
      'shortDescription': 'Capital of Egypt',
      'history': 'Historic city',
      'geography': 'On the Nile',
      'famousPlaces': ['Khan el-Khalili'],
      'tourismInformation': 'Visit in winter',
    });

    expect(model.id, 'cairo');
    expect(model.name, 'Cairo');
    expect(model.famousPlaces, ['Khan el-Khalili']);
    expect(model.tourismInformation, 'Visit in winter');
  });

  test('fromJson rejects an empty required field', () {
    expect(
      () => CityModel.fromJson(const {
        'id': '',
        'name': 'Cairo',
        'image': 'image.jpg',
        'shortDescription': 'Description',
        'history': 'History',
        'geography': 'Geography',
        'famousPlaces': ['Museum'],
        'tourismInformation': 'Information',
      }),
      throwsFormatException,
    );
  });
}
