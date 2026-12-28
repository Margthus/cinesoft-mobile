import 'package:flutter_test/flutter_test.dart';
import 'package:raf/core/constants/app_constants.dart';

void main() {
  test('AppConstants genre lookup works for Turkish and English', () {
    expect(AppConstants.genreName(878, 'tr-TR'), 'Bilim Kurgu');
    expect(AppConstants.genreName(878, 'en-US'), 'Sci-Fi');
  });
}
